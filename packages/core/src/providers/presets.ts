import type { ProviderType } from '../types/index.js';

export interface ProviderPreset {
    key: string;
    name: string;
    provider: ProviderType;
    baseUrl: string;
    defaultModel: string;
    suggestedModels: string[];
    supportsImageGen?: boolean;
    defaultImageModel?: string;
    apiKeyPlaceholder?: string;
    docsUrl?: string;
}

/**
 * Built-in provider templates covering popular Chinese and global LLM & image providers.
 */
export const PROVIDER_PRESETS: ProviderPreset[] = [
    {
        key: 'deepseek',
        name: 'DeepSeek',
        provider: 'openai-compatible',
        baseUrl: 'https://api.deepseek.com/v1',
        defaultModel: 'deepseek-chat',
        suggestedModels: ['deepseek-chat', 'deepseek-reasoner'],
        apiKeyPlaceholder: 'sk-...',
        docsUrl: 'https://platform.deepseek.com/',
    },
    {
        key: 'openai',
        name: 'OpenAI',
        provider: 'openai-compatible',
        baseUrl: 'https://api.openai.com/v1',
        defaultModel: 'gpt-4o-mini',
        suggestedModels: ['gpt-4o', 'gpt-4o-mini', 'gpt-4.1', 'o3-mini'],
        supportsImageGen: true,
        defaultImageModel: 'gpt-image-1',
        apiKeyPlaceholder: 'sk-...',
        docsUrl: 'https://platform.openai.com/',
    },
    {
        key: 'anthropic',
        name: 'Anthropic Claude',
        provider: 'anthropic',
        baseUrl: 'https://api.anthropic.com',
        defaultModel: 'claude-3-7-sonnet-latest',
        suggestedModels: [
            'claude-sonnet-4-20250514',
            'claude-3-7-sonnet-latest',
            'claude-3-5-haiku-latest',
        ],
        apiKeyPlaceholder: 'sk-ant-...',
        docsUrl: 'https://console.anthropic.com/',
    },
    {
        key: 'gemini',
        name: 'Google Gemini',
        provider: 'gemini',
        baseUrl: 'https://generativelanguage.googleapis.com',
        defaultModel: 'gemini-2.5-flash',
        suggestedModels: ['gemini-2.5-pro', 'gemini-2.5-flash', 'gemini-2.0-flash'],
        apiKeyPlaceholder: 'AIza...',
        docsUrl: 'https://aistudio.google.com/',
    },
    {
        key: 'siliconflow',
        name: '硅基流动 (SiliconFlow)',
        provider: 'openai-compatible',
        baseUrl: 'https://api.siliconflow.cn/v1',
        defaultModel: 'deepseek-ai/DeepSeek-V3',
        suggestedModels: [
            'deepseek-ai/DeepSeek-V3',
            'deepseek-ai/DeepSeek-R1',
            'Qwen/Qwen2.5-72B-Instruct',
        ],
        supportsImageGen: true,
        defaultImageModel: 'black-forest-labs/FLUX.1-schnell',
        apiKeyPlaceholder: 'sk-...',
        docsUrl: 'https://cloud.siliconflow.cn/',
    },
    {
        key: 'doubao',
        name: '豆包 (Volcengine Ark)',
        provider: 'openai-compatible',
        baseUrl: 'https://ark.cn-beijing.volces.com/api/v3',
        defaultModel: 'doubao-1-5-pro-32k-250115',
        suggestedModels: [
            'doubao-1-5-pro-32k-250115',
            'doubao-1-5-thinking-pro-250415',
            'deepseek-r1-250120',
        ],
        apiKeyPlaceholder: 'Ark API Key',
        docsUrl: 'https://console.volcengine.com/ark',
    },
    {
        key: 'minimax',
        name: 'MiniMax',
        provider: 'openai-compatible',
        baseUrl: 'https://api.minimax.chat/v1',
        defaultModel: 'MiniMax-Text-01',
        suggestedModels: ['MiniMax-Text-01', 'abab6.5s-chat'],
        apiKeyPlaceholder: 'eyJ...',
        docsUrl: 'https://platform.minimaxi.com/',
    },
    {
        key: 'custom-openai',
        name: '自定义 OpenAI 兼容',
        provider: 'openai-compatible',
        baseUrl: 'https://your-proxy.example.com/v1',
        defaultModel: 'gpt-4o-mini',
        suggestedModels: [],
        supportsImageGen: true,
        apiKeyPlaceholder: 'sk-...',
    },
];

export function getProviderPreset(key: string): ProviderPreset | undefined {
    return PROVIDER_PRESETS.find((preset) => preset.key === key);
}
