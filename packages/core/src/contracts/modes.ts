import type {
    ChatCompletionPreset,
    ChatMessage,
    ChatSession,
    ConnectionProfile,
    ExternalPluginManifest,
    LunaBackupPayload,
    LunaCharacter,
    Persona,
    PluginConfigRecord,
    PromptRole,
    RegexScript,
    StoryMemoryEntry,
    ThemePack,
    WorldInfoBook,
} from '../types/index.js';

/**
 * LunaTavern's three-mode architecture:
 * - local: 100% offline/on-device IndexedDB + direct LLM API calls (Phase 1 Android APK)
 * - self-hosted: connects to user's own LunaTavern server (Mode 2)
 * - cloud: connects to LunaTavern Cloud Community & managed sync/marketplace (Mode 3)
 */
export type AppMode = 'local' | 'self-hosted' | 'cloud';

export interface GenerationMessage {
    role: PromptRole;
    content: string;
    name?: string;
}

export interface ChatGenerationRequest {
    messages: GenerationMessage[];
    model?: string;
    temperature?: number;
    top_p?: number;
    top_k?: number;
    max_tokens?: number;
    frequency_penalty?: number;
    presence_penalty?: number;
    repetition_penalty?: number;
    stop?: string[];
    stream?: boolean;
    extraBody?: Record<string, unknown>;
    signal?: AbortSignal;
}

export interface StreamChunk {
    delta: string;
    reasoningDelta?: string;
    done?: boolean;
    finishReason?: string;
    usage?: {
        promptTokens?: number;
        completionTokens?: number;
        totalTokens?: number;
    };
}

export interface ChatCompletionResult {
    content: string;
    reasoning?: string;
    finishReason?: string;
    model?: string;
    usage?: {
        promptTokens?: number;
        completionTokens?: number;
        totalTokens?: number;
    };
}

export interface ModelInfo {
    id: string;
    name: string;
    ownedBy?: string;
    contextLength?: number;
}

export interface ImageGenerationRequest {
    prompt: string;
    negativePrompt?: string;
    model?: string;
    size?: string;
    quality?: string;
    style?: string;
    n?: number;
    extraBody?: Record<string, unknown>;
    signal?: AbortSignal;
}

export interface ImageGenerationResult {
    /** Data URL (data:image/png;base64,...) or remote URL */
    url: string;
    b64Json?: string;
    revisedPrompt?: string;
}

/**
 * Unified generation provider contract implemented by local direct adapters
 * (OpenAI-compatible, Anthropic, Gemini) and future Mode 2/3 remote proxies.
 */
export interface IGenerationProvider {
    readonly id: string;
    readonly name: string;

    streamChat(
        request: ChatGenerationRequest,
        onChunk: (chunk: StreamChunk) => void,
    ): Promise<ChatCompletionResult>;

    completeChat(request: ChatGenerationRequest): Promise<ChatCompletionResult>;

    listModels(signal?: AbortSignal): Promise<ModelInfo[]>;

    generateImage?(request: ImageGenerationRequest): Promise<ImageGenerationResult[]>;
}

/**
 * Unified async persistence contract implemented by IndexedDB in Mode 1 (local)
 * and REST/WebSocket repositories in Mode 2 (self-hosted) & Mode 3 (cloud).
 */
export interface IDataRepository {
    // Characters
    listCharacters(): Promise<LunaCharacter[]>;
    getCharacter(id: string): Promise<LunaCharacter | null>;
    saveCharacter(character: LunaCharacter): Promise<void>;
    deleteCharacter(id: string): Promise<void>;

    // Chat Sessions
    listChats(characterId?: string): Promise<ChatSession[]>;
    getChat(id: string): Promise<ChatSession | null>;
    saveChat(chat: ChatSession): Promise<void>;
    deleteChat(id: string): Promise<void>;

    // Chat Messages
    listMessages(sessionId: string): Promise<ChatMessage[]>;
    saveMessage(message: ChatMessage): Promise<void>;
    saveMessages(messages: ChatMessage[]): Promise<void>;
    deleteMessage(id: string): Promise<void>;
    deleteMessagesBySession(sessionId: string): Promise<void>;

    // World Info Books
    listWorldBooks(): Promise<WorldInfoBook[]>;
    getWorldBook(id: string): Promise<WorldInfoBook | null>;
    saveWorldBook(book: WorldInfoBook): Promise<void>;
    deleteWorldBook(id: string): Promise<void>;

    // Presets
    listPresets(): Promise<ChatCompletionPreset[]>;
    getPreset(id: string): Promise<ChatCompletionPreset | null>;
    savePreset(preset: ChatCompletionPreset): Promise<void>;
    deletePreset(id: string): Promise<void>;

    // Personas
    listPersonas(): Promise<Persona[]>;
    getPersona(id: string): Promise<Persona | null>;
    savePersona(persona: Persona): Promise<void>;
    deletePersona(id: string): Promise<void>;

    // Regex Scripts
    listRegexScripts(): Promise<RegexScript[]>;
    saveRegexScript(script: RegexScript): Promise<void>;
    deleteRegexScript(id: string): Promise<void>;

    // Connection Profiles
    listConnectionProfiles(): Promise<ConnectionProfile[]>;
    getConnectionProfile(id: string): Promise<ConnectionProfile | null>;
    saveConnectionProfile(profile: ConnectionProfile): Promise<void>;
    deleteConnectionProfile(id: string): Promise<void>;

    // Story Memories
    listStoryMemories(filter?: { characterId?: string; sessionId?: string }): Promise<StoryMemoryEntry[]>;
    saveStoryMemory(entry: StoryMemoryEntry): Promise<void>;
    deleteStoryMemory(id: string): Promise<void>;

    // Plugin Configs & Custom Plugins
    listPluginConfigs(): Promise<PluginConfigRecord[]>;
    getPluginConfig(pluginId: string): Promise<PluginConfigRecord | null>;
    savePluginConfig(config: PluginConfigRecord): Promise<void>;

    listCustomPlugins(): Promise<ExternalPluginManifest[]>;
    saveCustomPlugin(plugin: ExternalPluginManifest): Promise<void>;
    deleteCustomPlugin(pluginId: string): Promise<void>;

    // Theme Packs
    listThemePacks(): Promise<ThemePack[]>;
    saveThemePack(theme: ThemePack): Promise<void>;
    deleteThemePack(id: string): Promise<void>;

    // Full Backup Export / Import
    exportBackup(): Promise<LunaBackupPayload>;
    importBackup(payload: LunaBackupPayload, options?: { merge?: boolean }): Promise<void>;
}

export interface SyncStatus {
    mode: AppMode;
    connected: boolean;
    lastSyncedAt?: number;
    pendingChanges: number;
    serverUrl?: string;
    userId?: string;
}

export interface CommunityCardSummary {
    id: string;
    name: string;
    tagline: string;
    category: string;
    tags: string[];
    avatarUrl: string;
    coverUrl?: string;
    author: string;
    downloads: number;
    likes: number;
    updatedAt: number;
}

export interface CommunityQuery {
    search?: string;
    category?: string;
    tags?: string[];
    sort?: 'trending' | 'newest' | 'popular';
    page?: number;
    pageSize?: number;
}

export interface SyncResult {
    pushed: number;
    pulled: number;
    conflicts: Array<{ entityType: string; entityId: string; resolution: 'local' | 'remote' }>;
    syncedAt: number;
}

/**
 * Sync & Community Discovery contract for Mode 2 (self-hosted) and Mode 3 (cloud).
 */
export interface ISyncProvider {
    readonly mode: AppMode;

    getStatus(): Promise<SyncStatus>;

    syncNow(options?: { direction?: 'both' | 'push' | 'pull' }): Promise<SyncResult>;

    discoverCharacters?(query?: CommunityQuery): Promise<{
        items: CommunityCardSummary[];
        total: number;
        page: number;
    }>;

    downloadCommunityCharacter?(cardId: string): Promise<LunaCharacter>;

    publishCharacter?(character: LunaCharacter, options?: { visibility?: 'public' | 'unlisted' }): Promise<{
        remoteId: string;
        url?: string;
    }>;
}
