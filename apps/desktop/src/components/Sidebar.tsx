import React from 'react';
import {
    Compass,
    MessageCircleHeart,
    Sparkles,
    SlidersHorizontal,
    Cpu,
    Globe,
    Server,
    HardDrive,
    Trash2,
} from 'lucide-react';
import { useLunaStore, type DesktopTab } from '../store/useLunaStore';
import { BRAND_NAME } from '../brand';

const NAV_ITEMS: Array<{ id: DesktopTab; label: string; sub: string; icon: React.ComponentType<{ className?: string }> }> = [
    { id: 'discover', label: '发现', sub: 'Discover', icon: Compass },
    { id: 'chat', label: '剧场', sub: 'Chat', icon: MessageCircleHeart },
    { id: 'create', label: '创作', sub: 'Studio', icon: Sparkles },
    { id: 'settings', label: '控制中心', sub: 'Power', icon: SlidersHorizontal },
];

export const Sidebar: React.FC = () => {
    const activeTab = useLunaStore((s) => s.activeTab);
    const setActiveTab = useLunaStore((s) => s.setActiveTab);
    const runtimeInfo = useLunaStore((s) => s.runtimeInfo);
    const appMode = useLunaStore((s) => s.appMode);
    const chats = useLunaStore((s) => s.chats);
    const characters = useLunaStore((s) => s.characters);
    const activeChatId = useLunaStore((s) => s.activeChatId);
    const selectChat = useLunaStore((s) => s.selectChat);
    const deleteChat = useLunaStore((s) => s.deleteChat);
    const activeProfileId = useLunaStore((s) => s.activeProfileId);
    const connectionProfiles = useLunaStore((s) => s.connectionProfiles);

    const activeProfile = connectionProfiles.find((p) => p.id === activeProfileId);

    const modeMeta =
        appMode === 'local'
            ? { label: 'Mode 1 · 本地直连', icon: HardDrive, color: 'text-emerald-300' }
            : appMode === 'self-hosted'
              ? { label: 'Mode 2 · 自托管', icon: Server, color: 'text-sky-300' }
              : { label: 'Mode 3 · 云端社区', icon: Globe, color: 'text-fuchsia-300' };

    const ModeIcon = modeMeta.icon;

    return (
        <aside className="w-64 shrink-0 h-full glass-panel border-r border-white/10 flex flex-col select-none z-20">
            {/* Brand Header */}
            <div className="p-4 flex items-center gap-3 border-b border-white/10">
                <div className="w-10 h-10 rounded-xl overflow-hidden shadow-glow ring-1 ring-white/20 shrink-0">
                    <img src="/icon.png" alt={BRAND_NAME} className="w-full h-full object-cover" />
                </div>
                <div className="min-w-0">
                    <div className="font-bold tracking-wide text-base luna-gradient-text truncate">
                        {BRAND_NAME}
                    </div>
                    <div className="text-[11px] text-luna-muted flex items-center gap-1 truncate">
                        <Cpu className="w-3 h-3 text-purple-400 shrink-0" />
                        <span className="truncate">{runtimeInfo.isTauri ? 'Tauri v2 · Rust' : 'Desktop Web'}</span>
                    </div>
                </div>
            </div>

            {/* Main Nav */}
            <nav className="p-3 space-y-1">
                {NAV_ITEMS.map((item) => {
                    const Icon = item.icon;
                    const active = activeTab === item.id;
                    return (
                        <button
                            key={item.id}
                            onClick={() => setActiveTab(item.id)}
                            className={`w-full flex items-center gap-3 px-3 py-2.5 rounded-xl text-left transition-all ${
                                active
                                    ? 'luna-gradient-btn text-white shadow-glow'
                                    : 'text-luna-muted hover:text-white hover:bg-white/5'
                            }`}
                        >
                            <Icon className="w-4 h-4 shrink-0" />
                            <div className="flex items-baseline gap-2 min-w-0">
                                <span className="font-medium text-sm">{item.label}</span>
                                <span className={`text-[10px] ${active ? 'text-white/80' : 'text-white/35'}`}>
                                    {item.sub}
                                </span>
                            </div>
                        </button>
                    );
                })}
            </nav>

            {/* Recent Conversations */}
            <div className="px-3 pt-2 pb-1 text-[11px] font-semibold uppercase tracking-wider text-white/40 flex items-center justify-between">
                <span>近期剧目 ({chats.length})</span>
            </div>
            <div className="flex-1 overflow-y-auto px-2 pb-2 space-y-1">
                {chats.length === 0 ? (
                    <div className="px-3 py-6 text-center text-xs text-white/35">
                        点击任意角色开始沉浸式演绎
                    </div>
                ) : (
                    chats.slice(0, 18).map((chat) => {
                        const char = characters.find((c) => c.id === chat.characterId);
                        const isSelected = activeTab === 'chat' && activeChatId === chat.id;
                        return (
                            <div
                                key={chat.id}
                                onClick={() => selectChat(chat.id)}
                                className={`group flex items-center gap-2.5 px-2.5 py-2 rounded-xl cursor-pointer transition-all ${
                                    isSelected
                                        ? 'bg-white/12 ring-1 ring-purple-400/40 text-white'
                                        : 'hover:bg-white/5 text-luna-muted'
                                }`}
                            >
                                <img
                                    src={char?.avatar || '/icon.png'}
                                    alt={char?.name || 'Character'}
                                    className="w-8 h-8 rounded-lg object-cover shrink-0 ring-1 ring-white/15"
                                />
                                <div className="min-w-0 flex-1">
                                    <div className="text-xs font-medium text-white truncate">
                                        {char?.name || chat.title}
                                    </div>
                                    <div className="text-[11px] text-white/45 truncate">
                                        {chat.lastMessagePreview || '点击继续对话'}
                                    </div>
                                </div>
                                <button
                                    title="删除会话"
                                    onClick={(e) => {
                                        e.stopPropagation();
                                        void deleteChat(chat.id);
                                    }}
                                    className="opacity-0 group-hover:opacity-100 p-1 rounded-md hover:bg-red-500/20 text-white/40 hover:text-red-300 transition"
                                >
                                    <Trash2 className="w-3.5 h-3.5" />
                                </button>
                            </div>
                        );
                    })
                )}
            </div>

            {/* Footer Engine & Mode Status */}
            <div className="p-3 border-t border-white/10 space-y-2 text-xs">
                <button
                    onClick={() => setActiveTab('settings')}
                    className="w-full px-3 py-2 rounded-xl bg-white/5 hover:bg-white/10 transition text-left"
                >
                    <div className={`flex items-center gap-1.5 font-medium ${modeMeta.color}`}>
                        <ModeIcon className="w-3.5 h-3.5" />
                        <span>{modeMeta.label}</span>
                    </div>
                    <div className="text-[11px] text-white/45 truncate mt-0.5">
                        {activeProfile
                            ? `模型: ${activeProfile.model}`
                            : '未配置 API Key · 点击设置'}
                    </div>
                </button>
                <div className="text-[10px] text-white/35 px-1 truncate" title={runtimeInfo.engineLabel}>
                    {runtimeInfo.engineLabel}
                </div>
            </div>
        </aside>
    );
};
