import type { IGenerationProvider } from '../contracts/modes.js';
import type { ConnectionProfile } from '../types/index.js';
import type { IHttpTransport } from './transport.js';
import { createFetchHttpTransport } from './transport.js';
import { createOpenAICompatibleProvider } from './openaiCompatible.js';
import { createAnthropicProvider } from './anthropic.js';
import { createGeminiProvider } from './gemini.js';

export type ProviderAdapterKind = 'llm' | 'image' | 'tts';

export interface ProviderAdapter {
    type: string;
    displayName: string;
    kind?: ProviderAdapterKind;
    create(profile: ConnectionProfile, transport: IHttpTransport): IGenerationProvider;
}

/**
 * Extensible ProviderRegistry allowing built-in adapters and third-party plugins
 * to register new LLM, Image, or TTS providers dynamically.
 */
export class ProviderRegistry {
    private readonly adapters = new Map<string, ProviderAdapter>();

    register(adapter: ProviderAdapter): () => void {
        const key = adapter.type.trim().toLowerCase();
        this.adapters.set(key, adapter);
        return () => {
            if (this.adapters.get(key) === adapter) {
                this.adapters.delete(key);
            }
        };
    }

    unregister(type: string): void {
        this.adapters.delete(type.trim().toLowerCase());
    }

    get(type: string): ProviderAdapter | undefined {
        return this.adapters.get(type.trim().toLowerCase());
    }

    list(kind?: ProviderAdapterKind): ProviderAdapter[] {
        const all = Array.from(this.adapters.values());
        if (!kind) return all;
        return all.filter((a) => (a.kind ?? 'llm') === kind);
    }

    createProvider(
        profile: ConnectionProfile,
        transport: IHttpTransport = createFetchHttpTransport(),
    ): IGenerationProvider {
        const adapter = this.get(profile.provider);
        if (!adapter) {
            throw new Error(`Unsupported provider type: "${profile.provider}"`);
        }
        return adapter.create(profile, transport);
    }
}

/**
 * Creates a ProviderRegistry pre-loaded with openai-compatible, anthropic, and gemini adapters.
 */
export function createDefaultProviderRegistry(): ProviderRegistry {
    const registry = new ProviderRegistry();

    registry.register({
        type: 'openai-compatible',
        displayName: 'OpenAI Compatible',
        kind: 'llm',
        create: createOpenAICompatibleProvider,
    });

    registry.register({
        type: 'anthropic',
        displayName: 'Anthropic Claude',
        kind: 'llm',
        create: createAnthropicProvider,
    });

    registry.register({
        type: 'gemini',
        displayName: 'Google Gemini',
        kind: 'llm',
        create: createGeminiProvider,
    });

    return registry;
}

const DEFAULT_PROVIDER_REGISTRY = createDefaultProviderRegistry();

export function createGenerationProvider(
    profile: ConnectionProfile,
    transport: IHttpTransport = createFetchHttpTransport(),
    registry: ProviderRegistry = DEFAULT_PROVIDER_REGISTRY,
): IGenerationProvider {
    return registry.createProvider(profile, transport);
}
