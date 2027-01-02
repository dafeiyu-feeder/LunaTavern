/**
 * Core TypeScript domain models for Otherlane.
 * Designed for full SillyTavern V2 / World Info / Preset / Regex compatibility
 * alongside MaoBox/Xingye-inspired mobile UI metadata and three-mode extensibility.
 */

export type WorldInfoPosition =
    | 'before_char'
    | 'after_char'
    | 'before_an'
    | 'after_an'
    | 'at_depth';

/**
 * SillyTavern World Info selective logic:
 * - 0: AND_ANY (at least one secondary key matches)
 * - 1: NOT_ALL (not all secondary keys match)
 * - 2: NOT_ANY (no secondary key matches)
 * - 3: AND_ALL (all secondary keys match)
 */
export type WorldInfoSelectiveLogic = 0 | 1 | 2 | 3;

export type WorldInfoRole = 'system' | 'user' | 'assistant';

export interface WorldInfoEntry {
    id: string;
    uid?: number;
    keys: string[];
    secondary_keys: string[];
    content: string;
    comment: string;
    enabled: boolean;
    constant: boolean;
    selective: boolean;
    selectiveLogic: WorldInfoSelectiveLogic;
    order: number;
    position: WorldInfoPosition;
    depth: number;
    role: WorldInfoRole;
    probability: number;
    case_sensitive?: boolean;
    match_whole_words?: boolean;
    prevent_recursion?: boolean;
    exclude_recursion?: boolean;
    scan_depth?: number;
    extensions?: Record<string, unknown>;
}

export interface WorldInfoBook {
    id: string;
    name: string;
    description?: string;
    scan_depth?: number;
    tokenBudget?: number;
    recursive_scanning?: boolean;
    entries: WorldInfoEntry[];
    extensions?: Record<string, unknown>;
    createdAt?: number;
    updatedAt?: number;
}

/**
 * Embedded SillyTavern Character Book V2 structure.
 */
export interface CharacterBookV2 {
    name?: string;
    description?: string;
    scan_depth?: number;
    token_budget?: number;
    recursive_scanning?: boolean;
    extensions?: Record<string, unknown>;
    entries: Array<{
        id?: number | string;
        keys: string[];
        secondary_keys?: string[];
        comment?: string;
        content: string;
        constant?: boolean;
        selective?: boolean;
        selectiveLogic?: WorldInfoSelectiveLogic;
        insertion_order?: number;
        order?: number;
        enabled?: boolean;
        position?: WorldInfoPosition | number;
        depth?: number;
        role?: WorldInfoRole | number;
        probability?: number;
        case_sensitive?: boolean;
        match_whole_words?: boolean;
        prevent_recursion?: boolean;
        exclude_recursion?: boolean;
        scan_depth?: number;
        name?: string;
        priority?: number;
        extensions?: Record<string, unknown>;
    }>;
}

/**
 * SillyTavern Character Card V2 `data` payload.
 */
export interface CharacterCardV2Data {
    name: string;
    description: string;
    personality: string;
    scenario: string;
    first_mes: string;
    mes_example: string;
    creator_notes: string;
    system_prompt: string;
    post_history_instructions: string;
    alternate_greetings: string[];
    character_book?: CharacterBookV2;
    tags: string[];
    creator: string;
    character_version: string;
    extensions: Record<string, unknown>;
}

/**
 * Standard SillyTavern Character Card V2 envelope.
 */
export interface CharacterCardV2 {
    spec: 'chara_card_v2';
    spec_version: '2.0';
    data: CharacterCardV2Data;
}

/**
 * Otherlane Character entity: combines full SillyTavern V2 fields
 * with Otherlane UI metadata for discovery cards, full-screen portraits, and lorebooks.
 */
export interface LunaCharacter extends CharacterCardV2Data {
    id: string;
    avatar: string;
    cover?: string;
    category?: string;
    tagline?: string;
    createdAt: number;
    updatedAt: number;
    isBuiltin?: boolean;
    pinned?: boolean;
    worldBookIds: string[];
}

export type PromptRole = 'system' | 'user' | 'assistant';

export interface PresetPromptItem {
    identifier: string;
    name: string;
    role: PromptRole;
    content: string;
    system_prompt?: boolean;
    marker?: boolean;
    enabled?: boolean;
    injection_position?: number;
    injection_depth?: number;
    forbid_overrides?: boolean;
}

export interface PresetPromptOrderEntry {
    identifier: string;
    enabled: boolean;
}

/**
 * Chat Completion preset compatible with SillyTavern Chat Completion preset JSON.
 */
export interface ChatCompletionPreset {
    otherOrders?: { character_id: number; order: PresetPromptOrderEntry[] }[];
    extensions?: Record<string, unknown>;
    retainedSampling?: Record<string, unknown>;
    id: string;
    name: string;
    temperature: number;
    top_p: number;
    top_k?: number;
    max_tokens: number;
    max_context: number;
    frequency_penalty: number;
    presence_penalty: number;
    repetition_penalty?: number;
    stream: boolean;
    prompts: PresetPromptItem[];
    prompt_order: PresetPromptOrderEntry[];
    createdAt?: number;
    updatedAt?: number;
}

export interface Persona {
    id: string;
    name: string;
    avatar?: string;
    description: string;
    isDefault?: boolean;
    createdAt: number;
    updatedAt: number;
}

export type ChatRole = 'user' | 'assistant' | 'system';

export interface ChatMessage {
    id: string;
    sessionId: string;
    role: ChatRole;
    content: string;
    /** Alternative generations for swipe navigation; swipeId indexes into swipes. */
    swipes: string[];
    swipeId: number;
    /** Optional reasoning/thinking text aligned with each swipe index. */
    reasoningSwipes?: Array<string | undefined>;
    parentMessageId?: string;
    branchId?: string;
    timestamp: number;
    extra?: Record<string, unknown>;
}

export interface ChatSession {
    id: string;
    characterId: string;
    personaId?: string;
    presetId?: string;
    title: string;
    worldBookIds?: string[];
    activeBranchId?: string;
    createdAt: number;
    updatedAt: number;
    lastMessagePreview?: string;
    extra?: Record<string, unknown>;
}

export interface StoryMemoryEntry {
    id: string;
    characterId: string;
    sessionId?: string;
    title: string;
    content: string;
    tags?: string[];
    enabled: boolean;
    importance?: number;
    createdAt: number;
    updatedAt: number;
}

/**
 * SillyTavern Regex Script schema.
 * placement: 1 = User Input, 2 = AI Output (supports array of placements).
 */
export interface RegexScript {
    id: string;
    scriptName: string;
    findRegex: string;
    replaceString: string;
    trimStrings: string[];
    placement: number[];
    disabled: boolean;
    markdownOnly: boolean;
    promptOnly: boolean;
    runOnEdit: boolean;
    substituteRegex: 0 | 1 | 2;
    minDepth?: number | null;
    maxDepth?: number | null;
    scopedCharacterId?: string;
}

export type ProviderType = 'openai-compatible' | 'anthropic' | 'gemini' | (string & {});

export interface ImageGenConfig {
    enabled?: boolean;
    provider?: ProviderType;
    baseUrl?: string;
    apiKey?: string;
    model?: string;
    size?: string;
    quality?: string;
    style?: string;
    negativePrompt?: string;
    extraBody?: Record<string, unknown>;
}

export interface ConnectionProfile {
    id: string;
    name: string;
    provider: ProviderType;
    presetKey?: string;
    baseUrl: string;
    apiKey: string;
    model: string;
    customHeaders?: Record<string, string>;
    extraBody?: Record<string, unknown>;
    /** Optional dedicated image generation endpoint/model settings */
    imageGen?: ImageGenConfig;
    isDefault?: boolean;
    createdAt: number;
    updatedAt: number;
}

export interface ThemePack {
    id: string;
    name: string;
    description?: string;
    author?: string;
    base: 'dark' | 'light';
    cssVariables: Record<string, string>;
    customCss?: string;
    isBuiltin?: boolean;
}

export interface PluginConfigRecord {
    pluginId: string;
    enabled: boolean;
    settings: Record<string, unknown>;
    updatedAt: number;
}

export interface ExternalPluginManifest {
    id: string;
    name: string;
    version: string;
    description?: string;
    author?: string;
    /** Declarative macros, prompt injections, regex scripts, or themes */
    macros?: Record<string, string>;
    promptInjections?: Array<{
        role: PromptRole;
        content: string;
        position?: 'start' | 'end' | 'before_history';
    }>;
    regexScripts?: RegexScript[];
    themes?: ThemePack[];
    /** Optional JS plugin factory source evaluated in an isolated Function scope */
    code?: string;
    enabled?: boolean;
    installedAt?: number;
}

export interface LunaBackupPayload {
    version: string;
    exportedAt: number;
    characters: LunaCharacter[];
    chats: ChatSession[];
    messages: ChatMessage[];
    worldBooks: WorldInfoBook[];
    presets: ChatCompletionPreset[];
    personas: Persona[];
    regexScripts: RegexScript[];
    connectionProfiles: ConnectionProfile[];
    storyMemories: StoryMemoryEntry[];
    pluginConfigs: PluginConfigRecord[];
    customPlugins: ExternalPluginManifest[];
    themePacks: ThemePack[];
}
