import React, { useRef, useState } from 'react';
import {
    Sparkles,
    Upload,
    Image as ImageIcon,
    Save,
    Download,
    Wand2,
    BookOpen,
} from 'lucide-react';
import { generateId, type LunaCharacter } from '@lunatavern/core';
import { useLunaStore } from '../store/useLunaStore';
import { BRAND_OWNER } from '../brand';
import { SEED_CATEGORIES } from '../data/seedCharacters';

export const CreateStudioView: React.FC = () => {
    const worldBooks = useLunaStore((s) => s.worldBooks);
    const saveCharacter = useLunaStore((s) => s.saveCharacter);
    const importCharacterFile = useLunaStore((s) => s.importCharacterFile);
    const exportCharacterPngFile = useLunaStore((s) => s.exportCharacterPngFile);
    const generateCharacterByWizard = useLunaStore((s) => s.generateCharacterByWizard);
    const generateByokImage = useLunaStore((s) => s.generateByokImage);
    const openCharacterChat = useLunaStore((s) => s.openCharacterChat);
    const showToast = useLunaStore((s) => s.showToast);

    const fileInputRef = useRef<HTMLInputElement>(null);

    const [concept, setConcept] = useState('');
    const [wizardBusy, setWizardBusy] = useState(false);

    const [imagePrompt, setImagePrompt] = useState('');
    const [imageBusy, setImageBusy] = useState(false);

    const [draft, setDraft] = useState<LunaCharacter>({
        id: generateId(),
        name: '',
        category: '奇幻',
        tagline: '',
        avatar: '/presets/characters/char_seraphina.jpg',
        description: '',
        personality: '',
        scenario: '',
        first_mes: '',
        mes_example: '',
        creator_notes: '',
        system_prompt: '',
        post_history_instructions: '',
        alternate_greetings: [],
        tags: [],
        creator: `${BRAND_OWNER} Studio`,
        character_version: '1.0',
        extensions: {},
        worldBookIds: [],
        createdAt: Date.now(),
        updatedAt: Date.now(),
    });

    const handleImport = async (e: React.ChangeEvent<HTMLInputElement>) => {
        const file = e.target.files?.[0];
        if (!file) return;
        try {
            const imported = await importCharacterFile(file);
            setDraft(imported);
        } catch (err) {
            showToast(`导入失败: ${(err as Error).message}`, 'error');
        } finally {
            e.target.value = '';
        }
    };

    const handleRunWizard = async () => {
        if (!concept.trim()) {
            showToast('请输入一句话角色灵感', 'info');
            return;
        }
        setWizardBusy(true);
        try {
            const generated = await generateCharacterByWizard(concept, draft.category || '奇幻');
            setDraft((prev) => ({
                ...prev,
                ...generated,
                name: generated.name || prev.name || '未命名角色',
                tags: Array.isArray(generated.tags) ? generated.tags : prev.tags,
                alternate_greetings: Array.isArray(generated.alternate_greetings)
                    ? generated.alternate_greetings
                    : prev.alternate_greetings,
            }));
            showToast('AI 角色设定已填充，可继续微调或保存', 'success');
        } catch (err) {
            showToast(`AI 生成失败: ${(err as Error).message}`, 'error');
        } finally {
            setWizardBusy(false);
        }
    };

    const handleGenerateImage = async () => {
        const prompt =
            imagePrompt.trim() ||
            `anime portrait, atmospheric dark lighting, ${draft.name || 'mysterious character'}, ${draft.description.slice(0, 120)}`;
        setImageBusy(true);
        try {
            const url = await generateByokImage(prompt);
            setDraft((prev) => ({ ...prev, avatar: url, cover: url }));
            showToast('BYOK 立绘已生成并应用', 'success');
        } catch (err) {
            showToast((err as Error).message, 'error');
        } finally {
            setImageBusy(false);
        }
    };

    const handleSaveAndChat = async (launchChat: boolean) => {
        if (!draft.name.trim()) {
            showToast('请填写角色名称', 'error');
            return;
        }
        const finalChar: LunaCharacter = {
            ...draft,
            id: draft.id || generateId(),
            cover: draft.cover || draft.avatar,
            updatedAt: Date.now(),
        };
        await saveCharacter(finalChar);
        if (launchChat) {
            await openCharacterChat(finalChar.id, true);
        }
    };

    const toggleWorldBook = (bookId: string) => {
        setDraft((prev) => {
            const has = prev.worldBookIds.includes(bookId);
            return {
                ...prev,
                worldBookIds: has
                    ? prev.worldBookIds.filter((id) => id !== bookId)
                    : [...prev.worldBookIds, bookId],
            };
        });
    };

    return (
        <div className="h-full flex flex-col overflow-hidden">
            <header className="shrink-0 px-6 py-4 glass-panel border-b border-white/10 flex items-center justify-between gap-4">
                <div>
                    <h1 className="text-lg font-bold text-white flex items-center gap-2">
                        <Sparkles className="w-5 h-5 text-purple-400" />
                        角色创作工坊 · Create Studio
                    </h1>
                    <p className="text-xs text-luna-muted">
                        AI 一键人设向导 · SillyTavern V2 PNG/JSON 双向导入导出 · BYOK 立绘生成
                    </p>
                </div>

                <div className="flex items-center gap-2">
                    <input
                        ref={fileInputRef}
                        type="file"
                        accept=".png,.json"
                        onChange={handleImport}
                        className="hidden"
                    />
                    <button
                        onClick={() => fileInputRef.current?.click()}
                        className="px-3.5 py-2 rounded-xl bg-white/8 hover:bg-white/15 border border-white/10 text-xs font-medium text-white flex items-center gap-1.5"
                    >
                        <Upload className="w-3.5 h-3.5 text-purple-300" />
                        导入 V2 PNG / JSON
                    </button>
                    <button
                        onClick={() => void exportCharacterPngFile(draft)}
                        className="px-3.5 py-2 rounded-xl bg-white/8 hover:bg-white/15 border border-white/10 text-xs font-medium text-white flex items-center gap-1.5"
                    >
                        <Download className="w-3.5 h-3.5 text-purple-300" />
                        导出 V2 PNG
                    </button>
                    <button
                        onClick={() => void handleSaveAndChat(false)}
                        className="px-4 py-2 rounded-xl bg-white/12 hover:bg-white/20 text-xs font-semibold text-white flex items-center gap-1.5"
                    >
                        <Save className="w-3.5 h-3.5" />
                        保存角色
                    </button>
                    <button
                        onClick={() => void handleSaveAndChat(true)}
                        className="px-4 py-2 rounded-xl luna-gradient-btn text-xs font-semibold text-white shadow-glow"
                    >
                        保存并开聊
                    </button>
                </div>
            </header>

            <div className="flex-1 overflow-y-auto p-6">
                <div className="max-w-6xl mx-auto grid grid-cols-1 lg:grid-cols-12 gap-6">
                    {/* Left Column: Portrait + BYOK Image Gen + AI Wizard */}
                    <div className="lg:col-span-4 space-y-5">
                        {/* AI Wizard */}
                        <section className="glass-card rounded-2xl p-4 space-y-3">
                            <div className="text-sm font-semibold text-white flex items-center gap-2">
                                <Wand2 className="w-4 h-4 text-purple-300" />
                                AI 角色向导
                            </div>
                            <textarea
                                value={concept}
                                onChange={(e) => setConcept(e.target.value)}
                                rows={3}
                                placeholder="例如：一位掌管星际失物招领处的冷面机械师，暗中收藏着地球最后的唱片..."
                                className="w-full rounded-xl bg-black/35 border border-white/10 p-3 text-xs text-white placeholder:text-white/35 focus:outline-none focus:border-purple-400"
                            />
                            <button
                                onClick={() => void handleRunWizard()}
                                disabled={wizardBusy}
                                className="w-full py-2 rounded-xl luna-gradient-btn text-white text-xs font-semibold flex items-center justify-center gap-1.5 shadow-glow disabled:opacity-50"
                            >
                                <Sparkles className={`w-3.5 h-3.5 ${wizardBusy ? 'animate-spin' : ''}`} />
                                {wizardBusy ? '正在构思完整 V2 角色卡...' : 'AI 自动生成完整人设与开场白'}
                            </button>
                        </section>

                        {/* Portrait Preview & BYOK Image Gen */}
                        <section className="glass-card rounded-2xl p-4 space-y-3">
                            <div className="text-sm font-semibold text-white flex items-center gap-2">
                                <ImageIcon className="w-4 h-4 text-pink-300" />
                                立绘与 BYOK 生图
                            </div>
                            <div className="aspect-[3/4] rounded-2xl overflow-hidden border border-white/10 bg-black/40">
                                <img
                                    src={draft.avatar}
                                    alt={draft.name || 'Preview'}
                                    className="w-full h-full object-cover"
                                />
                            </div>
                            <textarea
                                value={imagePrompt}
                                onChange={(e) => setImagePrompt(e.target.value)}
                                rows={2}
                                placeholder="生图提示词 (可选，留空自动依据角色设定拼接)..."
                                className="w-full rounded-xl bg-black/35 border border-white/10 p-2.5 text-xs text-white placeholder:text-white/35 focus:outline-none focus:border-purple-400"
                            />
                            <button
                                onClick={() => void handleGenerateImage()}
                                disabled={imageBusy}
                                className="w-full py-2 rounded-xl bg-white/10 hover:bg-white/15 border border-white/15 text-xs font-medium text-white flex items-center justify-center gap-1.5 disabled:opacity-50"
                            >
                                <ImageIcon className="w-3.5 h-3.5 text-pink-300" />
                                {imageBusy ? '正在调用 BYOK 生图接口...' : '调用 OpenAI / Flux 生成立绘'}
                            </button>
                        </section>
                    </div>

                    {/* Right Column: Full V2 Character Card Form */}
                    <div className="lg:col-span-8 space-y-4">
                        <section className="glass-card rounded-2xl p-5 space-y-4">
                            <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
                                <div className="md:col-span-2">
                                    <label className="block text-xs text-luna-muted mb-1">角色名称 *</label>
                                    <input
                                        value={draft.name}
                                        onChange={(e) => setDraft({ ...draft, name: e.target.value })}
                                        placeholder="如：林汐 / 塞拉菲娜"
                                        className="w-full rounded-xl bg-black/35 border border-white/10 px-3 py-2 text-sm text-white focus:outline-none focus:border-purple-400"
                                    />
                                </div>
                                <div>
                                    <label className="block text-xs text-luna-muted mb-1">分类</label>
                                    <select
                                        value={draft.category || '奇幻'}
                                        onChange={(e) => setDraft({ ...draft, category: e.target.value })}
                                        className="w-full rounded-xl bg-[#13131d] border border-white/10 px-3 py-2 text-sm text-white focus:outline-none focus:border-purple-400"
                                    >
                                        {SEED_CATEGORIES.map((c) => (
                                            <option key={c} value={c}>
                                                {c}
                                            </option>
                                        ))}
                                    </select>
                                </div>
                            </div>

                            <div>
                                <label className="block text-xs text-luna-muted mb-1">一句话简介 (Tagline)</label>
                                <input
                                    value={draft.tagline || ''}
                                    onChange={(e) => setDraft({ ...draft, tagline: e.target.value })}
                                    placeholder="展示在发现页卡片底部的一句话悬念..."
                                    className="w-full rounded-xl bg-black/35 border border-white/10 px-3 py-2 text-sm text-white focus:outline-none focus:border-purple-400"
                                />
                            </div>

                            <div>
                                <label className="block text-xs text-luna-muted mb-1">
                                    角色外貌与背景设定 (Description · 支持 {'{{char}}'} / {'{{user}}'})
                                </label>
                                <textarea
                                    value={draft.description}
                                    onChange={(e) => setDraft({ ...draft, description: e.target.value })}
                                    rows={4}
                                    className="w-full rounded-xl bg-black/35 border border-white/10 p-3 text-sm text-white focus:outline-none focus:border-purple-400"
                                />
                            </div>

                            <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                                <div>
                                    <label className="block text-xs text-luna-muted mb-1">性格特征 (Personality)</label>
                                    <textarea
                                        value={draft.personality}
                                        onChange={(e) => setDraft({ ...draft, personality: e.target.value })}
                                        rows={3}
                                        className="w-full rounded-xl bg-black/35 border border-white/10 p-3 text-sm text-white focus:outline-none focus:border-purple-400"
                                    />
                                </div>
                                <div>
                                    <label className="block text-xs text-luna-muted mb-1">互动场景 (Scenario)</label>
                                    <textarea
                                        value={draft.scenario}
                                        onChange={(e) => setDraft({ ...draft, scenario: e.target.value })}
                                        rows={3}
                                        className="w-full rounded-xl bg-black/35 border border-white/10 p-3 text-sm text-white focus:outline-none focus:border-purple-400"
                                    />
                                </div>
                            </div>

                            <div>
                                <label className="block text-xs text-luna-muted mb-1">首条开场白 (First Message)</label>
                                <textarea
                                    value={draft.first_mes}
                                    onChange={(e) => setDraft({ ...draft, first_mes: e.target.value })}
                                    rows={4}
                                    className="w-full rounded-xl bg-black/35 border border-white/10 p-3 text-sm text-white focus:outline-none focus:border-purple-400"
                                />
                            </div>

                            <div>
                                <label className="block text-xs text-luna-muted mb-1">
                                    角色专属系统指令 (System Prompt · 可选)
                                </label>
                                <textarea
                                    value={draft.system_prompt}
                                    onChange={(e) => setDraft({ ...draft, system_prompt: e.target.value })}
                                    rows={2}
                                    className="w-full rounded-xl bg-black/35 border border-white/10 p-3 text-xs text-white focus:outline-none focus:border-purple-400"
                                />
                            </div>

                            <div>
                                <label className="block text-xs text-luna-muted mb-2 flex items-center gap-1.5">
                                    <BookOpen className="w-3.5 h-3.5 text-purple-300" />
                                    绑定世界书 (World Info Lorebooks)
                                </label>
                                <div className="flex flex-wrap gap-2">
                                    {worldBooks.map((book) => {
                                        const selected = draft.worldBookIds.includes(book.id);
                                        return (
                                            <button
                                                key={book.id}
                                                onClick={() => toggleWorldBook(book.id)}
                                                className={`px-3 py-1.5 rounded-xl text-xs border transition ${
                                                    selected
                                                        ? 'bg-purple-500/25 border-purple-400/60 text-purple-100'
                                                        : 'bg-white/5 border-white/10 text-luna-muted hover:text-white'
                                                }`}
                                            >
                                                {book.name} ({book.entries.length})
                                            </button>
                                        );
                                    })}
                                </div>
                            </div>
                        </section>
                    </div>
                </div>
            </div>
        </div>
    );
};
