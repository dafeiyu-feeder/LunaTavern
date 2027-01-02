import { HtmlSandboxFrame } from './HtmlSandboxFrame';
import React, { useRef, useState } from 'react';
import {
    SlidersHorizontal,
    HardDrive,
    Server,
    Globe,
    Plug,
    BookOpen,
    Sliders,
    UserCircle,
    Code2,
    Puzzle,
    Palette,
    Plus,
    Trash2,
    Upload,
    Download,
    RefreshCw,
    CheckCircle2,
} from 'lucide-react';
import {
    PROVIDER_PRESETS,
    exportWorldInfoJson,
    generateId,
    type ConnectionProfile,
    type Persona,
    type RegexScript,
    type WorldInfoBook,
} from '@lunatavern/core';
import { useLunaStore } from '../store/useLunaStore';
import { COMMUNITY_AUTHOR, BRAND_NAME } from '../brand';

type SettingsSection =
    | 'modes'
    | 'profiles'
    | 'worldinfo'
    | 'presets'
    | 'personas'
    | 'regex'
    | 'plugins';

const SAMPLE_PLUGIN_JSON = JSON.stringify(
    {
        id: 'custom.roleplay-atmosphere',
        name: '电影感旁白增强插件',
        version: '1.0.0',
        description: '为对话注入自定义宏 {{mood}} 与电影镜头感提示词',
        author: COMMUNITY_AUTHOR,
        macros: {
            mood: '月光微凉、氛围克制而细腻',
        },
        promptInjections: [
            {
                role: 'system',
                position: 'before_history',
                content: '[镜头提示：当前氛围为 {{mood}}，注意光影与微表情刻画。]',
            },
        ],
    },
    null,
    2,
);

const SAMPLE_THEME_JSON = JSON.stringify(
    {
        id: 'custom-sakura-night',
        name: '夜樱微光 · Sakura Night',
        description: '自定义导入主题示例',
        base: 'dark',
        cssVariables: {
            '--luna-bg': '#0c080f',
            '--luna-surface': '#18111e',
            '--luna-elevated': '#24192e',
            '--luna-accent': '#f472b6',
            '--luna-accent-2': '#a855f7',
            '--luna-text': '#fdf2f8',
            '--luna-muted': '#c0a3b9',
            '--luna-border': 'rgba(244,114,182,0.18)',
        },
    },
    null,
    2,
);

export const SettingsCenterView: React.FC = () => {
    const [section, setSection] = useState<SettingsSection>('profiles');

    const runtimeInfo = useLunaStore((s) => s.runtimeInfo);
    const appMode = useLunaStore((s) => s.appMode);
    const serverUrl = useLunaStore((s) => s.serverUrl);
    const cloudEndpoint = useLunaStore((s) => s.cloudEndpoint);
    const setAppMode = useLunaStore((s) => s.setAppMode);

    const connectionProfiles = useLunaStore((s) => s.connectionProfiles);
    const activeProfileId = useLunaStore((s) => s.activeProfileId);
    const saveConnectionProfile = useLunaStore((s) => s.saveConnectionProfile);
    const deleteConnectionProfile = useLunaStore((s) => s.deleteConnectionProfile);
    const setActiveProfileId = useLunaStore((s) => s.setActiveProfileId);
    const fetchProfileModels = useLunaStore((s) => s.fetchProfileModels);

    const worldBooks = useLunaStore((s) => s.worldBooks);
    const saveWorldBook = useLunaStore((s) => s.saveWorldBook);
    const deleteWorldBook = useLunaStore((s) => s.deleteWorldBook);
    const importWorldInfoFile = useLunaStore((s) => s.importWorldInfoFile);

    const presets = useLunaStore((s) => s.presets);
    const activePresetId = useLunaStore((s) => s.activePresetId);
    const savePreset = useLunaStore((s) => s.savePreset);
    const deletePreset = useLunaStore((s) => s.deletePreset);
    const setActivePresetId = useLunaStore((s) => s.setActivePresetId);
    const importPresetFile = useLunaStore((s) => s.importPresetFile);

    const personas = useLunaStore((s) => s.personas);
    const activePersonaId = useLunaStore((s) => s.activePersonaId);
    const savePersona = useLunaStore((s) => s.savePersona);
    const deletePersona = useLunaStore((s) => s.deletePersona);
    const setActivePersonaId = useLunaStore((s) => s.setActivePersonaId);

    const regexScripts = useLunaStore((s) => s.regexScripts);
    const saveRegexScript = useLunaStore((s) => s.saveRegexScript);
    const deleteRegexScript = useLunaStore((s) => s.deleteRegexScript);
    const importRegexFile = useLunaStore((s) => s.importRegexFile);

    const pluginSnapshots = useLunaStore((s) => s.pluginSnapshots);
    const togglePlugin = useLunaStore((s) => s.togglePlugin);
    const importCustomPlugin = useLunaStore((s) => s.importCustomPlugin);
    const deleteCustomPlugin = useLunaStore((s) => s.deleteCustomPlugin);

    const themePacks = useLunaStore((s) => s.themePacks);
    const activeThemeId = useLunaStore((s) => s.activeThemeId);
    const setActiveThemeId = useLunaStore((s) => s.setActiveThemeId);
    const importThemePack = useLunaStore((s) => s.importThemePack);
    const deleteThemePack = useLunaStore((s) => s.deleteThemePack);

    const exportFullBackup = useLunaStore((s) => s.exportFullBackup);
    const importFullBackup = useLunaStore((s) => s.importFullBackup);
    const showToast = useLunaStore((s) => s.showToast);

    // Local draft states
    const [serverInput, setServerInput] = useState(serverUrl);
    const [cloudInput, setCloudInput] = useState(cloudEndpoint);

    const [profileDraft, setProfileDraft] = useState<ConnectionProfile>({
        id: generateId(),
        name: 'DeepSeek 主力',
        provider: 'openai-compatible',
        presetKey: 'deepseek',
        baseUrl: 'https://api.deepseek.com/v1',
        apiKey: '',
        model: 'deepseek-chat',
        isDefault: true,
        createdAt: Date.now(),
        updatedAt: Date.now(),
    });
    const [fetchedModels, setFetchedModels] = useState<string[]>([]);
    const [fetchingModels, setFetchingModels] = useState(false);

    const [personaName, setPersonaName] = useState('');
    const [personaDesc, setPersonaDesc] = useState('');

    const [regexName, setRegexName] = useState('');
    const [regexFind, setRegexFind] = useState('');
    const [regexReplace, setRegexReplace] = useState('');

    const [pluginJsonDraft, setPluginJsonDraft] = useState(SAMPLE_PLUGIN_JSON);
    const [themeJsonDraft, setThemeJsonDraft] = useState(SAMPLE_THEME_JSON);

    const [newBookName, setNewBookName] = useState('');
    const [selectedBookId, setSelectedBookId] = useState<string | null>(null);
    const [entryKeys, setEntryKeys] = useState('');
    const [entryContent, setEntryContent] = useState('');

    const wiFileRef = useRef<HTMLInputElement>(null);
    const presetFileRef = useRef<HTMLInputElement>(null);
    const regexFileRef = useRef<HTMLInputElement>(null);
    const backupFileRef = useRef<HTMLInputElement>(null);

    const activePreset = presets.find((p) => p.id === activePresetId) ?? presets[0];
    const selectedBook = worldBooks.find((b) => b.id === selectedBookId) ?? worldBooks[0] ?? null;

    const TABS: Array<{ id: SettingsSection; label: string; icon: React.ComponentType<{ className?: string }> }> = [
        { id: 'modes', label: '三模式与备份', icon: Globe },
        { id: 'profiles', label: '模型连接 (API)', icon: Plug },
        { id: 'worldinfo', label: '世界书 (WI)', icon: BookOpen },
        { id: 'presets', label: '对话预设', icon: Sliders },
        { id: 'personas', label: '用户人设', icon: UserCircle },
        { id: 'regex', label: '正则脚本', icon: Code2 },
        { id: 'plugins', label: '插件与主题中心', icon: Puzzle },
    ];

    const handleFetchModels = async () => {
        setFetchingModels(true);
        try {
            const list = await fetchProfileModels(profileDraft);
            setFetchedModels(list);
            showToast(`已拉取 ${list.length} 个模型`, 'success');
        } catch (err) {
            showToast(`拉取模型列表失败: ${(err as Error).message}`, 'error');
        } finally {
            setFetchingModels(false);
        }
    };

    const handleExportWorldBook = (book: WorldInfoBook) => {
        const json = exportWorldInfoJson(book);
        const blob = new Blob([JSON.stringify(json, null, 2)], { type: 'application/json' });
        const url = URL.createObjectURL(blob);
        const a = document.createElement('a');
        a.href = url;
        a.download = `${book.name}.json`;
        a.click();
        URL.revokeObjectURL(url);
    };

    const handleAddBookEntry = async () => {
        if (!selectedBook || !entryContent.trim()) return;
        const keys = entryKeys
            .split(/[,，]/)
            .map((k) => k.trim())
            .filter(Boolean);
        const updated: WorldInfoBook = {
            ...selectedBook,
            entries: [
                ...selectedBook.entries,
                {
                    id: generateId(),
                    keys,
                    secondary_keys: [],
                    content: entryContent.trim(),
                    comment: keys[0] || '新设定条目',
                    enabled: true,
                    constant: keys.length === 0,
                    selective: false,
                    selectiveLogic: 0,
                    order: 100,
                    position: 'before_char',
                    depth: 4,
                    role: 'system',
                    probability: 100,
                },
            ],
        };
        await saveWorldBook(updated);
        setEntryKeys('');
        setEntryContent('');
    };

    return (
        <div className="h-full flex flex-col overflow-hidden">
            <header className="shrink-0 px-6 py-4 glass-panel border-b border-white/10 flex items-center justify-between gap-4">
                <div>
                    <h1 className="text-lg font-bold text-white flex items-center gap-2">
                        <SlidersHorizontal className="w-5 h-5 text-purple-400" />
                        酒馆控制中心 · Power Center
                    </h1>
                    <p className="text-xs text-luna-muted">
                        三模式演进 · CORS-Free Tauri Rust 引擎 · SillyTavern 全量兼容 · 可扩展插件与主题包
                    </p>
                </div>
                <span className="text-xs px-3 py-1.5 rounded-xl bg-white/6 border border-white/10 text-purple-200">
                    {runtimeInfo.engineLabel}
                </span>
            </header>

            <div className="flex-1 flex min-h-0 overflow-hidden">
                {/* Left Sub-Nav */}
                <div className="w-52 shrink-0 border-r border-white/10 p-3 space-y-1 bg-black/20 overflow-y-auto">
                    {TABS.map((t) => {
                        const Icon = t.icon;
                        const active = section === t.id;
                        return (
                            <button
                                key={t.id}
                                onClick={() => setSection(t.id)}
                                className={`w-full flex items-center gap-2.5 px-3 py-2.5 rounded-xl text-xs font-medium text-left transition ${
                                    active
                                        ? 'bg-purple-500/25 text-white border border-purple-400/40'
                                        : 'text-luna-muted hover:text-white hover:bg-white/5 border border-transparent'
                                }`}
                            >
                                <Icon className="w-4 h-4 shrink-0" />
                                <span>{t.label}</span>
                            </button>
                        );
                    })}
                </div>

                {/* Right Detail Panel */}
                <div className="flex-1 overflow-y-auto p-6">
                    <div className="max-w-4xl space-y-6">
                        {/* 1. 3-Mode Architecture & Backup */}
                        {section === 'modes' && (
                            <div className="space-y-5">
                                <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
                                    {(
                                        [
                                            {
                                                mode: 'local' as const,
                                                title: 'Mode 1 · 本地直连',
                                                desc: '100% 本地 IndexedDB 存储 + Tauri Rust 无 CORS 直连大模型 API，隐私完全可控。',
                                                icon: HardDrive,
                                            },
                                            {
                                                mode: 'self-hosted' as const,
                                                title: 'Mode 2 · 自托管 Rust 后端',
                                                desc: '连接自建 Rust 服务器，多端共享对话、世界书与角色库。',
                                                icon: Server,
                                            },
                                            {
                                                mode: 'cloud' as const,
                                                title: 'Mode 3 · 云端社区',
                                                desc: `对接 ${BRAND_NAME} Cloud 角色广场、主题/插件商店与加密云同步。`,
                                                icon: Globe,
                                            },
                                        ] as const
                                    ).map((card) => {
                                        const Icon = card.icon;
                                        const active = appMode === card.mode;
                                        return (
                                            <button
                                                key={card.mode}
                                                onClick={() => setAppMode(card.mode, serverInput, cloudInput)}
                                                className={`p-4 rounded-2xl text-left border transition space-y-2 ${
                                                    active
                                                        ? 'bg-purple-500/20 border-purple-400/60 shadow-glow'
                                                        : 'glass-card hover:border-white/25'
                                                }`}
                                            >
                                                <div className="flex items-center justify-between">
                                                    <Icon className="w-5 h-5 text-purple-300" />
                                                    {active && <CheckCircle2 className="w-4 h-4 text-emerald-300" />}
                                                </div>
                                                <div className="text-sm font-bold text-white">{card.title}</div>
                                                <p className="text-xs text-luna-muted leading-relaxed">{card.desc}</p>
                                            </button>
                                        );
                                    })}
                                </div>

                                <div className="glass-card rounded-2xl p-5 space-y-4">
                                    <div className="text-sm font-semibold text-white">远端服务地址配置 (Mode 2 / Mode 3)</div>
                                    <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                                        <div>
                                            <label className="block text-xs text-luna-muted mb-1">
                                                自托管 Server URL (Mode 2)
                                            </label>
                                            <input
                                                value={serverInput}
                                                onChange={(e) => setServerInput(e.target.value)}
                                                className="w-full rounded-xl bg-black/35 border border-white/10 px-3 py-2 text-xs text-white"
                                            />
                                        </div>
                                        <div>
                                            <label className="block text-xs text-luna-muted mb-1">
                                                云社区 API Endpoint (Mode 3)
                                            </label>
                                            <input
                                                value={cloudInput}
                                                onChange={(e) => setCloudInput(e.target.value)}
                                                className="w-full rounded-xl bg-black/35 border border-white/10 px-3 py-2 text-xs text-white"
                                            />
                                        </div>
                                    </div>
                                    <button
                                        onClick={() => setAppMode(appMode, serverInput, cloudInput)}
                                        className="px-4 py-2 rounded-xl luna-gradient-btn text-xs font-semibold text-white"
                                    >
                                        保存服务配置
                                    </button>
                                </div>

                                <div className="glass-card rounded-2xl p-5 flex flex-wrap items-center justify-between gap-4">
                                    <div>
                                        <div className="text-sm font-semibold text-white">全量数据备份与迁移</div>
                                        <p className="text-xs text-luna-muted mt-0.5">
                                            一键导出或恢复所有角色卡、聊天记录、世界书、预设、插件与主题包 JSON
                                        </p>
                                    </div>
                                    <div className="flex gap-2">
                                        <button
                                            onClick={() => void exportFullBackup()}
                                            className="px-4 py-2 rounded-xl bg-white/10 hover:bg-white/15 text-xs text-white flex items-center gap-1.5"
                                        >
                                            <Download className="w-3.5 h-3.5" />
                                            导出备份 JSON
                                        </button>
                                        <input
                                            ref={backupFileRef}
                                            type="file"
                                            accept=".json"
                                            className="hidden"
                                            onChange={async (e) => {
                                                const f = e.target.files?.[0];
                                                if (!f) return;
                                                try {
                                                    await importFullBackup(f);
                                                } catch (err) {
                                                    showToast(`恢复失败: ${(err as Error).message}`, 'error');
                                                } finally {
                                                    e.target.value = '';
                                                }
                                            }}
                                        />
                                        <button
                                            onClick={() => backupFileRef.current?.click()}
                                            className="px-4 py-2 rounded-xl luna-gradient-btn text-xs text-white flex items-center gap-1.5"
                                        >
                                            <Upload className="w-3.5 h-3.5" />
                                            导入恢复备份
                                        </button>
                                    </div>
                                </div>
                            </div>
                        )}

                        {/* 2. Connection Profiles */}
                        {section === 'profiles' && (
                            <div className="space-y-5">
                                <div className="glass-card rounded-2xl p-5 space-y-4">
                                    <div className="flex items-center justify-between">
                                        <div className="text-sm font-semibold text-white">快速选择厂商模板</div>
                                        <span className="text-[11px] text-emerald-300">
                                            {runtimeInfo.isTauri
                                                ? 'Rust reqwest 原生无 CORS 通道已就绪'
                                                : '浏览器预览模式 (部分 API 需桌面端免 CORS)'}
                                        </span>
                                    </div>
                                    <div className="flex flex-wrap gap-2">
                                        {PROVIDER_PRESETS.map((p) => (
                                            <button
                                                key={p.key}
                                                onClick={() =>
                                                    setProfileDraft((prev) => ({
                                                        ...prev,
                                                        id: generateId(),
                                                        name: p.name,
                                                        presetKey: p.key,
                                                        provider: p.provider,
                                                        baseUrl: p.baseUrl,
                                                        model: p.defaultModel,
                                                        imageGen: p.supportsImageGen
                                                            ? {
                                                                  enabled: true,
                                                                  provider: p.provider,
                                                                  baseUrl: p.baseUrl,
                                                                  model: p.defaultImageModel,
                                                              }
                                                            : undefined,
                                                    }))
                                                }
                                                className="px-3 py-1.5 rounded-xl bg-white/6 hover:bg-purple-500/25 border border-white/10 text-xs text-white transition"
                                            >
                                                {p.name}
                                            </button>
                                        ))}
                                    </div>

                                    <div className="grid grid-cols-1 md:grid-cols-2 gap-3 pt-2">
                                        <div>
                                            <label className="block text-xs text-luna-muted mb-1">配置名称</label>
                                            <input
                                                value={profileDraft.name}
                                                onChange={(e) => setProfileDraft({ ...profileDraft, name: e.target.value })}
                                                className="w-full rounded-xl bg-black/35 border border-white/10 px-3 py-2 text-xs text-white"
                                            />
                                        </div>
                                        <div>
                                            <label className="block text-xs text-luna-muted mb-1">协议类型</label>
                                            <select
                                                value={profileDraft.provider}
                                                onChange={(e) =>
                                                    setProfileDraft({ ...profileDraft, provider: e.target.value })
                                                }
                                                className="w-full rounded-xl bg-[#13131d] border border-white/10 px-3 py-2 text-xs text-white"
                                            >
                                                <option value="openai-compatible">OpenAI Compatible</option>
                                                <option value="anthropic">Anthropic Claude</option>
                                                <option value="gemini">Google Gemini</option>
                                            </select>
                                        </div>
                                        <div className="md:col-span-2">
                                            <label className="block text-xs text-luna-muted mb-1">API Base URL</label>
                                            <input
                                                value={profileDraft.baseUrl}
                                                onChange={(e) =>
                                                    setProfileDraft({ ...profileDraft, baseUrl: e.target.value })
                                                }
                                                className="w-full rounded-xl bg-black/35 border border-white/10 px-3 py-2 text-xs text-white"
                                            />
                                        </div>
                                        <div>
                                            <label className="block text-xs text-luna-muted mb-1">API Key (BYOK)</label>
                                            <input
                                                type="password"
                                                value={profileDraft.apiKey}
                                                onChange={(e) =>
                                                    setProfileDraft({ ...profileDraft, apiKey: e.target.value })
                                                }
                                                placeholder="sk-..."
                                                className="w-full rounded-xl bg-black/35 border border-white/10 px-3 py-2 text-xs text-white"
                                            />
                                        </div>
                                        <div>
                                            <label className="block text-xs text-luna-muted mb-1">模型 ID</label>
                                            <div className="flex gap-1.5">
                                                <input
                                                    value={profileDraft.model}
                                                    onChange={(e) =>
                                                        setProfileDraft({ ...profileDraft, model: e.target.value })
                                                    }
                                                    className="flex-1 rounded-xl bg-black/35 border border-white/10 px-3 py-2 text-xs text-white"
                                                />
                                                <button
                                                    onClick={() => void handleFetchModels()}
                                                    disabled={fetchingModels}
                                                    title="拉取远端模型列表"
                                                    className="px-2.5 rounded-xl bg-white/10 hover:bg-white/15 text-xs text-white"
                                                >
                                                    <RefreshCw
                                                        className={`w-3.5 h-3.5 ${fetchingModels ? 'animate-spin' : ''}`}
                                                    />
                                                </button>
                                            </div>
                                        </div>
                                    </div>

                                    {fetchedModels.length > 0 && (
                                        <div className="flex flex-wrap gap-1.5 max-h-24 overflow-y-auto pt-1">
                                            {fetchedModels.slice(0, 24).map((m) => (
                                                <button
                                                    key={m}
                                                    onClick={() => setProfileDraft({ ...profileDraft, model: m })}
                                                    className="text-[11px] px-2 py-0.5 rounded-md bg-purple-500/20 text-purple-200 hover:bg-purple-500/35"
                                                >
                                                    {m}
                                                </button>
                                            ))}
                                        </div>
                                    )}

                                    <button
                                        onClick={() =>
                                            void saveConnectionProfile({
                                                ...profileDraft,
                                                id: profileDraft.id || generateId(),
                                            })
                                        }
                                        className="px-5 py-2 rounded-xl luna-gradient-btn text-xs font-semibold text-white shadow-glow"
                                    >
                                        保存连接配置
                                    </button>
                                </div>

                                <div className="space-y-2">
                                    <div className="text-xs font-semibold text-white/60">
                                        已保存的连接 ({connectionProfiles.length})
                                    </div>
                                    {connectionProfiles.map((p) => (
                                        <div
                                            key={p.id}
                                            className={`p-4 rounded-2xl border flex items-center justify-between gap-3 ${
                                                activeProfileId === p.id
                                                    ? 'bg-purple-500/15 border-purple-400/50'
                                                    : 'glass-card'
                                            }`}
                                        >
                                            <div>
                                                <div className="text-sm font-semibold text-white">{p.name}</div>
                                                <div className="text-xs text-luna-muted">
                                                    {p.provider} · {p.model} · {p.baseUrl}
                                                </div>
                                            </div>
                                            <div className="flex items-center gap-2">
                                                <button
                                                    onClick={() => setActiveProfileId(p.id)}
                                                    className={`px-3 py-1.5 rounded-xl text-xs ${
                                                        activeProfileId === p.id
                                                            ? 'bg-emerald-500/25 text-emerald-200'
                                                            : 'bg-white/10 text-white hover:bg-white/15'
                                                    }`}
                                                >
                                                    {activeProfileId === p.id ? '当前激活' : '设为激活'}
                                                </button>
                                                <button
                                                    onClick={() => void deleteConnectionProfile(p.id)}
                                                    className="p-2 rounded-xl hover:bg-red-500/20 text-white/50 hover:text-red-300"
                                                >
                                                    <Trash2 className="w-4 h-4" />
                                                </button>
                                            </div>
                                        </div>
                                    ))}
                                </div>
                            </div>
                        )}

                        {/* 3. World Info */}
                        {section === 'worldinfo' && (
                            <div className="space-y-5">
                                <div className="flex flex-wrap items-center gap-2">
                                    <input
                                        value={newBookName}
                                        onChange={(e) => setNewBookName(e.target.value)}
                                        placeholder="新世界书名称..."
                                        className="rounded-xl bg-black/35 border border-white/10 px-3 py-2 text-xs text-white"
                                    />
                                    <button
                                        onClick={async () => {
                                            if (!newBookName.trim()) return;
                                            const b: WorldInfoBook = {
                                                id: generateId(),
                                                name: newBookName.trim(),
                                                entries: [],
                                                createdAt: Date.now(),
                                                updatedAt: Date.now(),
                                            };
                                            await saveWorldBook(b);
                                            setSelectedBookId(b.id);
                                            setNewBookName('');
                                        }}
                                        className="px-3.5 py-2 rounded-xl luna-gradient-btn text-xs text-white flex items-center gap-1"
                                    >
                                        <Plus className="w-3.5 h-3.5" />
                                        新建世界书
                                    </button>
                                    <input
                                        ref={wiFileRef}
                                        type="file"
                                        accept=".json"
                                        className="hidden"
                                        onChange={async (e) => {
                                            const f = e.target.files?.[0];
                                            if (!f) return;
                                            try {
                                                const book = await importWorldInfoFile(f);
                                                setSelectedBookId(book.id);
                                            } catch (err) {
                                                showToast(`导入世界书失败: ${(err as Error).message}`, 'error');
                                            } finally {
                                                e.target.value = '';
                                            }
                                        }}
                                    />
                                    <button
                                        onClick={() => wiFileRef.current?.click()}
                                        className="px-3.5 py-2 rounded-xl bg-white/10 hover:bg-white/15 text-xs text-white flex items-center gap-1"
                                    >
                                        <Upload className="w-3.5 h-3.5" />
                                        导入 ST World Info JSON
                                    </button>
                                </div>

                                <div className="flex flex-wrap gap-2">
                                    {worldBooks.map((b) => (
                                        <button
                                            key={b.id}
                                            onClick={() => setSelectedBookId(b.id)}
                                            className={`px-3 py-1.5 rounded-xl text-xs border transition ${
                                                selectedBook?.id === b.id
                                                    ? 'bg-purple-500/25 border-purple-400/60 text-white'
                                                    : 'bg-white/5 border-white/10 text-luna-muted'
                                            }`}
                                        >
                                            {b.name} ({b.entries.length})
                                        </button>
                                    ))}
                                </div>

                                {selectedBook && (
                                    <div className="glass-card rounded-2xl p-5 space-y-4">
                                        <div className="flex items-center justify-between">
                                            <div>
                                                <div className="text-sm font-bold text-white">{selectedBook.name}</div>
                                                <div className="text-xs text-luna-muted">
                                                    共 {selectedBook.entries.length} 条设定（支持正则键、二级键与递归触发）
                                                </div>
                                            </div>
                                            <div className="flex gap-2">
                                                <button
                                                    onClick={() => handleExportWorldBook(selectedBook)}
                                                    className="px-3 py-1.5 rounded-xl bg-white/10 text-xs text-white flex items-center gap-1"
                                                >
                                                    <Download className="w-3.5 h-3.5" />
                                                    导出 ST JSON
                                                </button>
                                                <button
                                                    onClick={() => void deleteWorldBook(selectedBook.id)}
                                                    className="p-1.5 rounded-xl hover:bg-red-500/20 text-white/50 hover:text-red-300"
                                                >
                                                    <Trash2 className="w-4 h-4" />
                                                </button>
                                            </div>
                                        </div>

                                        <div className="p-3 rounded-xl bg-black/30 border border-white/10 space-y-2">
                                            <input
                                                value={entryKeys}
                                                onChange={(e) => setEntryKeys(e.target.value)}
                                                placeholder="触发关键词（逗号分隔，留空则为常驻 Constant 条目）"
                                                className="w-full rounded-lg bg-black/40 border border-white/10 px-3 py-1.5 text-xs text-white"
                                            />
                                            <textarea
                                                value={entryContent}
                                                onChange={(e) => setEntryContent(e.target.value)}
                                                rows={2}
                                                placeholder="设定内容..."
                                                className="w-full rounded-lg bg-black/40 border border-white/10 p-2.5 text-xs text-white"
                                            />
                                            <button
                                                onClick={() => void handleAddBookEntry()}
                                                className="px-3 py-1.5 rounded-lg bg-purple-500/30 hover:bg-purple-500/45 text-xs text-white"
                                            >
                                                添加条目
                                            </button>
                                        </div>

                                        <div className="space-y-2 max-h-80 overflow-y-auto">
                                            {selectedBook.entries.map((entry) => (
                                                <div
                                                    key={entry.id}
                                                    className="p-3 rounded-xl bg-white/5 border border-white/10 text-xs space-y-1"
                                                >
                                                    <div className="flex items-center justify-between gap-2">
                                                        <span className="font-semibold text-purple-200">
                                                            {entry.constant
                                                                ? '[常驻] '
                                                                : `[${entry.keys.join(', ')}] `}
                                                            {entry.comment}
                                                        </span>
                                                        <span className="text-[10px] text-white/45">
                                                            pos: {entry.position} · order: {entry.order}
                                                        </span>
                                                    </div>
                                                    <p className="text-white/75 line-clamp-2">{entry.content}</p>
                                                </div>
                                            ))}
                                        </div>
                                    </div>
                                )}
                            </div>
                        )}

                        {/* 4. Presets */}
                        {section === 'presets' && activePreset && (
                            <div className="space-y-4">
                                <div className="flex flex-wrap items-center justify-between gap-2">
                                    <div className="flex flex-wrap gap-2">
                                        {presets.map((p) => (
                                            <button
                                                key={p.id}
                                                onClick={() => setActivePresetId(p.id)}
                                                className={`px-3 py-1.5 rounded-xl text-xs border ${
                                                    p.id === activePreset.id
                                                        ? 'bg-purple-500/25 border-purple-400/60 text-white'
                                                        : 'bg-white/5 border-white/10 text-luna-muted'
                                                }`}
                                            >
                                                {p.name}
                                            </button>
                                        ))}
                                    </div>
                                    <input
                                        ref={presetFileRef}
                                        type="file"
                                        accept=".json"
                                        className="hidden"
                                        onChange={async (e) => {
                                            const f = e.target.files?.[0];
                                            if (!f) return;
                                            try {
                                                await importPresetFile(f);
                                            } catch (err) {
                                                showToast(`导入预设失败: ${(err as Error).message}`, 'error');
                                            } finally {
                                                e.target.value = '';
                                            }
                                        }}
                                    />
                                    <button
                                        onClick={() => presetFileRef.current?.click()}
                                        className="px-3.5 py-2 rounded-xl luna-gradient-btn text-xs text-white flex items-center gap-1.5"
                                    >
                                        <Upload className="w-3.5 h-3.5" />
                                        导入 ST Preset JSON
                                    </button>
                                </div>

                                <div className="glass-card rounded-2xl p-5 space-y-4">
                                    <div className="flex items-center justify-between">
                                        <div className="text-sm font-bold text-white">{activePreset.name}</div>
                                        {presets.length > 1 && (
                                            <button
                                                onClick={() => void deletePreset(activePreset.id)}
                                                className="text-xs text-red-300 hover:underline"
                                            >
                                                删除预设
                                            </button>
                                        )}
                                    </div>

                                    <div className="grid grid-cols-2 md:grid-cols-4 gap-4 text-xs">
                                        {(
                                            [
                                                ['temperature', 'Temperature', 0, 2, 0.05],
                                                ['top_p', 'Top P', 0, 1, 0.02],
                                                ['max_tokens', 'Max Tokens', 128, 8192, 64],
                                                ['max_context', 'Max Context', 2048, 128000, 1024],
                                            ] as const
                                        ).map(([key, label, min, max, step]) => (
                                            <div key={key}>
                                                <label className="block text-luna-muted mb-1">
                                                    {label}: <strong className="text-white">{activePreset[key]}</strong>
                                                </label>
                                                <input
                                                    type="range"
                                                    min={min}
                                                    max={max}
                                                    step={step}
                                                    value={activePreset[key]}
                                                    onChange={(e) =>
                                                        void savePreset({
                                                            ...activePreset,
                                                            [key]: Number(e.target.value),
                                                        })
                                                    }
                                                    className="w-full accent-purple-500"
                                                />
                                            </div>
                                        ))}
                                    </div>

                                    <div className="space-y-1.5">
                                        <div className="text-xs font-semibold text-white/70">
                                            Prompt Order 编排 ({activePreset.prompt_order.length} 项)
                                        </div>
                                        <div className="grid grid-cols-1 md:grid-cols-2 gap-2">
                                            {activePreset.prompt_order.map((item, idx) => (
                                                <label
                                                    key={item.identifier}
                                                    className="flex items-center justify-between px-3 py-2 rounded-xl bg-white/5 border border-white/10 text-xs cursor-pointer"
                                                >
                                                    <span className="text-white/85">
                                                        {idx + 1}. {item.identifier}
                                                    </span>
                                                    <input
                                                        type="checkbox"
                                                        checked={item.enabled}
                                                        onChange={() => {
                                                            const nextOrder = activePreset.prompt_order.map((o) =>
                                                                o.identifier === item.identifier
                                                                    ? { ...o, enabled: !o.enabled }
                                                                    : o,
                                                            );
                                                            void savePreset({
                                                                ...activePreset,
                                                                prompt_order: nextOrder,
                                                            });
                                                        }}
                                                        className="accent-purple-500"
                                                    />
                                                </label>
                                            ))}
                                        </div>
                                    </div>
                                </div>
                            </div>
                        )}

                        {/* 5. Personas */}
                        {section === 'personas' && (
                            <div className="space-y-4">
                                <div className="glass-card rounded-2xl p-5 space-y-3">
                                    <div className="text-sm font-semibold text-white">新建用户人设 (Persona)</div>
                                    <input
                                        value={personaName}
                                        onChange={(e) => setPersonaName(e.target.value)}
                                        placeholder="称呼 ({{user}})"
                                        className="w-full rounded-xl bg-black/35 border border-white/10 px-3 py-2 text-xs text-white"
                                    />
                                    <textarea
                                        value={personaDesc}
                                        onChange={(e) => setPersonaDesc(e.target.value)}
                                        rows={3}
                                        placeholder="你的外貌、身份、性格背景设定..."
                                        className="w-full rounded-xl bg-black/35 border border-white/10 p-3 text-xs text-white"
                                    />
                                    <button
                                        onClick={async () => {
                                            if (!personaName.trim()) return;
                                            const p: Persona = {
                                                id: generateId(),
                                                name: personaName.trim(),
                                                description: personaDesc.trim(),
                                                createdAt: Date.now(),
                                                updatedAt: Date.now(),
                                            };
                                            await savePersona(p);
                                            setActivePersonaId(p.id);
                                            setPersonaName('');
                                            setPersonaDesc('');
                                        }}
                                        className="px-4 py-2 rounded-xl luna-gradient-btn text-xs font-semibold text-white"
                                    >
                                        保存并启用人设
                                    </button>
                                </div>

                                <div className="space-y-2">
                                    {personas.map((p) => (
                                        <div
                                            key={p.id}
                                            className={`p-4 rounded-2xl border flex items-center justify-between gap-3 ${
                                                p.id === activePersonaId
                                                    ? 'bg-purple-500/15 border-purple-400/50'
                                                    : 'glass-card'
                                            }`}
                                        >
                                            <div>
                                                <div className="text-sm font-semibold text-white">{p.name}</div>
                                                <p className="text-xs text-luna-muted mt-0.5">{p.description}</p>
                                            </div>
                                            <div className="flex gap-2">
                                                <button
                                                    onClick={() => setActivePersonaId(p.id)}
                                                    className="px-3 py-1.5 rounded-xl bg-white/10 text-xs text-white"
                                                >
                                                    {p.id === activePersonaId ? '使用中' : '切换'}
                                                </button>
                                                {personas.length > 1 && (
                                                    <button
                                                        onClick={() => void deletePersona(p.id)}
                                                        className="p-2 rounded-xl hover:bg-red-500/20 text-white/50 hover:text-red-300"
                                                    >
                                                        <Trash2 className="w-4 h-4" />
                                                    </button>
                                                )}
                                            </div>
                                        </div>
                                    ))}
                                </div>
                            </div>
                        )}

                        {/* 6. Regex Scripts */}
                        {section === 'regex' && (
                            <div className="space-y-4">
                                <div className="glass-card rounded-2xl p-5 space-y-3">
                                    <div className="flex items-center justify-between">
                                        <div className="text-sm font-semibold text-white">
                                            SillyTavern 正则脚本 (Regex Scripts)
                                        </div>
                                        <input
                                            ref={regexFileRef}
                                            type="file"
                                            accept=".json"
                                            className="hidden"
                                            onChange={async (e) => {
                                                const f = e.target.files?.[0];
                                                if (!f) return;
                                                try {
                                                    await importRegexFile(f);
                                                } catch (err) {
                                                    showToast(`导入正则失败: ${(err as Error).message}`, 'error');
                                                } finally {
                                                    e.target.value = '';
                                                }
                                            }}
                                        />
                                        <button
                                            onClick={() => regexFileRef.current?.click()}
                                            className="px-3 py-1.5 rounded-xl bg-white/10 hover:bg-white/15 text-xs text-white flex items-center gap-1"
                                        >
                                            <Upload className="w-3.5 h-3.5" />
                                            导入 ST Regex JSON
                                        </button>
                                    </div>
                                    <div className="grid grid-cols-1 md:grid-cols-3 gap-2">
                                        <input
                                            value={regexName}
                                            onChange={(e) => setRegexName(e.target.value)}
                                            placeholder="脚本名称"
                                            className="rounded-xl bg-black/35 border border-white/10 px-3 py-2 text-xs text-white"
                                        />
                                        <input
                                            value={regexFind}
                                            onChange={(e) => setRegexFind(e.target.value)}
                                            placeholder="查找正则 (如 /\\[OOC:.*?\\]/gi)"
                                            className="rounded-xl bg-black/35 border border-white/10 px-3 py-2 text-xs text-white"
                                        />
                                        <input
                                            value={regexReplace}
                                            onChange={(e) => setRegexReplace(e.target.value)}
                                            placeholder="替换为 (支持 {{match}} / $1)"
                                            className="rounded-xl bg-black/35 border border-white/10 px-3 py-2 text-xs text-white"
                                        />
                                    </div>
                                    <button
                                        onClick={async () => {
                                            if (!regexName.trim() || !regexFind.trim()) return;
                                            const script: RegexScript = {
                                                id: generateId(),
                                                scriptName: regexName.trim(),
                                                findRegex: regexFind.trim(),
                                                replaceString: regexReplace,
                                                trimStrings: [],
                                                placement: [2],
                                                disabled: false,
                                                markdownOnly: true,
                                                promptOnly: false,
                                                runOnEdit: false,
                                                substituteRegex: 0,
                                            };
                                            await saveRegexScript(script);
                                            setRegexName('');
                                            setRegexFind('');
                                            setRegexReplace('');
                                        }}
                                        className="px-4 py-2 rounded-xl luna-gradient-btn text-xs font-semibold text-white"
                                    >
                                        添加正则脚本
                                    </button>
                                </div>

                                <div className="space-y-2">
                                    {regexScripts.map((r) => (
                                        <div
                                            key={r.id}
                                            className="p-3.5 rounded-2xl glass-card flex items-center justify-between gap-3 text-xs"
                                        >
                                            <div className="min-w-0">
                                                <div className="font-semibold text-white">{r.scriptName}</div>
                                                <div className="text-luna-muted font-mono truncate">
                                                    {r.findRegex} → {r.replaceString || '(移除)'}
                                                </div>
                                            </div>
                                            <div className="flex items-center gap-2 shrink-0">
                                                <input
                                                    type="checkbox"
                                                    checked={!r.disabled}
                                                    onChange={() =>
                                                        void saveRegexScript({ ...r, disabled: !r.disabled })
                                                    }
                                                    className="accent-purple-500"
                                                />
                                                <button
                                                    onClick={() => void deleteRegexScript(r.id)}
                                                    className="text-white/45 hover:text-red-300"
                                                >
                                                    <Trash2 className="w-4 h-4" />
                                                </button>
                                            </div>
                                        </div>
                                    ))}
                                </div>
                            </div>
                        )}

                        {/* 7. Plugin Center & Theme Packs */}
                        {section === 'plugins' && (
                            <div className="space-y-6">
                                {/* Built-in & Custom Plugins */}
                                <section className="space-y-3">
                                    <div className="text-sm font-bold text-white flex items-center gap-2">
                                        <Puzzle className="w-4 h-4 text-purple-300" />
                                        已安装插件 ({pluginSnapshots.length})
                                    </div>
                                    <div className="grid grid-cols-1 md:grid-cols-2 gap-3">
                                        {pluginSnapshots.map((p) => (
                                            <div
                                                key={p.id}
                                                className="p-4 rounded-2xl glass-card flex flex-col justify-between gap-3"
                                            >
                                                <div>
                                                    <div className="flex items-center justify-between gap-2">
                                                        <span className="text-sm font-semibold text-white">
                                                            {p.name}
                                                        </span>
                                                        <span className="text-[10px] px-2 py-0.5 rounded-full bg-white/8 text-purple-200">
                                                            {p.isBuiltin ? '官方内置' : '自定义扩展'}
                                                        </span>
                                                    </div>
                                                    <p className="text-xs text-luna-muted mt-1 leading-relaxed">
                                                        {p.description}
                                                    </p>
                                                    {p.id === 'luna.html-status-bar' && p.enabled && (
                                                        <HtmlSandboxFrame block={{ id: 'sample', kind: 'status_div', placeholder: '',
                                                            html: '<div class="status-card"><strong>月光小站</strong><p>候车室 · 雨夜</p></div>' }} />
                                                    )}
                                                    {p.lastError && (
                                                        <p className="text-[11px] text-red-300 mt-1">{p.lastError}</p>
                                                    )}
                                                </div>
                                                <div className="flex items-center justify-between pt-2 border-t border-white/10">
                                                    <span className="text-[10px] font-mono text-white/40">{p.id}</span>
                                                    <div className="flex items-center gap-2">
                                                        {!p.isBuiltin && (
                                                            <button
                                                                onClick={() => void deleteCustomPlugin(p.id)}
                                                                className="text-white/45 hover:text-red-300"
                                                            >
                                                                <Trash2 className="w-3.5 h-3.5" />
                                                            </button>
                                                        )}
                                                        <button
                                                            onClick={() => void togglePlugin(p.id, !p.enabled)}
                                                            className={`px-3 py-1 rounded-lg text-xs font-medium transition ${
                                                                p.enabled
                                                                    ? 'bg-emerald-500/25 text-emerald-200'
                                                                    : 'bg-white/10 text-white/60'
                                                            }`}
                                                        >
                                                            {p.enabled ? '已启用' : '已停用'}
                                                        </button>
                                                    </div>
                                                </div>
                                            </div>
                                        ))}
                                    </div>
                                </section>

                                {/* Import Custom JSON/JS Plugin */}
                                <section className="glass-card rounded-2xl p-5 space-y-3">
                                    <div className="text-sm font-semibold text-white">
                                        导入自定义插件包 (Declarative JSON / Sandboxed JS)
                                    </div>
                                    <textarea
                                        value={pluginJsonDraft}
                                        onChange={(e) => setPluginJsonDraft(e.target.value)}
                                        rows={7}
                                        className="w-full rounded-xl bg-black/40 border border-white/10 p-3 font-mono text-xs text-purple-100"
                                    />
                                    <button
                                        onClick={async () => {
                                            try {
                                                await importCustomPlugin(pluginJsonDraft);
                                            } catch (err) {
                                                showToast(`插件导入失败: ${(err as Error).message}`, 'error');
                                            }
                                        }}
                                        className="px-4 py-2 rounded-xl luna-gradient-btn text-xs font-semibold text-white"
                                    >
                                        安装并激活自定义插件
                                    </button>
                                </section>

                                {/* Theme Packs */}
                                <section className="glass-card rounded-2xl p-5 space-y-4">
                                    <div className="text-sm font-semibold text-white flex items-center gap-2">
                                        <Palette className="w-4 h-4 text-pink-300" />
                                        动态主题包 (ThemePack · CSS Variables + Custom CSS)
                                    </div>
                                    <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
                                        {themePacks.map((t) => (
                                            <div
                                                key={t.id}
                                                onClick={() => setActiveThemeId(t.id)}
                                                className={`p-3.5 rounded-xl border cursor-pointer transition flex items-center justify-between ${
                                                    activeThemeId === t.id
                                                        ? 'border-purple-400 bg-purple-500/15'
                                                        : 'border-white/10 bg-white/5 hover:border-white/25'
                                                }`}
                                            >
                                                <div className="flex items-center gap-3">
                                                    <div
                                                        className="w-8 h-8 rounded-lg ring-1 ring-white/20 shrink-0"
                                                        style={{
                                                            background: `linear-gradient(135deg, ${t.cssVariables['--luna-accent'] || '#a855f7'}, ${t.cssVariables['--luna-accent-2'] || '#ec4899'})`,
                                                        }}
                                                    />
                                                    <div>
                                                        <div className="text-xs font-semibold text-white">{t.name}</div>
                                                        <div className="text-[11px] text-luna-muted">
                                                            {t.description || t.id}
                                                        </div>
                                                    </div>
                                                </div>
                                                {!t.isBuiltin && (
                                                    <button
                                                        onClick={(e) => {
                                                            e.stopPropagation();
                                                            void deleteThemePack(t.id);
                                                        }}
                                                        className="text-white/40 hover:text-red-300"
                                                    >
                                                        <Trash2 className="w-3.5 h-3.5" />
                                                    </button>
                                                )}
                                            </div>
                                        ))}
                                    </div>

                                    <div className="space-y-2 pt-2 border-t border-white/10">
                                        <div className="text-xs text-luna-muted">导入自定义 ThemePack JSON：</div>
                                        <textarea
                                            value={themeJsonDraft}
                                            onChange={(e) => setThemeJsonDraft(e.target.value)}
                                            rows={6}
                                            className="w-full rounded-xl bg-black/40 border border-white/10 p-3 font-mono text-xs text-pink-100"
                                        />
                                        <button
                                            onClick={async () => {
                                                try {
                                                    await importThemePack(themeJsonDraft);
                                                } catch (err) {
                                                    showToast(`主题导入失败: ${(err as Error).message}`, 'error');
                                                }
                                            }}
                                            className="px-4 py-2 rounded-xl bg-white/12 hover:bg-white/20 text-xs font-semibold text-white"
                                        >
                                            导入并立即应用主题
                                        </button>
                                    </div>
                                </section>
                            </div>
                        )}
                    </div>
                </div>
            </div>
        </div>
    );
};
