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

const ANTHROPIC_VERSION = '2023-06-01';

function normalizeBaseUrl(baseUrl: string): string {
    return baseUrl.replace(/\/+$/, '');
}

function buildAnthropicHeaders(
    apiKey: string,
    customHeaders?: Record<string, string>,
): Record<string, string> {
    const headers: Record<string, string> = {
        'Content-Type': 'application/json',
        'anthropic-version': ANTHROPIC_VERSION,
        'anthropic-dangerous-direct-browser-access': 'true',
    };
    if (apiKey) {
        headers['x-api-key'] = apiKey;
    }
    if (customHeaders) {
        for (const [k, v] of Object.entries(customHeaders)) {
            headers[k] = v;
        }
    }
    return headers;
}

function convertMessagesForAnthropic(messages: GenerationMessage[]): {
    system: string;
    messages: Array<{ role: 'user' | 'assistant'; content: string }>;
} {
    const systemParts: string[] = [];
    const merged: Array<{ role: 'user' | 'assistant'; content: string }> = [];

    for (const msg of messages) {
        if (msg.role === 'system') {
            if (msg.content.trim()) systemParts.push(msg.content);
            continue;
        }
        const role: 'user' | 'assistant' = msg.role === 'assistant' ? 'assistant' : 'user';
        const last = merged[merged.length - 1];
        if (last && last.role === role) {
            last.content = `${last.content}\n\n${msg.content}`;
        } else {
            merged.push({ role, content: msg.content });
        }
    }

    // Anthropic Messages API requires the first non-system turn to be 'user'
    if (merged.length === 0) {
        merged.push({ role: 'user', content: 'Continue.' });
    } else if (merged[0].role !== 'user') {
        merged.unshift({ role: 'user', content: '[Start Roleplay]' });
    }

    return {
        system: systemParts.join('\n\n'),
        messages: merged,
    };
}

function buildAnthropicPayload(
    profile: ConnectionProfile,
    request: ChatGenerationRequest,
    stream: boolean,
): Record<string, unknown> {
    const { system, messages } = convertMessagesForAnthropic(request.messages);

    const payload: Record<string, unknown> = {
        ...(profile.extraBody ?? {}),
        ...(request.extraBody ?? {}),
        model: request.model || profile.model,
        max_tokens: request.max_tokens ?? 2048,
        messages,
        stream,
    };

    if (system) payload.system = system;
    if (request.temperature !== undefined) payload.temperature = request.temperature;
    if (request.top_p !== undefined) payload.top_p = request.top_p;
    if (request.top_k !== undefined) payload.top_k = request.top_k;
    if (request.stop && request.stop.length > 0) payload.stop_sequences = request.stop;

    return payload;
}

/**
 * Native Anthropic Claude Messages API (`/v1/messages`) adapter.
 * Supports `thinking_delta` + `text_delta` SSE streaming and `/v1/models`.
 */
export function createAnthropicProvider(
    profile: ConnectionProfile,
    transport: IHttpTransport,
): IGenerationProvider {
    const baseUrl = normalizeBaseUrl(profile.baseUrl || 'https://api.anthropic.com');

    return {
        id: profile.id,
        name: profile.name,

        async streamChat(
            request: ChatGenerationRequest,
            onChunk: (chunk: StreamChunk) => void,
        ): Promise<ChatCompletionResult> {
            const url = `${baseUrl}/v1/messages`;
            const headers = {
                ...buildAnthropicHeaders(profile.apiKey, profile.customHeaders),
                Accept: 'text/event-stream',
            };
            const payload = buildAnthropicPayload(profile, request, true);

            let content = '';
            let reasoning = '';
            let finishReason: string | undefined;
            let modelName = String(payload.model ?? '');
            let promptTokens: number | undefined;
            let completionTokens: number | undefined;

            const parser = createSSEParser((evt) => {
                const rawData = evt.data.trim();
                if (!rawData) return;

                let parsed: Record<string, unknown>;
                try {
                    parsed = JSON.parse(rawData) as Record<string, unknown>;
                } catch {
                    return;
                }

                const eventType = evt.event || (typeof parsed.type === 'string' ? parsed.type : '');

                if (eventType === 'message_start') {
                    const msg = parsed.message as Record<string, unknown> | undefined;
                    if (typeof msg?.model === 'string') modelName = msg.model;
                    const usage = msg?.usage as Record<string, unknown> | undefined;
                    if (typeof usage?.input_tokens === 'number') promptTokens = usage.input_tokens;
                } else if (eventType === 'content_block_delta') {
                    const delta = parsed.delta as Record<string, unknown> | undefined;
                    if (!delta) return;
                    if (delta.type === 'text_delta' && typeof delta.text === 'string') {
                        content += delta.text;
                        onChunk({ delta: delta.text });
                    } else if (delta.type === 'thinking_delta' && typeof delta.thinking === 'string') {
                        reasoning += delta.thinking;
                        onChunk({ delta: '', reasoningDelta: delta.thinking });
                    }
                } else if (eventType === 'message_delta') {
                    const delta = parsed.delta as Record<string, unknown> | undefined;
                    if (typeof delta?.stop_reason === 'string') finishReason = delta.stop_reason;
                    const usage = parsed.usage as Record<string, unknown> | undefined;
                    if (typeof usage?.output_tokens === 'number') completionTokens = usage.output_tokens;
                } else if (eventType === 'message_stop') {
                    onChunk({
                        delta: '',
                        done: true,
                        finishReason,
                        usage: {
                            promptTokens,
                            completionTokens,
                            totalTokens:
                                promptTokens !== undefined && completionTokens !== undefined
                                    ? promptTokens + completionTokens
                                    : undefined,
                        },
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
                usage:
                    promptTokens !== undefined || completionTokens !== undefined
                        ? {
                            promptTokens,
                            completionTokens,
                            totalTokens:
                                promptTokens !== undefined && completionTokens !== undefined
                                    ? promptTokens + completionTokens
                                    : undefined,
                        }
                        : undefined,
            };
        },

        async completeChat(request: ChatGenerationRequest): Promise<ChatCompletionResult> {
            const url = `${baseUrl}/v1/messages`;
            const headers = buildAnthropicHeaders(profile.apiKey, profile.customHeaders);
            const payload = buildAnthropicPayload(profile, request, false);

            const res = await transport.request({
                url,
                method: 'POST',
                headers,
                body: JSON.stringify(payload),
                signal: request.signal,
            });

            if (res.status < 200 || res.status >= 300) {
                throw new Error(`Anthropic request failed (${res.status}): ${res.body}`);
            }

            const data = JSON.parse(res.body) as Record<string, unknown>;
            const blocks = Array.isArray(data.content) ? data.content : [];
            let content = '';
            let reasoning = '';

            for (const block of blocks) {
                if (!block || typeof block !== 'object') continue;
                const b = block as Record<string, unknown>;
                if (b.type === 'text' && typeof b.text === 'string') {
                    content += b.text;
                } else if (b.type === 'thinking' && typeof b.thinking === 'string') {
                    reasoning += b.thinking;
                }
            }

            const u = data.usage as Record<string, unknown> | undefined;
            const inputTokens = typeof u?.input_tokens === 'number' ? u.input_tokens : undefined;
            const outputTokens = typeof u?.output_tokens === 'number' ? u.output_tokens : undefined;

            return {
                content,
                ...(reasoning ? { reasoning } : {}),
                finishReason: typeof data.stop_reason === 'string' ? data.stop_reason : undefined,
                model: typeof data.model === 'string' ? data.model : String(payload.model ?? ''),
                usage:
                    inputTokens !== undefined || outputTokens !== undefined
                        ? {
                            promptTokens: inputTokens,
                            completionTokens: outputTokens,
                            totalTokens:
                                inputTokens !== undefined && outputTokens !== undefined
                                    ? inputTokens + outputTokens
                                    : undefined,
                        }
                        : undefined,
            };
        },

        async listModels(signal?: AbortSignal): Promise<ModelInfo[]> {
            const url = `${baseUrl}/v1/models`;
            const headers = buildAnthropicHeaders(profile.apiKey, profile.customHeaders);

            const res = await transport.request({
                url,
                method: 'GET',
                headers,
                signal,
            });

            if (res.status < 200 || res.status >= 300) {
                throw new Error(`Anthropic listModels failed (${res.status}): ${res.body}`);
            }

            const parsed = JSON.parse(res.body) as Record<string, unknown>;
            const items = Array.isArray(parsed.data) ? parsed.data : [];

            return items
                .filter((item): item is Record<string, unknown> => Boolean(item && typeof item === 'object'))
                .map((item) => ({
                    id: String(item.id ?? ''),
                    name: String(item.display_name ?? item.id ?? ''),
                    ownedBy: 'anthropic',
                }))
                .filter((m) => Boolean(m.id));
        },
    };
}
