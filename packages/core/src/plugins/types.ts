import type {
    ChatCompletionPreset,
    ChatMessage,
    LunaCharacter,
    Persona,
    PromptRole,
    RegexScript,
    StoryMemoryEntry,
    ThemePack,
    WorldInfoBook,
} from '../types/index.js';
import type { MacroContext, MacroHandler } from '../macros/engine.js';
import type { ProviderAdapter } from '../providers/registry.js';
import type { EventBus } from './eventBus.js';

export type PluginSlotName =
    | 'chat-toolbar'
    | 'message-actions'
    | 'chat-drawer'
    | 'profile-settings'
    | 'discover-card';

export interface PluginSlotRegistration {
    id: string;
    pluginId: string;
    slot: PluginSlotName;
    title: string;
    icon?: string;
    description?: string;
    order?: number;
    actionId?: string;
    payload?: Record<string, unknown>;
}

export interface PromptInjectionItem {
    role: PromptRole;
    content: string;
    position: 'start' | 'before_history' | 'end';
    identifier?: string;
}

export interface PromptMessage {
    role: PromptRole;
    content: string;
    identifier?: string;
}

export interface BeforePromptBuildContext {
    character: LunaCharacter;
    persona?: Persona;
    preset: ChatCompletionPreset;
    messages: ChatMessage[];
    worldBooks: WorldInfoBook[];
    storyMemories: StoryMemoryEntry[];
    regexScripts: RegexScript[];
    macroContext: MacroContext;
    extraInjections: PromptInjectionItem[];
}

export interface AfterPromptBuildContext {
    character: LunaCharacter;
    persona?: Persona;
    preset: ChatCompletionPreset;
    promptMessages: PromptMessage[];
    estimatedTokens: number;
}

export interface MessageHookPayload {
    role: 'user' | 'assistant' | 'system';
    text: string;
    reasoning?: string;
    character?: LunaCharacter;
    sessionId?: string;
    depth?: number;
    macroContext?: MacroContext;
    regexScripts?: RegexScript[];
    /** Structured outputs written by plugins (e.g. reasoningSegments, htmlBlocks) */
    metadata: Record<string, unknown>;
}

export type BeforePromptBuildHook = (ctx: BeforePromptBuildContext) => void | Promise<void>;
export type AfterPromptBuildHook = (ctx: AfterPromptBuildContext) => void | Promise<void>;
export type MessageTransformHook = (payload: MessageHookPayload) => void | Promise<void>;

export interface PluginStorage {
    get<T = unknown>(key: string): T | undefined;
    set(key: string, value: unknown): void;
    remove(key: string): void;
    getAll(): Record<string, unknown>;
}

export interface LunaPluginContext {
    readonly pluginId: string;
    readonly storage: PluginStorage;
    readonly events: EventBus;

    getSetting<T>(key: string, fallback: T): T;
    setSetting(key: string, value: unknown): void;

    registerSlot(slot: Omit<PluginSlotRegistration, 'pluginId'>): () => void;
    registerMacro(name: string, handler: MacroHandler): () => void;
    registerProvider(adapter: ProviderAdapter): () => void;
    registerTheme(theme: ThemePack): () => void;

    onBeforePromptBuild(hook: BeforePromptBuildHook): () => void;
    onAfterPromptBuild(hook: AfterPromptBuildHook): () => void;
    onBeforeSend(hook: MessageTransformHook): () => void;
    onAfterReceive(hook: MessageTransformHook): () => void;
    onDisplayTransform(hook: MessageTransformHook): () => void;
}

export interface LunaPlugin {
    readonly id: string;
    readonly name: string;
    readonly version: string;
    readonly description: string;
    readonly author?: string;
    readonly isBuiltin?: boolean;
    readonly defaultEnabled?: boolean;
    readonly defaultSettings?: Record<string, unknown>;

    setup(ctx: LunaPluginContext): void | Promise<void>;
    teardown?(): void | Promise<void>;
}

export interface PluginErrorRecord {
    pluginId: string;
    phase: string;
    message: string;
    timestamp: number;
}

export interface PluginInfoSnapshot {
    id: string;
    name: string;
    version: string;
    description: string;
    author?: string;
    isBuiltin: boolean;
    enabled: boolean;
    settings: Record<string, unknown>;
    lastError?: string;
}
