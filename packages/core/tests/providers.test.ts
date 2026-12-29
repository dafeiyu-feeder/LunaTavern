import { describe, expect, it } from 'vitest';
import {
    PROVIDER_PRESETS,
    createDefaultProviderRegistry,
    createGenerationProvider,
} from '../src/index.js';
import type {
    ConnectionProfile,
    HttpRequestOptions,
    HttpResponse,
    HttpStreamOptions,
    IHttpTransport,
} from '../src/index.js';

function createMockTransport(handlers: {
    onRequest?: (opts: HttpRequestOptions) => HttpResponse;
    onStream?: (opts: HttpStreamOptions) => string[];
}): IHttpTransport {
    return {
        async request(opts) {
            if (!handlers.onRequest) throw new Error(`Unexpected request: ${opts.url}`);
            return handlers.onRequest(opts);
        },
        async streamSSE(opts) {
            if (!handlers.onStream) throw new Error(`Unexpected streamSSE: ${opts.url}`);
            const chunks = handlers.onStream(opts);
            for (const chunk of chunks) {
                opts.onChunk(chunk);
            }
            return { status: 200 };
        },
    };
}

describe('LLM & Image Providers + ProviderRegistry', () => {
    it('includes all required Chinese & global PROVIDER_PRESETS', () => {
        const keys = PROVIDER_PRESETS.map((p) => p.key);
        expect(keys).toEqual(
            expect.arrayContaining([
                'deepseek',
                'openai',
                'anthropic',
                'gemini',
                'siliconflow',
                'doubao',
                'minimax',
                'custom-openai',
            ]),
        );
    });

    it('streams OpenAI-compatible SSE with reasoning_content, lists models, and generates images (OpenAI + SiliconFlow)', async () => {
        const capturedUrls: string[] = [];
        const transport = createMockTransport({
            onStream(opts) {
                capturedUrls.push(opts.url);
                // Intentionally split SSE chunks mid-line to verify incremental buffering
                return [
                    'data: {"model":"deepseek-reasoner","choices":[{"delta":{"reasoning_content":"先分析"}}]}\n\n',
                    'data: {"choices":[{"delta":{"reasoning_content":"场景。"}}]}\n\n',
                    'data: {"choices":[{"delta":{"con',
                    'tent":"月光洒落。"}}]}\n\n',
                    'data: {"choices":[{"delta":{"content":"他轻声开口。"},"finish_reason":"stop"}],"usage":{"prompt_tokens":10,"completion_tokens":5,"total_tokens":15}}\n\n',
                    'data: [DONE]\n\n',
                ];
            },
            onRequest(opts) {
                capturedUrls.push(opts.url);
                if (opts.url.endsWith('/models')) {
                    return {
                        status: 200,
                        headers: {},
                        body: JSON.stringify({
                            data: [{ id: 'deepseek-reasoner', owned_by: 'deepseek' }, { id: 'deepseek-chat' }],
                        }),
                    };
                }
                if (opts.url.endsWith('/images/generations')) {
                    return {
                        status: 200,
                        headers: {},
                        body: JSON.stringify({
                            images: [{ url: 'https://cdn.siliconflow.cn/flux-1.png' }],
                        }),
                    };
                }
                return { status: 404, headers: {}, body: 'not found' };
            },
        });

        const profile: ConnectionProfile = {
            id: 'prof_ds',
            name: 'DeepSeek',
            provider: 'openai-compatible',
            baseUrl: 'https://api.deepseek.com/v1/',
            apiKey: 'sk-test',
            model: 'deepseek-reasoner',
            imageGen: {
                enabled: true,
                baseUrl: 'https://api.siliconflow.cn/v1',
                model: 'black-forest-labs/FLUX.1-schnell',
            },
            createdAt: 1,
            updatedAt: 1,
        };

        const provider = createGenerationProvider(profile, transport);

        const deltas: string[] = [];
        const reasonings: string[] = [];
        const result = await provider.streamChat(
            { messages: [{ role: 'user', content: '你好' }] },
            (chunk) => {
                if (chunk.delta) deltas.push(chunk.delta);
                if (chunk.reasoningDelta) reasonings.push(chunk.reasoningDelta);
            },
        );

        expect(result.content).toBe('月光洒落。他轻声开口。');
        expect(result.reasoning).toBe('先分析场景。');
        expect(result.finishReason).toBe('stop');
        expect(result.usage?.totalTokens).toBe(15);
        expect(deltas.join('')).toBe('月光洒落。他轻声开口。');
        expect(reasonings.join('')).toBe('先分析场景。');

        const models = await provider.listModels();
        expect(models.map((m) => m.id)).toEqual(['deepseek-chat', 'deepseek-reasoner']);

        const imgs = await provider.generateImage!({ prompt: 'moonlit bamboo forest' });
        expect(imgs).toHaveLength(1);
        expect(imgs[0].url).toBe('https://cdn.siliconflow.cn/flux-1.png');
        expect(capturedUrls).toContain('https://api.siliconflow.cn/v1/images/generations');
    });

    it('streams native Anthropic /v1/messages with thinking_delta and text_delta', async () => {
        let capturedBody = '';
        const transport = createMockTransport({
            onStream(opts) {
                capturedBody = opts.body ?? '';
                return [
                    'event: message_start\ndata: {"type":"message_start","message":{"model":"claude-3-7-sonnet","usage":{"input_tokens":42}}}\n\n',
                    'event: content_block_delta\ndata: {"type":"content_block_delta","delta":{"type":"thinking_delta","thinking":"Thinking deeply..."}}\n\n',
                    'event: content_block_delta\ndata: {"type":"content_block_delta","delta":{"type":"text_delta","text":"Hello from Claude!"}}\n\n',
                    'event: message_delta\ndata: {"type":"message_delta","delta":{"stop_reason":"end_turn"},"usage":{"output_tokens":12}}\n\n',
                    'event: message_stop\ndata: {"type":"message_stop"}\n\n',
                ];
            },
            onRequest() {
                return {
                    status: 200,
                    headers: {},
                    body: JSON.stringify({
                        data: [{ id: 'claude-3-7-sonnet-latest', display_name: 'Claude 3.7 Sonnet' }],
                    }),
                };
            },
        });

        const profile: ConnectionProfile = {
            id: 'prof_claude',
            name: 'Anthropic',
            provider: 'anthropic',
            baseUrl: 'https://api.anthropic.com',
            apiKey: 'sk-ant-test',
            model: 'claude-3-7-sonnet-latest',
            createdAt: 1,
            updatedAt: 1,
        };

        const provider = createGenerationProvider(profile, transport);
        const res = await provider.streamChat(
            {
                messages: [
                    { role: 'system', content: 'Stay in character.' },
                    { role: 'assistant', content: 'Greeting.' },
                    { role: 'user', content: 'Hi!' },
                ],
            },
            () => {},
        );

        expect(res.content).toBe('Hello from Claude!');
        expect(res.reasoning).toBe('Thinking deeply...');
        expect(res.usage?.totalTokens).toBe(54);

        const parsedReq = JSON.parse(capturedBody);
        expect(parsedReq.system).toBe('Stay in character.');
        expect(parsedReq.messages[0].role).toBe('user');

        const models = await provider.listModels();
        expect(models[0].id).toBe('claude-3-7-sonnet-latest');
    });

    it('streams native Gemini streamGenerateContent?alt=sse with thought and text parts', async () => {
        let capturedUrl = '';
        const transport = createMockTransport({
            onStream(opts) {
                capturedUrl = opts.url;
                return [
                    'data: {"candidates":[{"content":{"parts":[{"text":"Internal reasoning","thought":true}]}}]}\n\n',
                    'data: {"candidates":[{"content":{"parts":[{"text":"Gemini response."}]},"finishReason":"STOP"}],"usageMetadata":{"promptTokenCount":20,"candidatesTokenCount":8,"totalTokenCount":28}}\n\n',
                ];
            },
            onRequest() {
                return {
                    status: 200,
                    headers: {},
                    body: JSON.stringify({
                        models: [
                            {
                                name: 'models/gemini-2.5-flash',
                                displayName: 'Gemini 2.5 Flash',
                                supportedGenerationMethods: ['generateContent'],
                                inputTokenLimit: 1048576,
                            },
                        ],
                    }),
                };
            },
        });

        const profile: ConnectionProfile = {
            id: 'prof_gemini',
            name: 'Gemini',
            provider: 'gemini',
            baseUrl: 'https://generativelanguage.googleapis.com',
            apiKey: 'AIza-test',
            model: 'gemini-2.5-flash',
            createdAt: 1,
            updatedAt: 1,
        };

        const provider = createGenerationProvider(profile, transport);
        const res = await provider.streamChat(
            {
                messages: [
                    { role: 'system', content: 'System prompt' },
                    { role: 'user', content: 'Hello Gemini' },
                ],
            },
            () => {},
        );

        expect(capturedUrl).toContain('streamGenerateContent?alt=sse&key=AIza-test');
        expect(res.content).toBe('Gemini response.');
        expect(res.reasoning).toBe('Internal reasoning');
        expect(res.usage?.totalTokens).toBe(28);

        const models = await provider.listModels();
        expect(models[0].id).toBe('gemini-2.5-flash');
        expect(models[0].contextLength).toBe(1048576);
    });

    it('allows plugins to register custom provider adapters in ProviderRegistry', async () => {
        const registry = createDefaultProviderRegistry();
        registry.register({
            type: 'custom-mock-tts-llm',
            displayName: 'Mock Custom',
            create: (profile) => ({
                id: profile.id,
                name: profile.name,
                async streamChat(_req, onChunk) {
                    onChunk({ delta: 'Custom!', done: true });
                    return { content: 'Custom!' };
                },
                async completeChat() {
                    return { content: 'Custom!' };
                },
                async listModels() {
                    return [{ id: 'mock-1', name: 'Mock 1' }];
                },
            }),
        });

        const provider = registry.createProvider({
            id: 'p_custom',
            name: 'Custom',
            provider: 'custom-mock-tts-llm',
            baseUrl: '',
            apiKey: '',
            model: 'mock-1',
            createdAt: 1,
            updatedAt: 1,
        });

        const out = await provider.completeChat({ messages: [] });
        expect(out.content).toBe('Custom!');
    });
});
