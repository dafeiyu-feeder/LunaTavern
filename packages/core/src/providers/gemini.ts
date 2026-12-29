import type {
    ChatCompletionResult,
    ChatGenerationRequest,
    GenerationMessage,
    IGenerationProvider,
    ModelInfo,
    StreamChunk,
} from '../contracts/modes.js';
import type { ConnectionProfile } from '../types/index.js';
import type { IHttpTransport } from './transport.js';
import { createSSEParser } from './transport.js';

function normalizeBaseUrl(baseUrl: string): string {
    return baseUrl.replace(/\/+$/, '');
}

function buildGeminiHeaders(customHeaders?: Record<string, string>): Record<string, string> {
    return {
        'Content-Type': 'application/json',
        ...(customHeaders ?? {}),
    };
}

function convertMessagesForGemini(messages: GenerationMessage[]): {
    systemInstruction?: { parts: Array<{ text: string }> };
    contents: Array<{ role: 'user' | 'model'; parts: Array<{ text: string }> }>;
} {
    const systemParts: string[] = [];
    const contents: Array<{ role: 'user' | 'model'; parts: Array<{ text: string }> }> = [];

    for (const msg of messages) {
        if (msg.role === 'system') {
            if (msg.content.trim()) systemParts.push(msg.content);
            continue;
        }
        const role: 'user' | 'model' = msg.role === 'assistant' ? 'model' : 'user';
        const last = contents[contents.length - 1];
        if (last && last.role === role) {
            last.parts.push({ text: msg.content });
        } else {
            contents.push({ role, parts: [{ text: msg.content }] });
        }
    }

    if (contents.length === 0) {
        contents.push({ role: 'user', parts: [{ text: 'Continue.' }] });
    }

    return {
        ...(systemParts.length > 0
            ? { systemInstruction: { parts: [{ text: systemParts.join('\n\n') }] } }
            : {}),
        contents,
    };
}

function buildGeminiPayload(
    profile: ConnectionProfile,
    request: ChatGenerationRequest,
): Record<string, unknown> {
    const { systemInstruction, contents } = convertMessagesForGemini(request.messages);
    const generationConfig: Record<string, unknown> = {};

    if (request.temperature !== undefined) generationConfig.temperature = request.temperature;
    if (request.top_p !== undefined) generationConfig.topP = request.top_p;
    if (request.top_k !== undefined) generationConfig.topK = request.top_k;
    if (request.max_tokens !== undefined) generationConfig.maxOutputTokens = request.max_tokens;
    if (request.stop && request.stop.length > 0) generationConfig.stopSequences = request.stop;

    return {
        ...(profile.extraBody ?? {}),
        ...(request.extraBody ?? {}),
        ...(systemInstruction ? { systemInstruction } : {}),
        contents,
        ...(Object.keys(generationConfig).length > 0 ? { generationConfig } : {}),
    };
}

function stripModelsPrefix(model: string): string {
    return model.replace(/^models\//, '');
}

/**
 * Native Google Gemini API (`v1beta/models/{model}:streamGenerateContent?alt=sse`) adapter.
 */
export function createGeminiProvider(
    profile: ConnectionProfile,
    transport: IHttpTransport,
): IGenerationProvider {
    const baseUrl = normalizeBaseUrl(profile.baseUrl || 'https://generativelanguage.googleapis.com');

    return {
        id: profile.id,
        name: profile.name,

        async streamChat(
            request: ChatGenerationRequest,
            onChunk: (chunk: StreamChunk) => void,
        ): Promise<ChatCompletionResult> {
            const model = stripModelsPrefix(request.model || profile.model || 'gemini-2.5-flash');
            const keyParam = profile.apiKey ? `&key=${encodeURIComponent(profile.apiKey)}` : '';
            const url = `${baseUrl}/v1beta/models/${encodeURIComponent(model)}:streamGenerateContent?alt=sse${keyParam}`;
            const payload = buildGeminiPayload(profile, request);

            let content = '';
            let reasoning = '';
            let finishReason: string | undefined;
            let usage: ChatCompletionResult['usage'];

            const parser = createSSEParser((evt) => {
                const rawData = evt.data.trim();
                if (!rawData) return;

                let parsed: Record<string, unknown>;
                try {
                    parsed = JSON.parse(rawData) as Record<string, unknown>;
                } catch {
                    return;
                }

                if (parsed.usageMetadata && typeof parsed.usageMetadata === 'object') {
                    const u = parsed.usageMetadata as Record<string, unknown>;
                    usage = {
                        promptTokens: typeof u.promptTokenCount === 'number' ? u.promptTokenCount : undefined,
                        completionTokens:
                            typeof u.candidatesTokenCount === 'number' ? u.candidatesTokenCount : undefined,
                        totalTokens: typeof u.totalTokenCount === 'number' ? u.totalTokenCount : undefined,
                    };
                }

                const candidates = Array.isArray(parsed.candidates) ? parsed.candidates : [];
                const candidate = candidates[0] as Record<string, unknown> | undefined;
                if (!candidate) return;

                if (typeof candidate.finishReason === 'string') {
                    finishReason = candidate.finishReason;
                }

                const contentObj = candidate.content as Record<string, unknown> | undefined;
                const parts = Array.isArray(contentObj?.parts) ? contentObj.parts : [];

                for (const part of parts) {
                    if (!part || typeof part !== 'object') continue;
                    const p = part as Record<string, unknown>;
                    if (typeof p.text !== 'string' || !p.text) continue;
                    if (p.thought === true) {
                        reasoning += p.text;
                        onChunk({ delta: '', reasoningDelta: p.text, finishReason });
                    } else {
                        content += p.text;
                        onChunk({ delta: p.text, finishReason });
                    }
                }
            });

            await transport.streamSSE({
                url,
                method: 'POST',
                headers: {
                    ...buildGeminiHeaders(profile.customHeaders),
                    Accept: 'text/event-stream',
                },
                body: JSON.stringify(payload),
                signal: request.signal,
                onChunk: (chunk) => parser.feed(chunk),
            });

            parser.flush();
            onChunk({ delta: '', done: true, finishReason, usage });

            return {
                content,
                ...(reasoning ? { reasoning } : {}),
                finishReason,
                model,
                usage,
            };
        },

        async completeChat(request: ChatGenerationRequest): Promise<ChatCompletionResult> {
            const model = stripModelsPrefix(request.model || profile.model || 'gemini-2.5-flash');
            const keyParam = profile.apiKey ? `?key=${encodeURIComponent(profile.apiKey)}` : '';
            const url = `${baseUrl}/v1beta/models/${encodeURIComponent(model)}:generateContent${keyParam}`;
            const payload = buildGeminiPayload(profile, request);

            const res = await transport.request({
                url,
                method: 'POST',
                headers: buildGeminiHeaders(profile.customHeaders),
                body: JSON.stringify(payload),
                signal: request.signal,
            });

            if (res.status < 200 || res.status >= 300) {
                throw new Error(`Gemini request failed (${res.status}): ${res.body}`);
            }

            const data = JSON.parse(res.body) as Record<string, unknown>;
            const candidates = Array.isArray(data.candidates) ? data.candidates : [];
            const candidate = candidates[0] as Record<string, unknown> | undefined;
            const contentObj = candidate?.content as Record<string, unknown> | undefined;
            const parts = Array.isArray(contentObj?.parts) ? contentObj.parts : [];

            let content = '';
            let reasoning = '';
            for (const part of parts) {
                if (!part || typeof part !== 'object') continue;
                const p = part as Record<string, unknown>;
                if (typeof p.text !== 'string') continue;
                if (p.thought === true) {
                    reasoning += p.text;
                } else {
                    content += p.text;
                }
            }

            const u = data.usageMetadata as Record<string, unknown> | undefined;

            return {
                content,
                ...(reasoning ? { reasoning } : {}),
                finishReason: typeof candidate?.finishReason === 'string' ? candidate.finishReason : undefined,
                model,
                usage: u
                    ? {
                        promptTokens: typeof u.promptTokenCount === 'number' ? u.promptTokenCount : undefined,
                        completionTokens:
                            typeof u.candidatesTokenCount === 'number' ? u.candidatesTokenCount : undefined,
                        totalTokens: typeof u.totalTokenCount === 'number' ? u.totalTokenCount : undefined,
                    }
                    : undefined,
            };
        },

        async listModels(signal?: AbortSignal): Promise<ModelInfo[]> {
            const keyParam = profile.apiKey ? `?key=${encodeURIComponent(profile.apiKey)}` : '';
            const url = `${baseUrl}/v1beta/models${keyParam}`;

            const res = await transport.request({
                url,
                method: 'GET',
                headers: buildGeminiHeaders(profile.customHeaders),
                signal,
            });

            if (res.status < 200 || res.status >= 300) {
                throw new Error(`Gemini listModels failed (${res.status}): ${res.body}`);
            }

            const parsed = JSON.parse(res.body) as Record<string, unknown>;
            const models = Array.isArray(parsed.models) ? parsed.models : [];

            return models
                .filter((m): m is Record<string, unknown> => Boolean(m && typeof m === 'object'))
                .filter((m) => {
                    const methods = m.supportedGenerationMethods;
                    return !Array.isArray(methods) || methods.includes('generateContent');
                })
                .map((m) => {
                    const rawName = String(m.name ?? '');
                    const id = stripModelsPrefix(rawName);
                    return {
                        id,
                        name: typeof m.displayName === 'string' ? m.displayName : id,
                        ownedBy: 'google',
                        contextLength:
                            typeof m.inputTokenLimit === 'number' ? m.inputTokenLimit : undefined,
                    };
                })
                .filter((m) => Boolean(m.id));
        },
    };
}
