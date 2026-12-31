import { retired } from '../data/catalog';
import React, { useMemo, useRef, useState } from 'react';
import {
    Search,
    LayoutGrid,
    Sparkles,
    Pin,
    BookOpen,
    MessageSquarePlus,
    Upload,
    ChevronLeft,
    ChevronRight,
    Play,
    Film,
} from 'lucide-react';
import { useLunaStore } from '../store/useLunaStore';
import { SEED_CATEGORIES } from '../data/seedCharacters';

export const DiscoverView: React.FC = () => {
    const characters = useLunaStore((s) => s.characters);
    const discoverMode = useLunaStore((s) => s.discoverMode);
    const setDiscoverMode = useLunaStore((s) => s.setDiscoverMode);
    const openCharacterChat = useLunaStore((s) => s.openCharacterChat);
    const togglePinCharacter = useLunaStore((s) => s.togglePinCharacter);
    const importCharacterFile = useLunaStore((s) => s.importCharacterFile);
    const showToast = useLunaStore((s) => s.showToast);

    const [selectedCategory, setSelectedCategory] = useState<string>('全部');
    const [search, setSearch] = useState('');
    const [maoboxIdx, setMaoboxIdx] = useState(0);
    const fileInputRef = useRef<HTMLInputElement>(null);

    const filtered = useMemo(() => {
        const q = search.trim().toLowerCase();
        return characters.filter((c) => {
            if (retired(c)) return false;
            if (selectedCategory !== '全部' && c.category !== selectedCategory) return false;
            if (!q) return true;
            return (
                c.name.toLowerCase().includes(q) ||
                (c.tagline ?? '').toLowerCase().includes(q) ||
                (c.tags ?? []).some((t) => t.toLowerCase().includes(q)) ||
                c.description.toLowerCase().includes(q)
            );
        });
    }, [characters, selectedCategory, search]);

    const safeIdx = filtered.length > 0 ? ((maoboxIdx % filtered.length) + filtered.length) % filtered.length : 0;
    const spotlight = filtered[safeIdx] ?? null;

    const handleImport = async (e: React.ChangeEvent<HTMLInputElement>) => {
        const file = e.target.files?.[0];
        if (!file) return;
        try {
            await importCharacterFile(file);
        } catch (err) {
            showToast(`导入角色卡失败: ${(err as Error).message}`, 'error');
        } finally {
            e.target.value = '';
        }
    };

    return (
        <div className="h-full flex flex-col overflow-hidden relative">
            {/* Top Bar */}
            <header className="shrink-0 px-6 py-4 border-b border-white/10 glass-panel flex flex-wrap items-center justify-between gap-4 z-10">
                <div className="flex items-center gap-3">
                    <div>
                        <h1 className="text-lg font-bold text-white flex items-center gap-2">
                            <Sparkles className="w-5 h-5 text-purple-400" />
                            探索剧场
                        </h1>
                        <p className="text-xs text-luna-muted">
                            星野画廊与猫箱全屏剧场 · 完整兼容 SillyTavern V2 角色卡与世界书
                        </p>
                    </div>
                </div>

                <div className="flex items-center gap-2.5 flex-wrap">
                    {/* Search */}
                    <div className="relative">
                        <Search className="w-4 h-4 text-white/40 absolute left-3 top-1/2 -translate-y-1/2" />
                        <input
                            value={search}
                            onChange={(e) => setSearch(e.target.value)}
                            placeholder="搜索角色、标签或剧情..."
                            className="pl-9 pr-3 py-1.5 w-56 rounded-xl bg-white/5 border border-white/10 text-sm text-white placeholder:text-white/35 focus:outline-none focus:border-purple-400/60"
                        />
                    </div>

                    {/* View Toggle: Xingye Grid vs MaoBox Full-Screen */}
                    <div className="flex items-center p-1 rounded-xl bg-white/5 border border-white/10">
                        <button
                            onClick={() => setDiscoverMode('grid')}
                            className={`px-3 py-1 rounded-lg text-xs font-medium flex items-center gap-1.5 transition ${
                                discoverMode === 'grid'
                                    ? 'luna-gradient-btn text-white'
                                    : 'text-luna-muted hover:text-white'
                            }`}
                        >
                            <LayoutGrid className="w-3.5 h-3.5" />
                            星野画廊
                        </button>
                        <button
                            onClick={() => setDiscoverMode('maobox')}
                            className={`px-3 py-1 rounded-lg text-xs font-medium flex items-center gap-1.5 transition ${
                                discoverMode === 'maobox'
                                    ? 'luna-gradient-btn text-white'
                                    : 'text-luna-muted hover:text-white'
                            }`}
                        >
                            <Film className="w-3.5 h-3.5" />
                            猫箱全屏
                        </button>
                    </div>

                    {/* Quick V2 Import */}
                    <input
                        ref={fileInputRef}
                        type="file"
                        accept=".png,.json"
                        onChange={handleImport}
                        className="hidden"
                    />
                    <button
                        onClick={() => fileInputRef.current?.click()}
                        className="px-3 py-1.5 rounded-xl bg-white/8 hover:bg-white/15 border border-white/10 text-xs font-medium text-white flex items-center gap-1.5 transition"
                    >
                        <Upload className="w-3.5 h-3.5 text-purple-300" />
                        导入 V2 PNG/JSON
                    </button>
                </div>
            </header>

            {/* Category Pills */}
            <div className="shrink-0 px-6 py-2.5 flex items-center gap-2 overflow-x-auto border-b border-white/5 bg-black/20 z-10">
                {['全部', ...SEED_CATEGORIES].map((cat) => (
                    <button
                        key={cat}
                        onClick={() => {
                            setSelectedCategory(cat);
                            setMaoboxIdx(0);
                        }}
                        className={`px-3.5 py-1 rounded-full text-xs font-medium whitespace-nowrap transition ${
                            selectedCategory === cat
                                ? 'bg-purple-500/25 text-purple-200 border border-purple-400/50'
                                : 'bg-white/5 text-luna-muted border border-transparent hover:bg-white/10 hover:text-white'
                        }`}
                    >
                        {cat}
                    </button>
                ))}
            </div>

            {/* Content Area */}
            {filtered.length === 0 ? (
                <div className="flex-1 flex items-center justify-center text-luna-muted text-sm">
                    暂无匹配角色，尝试切换分类或导入 SillyTavern V2 角色卡
                </div>
            ) : discoverMode === 'grid' ? (
                /* Xingye Portrait Grid */
                <div className="flex-1 overflow-y-auto p-6">
                    <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4 gap-5">
                        {filtered.map((char) => (
                            <article
                                key={char.id}
                                onClick={() => void openCharacterChat(char.id)}
                                className="group relative rounded-2xl overflow-hidden cursor-pointer border border-white/10 hover:border-purple-400/50 transition-all duration-300 hover:-translate-y-1 shadow-glass aspect-[3/4] bg-luna-surface"
                            >
                                <img
                                    src={char.cover || char.avatar}
                                    alt={char.name}
                                    className="w-full h-full object-cover transition-transform duration-500 group-hover:scale-105"
                                />
                                <div className="absolute inset-0 bg-gradient-to-t from-[#09090e] via-[#09090e]/45 to-transparent" />

                                {/* Top Badges */}
                                <div className="absolute top-3 left-3 right-3 flex items-center justify-between">
                                    <span className="px-2.5 py-0.5 rounded-full text-[11px] font-medium bg-black/55 backdrop-blur-md text-purple-200 border border-white/15">
                                        {char.category || '角色'}
                                    </span>
                                    <button
                                        title={char.pinned ? '取消置顶' : '置顶角色'}
                                        onClick={(e) => {
                                            e.stopPropagation();
                                            void togglePinCharacter(char.id);
                                        }}
                                        className={`p-1.5 rounded-full backdrop-blur-md border transition ${
                                            char.pinned
                                                ? 'bg-purple-500/40 border-purple-300/60 text-white'
                                                : 'bg-black/45 border-white/15 text-white/60 hover:text-white'
                                        }`}
                                    >
                                        <Pin className="w-3.5 h-3.5" />
                                    </button>
                                </div>

                                {/* Bottom Info */}
                                <div className="absolute bottom-0 inset-x-0 p-4 space-y-2">
                                    <div className="flex items-end justify-between gap-2">
                                        <h2 className="text-lg font-bold text-white drop-shadow">{char.name}</h2>
                                        {(char.worldBookIds?.length > 0 || char.character_book) && (
                                            <span className="text-[10px] px-2 py-0.5 rounded-full bg-purple-500/25 border border-purple-300/30 text-purple-200 flex items-center gap-1 shrink-0">
                                                <BookOpen className="w-2.5 h-2.5" />
                                                世界书
                                            </span>
                                        )}
                                    </div>
                                    <p className="text-xs text-white/75 line-clamp-2 leading-relaxed">
                                        {char.tagline || char.scenario || char.description}
                                    </p>
                                    <div className="flex flex-wrap gap-1 pt-0.5">
                                        {(char.tags ?? []).slice(0, 3).map((tag) => (
                                            <span
                                                key={tag}
                                                className="text-[10px] px-2 py-0.5 rounded-md bg-white/10 text-white/80"
                                            >
                                                #{tag}
                                            </span>
                                        ))}
                                    </div>
                                    <div className="pt-1 flex items-center gap-2 opacity-90 group-hover:opacity-100">
                                        <button
                                            onClick={(e) => {
                                                e.stopPropagation();
                                                void openCharacterChat(char.id);
                                            }}
                                            className="flex-1 py-2 rounded-xl luna-gradient-btn text-white text-xs font-semibold flex items-center justify-center gap-1.5 shadow-glow"
                                        >
                                            <Play className="w-3.5 h-3.5 fill-current" />
                                            开始演绎
                                        </button>
                                        <button
                                            title="新建平行会话"
                                            onClick={(e) => {
                                                e.stopPropagation();
                                                void openCharacterChat(char.id, true);
                                            }}
                                            className="p-2 rounded-xl bg-white/10 hover:bg-white/20 text-white border border-white/15"
                                        >
                                            <MessageSquarePlus className="w-3.5 h-3.5" />
                                        </button>
                                    </div>
                                </div>
                            </article>
                        ))}
                    </div>
                </div>
            ) : (
                /* MaoBox Full-Screen Immersive Showcase Mode */
                spotlight && (
                    <div className="flex-1 relative overflow-hidden flex items-center justify-center">
                        {/* Ambient Blurred Background */}
                        <img
                            src={spotlight.cover || spotlight.avatar}
                            alt=""
                            className="absolute inset-0 w-full h-full object-cover scale-110 blur-2xl opacity-45 transition-all duration-700"
                        />
                        <div className="absolute inset-0 bg-gradient-to-r from-[#09090e]/90 via-[#09090e]/55 to-[#09090e]/90" />

                        {/* Navigation Arrows */}
                        <button
                            onClick={() => setMaoboxIdx((i) => i - 1)}
                            className="absolute left-6 z-20 p-3 rounded-full glass-card hover:bg-white/15 text-white transition"
                            title="上一位角色"
                        >
                            <ChevronLeft className="w-6 h-6" />
                        </button>
                        <button
                            onClick={() => setMaoboxIdx((i) => i + 1)}
                            className="absolute right-6 z-20 p-3 rounded-full glass-card hover:bg-white/15 text-white transition"
                            title="下一位角色"
                        >
                            <ChevronRight className="w-6 h-6" />
                        </button>

                        {/* Center Cinematic Stage */}
                        <div className="relative z-10 max-w-5xl w-full mx-16 grid grid-cols-12 gap-8 items-center">
                            <div className="col-span-5">
                                <div className="rounded-3xl overflow-hidden shadow-glass border border-white/15 aspect-[3/4] relative">
                                    <img
                                        src={spotlight.cover || spotlight.avatar}
                                        alt={spotlight.name}
                                        className="w-full h-full object-cover"
                                    />
                                    <div className="absolute bottom-3 left-3 right-3 flex justify-between items-center text-xs">
                                        <span className="px-3 py-1 rounded-full bg-black/60 backdrop-blur-md text-purple-200 border border-white/15">
                                            {safeIdx + 1} / {filtered.length}
                                        </span>
                                        <span className="px-3 py-1 rounded-full bg-black/60 backdrop-blur-md text-white/90 border border-white/15">
                                            {spotlight.category || '剧场'}
                                        </span>
                                    </div>
                                </div>
                            </div>

                            <div className="col-span-7 glass-panel rounded-3xl p-7 space-y-5 shadow-glass">
                                <div>
                                    <div className="flex items-center gap-2 mb-2">
                                        {(spotlight.tags ?? []).slice(0, 5).map((tag) => (
                                            <span
                                                key={tag}
                                                className="text-xs px-2.5 py-0.5 rounded-full bg-purple-500/20 text-purple-200 border border-purple-400/30"
                                            >
                                                #{tag}
                                            </span>
                                        ))}
                                    </div>
                                    <h2 className="text-3xl font-bold text-white">{spotlight.name}</h2>
                                    <p className="text-sm text-purple-200/90 mt-1">{spotlight.tagline}</p>
                                </div>

                                <div className="space-y-2 text-sm text-white/80 leading-relaxed max-h-40 overflow-y-auto pr-1">
                                    <div className="text-xs uppercase tracking-wider text-white/45 font-semibold">
                                        开场剧幕预览
                                    </div>
                                    <p className="whitespace-pre-line">{spotlight.first_mes.slice(0, 320)}...</p>
                                </div>

                                <div className="flex items-center gap-3 pt-2">
                                    <button
                                        onClick={() => void openCharacterChat(spotlight.id)}
                                        className="px-6 py-3 rounded-2xl luna-gradient-btn text-white font-semibold text-sm flex items-center gap-2 shadow-glow hover:opacity-95 transition"
                                    >
                                        <Play className="w-4 h-4 fill-current" />
                                        进入沉浸对话
                                    </button>
                                    <button
                                        onClick={() => void openCharacterChat(spotlight.id, true)}
                                        className="px-5 py-3 rounded-2xl bg-white/8 hover:bg-white/15 border border-white/15 text-white text-sm font-medium flex items-center gap-2 transition"
                                    >
                                        <MessageSquarePlus className="w-4 h-4" />
                                        全新开局
                                    </button>
                                </div>
                            </div>
                        </div>
                    </div>
                )
            )}
        </div>
    );
};
