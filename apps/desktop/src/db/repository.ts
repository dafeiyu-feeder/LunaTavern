import { catalogCharacter } from '../data/catalog';
import hfeilong from '../../../flutter_app/assets/presets/hfeilong.json';
import { importSTPresetJson } from '@lunatavern/core';
import { openDB, type IDBPDatabase } from 'idb';
import {
    DEFAULT_CHAT_PRESET,
    type ChatCompletionPreset,
    type ChatMessage,
    type ChatSession,
    type ConnectionProfile,
    type ExternalPluginManifest,
    type IDataRepository,
    type LunaBackupPayload,
    type LunaCharacter,
    type Persona,
    type PluginConfigRecord,
    type RegexScript,
    type StoryMemoryEntry,
    type ThemePack,
    type WorldInfoBook,
} from '@lunatavern/core';
import { SEED_CHARACTERS, SEED_WORLD_BOOKS } from '../data/seedCharacters';
import { OFFICIAL_CREATOR } from '../brand';

const DB_NAME = 'lunatavern_desktop_v1';
const DB_VERSION = 1;

const STORES = [
    'characters',
    'chats',
    'messages',
    'worldBooks',
    'presets',
    'personas',
    'regexScripts',
    'connectionProfiles',
    'storyMemories',
    'pluginConfigs',
    'customPlugins',
    'themePacks',
    'meta',
] as const;

export const BUILTIN_THEME_PACKS: ThemePack[] = [
    {
        id: 'luna-starlight-dark',
        name: '星夜紫 · Starlight',
        description: '默认暗夜磨砂玻璃，紫粉星云渐变光晕',
        author: OFFICIAL_CREATOR,
        base: 'dark',
        isBuiltin: true,
        cssVariables: {
            '--luna-bg': '#09090e',
            '--luna-surface': '#13131d',
            '--luna-elevated': '#1c1b29',
            '--luna-accent': '#a855f7',
            '--luna-accent-2': '#ec4899',
            '--luna-text': '#f5f3ff',
            '--luna-muted': '#9b97b3',
            '--luna-border': 'rgba(255,255,255,0.1)',
        },
    },
    {
        id: 'luna-abyss-cyan',
        name: '深海青 · Cyber Abyss',
        description: '霓虹青蓝冷调，适合科幻与赛博朋克剧本',
        author: OFFICIAL_CREATOR,
        base: 'dark',
        isBuiltin: true,
        cssVariables: {
            '--luna-bg': '#060c14',
            '--luna-surface': '#0d1726',
            '--luna-elevated': '#132238',
            '--luna-accent': '#22d3ee',
            '--luna-accent-2': '#3b82f6',
            '--luna-text': '#eef8ff',
            '--luna-muted': '#8da6c2',
            '--luna-border': 'rgba(125,211,252,0.15)',
        },
    },
    {
        id: 'luna-amber-ink',
        name: '琥珀墨 · Warm Lantern',
        description: '古风书斋暖烛金棕色调，低对比护眼',
        author: OFFICIAL_CREATOR,
        base: 'dark',
        isBuiltin: true,
        cssVariables: {
            '--luna-bg': '#0e0b09',
            '--luna-surface': '#191411',
            '--luna-elevated': '#241d18',
            '--luna-accent': '#f59e0b',
            '--luna-accent-2': '#ef4444',
            '--luna-text': '#fdf6ee',
            '--luna-muted': '#b5a290',
            '--luna-border': 'rgba(245,158,11,0.16)',
        },
    },
    {
        id: 'luna-crimson-velvet',
        name: '绯月丝绒 · Crimson',
        description: '暗红玫瑰与深黑丝绒，戏剧感强烈',
        author: OFFICIAL_CREATOR,
        base: 'dark',
        isBuiltin: true,
        cssVariables: {
            '--luna-bg': '#0e080b',
            '--luna-surface': '#1a1016',
            '--luna-elevated': '#261720',
            '--luna-accent': '#f43f5e',
            '--luna-accent-2': '#c026d3',
            '--luna-text': '#fff1f5',
            '--luna-muted': '#b894a3',
            '--luna-border': 'rgba(244,63,94,0.16)',
        },
    },
];

export const DEFAULT_PERSONA: Persona = {
    id: 'persona-default',
    name: '旅人',
    description: '好奇而敏锐的同行者，喜欢深入每个故事的细节与人物内心世界。',
    isDefault: true,
    createdAt: 1735430400000,
    updatedAt: 1735430400000,
};

let dbPromise: Promise<IDBPDatabase> | null = null;

function getDb(): Promise<IDBPDatabase> {
    if (!dbPromise) {
        dbPromise = openDB(DB_NAME, DB_VERSION, {
            upgrade(db) {
                for (const storeName of STORES) {
                    if (!db.objectStoreNames.contains(storeName)) {
                        const keyPath = storeName === 'pluginConfigs' ? 'pluginId' : 'id';
                        const store = db.createObjectStore(storeName, { keyPath });
                        if (storeName === 'messages') {
                            store.createIndex('by-session', 'sessionId');
                        } else if (storeName === 'chats') {
                            store.createIndex('by-character', 'characterId');
                        }
                    }
                }
            },
        });
    }
    return dbPromise;
}

export class DesktopIndexedDbRepository implements IDataRepository {
    async ensureSeeded(): Promise<void> {
        const db = await getDb();
        const existingChars = await db.count('characters');
        if (await db.get('meta', 'catalog-v2')) return;
        if (existingChars === 0 && !(await db.count('presets')) && !(await db.count('personas')) &&
            !(await db.count('chats')) && !(await db.count('worldBooks'))) {
            const tx = db.transaction(['characters', 'worldBooks', 'presets', 'personas', 'themePacks'], 'readwrite');
            for (const char of SEED_CHARACTERS) {
                await tx.objectStore('characters').put(char as unknown as LunaCharacter);
            }
            for (const book of SEED_WORLD_BOOKS) {
                await tx.objectStore('worldBooks').put(book as unknown as WorldInfoBook);
            }
            await tx.objectStore('presets').put({ ...DEFAULT_CHAT_PRESET });
            await tx.objectStore('personas').put({ ...DEFAULT_PERSONA });
            for (const theme of BUILTIN_THEME_PACKS) {
                await tx.objectStore('themePacks').put(theme);
            }
            await tx.done;
        }
        await this.ensureCatalogPreset();
    }

    private async ensureCatalogPreset(): Promise<void> {
        const db = await getDb();
        const tx = db.transaction(['presets', 'meta'], 'readwrite');
        const id = 'luna.hfeilong.v1';
        if (!await tx.objectStore('presets').get(id)) {
            await tx.objectStore('presets').put({ ...importSTPresetJson(hfeilong), id, updatedAt: 0 });
        }
        await tx.objectStore('meta').put({ id: 'catalog-v2' });
        await tx.done;
    }

    async listCharacters(): Promise<LunaCharacter[]> {
        const db = await getDb();
        const all = (await db.getAll('characters')) as LunaCharacter[];
        return (await Promise.all(all.map(catalogCharacter))).sort((a, b) => Number(Boolean(b.pinned)) - Number(Boolean(a.pinned)) || b.updatedAt - a.updatedAt);
    }

    async getCharacter(id: string): Promise<LunaCharacter | null> {
        const db = await getDb();
        const c = await db.get('characters', id);
        return c ? catalogCharacter(c) : null;
    }

    async saveCharacter(character: LunaCharacter): Promise<void> {
        const db = await getDb();
        await db.put('characters', character);
    }

    async deleteCharacter(id: string): Promise<void> {
        const db = await getDb();
        await db.delete('characters', id);
    }

    async listChats(characterId?: string): Promise<ChatSession[]> {
        const db = await getDb();
        const all = characterId
            ? ((await db.getAllFromIndex('chats', 'by-character', characterId)) as ChatSession[])
            : ((await db.getAll('chats')) as ChatSession[]);
        return all.sort((a, b) => b.updatedAt - a.updatedAt);
    }

    async getChat(id: string): Promise<ChatSession | null> {
        const db = await getDb();
        return ((await db.get('chats', id)) as ChatSession | undefined) ?? null;
    }

    async saveChat(chat: ChatSession): Promise<void> {
        const db = await getDb();
        await db.put('chats', chat);
    }

    async deleteChat(id: string): Promise<void> {
        const db = await getDb();
        await this.deleteMessagesBySession(id);
        await db.delete('chats', id);
    }

    async listMessages(sessionId: string): Promise<ChatMessage[]> {
        const db = await getDb();
        const all = (await db.getAllFromIndex('messages', 'by-session', sessionId)) as ChatMessage[];
        return all.sort((a, b) => a.timestamp - b.timestamp);
    }

    async saveMessage(message: ChatMessage): Promise<void> {
        const db = await getDb();
        await db.put('messages', message);
    }

    async saveMessages(messages: ChatMessage[]): Promise<void> {
        const db = await getDb();
        const tx = db.transaction('messages', 'readwrite');
        for (const msg of messages) {
            await tx.store.put(msg);
        }
        await tx.done;
    }

    async deleteMessage(id: string): Promise<void> {
        const db = await getDb();
        await db.delete('messages', id);
    }

    async deleteMessagesBySession(sessionId: string): Promise<void> {
        const db = await getDb();
        const msgs = await this.listMessages(sessionId);
        const tx = db.transaction('messages', 'readwrite');
        for (const msg of msgs) {
            await tx.store.delete(msg.id);
        }
        await tx.done;
    }

    async listWorldBooks(): Promise<WorldInfoBook[]> {
        const db = await getDb();
        return (await db.getAll('worldBooks')) as WorldInfoBook[];
    }

    async getWorldBook(id: string): Promise<WorldInfoBook | null> {
        const db = await getDb();
        return ((await db.get('worldBooks', id)) as WorldInfoBook | undefined) ?? null;
    }

    async saveWorldBook(book: WorldInfoBook): Promise<void> {
        const db = await getDb();
        await db.put('worldBooks', book);
    }

    async deleteWorldBook(id: string): Promise<void> {
        const db = await getDb();
        await db.delete('worldBooks', id);
    }

    async listPresets(): Promise<ChatCompletionPreset[]> {
        const db = await getDb();
        return (await db.getAll('presets')) as ChatCompletionPreset[];
    }

    async getPreset(id: string): Promise<ChatCompletionPreset | null> {
        const db = await getDb();
        return ((await db.get('presets', id)) as ChatCompletionPreset | undefined) ?? null;
    }

    async savePreset(preset: ChatCompletionPreset): Promise<void> {
        const db = await getDb();
        await db.put('presets', preset);
    }

    async deletePreset(id: string): Promise<void> {
        const db = await getDb();
        await db.delete('presets', id);
    }

    async listPersonas(): Promise<Persona[]> {
        const db = await getDb();
        return (await db.getAll('personas')) as Persona[];
    }

    async getPersona(id: string): Promise<Persona | null> {
        const db = await getDb();
        return ((await db.get('personas', id)) as Persona | undefined) ?? null;
    }

    async savePersona(persona: Persona): Promise<void> {
        const db = await getDb();
        await db.put('personas', persona);
    }

    async deletePersona(id: string): Promise<void> {
        const db = await getDb();
        await db.delete('personas', id);
    }

    async listRegexScripts(): Promise<RegexScript[]> {
        const db = await getDb();
        return (await db.getAll('regexScripts')) as RegexScript[];
    }

    async saveRegexScript(script: RegexScript): Promise<void> {
        const db = await getDb();
        await db.put('regexScripts', script);
    }

    async deleteRegexScript(id: string): Promise<void> {
        const db = await getDb();
        await db.delete('regexScripts', id);
    }

    async listConnectionProfiles(): Promise<ConnectionProfile[]> {
        const db = await getDb();
        return (await db.getAll('connectionProfiles')) as ConnectionProfile[];
    }

    async getConnectionProfile(id: string): Promise<ConnectionProfile | null> {
        const db = await getDb();
        return ((await db.get('connectionProfiles', id)) as ConnectionProfile | undefined) ?? null;
    }

    async saveConnectionProfile(profile: ConnectionProfile): Promise<void> {
        const db = await getDb();
        await db.put('connectionProfiles', profile);
    }

    async deleteConnectionProfile(id: string): Promise<void> {
        const db = await getDb();
        await db.delete('connectionProfiles', id);
    }

    async listStoryMemories(filter?: {
        characterId?: string;
        sessionId?: string;
    }): Promise<StoryMemoryEntry[]> {
        const db = await getDb();
        const all = (await db.getAll('storyMemories')) as StoryMemoryEntry[];
        return all.filter((item) => {
            if (filter?.characterId && item.characterId !== filter.characterId) return false;
            if (filter?.sessionId && item.sessionId && item.sessionId !== filter.sessionId) return false;
            return true;
        });
    }

    async saveStoryMemory(entry: StoryMemoryEntry): Promise<void> {
        const db = await getDb();
        await db.put('storyMemories', entry);
    }

    async deleteStoryMemory(id: string): Promise<void> {
        const db = await getDb();
        await db.delete('storyMemories', id);
    }

    async listPluginConfigs(): Promise<PluginConfigRecord[]> {
        const db = await getDb();
        return (await db.getAll('pluginConfigs')) as PluginConfigRecord[];
    }

    async getPluginConfig(pluginId: string): Promise<PluginConfigRecord | null> {
        const db = await getDb();
        return ((await db.get('pluginConfigs', pluginId)) as PluginConfigRecord | undefined) ?? null;
    }

    async savePluginConfig(config: PluginConfigRecord): Promise<void> {
        const db = await getDb();
        await db.put('pluginConfigs', config);
    }

    async listCustomPlugins(): Promise<ExternalPluginManifest[]> {
        const db = await getDb();
        return (await db.getAll('customPlugins')) as ExternalPluginManifest[];
    }

    async saveCustomPlugin(plugin: ExternalPluginManifest): Promise<void> {
        const db = await getDb();
        await db.put('customPlugins', plugin);
    }

    async deleteCustomPlugin(pluginId: string): Promise<void> {
        const db = await getDb();
        await db.delete('customPlugins', pluginId);
    }

    async listThemePacks(): Promise<ThemePack[]> {
        const db = await getDb();
        return (await db.getAll('themePacks')) as ThemePack[];
    }

    async saveThemePack(theme: ThemePack): Promise<void> {
        const db = await getDb();
        await db.put('themePacks', theme);
    }

    async deleteThemePack(id: string): Promise<void> {
        const db = await getDb();
        await db.delete('themePacks', id);
    }

    async exportBackup(): Promise<LunaBackupPayload> {
        const db = await getDb();
        return {
            version: '1.0.0',
            exportedAt: Date.now(),
            characters: (await db.getAll('characters')) as LunaCharacter[],
            chats: (await db.getAll('chats')) as ChatSession[],
            messages: (await db.getAll('messages')) as ChatMessage[],
            worldBooks: (await db.getAll('worldBooks')) as WorldInfoBook[],
            presets: (await db.getAll('presets')) as ChatCompletionPreset[],
            personas: (await db.getAll('personas')) as Persona[],
            regexScripts: (await db.getAll('regexScripts')) as RegexScript[],
            connectionProfiles: (await db.getAll('connectionProfiles')) as ConnectionProfile[],
            storyMemories: (await db.getAll('storyMemories')) as StoryMemoryEntry[],
            pluginConfigs: (await db.getAll('pluginConfigs')) as PluginConfigRecord[],
            customPlugins: (await db.getAll('customPlugins')) as ExternalPluginManifest[],
            themePacks: (await db.getAll('themePacks')) as ThemePack[],
        };
    }

    async importBackup(payload: LunaBackupPayload, options?: { merge?: boolean }): Promise<void> {
        const db = await getDb();
        const merge = options?.merge ?? true;
        const storeMap: Array<[typeof STORES[number], unknown[]]> = [
            ['characters', payload.characters ?? []],
            ['chats', payload.chats ?? []],
            ['messages', payload.messages ?? []],
            ['worldBooks', payload.worldBooks ?? []],
            ['presets', payload.presets ?? []],
            ['personas', payload.personas ?? []],
            ['regexScripts', payload.regexScripts ?? []],
            ['connectionProfiles', payload.connectionProfiles ?? []],
            ['storyMemories', payload.storyMemories ?? []],
            ['pluginConfigs', payload.pluginConfigs ?? []],
            ['customPlugins', payload.customPlugins ?? []],
            ['themePacks', payload.themePacks ?? []],
        ];
        for (const [storeName, items] of storeMap) {
            const tx = db.transaction(storeName, 'readwrite');
            if (!merge) {
                await tx.store.clear();
            }
            for (const item of items) {
                await tx.store.put(item);
            }
            await tx.done;
        }
        if (!merge) await this.ensureCatalogPreset();
    }
}

export const desktopRepo = new DesktopIndexedDbRepository();
