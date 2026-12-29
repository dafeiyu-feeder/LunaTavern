import type {
    ChatCompletionResult,
    ChatGenerationRequest,
    IGenerationProvider,
    ImageGenerationRequest,
    ImageGenerationResult,
    ModelInfo,
    StreamChunk,
} from '../contracts/modes.js';
import type { ConnectionProfile } from '../types/index.js';
import type { IHttpTransport } from './transport.js';
import { createSSEParser } from './transport.js';

function normalizeBaseUrl(baseUrl: string): string {
    return baseUrl.replace(/\/+$/, '');
}

function buildAuthHeaders(
    apiKey: string,
    customHeaders?: Record<string, string>,
): Record<string, string> {
    const headers: Record<string, string> = {
        'Content-Type': 'application/json',
    };
    if (apiKey) {
        headers.Authorization = `Bearer ${apiKey}`;
    }
    if (customHeaders) {
        for (const [k, v] of Object.entries(customHeaders)) {
            headers[k] = v;
        }
    }
    return headers;
}

function buildChatPayload(
    profile: ConnectionProfile,
    request: ChatGenerationRequest,
    stream: boolean,
): Record<string, unknown> {
    const payload: Record<string, unknown> = {
        ...(profile.extraBody ?? {}),
        ...(request.extraBody ?? {}),
        model: request.model || profile.model,
        messages: request.messages.map((m) => ({
            role: m.role,
            content: m.content,
            ...(m.name ? { name: m.name } : {}),
        })),
        stream,
    };

    if (request.temperature !== undefined) payload.temperature = request.temperature;
    if (request.top_p !== undefined) payload.top_p = request.top_p;
    if (request.max_tokens !== undefined) payload.max_tokens = request.max_tokens;
    if (request.frequency_penalty !== undefined) payload.frequency_penalty = request.frequency_penalty;
    if (request.presence_penalty !== undefined) payload.presence_penalty = request.presence_penalty;
    if (request.repetition_penalty !== undefined) payload.repetition_penalty = request.repetition_penalty;
    if (request.stop && request.stop.length > 0) payload.stop = request.stop;

    return payload;
}

/**
 * OpenAI-compatible provider adapter supporting DeepSeek, OpenAI, SiliconFlow,
 * Volcengine Ark (Doubao), MiniMax, and custom relays.
 * Supports `delta.content`, `delta.reasoning_content` (DeepSeek R1 / Ark),
 * `listModels`, and `generateImage` (`/images/generations`).
 */
export function createOpenAICompatibleProvider(
    profile: ConnectionProfile,
    transport: IHttpTransport,
): IGenerationProvider {
    const baseUrl = normalizeBaseUrl(profile.baseUrl || 'https://api.openai.com/v1');

    return {
        id: profile.id,
        name: profile.name,

        async streamChat(
            request: ChatGenerationRequest,
            onChunk: (chunk: StreamChunk) => void,
        ): Promise<ChatCompletionResult> {
            const url = `${baseUrl}/chat/completions`;
            const headers = {
                ...buildAuthHeaders(profile.apiKey, profile.customHeaders),
                Accept: 'text/event-stream',
            };
            const payload = buildChatPayload(profile, request, true);

            let content = '';
            let reasoning = '';
            let finishReason: string | undefined;
            let usage: ChatCompletionResult['usage'];
            let modelName = String(payload.model ?? '');

            const parser = createSSEParser((evt) => {
                const rawData = evt.data.trim();
                if (!rawData) return;
                if (rawData === '[DONE]') {
                    onChunk({ delta: '', done: true, finishReason, usage });
                    return;
                }

                let parsed: Record<string, unknown>;
                try {
                    parsed = JSON.parse(rawData) as Record<string, unknown>;
                } catch {
                    return;
                }

                if (typeof parsed.model === 'string') {
                    modelName = parsed.model;
                }

                if (parsed.usage && typeof parsed.usage === 'object') {
                    const u = parsed.usage as Record<string, unknown>;
                    usage = {
                        promptTokens: typeof u.prompt_tokens === 'number' ? u.prompt_tokens : undefined,
                        completionTokens: typeof u.completion_tokens === 'number' ? u.completion_tokens : undefined,
                        totalTokens: typeof u.total_tokens === 'number' ? u.total_tokens : undefined,
                    };
                }

                const choices = Array.isArray(parsed.choices) ? parsed.choices : [];
                const choice = choices[0] as Record<string, unknown> | undefined;
                if (!choice) return;

                if (typeof choice.finish_reason === 'string') {
                    finishReason = choice.finish_reason;
                }

                const deltaObj = choice.delta as Record<string, unknown> | undefined;
                if (!deltaObj) return;

                const textDelta = typeof deltaObj.content === 'string' ? deltaObj.content : '';
                const reasoningDelta =
                    typeof deltaObj.reasoning_content === 'string'
                        ? deltaObj.reasoning_content
                        : typeof deltaObj.reasoning === 'string'
                            ? deltaObj.reasoning
                            : '';

                if (textDelta || reasoningDelta) {
                    content += textDelta;
                    reasoning += reasoningDelta;
                    onChunk({
                        delta: textDelta,
                        ...(reasoningDelta ? { reasoningDelta } : {}),
                        finishReason,
                    });
                }
            });

            await transport.streamSSE({
                url,
                method: 'POST',
                headers,
                body: JSON.stringify(payload),
                signal: request.signal,
                onChunk: (chunk) => parser.feed(chunk),
            });

            parser.flush();

            return {
                content,
                ...(reasoning ? { reasoning } : {}),
                finishReason,
                model: modelName,
                usage,
            };
        },

        async completeChat(request: ChatGenerationRequest): Promise<ChatCompletionResult> {
            const url = `${baseUrl}/chat/completions`;
            const headers = buildAuthHeaders(profile.apiKey, profile.customHeaders);
            const payload = buildChatPayload(profile, request, false);

            const res = await transport.request({
                url,
                method: 'POST',
                headers,
                body: JSON.stringify(payload),
                signal: request.signal,
            });

            if (res.status < 200 || res.status >= 300) {
                throw new Error(`OpenAI-compatible request failed (${res.status}): ${res.body}`);
            }

            const data = JSON.parse(res.body) as Record<string, unknown>;
            const choices = Array.isArray(data.choices) ? data.choices : [];
            const choice = choices[0] as Record<string, unknown> | undefined;
            const message = choice?.message as Record<string, unknown> | undefined;

            const content = typeof message?.content === 'string' ? message.content : '';
            const reasoning =
                typeof message?.reasoning_content === 'string'
                    ? message.reasoning_content
                    : typeof message?.reasoning === 'string'
                        ? message.reasoning
                        : undefined;

            const u = data.usage as Record<string, unknown> | undefined;

            return {
                content,
                reasoning,
                finishReason: typeof choice?.finish_reason === 'string' ? choice.finish_reason : undefined,
                model: typeof data.model === 'string' ? data.model : String(payload.model ?? ''),
                usage: u
                    ? {
                        promptTokens: typeof u.prompt_tokens === 'number' ? u.prompt_tokens : undefined,
                        completionTokens: typeof u.completion_tokens === 'number' ? u.completion_tokens : undefined,
                        totalTokens: typeof u.total_tokens === 'number' ? u.total_tokens : undefined,
                    }
                    : undefined,
            };
        },

        async listModels(signal?: AbortSignal): Promise<ModelInfo[]> {
            const url = `${baseUrl}/models`;
            const headers = buildAuthHeaders(profile.apiKey, profile.customHeaders);

            const res = await transport.request({
                url,
                method: 'GET',
                headers,
                signal,
            });

            if (res.status < 200 || res.status >= 300) {
                throw new Error(`Failed to fetch models (${res.status}): ${res.body}`);
            }

            const parsed = JSON.parse(res.body) as Record<string, unknown>;
            const list = Array.isArray(parsed.data) ? parsed.data : [];

            return list
                .filter((item): item is Record<string, unknown> => Boolean(item && typeof item === 'object'))
                .map((item) => ({
                    id: String(item.id ?? ''),
                    name: String(item.id ?? ''),
                    ownedBy: typeof item.owned_by === 'string' ? item.owned_by : undefined,
                }))
                .filter((m) => Boolean(m.id))
                .sort((a, b) => a.id.localeCompare(b.id));
        },

        async generateImage(request: ImageGenerationRequest): Promise<ImageGenerationResult[]> {
            const imgCfg = profile.imageGen;
            const imgBaseUrl = normalizeBaseUrl(imgCfg?.baseUrl || baseUrl);
            const imgApiKey = imgCfg?.apiKey || profile.apiKey;
            const url = `${imgBaseUrl}/images/generations`;

            const headers = buildAuthHeaders(imgApiKey, profile.customHeaders);
            const body: Record<string, unknown> = {
                ...(imgCfg?.extraBody ?? {}),
                ...(request.extraBody ?? {}),
                model: request.model || imgCfg?.model || 'dall-e-3',
                prompt: request.prompt,
                ...(request.negativePrompt || imgCfg?.negativePrompt
                    ? { negative_prompt: request.negativePrompt || imgCfg?.negativePrompt }
                    : {}),
                ...(request.size || imgCfg?.size ? { size: request.size || imgCfg?.size } : {}),
                ...(request.quality || imgCfg?.quality ? { quality: request.quality || imgCfg?.quality } : {}),
                ...(request.style || imgCfg?.style ? { style: request.style || imgCfg?.style } : {}),
                ...(request.n !== undefined ? { n: request.n } : {}),
            };

            const res = await transport.request({
                url,
                method: 'POST',
                headers,
                body: JSON.stringify(body),
                signal: request.signal,
            });

            if (res.status < 200 || res.status >= 300) {
                throw new Error(`Image generation failed (${res.status}): ${res.body}`);
            }

            const parsed = JSON.parse(res.body) as Record<string, unknown>;
            // OpenAI returns `{ data: [{ url, b64_json, revised_prompt }] }`
            // SiliconFlow Flux returns `{ images: [{ url }] }`
            const rawItems = Array.isArray(parsed.data)
                ? parsed.data
                : Array.isArray(parsed.images)
                    ? parsed.images
                    : [];

            return rawItems
                .filter((item): item is Record<string, unknown> => Boolean(item && typeof item === 'object'))
                .map((item) => {
                    const b64 = typeof item.b64_json === 'string' ? item.b64_json : undefined;
                    const directUrl = typeof item.url === 'string' ? item.url : undefined;
                    const urlOut = directUrl ?? (b64 ? `data:image/png;base64,${b64}` : '');
                    return {
                        url: urlOut,
                        b64Json: b64,
                        revisedPrompt:
                            typeof item.revised_prompt === 'string' ? item.revised_prompt : undefined,
                    };
                })
                .filter((img) => Boolean(img.url));
        },
    };
}
