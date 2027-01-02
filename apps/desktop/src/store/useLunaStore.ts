import { storyCharacter, storyHistory, storyText } from '../data/storyText';
import { retired } from '../data/catalog';
import { create } from 'zustand';
import {
    BUILTIN_PLUGINS,
    DEFAULT_CHAT_PRESET,
    PluginManager,
    buildInspirationPrompt,
    buildPrompt,
    buildSummaryPrompt,
    createGenerationProvider,
    generateId,
    importRegexScripts,
    importSTPresetJson,
    importWorldInfoJson,
    loadExternalPluginPackage,
    parseCharacterJson,
    parseInspirationReplies,
    substituteMacros,
    type AppMode,
    type ChatCompletionPreset,
    type ChatMessage,
    type ChatSession,
    type ConnectionProfile,
    type ExternalPluginManifest,
    type LunaBackupPayload,
    type LunaCharacter,
    type Persona,
    type PluginConfigRecord,
    type PluginInfoSnapshot,
    type RegexScript,
    type StoryMemoryEntry,
    type ThemePack,
    type WorldInfoBook,
} from '@lunatavern/core';
import {
    createDesktopHttpTransport,
    exportCharacterPngSmart,
    getCoreRuntimeInfo,
    parseCharacterPngSmart,
    type CoreRuntimeInfo,
} from '../bridge/tauriBridge';
import { BUILTIN_THEME_PACKS, DEFAULT_PERSONA, desktopRepo } from '../db/repository';
import { BACKUP_FILENAME_PREFIX } from '../brand';

export type DesktopTab = 'discover' | 'chat' | 'create' | 'settings';
export type DiscoverMode = 'grid' | 'maobox';
export type ChatLayoutMode = 'split' | 'fullbleed';

interface ToastState {
    id: string;
    message: string;
    kind: 'info' | 'success' | 'error';
}

const PREFS_KEY = 'lunatavern_desktop_prefs_v1';

interface SavedPrefs {
    appMode?: AppMode;
    serverUrl?: string;
    cloudEndpoint?: string;
    activeProfileId?: string;
    activePresetId?: string;
    activePersonaId?: string;
    activeThemeId?: string;
    discoverMode?: DiscoverMode;
    chatLayout?: ChatLayoutMode;
}

function loadPrefs(): SavedPrefs {
    try {
        const raw = localStorage.getItem(PREFS_KEY);
        return raw ? (JSON.parse(raw) as SavedPrefs) : {};
    } catch {
        return {};
    }
}

function savePrefs(patch: Partial<SavedPrefs>): void {
    try {
        const current = loadPrefs();
        localStorage.setItem(PREFS_KEY, JSON.stringify({ ...current, ...patch }));
    } catch {
        // Ignore storage quota errors
    }
}

export function applyThemePackToDocument(theme: ThemePack | undefined): void {
    if (!theme || typeof document === 'undefined') return;
    const root = document.documentElement;
    for (const [key, val] of Object.entries(theme.cssVariables)) {
        root.style.setProperty(key, val);
    }
    root.classList.toggle('dark', theme.base !== 'light');

    const styleId = 'luna-custom-theme-css';
    let styleEl = document.getElementById(styleId) as HTMLStyleElement | null;
    if (!styleEl) {
        styleEl = document.createElement('style');
        styleEl.id = styleId;
        document.head.appendChild(styleEl);
    }
    styleEl.textContent = theme.customCss ?? '';
}

function createMinimalPngPlaceholder(): Uint8Array {
    // 1x1 dark purple PNG used when exporting a character without a local PNG image
    const b64 =
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==';
    const bin = atob(b64);
    const bytes = new Uint8Array(bin.length);
    for (let i = 0; i < bin.length; i++) bytes[i] = bin.charCodeAt(i);
    return bytes;
}

async function fetchImageAsPngBytes(url: string): Promise<Uint8Array> {
    try {
        const res = await fetch(url);
        if (!res.ok) return createMinimalPngPlaceholder();
        const blob = await res.blob();
        if (blob.type === 'image/png') {
            return new Uint8Array(await blob.arrayBuffer());
        }
        // Convert JPEG/WebP to PNG via offscreen canvas so V2 tEXt chunk is valid
        const bitmap = await createImageBitmap(blob);
        const canvas = document.createElement('canvas');
        canvas.width = bitmap.width;
        canvas.height = bitmap.height;
        const ctx = canvas.getContext('2d');
        if (!ctx) return createMinimalPngPlaceholder();
        ctx.drawImage(bitmap, 0, 0);
        const pngBlob = await new Promise<Blob | null>((resolve) =>
            canvas.toBlob((b) => resolve(b), 'image/png'),
        );
        if (!pngBlob) return createMinimalPngPlaceholder();
        return new Uint8Array(await pngBlob.arrayBuffer());
    } catch {
        return createMinimalPngPlaceholder();
    }
}

export interface LunaDesktopState {
    initialized: boolean;
    runtimeInfo: CoreRuntimeInfo;
    activeTab: DesktopTab;
    discoverMode: DiscoverMode;
    chatLayout: ChatLayoutMode;

    // Three-Mode Architecture
    appMode: AppMode;
    serverUrl: string;
    cloudEndpoint: string;

    // Domain Data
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
    pluginSnapshots: PluginInfoSnapshot[];

    // Active selections
    activeCharacterId: string | null;
    activeChatId: string | null;
    activeBranchId: string;
    activeProfileId: string | null;
    activePresetId: string;
    activePersonaId: string;
    activeThemeId: string;

    // Generation state
    isGenerating: boolean;
    abortController: AbortController | null;
    lastActivatedLoreCount: number;
    lastPromptTokens: number;
    replyInspirations: string[];
    isGeneratingInspirations: boolean;
    isSummarizingMemory: boolean;
    toast: ToastState | null;

    // Plugin runtime
    pluginManager: PluginManager;

    // Lifecycle & Navigation
    bootstrap: () => Promise<void>;
    setActiveTab: (tab: DesktopTab) => void;
    setDiscoverMode: (mode: DiscoverMode) => void;
    setChatLayout: (layout: ChatLayoutMode) => void;
    setAppMode: (mode: AppMode, serverUrl?: string, cloudEndpoint?: string) => void;
    showToast: (message: string, kind?: ToastState['kind']) => void;
    clearToast: () => void;

    // Character actions
    openCharacterChat: (characterId: string, forceNew?: boolean) => Promise<void>;
    selectChat: (chatId: string) => Promise<void>;
    deleteChat: (chatId: string) => Promise<void>;
    saveCharacter: (character: LunaCharacter) => Promise<void>;
    deleteCharacter: (characterId: string) => Promise<void>;
    togglePinCharacter: (characterId: string) => Promise<void>;
    importCharacterFile: (file: File) => Promise<LunaCharacter>;
    exportCharacterPngFile: (character: LunaCharacter) => Promise<void>;

    // Messaging / Generation / Swipes / Branches
    sendMessage: (text: string) => Promise<void>;
    regenerateMessage: (messageId: string) => Promise<void>;
    continueGeneration: () => Promise<void>;
    stopGeneration: () => void;
    swipeMessage: (messageId: string, delta: number) => Promise<void>;
    editMessage: (messageId: string, newContent: string) => Promise<void>;
    deleteMessage: (messageId: string) => Promise<void>;
    forkBranchFromMessage: (messageId: string) => Promise<void>;
    switchBranch: (branchId: string) => Promise<void>;
    setActionOptions: (enabled: boolean) => Promise<void>;
    suggestionRevision: number;
    generateReplyInspirations: () => Promise<void>;
    clearReplyInspirations: () => void;

    // Story Memory
    addStoryMemory: (title: string, content: string, importance?: number) => Promise<void>;
    toggleStoryMemory: (id: string) => Promise<void>;
    deleteStoryMemory: (id: string) => Promise<void>;
    summarizeStoryMemory: () => Promise<void>;

    // Profiles, World Info, Presets, Personas, Regex
    saveConnectionProfile: (profile: ConnectionProfile) => Promise<void>;
    deleteConnectionProfile: (id: string) => Promise<void>;
    setActiveProfileId: (id: string | null) => void;
    fetchProfileModels: (profile: ConnectionProfile) => Promise<string[]>;
    generateByokImage: (prompt: string, negativePrompt?: string) => Promise<string>;
    generateCharacterByWizard: (concept: string, category: string) => Promise<Partial<LunaCharacter>>;

    saveWorldBook: (book: WorldInfoBook) => Promise<void>;
    deleteWorldBook: (id: string) => Promise<void>;
    importWorldInfoFile: (file: File) => Promise<WorldInfoBook>;

    savePreset: (preset: ChatCompletionPreset) => Promise<void>;
    deletePreset: (id: string) => Promise<void>;
    setActivePresetId: (id: string) => void;
    importPresetFile: (file: File) => Promise<ChatCompletionPreset>;

    savePersona: (persona: Persona) => Promise<void>;
    deletePersona: (id: string) => Promise<void>;
    setActivePersonaId: (id: string) => void;

    saveRegexScript: (script: RegexScript) => Promise<void>;
    deleteRegexScript: (id: string) => Promise<void>;
    importRegexFile: (file: File) => Promise<number>;

    // Plugins & Themes
    togglePlugin: (pluginId: string, enabled: boolean) => Promise<void>;
    importCustomPlugin: (rawJson: string) => Promise<void>;
    deleteCustomPlugin: (pluginId: string) => Promise<void>;
    setActiveThemeId: (themeId: string) => void;
    importThemePack: (rawJson: string) => Promise<void>;
    deleteThemePack: (themeId: string) => Promise<void>;

    // Full Backup
    exportFullBackup: () => Promise<void>;
    importFullBackup: (file: File) => Promise<void>;
}

const sharedPluginManager = new PluginManager();

export const useLunaStore = create<LunaDesktopState>((set, get) => ({
    initialized: false,
    runtimeInfo: { isTauri: false, engineLabel: 'Initializing...' },
    activeTab: 'discover',
    discoverMode: 'grid',
    chatLayout: 'split',

    appMode: 'local',
    serverUrl: 'http://127.0.0.1:8787',
    cloudEndpoint: 'https://cloud.lunatavern.app/api/v1',

    characters: [],
    chats: [],
    messages: [],
    worldBooks: [],
    presets: [DEFAULT_CHAT_PRESET],
    personas: [DEFAULT_PERSONA],
    regexScripts: [],
    connectionProfiles: [],
    storyMemories: [],
    pluginConfigs: [],
    customPlugins: [],
    themePacks: BUILTIN_THEME_PACKS,
    pluginSnapshots: [],

    activeCharacterId: null,
    activeChatId: null,
    activeBranchId: 'main',
    activeProfileId: null,
    activePresetId: DEFAULT_CHAT_PRESET.id,
    activePersonaId: DEFAULT_PERSONA.id,
    activeThemeId: BUILTIN_THEME_PACKS[0].id,

    isGenerating: false,
    abortController: null,
    lastActivatedLoreCount: 0,
    lastPromptTokens: 0,
    replyInspirations: [],
    isGeneratingInspirations: false,
    suggestionRevision: 0,
    isSummarizingMemory: false,
    toast: null,

    pluginManager: sharedPluginManager,

    showToast(message, kind = 'info') {
        const id = generateId();
        set({ toast: { id, message, kind } });
        setTimeout(() => {
            if (get().toast?.id === id) {
                set({ toast: null });
            }
        }, 3600);
    },

    clearToast() {
        set({ toast: null });
    },

    async bootstrap() {
        if (get().initialized) return;
        await desktopRepo.ensureSeeded();

        const [
            runtimeInfo,
            characters,
            chats,
            worldBooks,
            presets,
            personas,
            regexScripts,
            connectionProfiles,
            storyMemories,
            pluginConfigs,
            customPlugins,
            storedThemes,
        ] = await Promise.all([
            getCoreRuntimeInfo(),
            desktopRepo.listCharacters(),
            desktopRepo.listChats(),
            desktopRepo.listWorldBooks(),
            desktopRepo.listPresets(),
            desktopRepo.listPersonas(),
            desktopRepo.listRegexScripts(),
            desktopRepo.listConnectionProfiles(),
            desktopRepo.listStoryMemories(),
            desktopRepo.listPluginConfigs(),
            desktopRepo.listCustomPlugins(),
            desktopRepo.listThemePacks(),
        ]);

        const configMap = new Map(pluginConfigs.map((c) => [c.pluginId, c]));
        for (const plugin of BUILTIN_PLUGINS) {
            const cfg = configMap.get(plugin.id);
            await sharedPluginManager.register(plugin, cfg ? { enabled: cfg.enabled, settings: cfg.settings } : undefined);
        }
        for (const manifest of customPlugins) {
            try {
                const loaded = loadExternalPluginPackage(manifest);
                const cfg = configMap.get(loaded.id);
                await sharedPluginManager.register(
                    loaded,
                    cfg ? { enabled: cfg.enabled, settings: cfg.settings } : { enabled: manifest.enabled ?? true },
                );
            } catch {
                // Skip invalid custom plugin safely
            }
        }

        const prefs = loadPrefs();
        const themePacks = [
            ...storedThemes,
            ...sharedPluginManager
                .getThemes()
                .filter((t) => !storedThemes.some((s) => s.id === t.id)),
        ];
        const finalPresets = presets.length > 0 ? presets : [DEFAULT_CHAT_PRESET];
        const finalPersonas = personas.length > 0 ? personas : [DEFAULT_PERSONA];

        const activeThemeId =
            themePacks.find((t) => t.id === prefs.activeThemeId)?.id ??
            themePacks[0]?.id ??
            BUILTIN_THEME_PACKS[0].id;
        applyThemePackToDocument(themePacks.find((t) => t.id === activeThemeId));

        const activeProfileId =
            connectionProfiles.find((p) => p.id === prefs.activeProfileId)?.id ??
            connectionProfiles.find((p) => p.isDefault)?.id ??
            connectionProfiles[0]?.id ??
            null;

        const activePresetId =
            finalPresets.find((p) => p.id === prefs.activePresetId)?.id ?? finalPresets[0].id;
        const activePersonaId =
            finalPersonas.find((p) => p.id === prefs.activePersonaId)?.id ??
            finalPersonas.find((p) => p.isDefault)?.id ??
            finalPersonas[0].id;

        const latestChat = chats[0] ?? null;
        const initialMessages = latestChat ? await desktopRepo.listMessages(latestChat.id) : [];

        set({
            initialized: true,
            runtimeInfo,
            appMode: prefs.appMode ?? 'local',
            serverUrl: prefs.serverUrl ?? 'http://127.0.0.1:8787',
            cloudEndpoint: prefs.cloudEndpoint ?? 'https://cloud.lunatavern.app/api/v1',
            discoverMode: prefs.discoverMode ?? 'grid',
            chatLayout: prefs.chatLayout ?? 'split',
            characters,
            chats,
            messages: initialMessages,
            worldBooks,
            presets: finalPresets,
            personas: finalPersonas,
            regexScripts,
            connectionProfiles,
            storyMemories,
            pluginConfigs,
            customPlugins,
            themePacks,
            pluginSnapshots: sharedPluginManager.listPlugins(),
            activeCharacterId: latestChat?.characterId ?? characters.find(c => !retired(c))?.id ?? null,
            activeChatId: latestChat?.id ?? null,
            activeBranchId: latestChat?.activeBranchId ?? 'main',
            activeProfileId,
            activePresetId,
            activePersonaId,
            activeThemeId,
        });
    },

    setActiveTab(tab) {
        set({ activeTab: tab });
    },

    setDiscoverMode(mode) {
        savePrefs({ discoverMode: mode });
        set({ discoverMode: mode });
    },

    setChatLayout(layout) {
        savePrefs({ chatLayout: layout });
        set({ chatLayout: layout });
    },

    setAppMode(mode, serverUrl, cloudEndpoint) {
        const nextServer = serverUrl ?? get().serverUrl;
        const nextCloud = cloudEndpoint ?? get().cloudEndpoint;
        savePrefs({ appMode: mode, serverUrl: nextServer, cloudEndpoint: nextCloud });
        set({ appMode: mode, serverUrl: nextServer, cloudEndpoint: nextCloud });
        get().showToast(
            mode === 'local'
                ? '已切换至 Mode 1 本地直连模式'
                : mode === 'self-hosted'
                  ? '已切换至 Mode 2 自托管服务器模式'
                  : '已切换至 Mode 3 云端社区模式',
            'success',
        );
    },

    async openCharacterChat(characterId, forceNew = false) {
        const state = get();
        const character = state.characters.find((c) => c.id === characterId);
        if (!character) return;

        if (!forceNew || retired(character)) {
            const existing = state.chats.find((c) => c.characterId === characterId);
            if (existing) {
                const msgs = await desktopRepo.listMessages(existing.id);
                set({
                    activeCharacterId: characterId,
                    activeChatId: existing.id,
                    activeBranchId: existing.activeBranchId ?? 'main',
                    messages: msgs,
                    activeTab: 'chat',
                    replyInspirations: [],
                });
                return;
            }
        }

        const persona = state.personas.find((p) => p.id === state.activePersonaId) ?? DEFAULT_PERSONA;
        const now = Date.now();
        const chatId = generateId();
        if (retired(character)) return;
        const greetings = [
            character.first_mes,
            ...(character.alternate_greetings ?? []).filter((g) => g.trim().length > 0),
        ].map((g) =>
            substituteMacros(g, {
                char: character.name,
                user: persona.name,
                persona: persona.description,
                description: character.description,
                personality: character.personality,
                scenario: character.scenario,
            }),
        );

        const openingContent = greetings[0] || `（${character.name} 抬眸看向你。）`;
        const firstMessage: ChatMessage = {
            id: generateId(),
            sessionId: chatId,
            role: 'assistant',
            content: openingContent,
            swipes: greetings.length > 0 ? greetings : [openingContent],
            swipeId: 0,
            reasoningSwipes: greetings.map(() => undefined),
            branchId: 'main',
            timestamp: now,
        };

        const session: ChatSession = {
            id: chatId,
            characterId: character.id,
            personaId: state.activePersonaId,
            presetId: state.activePresetId,
            title: `${character.name} · 新剧目`,
            worldBookIds: [...(character.worldBookIds ?? [])],
            activeBranchId: 'main',
            createdAt: now,
            updatedAt: now,
            lastMessagePreview: openingContent.slice(0, 80),
        };

        await desktopRepo.saveChat(session);
        await desktopRepo.saveMessage(firstMessage);

        set({
            chats: [session, ...state.chats],
            activeCharacterId: character.id,
            activeChatId: chatId,
            activeBranchId: 'main',
            messages: [firstMessage],
            activeTab: 'chat',
            replyInspirations: [],
        });
    },

    async selectChat(chatId) {
        const chat = get().chats.find((c) => c.id === chatId);
        if (!chat) return;
        const msgs = await desktopRepo.listMessages(chat.id);
        set({
            activeChatId: chat.id,
            activeCharacterId: chat.characterId,
            activeBranchId: chat.activeBranchId ?? 'main',
            messages: msgs,
            activeTab: 'chat',
            replyInspirations: [],
        });
    },

    async deleteChat(chatId) {
        await desktopRepo.deleteChat(chatId);
        const remaining = get().chats.filter((c) => c.id !== chatId);
        const wasActive = get().activeChatId === chatId;
        const next = wasActive ? remaining[0] ?? null : get().chats.find((c) => c.id === get().activeChatId) ?? null;
        const nextMsgs = next ? await desktopRepo.listMessages(next.id) : [];
        set({
            chats: remaining,
            activeChatId: next?.id ?? null,
            activeCharacterId: next?.characterId ?? get().activeCharacterId,
            activeBranchId: next?.activeBranchId ?? 'main',
            messages: nextMsgs,
        });
    },

    async saveCharacter(character) {
        const updated: LunaCharacter = { ...character, updatedAt: Date.now() };
        await desktopRepo.saveCharacter(updated);
        const list = await desktopRepo.listCharacters();
        set({ characters: list });
        get().showToast(`已保存角色「${updated.name}」`, 'success');
    },

    async deleteCharacter(characterId) {
        await desktopRepo.deleteCharacter(characterId);
        const list = await desktopRepo.listCharacters();
        set({ characters: list });
        get().showToast('角色已删除', 'info');
    },

    async togglePinCharacter(characterId) {
        const target = get().characters.find((c) => c.id === characterId);
        if (!target) return;
        await desktopRepo.saveCharacter({ ...target, pinned: !target.pinned, updatedAt: Date.now() });
        const list = await desktopRepo.listCharacters();
        set({ characters: list });
    },

    async importCharacterFile(file) {
        const isPng = file.name.toLowerCase().endsWith('.png') || file.type === 'image/png';
        let character: LunaCharacter;

        if (isPng) {
            const bytes = new Uint8Array(await file.arrayBuffer());
            character = await parseCharacterPngSmart(bytes);
            const dataUrl = await new Promise<string>((resolve) => {
                const reader = new FileReader();
                reader.onload = () => resolve(typeof reader.result === 'string' ? reader.result : '');
                reader.readAsDataURL(file);
            });
            character = {
                ...character,
                id: generateId(),
                avatar: dataUrl || character.avatar || '/presets/characters/char_seraphina.jpg',
                cover: dataUrl || character.cover,
                category: character.category || '奇幻',
                tagline: character.tagline || character.creator_notes?.slice(0, 60) || 'V2 角色卡导入',
                createdAt: Date.now(),
                updatedAt: Date.now(),
            };
        } else {
            const rawText = await file.text();
            const parsed = parseCharacterJson(JSON.parse(rawText));
            character = {
                ...parsed,
                id: generateId(),
                avatar: parsed.avatar || '/presets/characters/char_linxi.jpg',
                category: parsed.category || '奇幻',
                tagline: parsed.tagline || parsed.creator_notes?.slice(0, 60) || 'JSON 角色卡导入',
                createdAt: Date.now(),
                updatedAt: Date.now(),
            };
        }

        await desktopRepo.saveCharacter(character);
        const list = await desktopRepo.listCharacters();
        set({ characters: list });
        get().showToast(`成功导入 V2 角色卡「${character.name}」`, 'success');
        return character;
    },

    async exportCharacterPngFile(character) {
        const basePng = await fetchImageAsPngBytes(character.avatar || '/icon.png');
        const outBytes = await exportCharacterPngSmart(basePng, character);
        const blob = new Blob([outBytes.buffer as ArrayBuffer], { type: 'image/png' });
        const url = URL.createObjectURL(blob);
        const a = document.createElement('a');
        a.href = url;
        a.download = `${character.name.replace(/[^\w\u4e00-\u9fa5-]+/g, '_')}_v2.png`;
        a.click();
        URL.revokeObjectURL(url);
        get().showToast(`已导出 V2 PNG 角色卡「${character.name}」`, 'success');
    },

    stopGeneration() {
        get().abortController?.abort();
        set({ isGenerating: false, abortController: null });
    },

    async sendMessage(rawText) {
        const text = rawText.trim();
        if (!text || get().isGenerating) return;
        const state = get();
        if (!state.activeChatId || !state.activeCharacterId) return;

        const character = state.characters.find((c) => c.id === state.activeCharacterId);
        const chat = state.chats.find((c) => c.id === state.activeChatId);
        if (!character || !chat) return;

        const now = Date.now();
        const branchId = state.activeBranchId || 'main';
        const branchMsgs = state.messages.filter((m) => (m.branchId ?? 'main') === branchId);
        const lastMsg = branchMsgs[branchMsgs.length - 1];

        const userMsg: ChatMessage = {
            id: generateId(),
            sessionId: chat.id,
            role: 'user',
            content: text,
            swipes: [text],
            swipeId: 0,
            parentMessageId: lastMsg?.id,
            branchId,
            timestamp: now,
        };

        await desktopRepo.saveMessage(userMsg);
        const updatedMsgs = [...state.messages, userMsg];
        set({ messages: updatedMsgs, replyInspirations: [] });

        await runAssistantGeneration(get, set, {
            chat,
            character,
            branchId,
            targetAssistantMessageId: null,
            mode: 'reply',
        });
    },

    async regenerateMessage(messageId) {
        if (get().isGenerating) return;
        const state = get();
        const chat = state.chats.find((c) => c.id === state.activeChatId);
        const character = state.characters.find((c) => c.id === state.activeCharacterId);
        if (!chat || !character) return;

        await runAssistantGeneration(get, set, {
            chat,
            character,
            branchId: state.activeBranchId || 'main',
            targetAssistantMessageId: messageId,
            mode: 'regenerate',
        });
    },

    async continueGeneration() {
        if (get().isGenerating) return;
        const state = get();
        const chat = state.chats.find((c) => c.id === state.activeChatId);
        const character = state.characters.find((c) => c.id === state.activeCharacterId);
        if (!chat || !character) return;

        const branchId = state.activeBranchId || 'main';
        const branchMsgs = state.messages.filter((m) => (m.branchId ?? 'main') === branchId);
        const lastAssistant = [...branchMsgs].reverse().find((m) => m.role === 'assistant');

        await runAssistantGeneration(get, set, {
            chat,
            character,
            branchId,
            targetAssistantMessageId: lastAssistant?.id ?? null,
            mode: 'continue',
        });
    },

    async swipeMessage(messageId, delta) {
        const msg = get().messages.find((m) => m.id === messageId);
        if (!msg || msg.swipes.length <= 1) return;
        const nextIdx = (msg.swipeId + delta + msg.swipes.length) % msg.swipes.length;
        const updated: ChatMessage = {
            ...msg,
            swipeId: nextIdx,
            content: msg.swipes[nextIdx] ?? msg.content,
        };
        await desktopRepo.saveMessage(updated);
        set({
            messages: get().messages.map((m) => (m.id === messageId ? updated : m)),
        });
    },

    async editMessage(messageId, newContent) {
        const msg = get().messages.find((m) => m.id === messageId);
        if (!msg) return;
        const nextSwipes = [...msg.swipes];
        nextSwipes[msg.swipeId] = newContent;
        const updated: ChatMessage = { ...msg, content: newContent, swipes: nextSwipes };
        await desktopRepo.saveMessage(updated);
        set({
            messages: get().messages.map((m) => (m.id === messageId ? updated : m)),
        });
    },

    async deleteMessage(messageId) {
        await desktopRepo.deleteMessage(messageId);
        set({ messages: get().messages.filter((m) => m.id !== messageId) });
    },

    async forkBranchFromMessage(messageId) {
        const state = get();
        const chat = state.chats.find((c) => c.id === state.activeChatId);
        if (!chat) return;

        const currentBranch = state.activeBranchId || 'main';
        const branchMsgs = state.messages.filter((m) => (m.branchId ?? 'main') === currentBranch);
        const cutIndex = branchMsgs.findIndex((m) => m.id === messageId);
        if (cutIndex === -1) return;

        const newBranchId = `branch_${Date.now().toString(36).slice(-4)}`;
        const cloned: ChatMessage[] = branchMsgs.slice(0, cutIndex + 1).map((m, idx) => ({
            ...m,
            id: generateId(),
            branchId: newBranchId,
            timestamp: Date.now() + idx,
        }));

        await desktopRepo.saveMessages(cloned);
        const updatedChat: ChatSession = { ...chat, activeBranchId: newBranchId, updatedAt: Date.now() };
        await desktopRepo.saveChat(updatedChat);

        set({
            messages: [...state.messages, ...cloned],
            chats: state.chats.map((c) => (c.id === chat.id ? updatedChat : c)),
            activeBranchId: newBranchId,
        });
        get().showToast(`已创建剧情分支 ${newBranchId}`, 'success');
    },

    async switchBranch(branchId) {
        const state = get();
        const chat = state.chats.find((c) => c.id === state.activeChatId);
        if (!chat) return;
        const updatedChat: ChatSession = { ...chat, activeBranchId: branchId };
        await desktopRepo.saveChat(updatedChat);
        set({
            activeBranchId: branchId,
            chats: state.chats.map((c) => (c.id === chat.id ? updatedChat : c)),
        });
    },

    async setActionOptions(enabled) {
        const state = get();
        const chat = state.chats.find(c => c.id === state.activeChatId);
        if (!chat || state.isGenerating) return;
        const updated = { ...chat, extra: { ...chat.extra, actionOptions: enabled } };
        try {
            await desktopRepo.saveChat(updated);
            set({ chats: get().chats.map(c => c.id === chat.id ? updated : c) });
            get().clearReplyInspirations();
        } catch {
            get().showToast('行动选项保存失败', 'error');
        }
    },

    async generateReplyInspirations() {
        const state = get();
        const chat = state.chats.find(c => c.id === state.activeChatId);
        if (state.isGenerating || state.isGeneratingInspirations || chat?.extra?.actionOptions !== true ||
            !state.pluginSnapshots.some(p => p.id === 'luna.reply-inspiration' && p.enabled)) return;
        const character = state.characters.find((c) => c.id === state.activeCharacterId);
        if (!character) return;
        const persona = state.personas.find((p) => p.id === state.activePersonaId);
        const branchMsgs = state.messages.filter((m) => (m.branchId ?? 'main') === state.activeBranchId);
        const profile = state.connectionProfiles.find((p) => p.id === state.activeProfileId);

        if (!profile || !profile.apiKey) {
            get().showToast('请先配置模型连接', 'error');
            return;
        }
        const revision = state.suggestionRevision + 1;
        const current = () => get().suggestionRevision === revision && get().messages === state.messages &&
            get().activeChatId === state.activeChatId && get().activeBranchId === state.activeBranchId;
        set({ suggestionRevision: revision, isGeneratingInspirations: true, replyInspirations: [] });
        try {
            const provider = createGenerationProvider(
                profile,
                createDesktopHttpTransport(),
                state.pluginManager.providers,
            );
            const promptMsgs = buildInspirationPrompt(storyCharacter(character), persona, storyHistory(branchMsgs));
            const res = await provider.completeChat({
                messages: promptMsgs,
                model: profile.model,
                temperature: 0.9,
                max_tokens: 300,
                stream: false,
            });
            if (!current()) return;
            const suggestions = parseInspirationReplies(res.content, 3).filter(s => !/<[^>]+>|```/.test(s));
            if (suggestions.length !== 3) throw new Error('没有收到三条有效建议');
            set({ replyInspirations: suggestions });
        } catch {
            if (current()) get().showToast('获取建议失败，请重试', 'error');
        } finally {
            if (current()) set({ isGeneratingInspirations: false });
        }
    },

    clearReplyInspirations() {
        set({ suggestionRevision: get().suggestionRevision + 1, replyInspirations: [], isGeneratingInspirations: false });
    },

    async addStoryMemory(title, content, importance = 5) {
        const state = get();
        if (!state.activeCharacterId || !content.trim()) return;
        const now = Date.now();
        const entry: StoryMemoryEntry = {
            id: generateId(),
            characterId: state.activeCharacterId,
            sessionId: state.activeChatId ?? undefined,
            title: title.trim() || '剧情节点',
            content: content.trim(),
            enabled: true,
            importance,
            createdAt: now,
            updatedAt: now,
        };
        await desktopRepo.saveStoryMemory(entry);
        set({ storyMemories: [entry, ...state.storyMemories] });
        get().showToast('已添加剧情记忆', 'success');
    },

    async toggleStoryMemory(id) {
        const target = get().storyMemories.find((m) => m.id === id);
        if (!target) return;
        const updated = { ...target, enabled: !target.enabled, updatedAt: Date.now() };
        await desktopRepo.saveStoryMemory(updated);
        set({ storyMemories: get().storyMemories.map((m) => (m.id === id ? updated : m)) });
    },

    async deleteStoryMemory(id) {
        await desktopRepo.deleteStoryMemory(id);
        set({ storyMemories: get().storyMemories.filter((m) => m.id !== id) });
    },

    async summarizeStoryMemory() {
        const state = get();
        const character = state.characters.find((c) => c.id === state.activeCharacterId);
        if (!character) return;
        const profile = state.connectionProfiles.find((p) => p.id === state.activeProfileId);
        const branchMsgs = state.messages.filter((m) => (m.branchId ?? 'main') === state.activeBranchId);
        if (branchMsgs.length < 2) {
            get().showToast('对话轮次过少，暂无需总结', 'info');
            return;
        }
        if (!profile || !profile.apiKey) {
            const fallbackSummary = `与 ${character.name} 展开了 ${branchMsgs.length} 轮互动，最新进展：${branchMsgs[branchMsgs.length - 1].content.slice(0, 120)}`;
            await get().addStoryMemory(`剧情摘录 #${state.storyMemories.length + 1}`, fallbackSummary, 6);
            return;
        }

        set({ isSummarizingMemory: true });
        try {
            const provider = createGenerationProvider(
                profile,
                createDesktopHttpTransport(),
                state.pluginManager.providers,
            );
            const existing = state.storyMemories.filter((m) => m.characterId === character.id);
            const promptMsgs = buildSummaryPrompt(storyHistory(branchMsgs), storyCharacter(character), existing);
            const res = await provider.completeChat({
                messages: promptMsgs,
                model: profile.model,
                temperature: 0.4,
                max_tokens: 400,
                stream: false,
            });
            await get().addStoryMemory(`AI 自动记忆 · ${new Date().toLocaleTimeString()}`, res.content.trim(), 7);
        } catch (err) {
            get().showToast(`记忆摘要失败: ${(err as Error).message}`, 'error');
        } finally {
            set({ isSummarizingMemory: false });
        }
    },

    async saveConnectionProfile(profile) {
        const updated = { ...profile, updatedAt: Date.now() };
        await desktopRepo.saveConnectionProfile(updated);
        const list = await desktopRepo.listConnectionProfiles();
        const nextActive = updated.isDefault || !get().activeProfileId ? updated.id : get().activeProfileId;
        savePrefs({ activeProfileId: nextActive ?? undefined });
        set({ connectionProfiles: list, activeProfileId: nextActive });
        get().showToast(`已保存连接配置「${updated.name}」`, 'success');
    },

    async deleteConnectionProfile(id) {
        await desktopRepo.deleteConnectionProfile(id);
        const list = await desktopRepo.listConnectionProfiles();
        const nextActive = get().activeProfileId === id ? list[0]?.id ?? null : get().activeProfileId;
        savePrefs({ activeProfileId: nextActive ?? undefined });
        set({ connectionProfiles: list, activeProfileId: nextActive });
    },

    setActiveProfileId(id) {
        savePrefs({ activeProfileId: id ?? undefined });
        set({ activeProfileId: id });
    },

    async fetchProfileModels(profile) {
        const provider = createGenerationProvider(
            profile,
            createDesktopHttpTransport(),
            get().pluginManager.providers,
        );
        const models = await provider.listModels();
        return models.map((m) => m.id);
    },

    async generateByokImage(prompt, negativePrompt) {
        const state = get();
        const profile = state.connectionProfiles.find((p) => p.id === state.activeProfileId);
        if (!profile || (!profile.apiKey && !profile.imageGen?.apiKey)) {
            throw new Error('请先在「设置 -> 模型连接」配置支持生图的 API Key（如 OpenAI 或硅基流动 Flux）');
        }
        const imgProfile: ConnectionProfile = {
            ...profile,
            provider: profile.imageGen?.provider ?? profile.provider,
            baseUrl: profile.imageGen?.baseUrl || profile.baseUrl,
            apiKey: profile.imageGen?.apiKey || profile.apiKey,
        };
        const provider = createGenerationProvider(
            imgProfile,
            createDesktopHttpTransport(),
            state.pluginManager.providers,
        );
        if (!provider.generateImage) {
            throw new Error(`当前 Provider (${imgProfile.provider}) 不支持生图接口`);
        }
        const results = await provider.generateImage({
            prompt,
            negativePrompt,
            model: profile.imageGen?.model || undefined,
            size: profile.imageGen?.size || '1024x1024',
        });
        if (!results[0]?.url) {
            throw new Error('未返回有效图像结果');
        }
        return results[0].url;
    },

    async generateCharacterByWizard(concept, category) {
        const state = get();
        const profile = state.connectionProfiles.find((p) => p.id === state.activeProfileId);
        if (!profile || !profile.apiKey) {
            // Structured local fallback template when no API key is configured yet
            return {
                name: concept.slice(0, 12) || '星夜旅伴',
                category,
                tagline: `${category}主题原创角色 · ${concept.slice(0, 32)}`,
                description: `围绕「${concept}」构筑的原创角色。拥有鲜明的外貌辨识度、细腻的微表情与层层递进的个人秘密。`,
                personality: '外冷内热、观察敏锐，在关键时刻展现出令人安心的担当与微妙的幽默感。',
                scenario: `夜色沉静，你在命运交汇的节点与角色初次重逢，围绕「${concept}」的故事由此拉开序幕。`,
                first_mes: `（对方抬眸望向你。）\n\n“你终于来了，{{user}}。关于${concept}的事——我只对你一个人说。”`,
                alternate_greetings: [
                    `雨声敲打着窗棂。（对方推过一杯热茶。）\n\n“别站在门口了，{{user}}，外面风大。先坐下聊聊吧。”`,
                ],
                tags: [category, '原创', 'AI向导'],
            };
        }

        const provider = createGenerationProvider(
            profile,
            createDesktopHttpTransport(),
            state.pluginManager.providers,
        );
        const res = await provider.completeChat({
            messages: [
                {
                    role: 'system',
                    content:
                        '你是顶级的 SillyTavern V2 中文角色卡设计师。请严格返回 JSON 对象（不要 markdown 代码块或多余文字），包含字段：name, tagline, description, personality, scenario, first_mes, alternate_greetings(字符串数组，2条), tags(字符串数组)。使用 {{char}} 与 {{user}} 占位符，开场白使用（动作）与“对白”，环境用普通正文。',
                },
                {
                    role: 'user',
                    content: `题材分类：${category}\n角色灵感：${concept}\n请生成完整、高沉浸感 V2 角色卡 JSON：`,
                },
            ],
            model: profile.model,
            temperature: 0.85,
            max_tokens: 1200,
            stream: false,
        });

        const raw = res.content.trim();
        const start = raw.indexOf('{');
        const end = raw.lastIndexOf('}');
        const parsed = JSON.parse(start !== -1 && end > start ? raw.slice(start, end + 1) : raw) as Partial<LunaCharacter>;
        return { ...parsed, category };
    },

    async saveWorldBook(book) {
        const updated = { ...book, updatedAt: Date.now() };
        await desktopRepo.saveWorldBook(updated);
        set({ worldBooks: await desktopRepo.listWorldBooks() });
        get().showToast(`已保存世界书「${updated.name}」`, 'success');
    },

    async deleteWorldBook(id) {
        await desktopRepo.deleteWorldBook(id);
        set({ worldBooks: await desktopRepo.listWorldBooks() });
    },

    async importWorldInfoFile(file) {
        const raw = JSON.parse(await file.text());
        const book = importWorldInfoJson(raw, file.name.replace(/\.json$/i, ''));
        await desktopRepo.saveWorldBook(book);
        set({ worldBooks: await desktopRepo.listWorldBooks() });
        get().showToast(`已导入世界书「${book.name}」(${book.entries.length} 条目)`, 'success');
        return book;
    },

    async savePreset(preset) {
        const updated = { ...preset, updatedAt: Date.now() };
        await desktopRepo.savePreset(updated);
        set({ presets: await desktopRepo.listPresets() });
        get().showToast(`已保存预设「${updated.name}」`, 'success');
    },

    async deletePreset(id) {
        await desktopRepo.deletePreset(id);
        const list = await desktopRepo.listPresets();
        const finalList = list.length > 0 ? list : [DEFAULT_CHAT_PRESET];
        set({
            presets: finalList,
            activePresetId: get().activePresetId === id ? finalList[0].id : get().activePresetId,
        });
    },

    setActivePresetId(id) {
        savePrefs({ activePresetId: id });
        set({ activePresetId: id });
    },

    async importPresetFile(file) {
        const raw = JSON.parse(await file.text());
        const preset = importSTPresetJson(raw, file.name.replace(/\.json$/i, ''));
        await desktopRepo.savePreset(preset);
        set({ presets: await desktopRepo.listPresets(), activePresetId: preset.id });
        savePrefs({ activePresetId: preset.id });
        get().showToast(`已导入 SillyTavern 预设「${preset.name}」`, 'success');
        return preset;
    },

    async savePersona(persona) {
        const updated = { ...persona, updatedAt: Date.now() };
        await desktopRepo.savePersona(updated);
        set({ personas: await desktopRepo.listPersonas() });
        get().showToast(`已保存人设「${updated.name}」`, 'success');
    },

    async deletePersona(id) {
        await desktopRepo.deletePersona(id);
        const list = await desktopRepo.listPersonas();
        const finalList = list.length > 0 ? list : [DEFAULT_PERSONA];
        set({
            personas: finalList,
            activePersonaId: get().activePersonaId === id ? finalList[0].id : get().activePersonaId,
        });
    },

    setActivePersonaId(id) {
        savePrefs({ activePersonaId: id });
        set({ activePersonaId: id });
    },

    async saveRegexScript(script) {
        await desktopRepo.saveRegexScript(script);
        set({ regexScripts: await desktopRepo.listRegexScripts() });
        get().showToast(`已保存正则脚本「${script.scriptName}」`, 'success');
    },

    async deleteRegexScript(id) {
        await desktopRepo.deleteRegexScript(id);
        set({ regexScripts: await desktopRepo.listRegexScripts() });
    },

    async importRegexFile(file) {
        const raw = JSON.parse(await file.text());
        const scripts = importRegexScripts(raw);
        for (const s of scripts) {
            await desktopRepo.saveRegexScript(s);
        }
        set({ regexScripts: await desktopRepo.listRegexScripts() });
        get().showToast(`已导入 ${scripts.length} 条 SillyTavern 正则脚本`, 'success');
        return scripts.length;
    },

    async togglePlugin(pluginId, enabled) {
        if (enabled) {
            await sharedPluginManager.enable(pluginId);
        } else {
            await sharedPluginManager.disable(pluginId);
        }
        const snap = sharedPluginManager.listPlugins().find((p) => p.id === pluginId);
        const record: PluginConfigRecord = {
            pluginId,
            enabled,
            settings: snap?.settings ?? {},
            updatedAt: Date.now(),
        };
        await desktopRepo.savePluginConfig(record);
        set({
            pluginConfigs: await desktopRepo.listPluginConfigs(),
            pluginSnapshots: sharedPluginManager.listPlugins(),
        });
    },

    async importCustomPlugin(rawJson) {
        const manifest = JSON.parse(rawJson) as ExternalPluginManifest;
        const plugin = loadExternalPluginPackage(manifest);
        await sharedPluginManager.register(plugin, { enabled: true });
        await desktopRepo.saveCustomPlugin({ ...manifest, enabled: true, installedAt: Date.now() });

        const storedThemes = await desktopRepo.listThemePacks();
        const mergedThemes = [
            ...storedThemes,
            ...sharedPluginManager.getThemes().filter((t) => !storedThemes.some((s) => s.id === t.id)),
        ];

        set({
            customPlugins: await desktopRepo.listCustomPlugins(),
            pluginSnapshots: sharedPluginManager.listPlugins(),
            themePacks: mergedThemes,
        });
        get().showToast(`插件「${plugin.name}」安装并激活成功`, 'success');
    },

    async deleteCustomPlugin(pluginId) {
        await sharedPluginManager.unregister(pluginId);
        await desktopRepo.deleteCustomPlugin(pluginId);
        set({
            customPlugins: await desktopRepo.listCustomPlugins(),
            pluginSnapshots: sharedPluginManager.listPlugins(),
        });
        get().showToast('自定义插件已卸载', 'info');
    },

    setActiveThemeId(themeId) {
        const theme = get().themePacks.find((t) => t.id === themeId);
        if (!theme) return;
        applyThemePackToDocument(theme);
        savePrefs({ activeThemeId: themeId });
        set({ activeThemeId: themeId });
        get().showToast(`已切换主题「${theme.name}」`, 'success');
    },

    async importThemePack(rawJson) {
        const parsed = JSON.parse(rawJson) as ThemePack;
        if (!parsed.id || !parsed.name || !parsed.cssVariables) {
            throw new Error('主题包 JSON 需包含 id, name, cssVariables 字段');
        }
        await desktopRepo.saveThemePack(parsed);
        const themes = await desktopRepo.listThemePacks();
        applyThemePackToDocument(parsed);
        savePrefs({ activeThemeId: parsed.id });
        set({ themePacks: themes, activeThemeId: parsed.id });
        get().showToast(`已导入并应用主题「${parsed.name}」`, 'success');
    },

    async deleteThemePack(themeId) {
        await desktopRepo.deleteThemePack(themeId);
        const themes = await desktopRepo.listThemePacks();
        const nextId = get().activeThemeId === themeId ? themes[0]?.id ?? BUILTIN_THEME_PACKS[0].id : get().activeThemeId;
        applyThemePackToDocument(themes.find((t) => t.id === nextId));
        set({ themePacks: themes, activeThemeId: nextId });
    },

    async exportFullBackup() {
        const backup = await desktopRepo.exportBackup();
        const blob = new Blob([JSON.stringify(backup, null, 2)], { type: 'application/json' });
        const url = URL.createObjectURL(blob);
        const a = document.createElement('a');
        a.href = url;
        a.download = `${BACKUP_FILENAME_PREFIX}-${new Date().toISOString().slice(0, 10)}.json`;
        a.click();
        URL.revokeObjectURL(url);
        get().showToast('完整备份 JSON 已导出', 'success');
    },

    async importFullBackup(file) {
        const payload = JSON.parse(await file.text()) as LunaBackupPayload;
        await desktopRepo.importBackup(payload, { merge: true });
        set({ initialized: false });
        await get().bootstrap();
        get().showToast('备份已成功合并恢复', 'success');
    },
}));

async function runAssistantGeneration(
    get: () => LunaDesktopState,
    set: (partial: Partial<LunaDesktopState>) => void,
    params: {
        chat: ChatSession;
        character: LunaCharacter;
        branchId: string;
        targetAssistantMessageId: string | null;
        mode: 'reply' | 'regenerate' | 'continue';
    },
): Promise<void> {
    const state = get();
    const { chat, character, branchId, targetAssistantMessageId, mode } = params;

    const branchMsgs = state.messages.filter((m) => (m.branchId ?? 'main') === branchId);
    const persona = state.personas.find((p) => p.id === state.activePersonaId) ?? DEFAULT_PERSONA;
    const preset = state.presets.find((p) => p.id === state.activePresetId) ?? DEFAULT_CHAT_PRESET;
    const profile = state.connectionProfiles.find((p) => p.id === state.activeProfileId);

    const linkedBookIds = new Set([...(character.worldBookIds ?? []), ...(chat.worldBookIds ?? [])]);
    const activeBooks = state.worldBooks.filter((b) => linkedBookIds.has(b.id));
    const memories = state.storyMemories.filter(
        (m) => m.characterId === character.id && (!m.sessionId || m.sessionId === chat.id),
    );

    let historyForPrompt = branchMsgs;
    let assistantMsg: ChatMessage;
    let swipeIndex = 0;
    let baseContentForContinue = '';

    if (mode === 'regenerate' && targetAssistantMessageId) {
        const idx = branchMsgs.findIndex((m) => m.id === targetAssistantMessageId);
        if (idx === -1) return;
        const target = branchMsgs[idx];
        historyForPrompt = branchMsgs.slice(0, idx);
        swipeIndex = target.swipes.length;
        assistantMsg = {
            ...target,
            swipes: [...target.swipes, ''],
            swipeId: swipeIndex,
            reasoningSwipes: [...(target.reasoningSwipes ?? target.swipes.map(() => undefined)), ''],
            content: '',
        };
    } else if (mode === 'continue' && targetAssistantMessageId) {
        const target = branchMsgs.find((m) => m.id === targetAssistantMessageId);
        if (!target) return;
        swipeIndex = target.swipeId;
        baseContentForContinue = target.swipes[swipeIndex] ?? target.content;
        assistantMsg = { ...target };
    } else {
        assistantMsg = {
            id: generateId(),
            sessionId: chat.id,
            role: 'assistant',
            content: '',
            swipes: [''],
            swipeId: 0,
            reasoningSwipes: [''],
            parentMessageId: branchMsgs[branchMsgs.length - 1]?.id,
            branchId,
            timestamp: Date.now(),
        };
    }

    const built = await buildPrompt({
        character: storyCharacter(character),
        persona,
        preset,
        messages: storyHistory(historyForPrompt),
        worldBooks: activeBooks,
        storyMemories: memories,
        regexScripts: state.regexScripts,
        pluginManager: state.pluginManager,
    });

    const generationMessages = built.messages.map((m) => ({
        role: m.role,
        content: m.content,
    }));

    if (mode === 'continue') {
        generationMessages.push({
            role: 'user',
            content: '[请紧接上一句自然续写，保持当前场景与语气，不要重复前文。]',
        });
    }

    // Insert or replace target assistant message in store
    const upsertAssistant = (msg: ChatMessage) => {
        const exists = get().messages.some((m) => m.id === msg.id);
        set({
            messages: exists
                ? get().messages.map((m) => (m.id === msg.id ? msg : m))
                : [...get().messages, msg],
        });
    };

    const controller = new AbortController();
    set({
        isGenerating: true,
        abortController: controller,
        lastActivatedLoreCount: built.activatedWorldInfo.activated.length,
        lastPromptTokens: built.estimatedTokens,
    });
    upsertAssistant(assistantMsg);

    // Helpful interactive offline demo when user has not configured an API key yet
    if (!profile || !profile.apiKey.trim()) {
        const demoReasoning = '当前未配置模型连接，正在展示离线演示。';
        const demoContent = '（她抬起头。）\n\n“先去 **设置 → 模型连接** 选一个可用的模型，再回来接着聊吧。”';

        const fullContent = mode === 'continue' ? `${baseContentForContinue}\n\n${demoContent}` : demoContent;
        const nextSwipes = [...assistantMsg.swipes];
        nextSwipes[swipeIndex] = fullContent;
        const nextReasonings = [...(assistantMsg.reasoningSwipes ?? assistantMsg.swipes.map(() => undefined))];
        nextReasonings[swipeIndex] = demoReasoning;
        const finalized: ChatMessage = {
            ...assistantMsg,
            content: fullContent,
            swipes: nextSwipes,
            reasoningSwipes: nextReasonings,
        };
        await desktopRepo.saveMessage(finalized);
        upsertAssistant(finalized);
        set({ isGenerating: false, abortController: null });
        return;
    }

    try {
        const provider = createGenerationProvider(
            profile,
            createDesktopHttpTransport(),
            state.pluginManager.providers,
        );

        let streamedText = baseContentForContinue;
        let streamedReasoning = assistantMsg.reasoningSwipes?.[swipeIndex] ?? '';

        const result = await provider.streamChat(
            {
                messages: generationMessages,
                model: profile.model,
                temperature: preset.temperature,
                top_p: preset.top_p,
                top_k: preset.top_k,
                max_tokens: preset.max_tokens,
                frequency_penalty: preset.frequency_penalty,
                presence_penalty: preset.presence_penalty,
                repetition_penalty: preset.repetition_penalty,
                stream: preset.stream,
                extraBody: profile.extraBody,
                signal: controller.signal,
            },
            (chunk) => {
                if (chunk.delta) streamedText += chunk.delta;
                if (chunk.reasoningDelta) streamedReasoning += chunk.reasoningDelta;

                const nextSwipes = [...assistantMsg.swipes];
                nextSwipes[swipeIndex] = streamedText;
                const nextReasonings = [...(assistantMsg.reasoningSwipes ?? assistantMsg.swipes.map(() => undefined))];
                nextReasonings[swipeIndex] = streamedReasoning || undefined;

                assistantMsg = {
                    ...assistantMsg,
                    content: streamedText,
                    swipes: nextSwipes,
                    reasoningSwipes: nextReasonings,
                };
                upsertAssistant(assistantMsg);
            },
        );

        const finalContent =
            mode === 'continue'
                ? baseContentForContinue + (result.content || streamedText.slice(baseContentForContinue.length))
                : result.content || streamedText;
        const finalReasoning = result.reasoning || streamedReasoning || undefined;

        const nextSwipes = [...assistantMsg.swipes];
        nextSwipes[swipeIndex] = finalContent;
        const nextReasonings = [...(assistantMsg.reasoningSwipes ?? assistantMsg.swipes.map(() => undefined))];
        nextReasonings[swipeIndex] = finalReasoning;

        const savedMsg: ChatMessage = {
            ...assistantMsg,
            content: finalContent,
            swipes: nextSwipes,
            reasoningSwipes: nextReasonings,
        };
        await desktopRepo.saveMessage(savedMsg);
        upsertAssistant(savedMsg);

        const updatedChat: ChatSession = {
            ...chat,
            updatedAt: Date.now(),
            lastMessagePreview: storyText(finalContent).slice(0, 80),
        };
        await desktopRepo.saveChat(updatedChat);
        set({
            chats: get().chats.map((c) => (c.id === chat.id ? updatedChat : c)),
        });
    } catch (err) {
        if ((err as Error).name !== 'AbortError') {
            get().showToast(`生成出错: ${(err as Error).message}`, 'error');
        }
    } finally {
        set({ isGenerating: false, abortController: null });
    }
}
