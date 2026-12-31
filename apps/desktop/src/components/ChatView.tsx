import { retired } from '../data/catalog';
import React, { useEffect, useMemo, useRef, useState } from 'react';
import {
    Send,
    Square,
    Sparkles,
    RefreshCw,
    GitBranch,
    ChevronLeft,
    ChevronRight,
    Brain,
    BookOpen,
    Columns,
    Maximize2,
    Pencil,
    Trash2,
    Check,
    X,
    Download,
    Plus,
    FastForward,
    ChevronDown,
    ChevronUp,
} from 'lucide-react';
import {
    applyRegexScripts,
    extractReasoningSegments,
    type ChatMessage,
} from '@lunatavern/core';
import { useLunaStore } from '../store/useLunaStore';
import { storyText } from '../data/storyText';

function renderFormattedParagraphs(text: string): React.ReactNode {
    const paragraphs = text.split(/\n{2,}/).filter((p) => p.trim().length > 0);
    return paragraphs.map((para, pIdx) => {
        const parts = para.split(/(\*\*[^*\n]+\*\*|（[^（）\n]+）|“[^”\n]+”)/g);
        return (
            <p key={pIdx} className="leading-relaxed whitespace-pre-wrap mb-2 last:mb-0">
                {parts.map((part, idx) => {
                    if (part.startsWith('**') && part.endsWith('**') && part.length > 4)
                        return <strong key={idx}>{part.slice(2, -2)}</strong>;
                    if (part.startsWith('（') && part.endsWith('）'))
                        return <span key={idx} className="text-purple-200/75">{part}</span>;
                    if (part.startsWith('“') && part.endsWith('”'))
                        return <span key={idx} className="text-blue-200">{part}</span>;
                    return <React.Fragment key={idx}>{part}</React.Fragment>;
                })}
            </p>
        );
    });
}

export const ChatView: React.FC = () => {
    const characters = useLunaStore((s) => s.characters);
    const chats = useLunaStore((s) => s.chats);
    const messages = useLunaStore((s) => s.messages);
    const activeCharacterId = useLunaStore((s) => s.activeCharacterId);
    const activeChatId = useLunaStore((s) => s.activeChatId);
    const activeBranchId = useLunaStore((s) => s.activeBranchId);
    const chatLayout = useLunaStore((s) => s.chatLayout);
    const setChatLayout = useLunaStore((s) => s.setChatLayout);
    const isGenerating = useLunaStore((s) => s.isGenerating);
    const lastActivatedLoreCount = useLunaStore((s) => s.lastActivatedLoreCount);
    const lastPromptTokens = useLunaStore((s) => s.lastPromptTokens);
    const regexScripts = useLunaStore((s) => s.regexScripts);
    const storyMemories = useLunaStore((s) => s.storyMemories);
    const replyInspirations = useLunaStore((s) => s.replyInspirations);
    const isGeneratingInspirations = useLunaStore((s) => s.isGeneratingInspirations);
    const isSummarizingMemory = useLunaStore((s) => s.isSummarizingMemory);
    const pluginSnapshots = useLunaStore((s) => s.pluginSnapshots);

    const openCharacterChat = useLunaStore((s) => s.openCharacterChat);
    const sendMessage = useLunaStore((s) => s.sendMessage);
    const regenerateMessage = useLunaStore((s) => s.regenerateMessage);
    const continueGeneration = useLunaStore((s) => s.continueGeneration);
    const stopGeneration = useLunaStore((s) => s.stopGeneration);
    const swipeMessage = useLunaStore((s) => s.swipeMessage);
    const editMessage = useLunaStore((s) => s.editMessage);
    const deleteMessage = useLunaStore((s) => s.deleteMessage);
    const forkBranchFromMessage = useLunaStore((s) => s.forkBranchFromMessage);
    const switchBranch = useLunaStore((s) => s.switchBranch);
    const generateReplyInspirations = useLunaStore((s) => s.generateReplyInspirations);
    const clearReplyInspirations = useLunaStore((s) => s.clearReplyInspirations);
    const addStoryMemory = useLunaStore((s) => s.addStoryMemory);
    const toggleStoryMemory = useLunaStore((s) => s.toggleStoryMemory);
    const deleteStoryMemory = useLunaStore((s) => s.deleteStoryMemory);
    const summarizeStoryMemory = useLunaStore((s) => s.summarizeStoryMemory);
    const exportCharacterPngFile = useLunaStore((s) => s.exportCharacterPngFile);
    const setActiveTab = useLunaStore((s) => s.setActiveTab);

    const [input, setInput] = useState('');
    const [drawerOpen, setDrawerOpen] = useState(false);
    const [drawerTab, setDrawerTab] = useState<'memory' | 'card'>('memory');
    const [editingId, setEditingId] = useState<string | null>(null);
    const [editDraft, setEditDraft] = useState('');
    const [expandedReasoning, setExpandedReasoning] = useState<Record<string, boolean>>({});
    const [memTitle, setMemTitle] = useState('');
    const [memContent, setMemContent] = useState('');
    const endRef = useRef<HTMLDivElement>(null);
    const draft = useRef<HTMLTextAreaElement>(null);
    const setActionOptions = useLunaStore(s => s.setActionOptions);
    const canSuggest = pluginSnapshots.some(p => p.id === 'luna.reply-inspiration' && p.enabled);

    const character = characters.find((c) => c.id === activeCharacterId) ?? characters.find(c => !retired(c)) ?? null;
    const chat = chats.find((c) => c.id === activeChatId) ?? null;

    const actionsEnabled = canSuggest && chat?.extra?.actionOptions === true;
    useEffect(() => () => clearReplyInspirations(),
        [activeChatId, activeBranchId, messages, actionsEnabled, isGenerating, clearReplyInspirations]);

    const branches = useMemo(() => {
        const setIds = new Set<string>(['main']);
        for (const m of messages) {
            if (m.branchId) setIds.add(m.branchId);
        }
        return Array.from(setIds);
    }, [messages]);

    const visibleMessages = useMemo(
        () => messages.filter((m) => (m.branchId ?? 'main') === activeBranchId),
        [messages, activeBranchId],
    );

    const charMemories = useMemo(
        () =>
            storyMemories.filter(
                (m) => m.characterId === character?.id && (!m.sessionId || m.sessionId === chat?.id),
            ),
        [storyMemories, character?.id, chat?.id],
    );

    const reasoningEnabled =
        pluginSnapshots.find((p) => p.id === 'luna.reasoning-fold')?.enabled ?? true;

    const regexEnabled =
        pluginSnapshots.find((p) => p.id === 'luna.regex-processor')?.enabled ?? true;

    useEffect(() => {
        endRef.current?.scrollIntoView({ behavior: 'smooth' });
    }, [visibleMessages.length, isGenerating]);

    if (!character) {
        return (
            <div className="h-full flex flex-col items-center justify-center gap-3 text-luna-muted">
                <p>暂无角色，请前往发现页选择或导入角色卡</p>
                <button
                    onClick={() => setActiveTab('discover')}
                    className="px-4 py-2 rounded-xl luna-gradient-btn text-white text-sm font-medium"
                >
                    前往发现页
                </button>
            </div>
        );
    }

    if (!chat) {
        return (
            <div className="h-full flex flex-col items-center justify-center gap-4">
                <img
                    src={character.avatar}
                    alt={character.name}
                    className="w-28 h-28 rounded-3xl object-cover shadow-glow ring-2 ring-purple-400/40"
                />
                <h2 className="text-xl font-bold text-white">{character.name}</h2>
                <p className="text-sm text-luna-muted max-w-md text-center">{character.tagline}</p>
                <button
                    onClick={() => void openCharacterChat(character.id)}
                    className="px-6 py-2.5 rounded-2xl luna-gradient-btn text-white font-semibold text-sm shadow-glow"
                >
                    开启沉浸剧场
                </button>
            </div>
        );
    }

    const handleSend = async () => {
        if (!input.trim() || isGenerating) return;
        const text = input;
        setInput('');
        await sendMessage(text);
    };

    const renderMessageContent = (msg: ChatMessage, idxFromEnd: number) => {
        const rawText = msg.swipes[msg.swipeId] ?? msg.content;
        const rawReasoning = msg.reasoningSwipes?.[msg.swipeId];

        let processedText = rawText;
        if (regexEnabled && regexScripts.length > 0) {
            processedText = applyRegexScripts(processedText, regexScripts, {
                placement: msg.role === 'user' ? 1 : 2,
                isDisplay: true,
                depth: idxFromEnd,
                characterId: character.id,
            });
        }

        const reasoningResult =
            msg.role === 'assistant' && reasoningEnabled
                ? extractReasoningSegments(processedText, rawReasoning)
                : { visibleText: processedText, segments: [], combinedReasoning: '' };

        const story = msg.role === 'assistant' ? storyText(reasoningResult.visibleText) : reasoningResult.visibleText;

        const isReasoningOpen = Boolean(expandedReasoning[msg.id]);

        return (
            <div className="space-y-2">
                {reasoningResult.combinedReasoning && (
                    <div className="rounded-xl border border-purple-400/25 bg-purple-950/30 overflow-hidden">
                        <button
                            onClick={() =>
                                setExpandedReasoning((prev) => ({ ...prev, [msg.id]: !prev[msg.id] }))
                            }
                            className="w-full px-3 py-1.5 text-xs text-purple-200 flex items-center justify-between hover:bg-purple-500/10 transition"
                        >
                            <span className="flex items-center gap-1.5 font-medium">
                                <Brain className="w-3.5 h-3.5 text-purple-300" />
                                思维链 (Reasoning Fold · {reasoningResult.combinedReasoning.length} 字)
                            </span>
                            {isReasoningOpen ? (
                                <ChevronUp className="w-3.5 h-3.5" />
                            ) : (
                                <ChevronDown className="w-3.5 h-3.5" />
                            )}
                        </button>
                        {isReasoningOpen && (
                            <div className="px-3 py-2 text-xs text-purple-100/75 border-t border-purple-400/15 whitespace-pre-wrap leading-relaxed max-h-56 overflow-y-auto">
                                {reasoningResult.combinedReasoning}
                            </div>
                        )}
                    </div>
                )}

                {story && <div className="text-sm text-white/95">{renderFormattedParagraphs(story)}</div>}
            </div>
        );
    };

    return (
        <div className="h-full flex relative overflow-hidden">
            {/* Full-Bleed Atmospheric Portrait Background */}
            {chatLayout === 'fullbleed' && (
                <div className="absolute inset-0 z-0 pointer-events-none">
                    <img
                        src={character.cover || character.avatar}
                        alt={character.name}
                        className="w-full h-full object-cover object-top opacity-40"
                    />
                    <div className="absolute inset-0 bg-gradient-to-t from-[#09090e] via-[#09090e]/70 to-[#09090e]/45" />
                </div>
            )}

            {/* Split Portrait Column (Left) */}
            {chatLayout === 'split' && (
                <div className="hidden lg:flex w-[320px] xl:w-[370px] shrink-0 h-full relative overflow-hidden border-r border-white/10">
                    <img
                        src={character.cover || character.avatar}
                        alt={character.name}
                        className="w-full h-full object-cover object-top"
                    />
                    <div className="absolute inset-0 bg-gradient-to-t from-[#09090e] via-transparent to-black/30" />
                    <div className="absolute bottom-0 inset-x-0 p-5 space-y-2">
                        <div className="flex items-center gap-2">
                            <span className="px-2.5 py-0.5 rounded-full text-[11px] bg-purple-500/30 border border-purple-300/40 text-purple-100 backdrop-blur-md">
                                {character.category || '角色'}
                            </span>
                            {lastActivatedLoreCount > 0 && (
                                <span className="px-2.5 py-0.5 rounded-full text-[11px] bg-emerald-500/25 border border-emerald-400/40 text-emerald-200 backdrop-blur-md">
                                    世界书激活 {lastActivatedLoreCount}
                                </span>
                            )}
                        </div>
                        <h2 className="text-2xl font-bold text-white drop-shadow">{character.name}</h2>
                        <p className="text-xs text-white/80 leading-relaxed line-clamp-3">
                            {character.tagline || character.scenario}
                        </p>
                    </div>
                </div>
            )}

            {/* Main Chat Column */}
            <div className="flex-1 flex flex-col min-w-0 h-full relative z-10">
                {/* Chat Top Bar */}
                <header className="shrink-0 px-5 py-3 glass-panel border-b border-white/10 flex items-center justify-between gap-3">
                    <div className="flex items-center gap-3 min-w-0">
                        <img
                            src={character.avatar}
                            alt={character.name}
                            className="w-9 h-9 rounded-xl object-cover ring-1 ring-white/20 shrink-0"
                        />
                        <div className="min-w-0">
                            <div className="font-semibold text-sm text-white flex items-center gap-2 truncate">
                                <span>{character.name}</span>
                                {lastPromptTokens > 0 && (
                                    <span className="text-[10px] px-2 py-0.5 rounded-full bg-white/8 text-luna-muted">
                                        ~{lastPromptTokens} tok
                                    </span>
                                )}
                            </div>
                            {/* Branch Pills */}
                            <div className="flex items-center gap-1.5 mt-0.5 overflow-x-auto">
                                <GitBranch className="w-3 h-3 text-purple-300 shrink-0" />
                                {branches.map((b) => (
                                    <button
                                        key={b}
                                        onClick={() => void switchBranch(b)}
                                        className={`text-[10px] px-2 py-0.5 rounded-full transition ${
                                            activeBranchId === b
                                                ? 'bg-purple-500/35 text-white border border-purple-300/40'
                                                : 'bg-white/5 text-white/50 hover:text-white'
                                        }`}
                                    >
                                        {b === 'main' ? '主线' : b}
                                    </button>
                                ))}
                            </div>
                        </div>
                    </div>

                    <div className="flex items-center gap-2">
                        <button
                            onClick={() => setChatLayout(chatLayout === 'split' ? 'fullbleed' : 'split')}
                            title={chatLayout === 'split' ? '切换为全屏立绘模式' : '切换为分屏立绘模式'}
                            className="px-3 py-1.5 rounded-xl bg-white/8 hover:bg-white/15 border border-white/10 text-xs text-white flex items-center gap-1.5 transition"
                        >
                            {chatLayout === 'split' ? (
                                <>
                                    <Maximize2 className="w-3.5 h-3.5 text-purple-300" />
                                    全屏立绘
                                </>
                            ) : (
                                <>
                                    <Columns className="w-3.5 h-3.5 text-purple-300" />
                                    分屏立绘
                                </>
                            )}
                        </button>

                        <button
                            onClick={() => {
                                setDrawerTab('memory');
                                setDrawerOpen((v) => !v);
                            }}
                            className={`px-3 py-1.5 rounded-xl border text-xs flex items-center gap-1.5 transition ${
                                drawerOpen && drawerTab === 'memory'
                                    ? 'luna-gradient-btn text-white border-transparent'
                                    : 'bg-white/8 hover:bg-white/15 border-white/10 text-white'
                            }`}
                        >
                            <Brain className="w-3.5 h-3.5" />
                            记忆库 ({charMemories.length})
                        </button>

                        <button
                            onClick={() => {
                                setDrawerTab('card');
                                setDrawerOpen((v) => !v);
                            }}
                            className={`px-3 py-1.5 rounded-xl border text-xs flex items-center gap-1.5 transition ${
                                drawerOpen && drawerTab === 'card'
                                    ? 'luna-gradient-btn text-white border-transparent'
                                    : 'bg-white/8 hover:bg-white/15 border-white/10 text-white'
                            }`}
                        >
                            <BookOpen className="w-3.5 h-3.5" />
                            角色档案
                        </button>
                    </div>
                </header>

                {/* Messages Feed */}
                <div className="flex-1 overflow-y-auto px-5 py-5 space-y-4">
                    {visibleMessages.map((msg, idx) => {
                        const original = msg.swipes[msg.swipeId] ?? msg.content;
                        if (msg.role === 'assistant' && original && !storyText(original)) return null;
                        const isUser = msg.role === 'user';
                        const idxFromEnd = visibleMessages.length - 1 - idx;
                        const isEditing = editingId === msg.id;

                        return (
                            <div
                                key={msg.id}
                                className={`flex flex-col ${isUser ? 'items-end' : 'items-start'} group`}
                            >
                                <div
                                    className={`max-w-2xl rounded-2xl px-4 py-3 shadow-glass ${
                                        isUser ? 'glass-bubble-user text-white' : 'glass-bubble-ai text-white'
                                    }`}
                                >
                                    <div className="flex items-center justify-between gap-4 mb-1.5">
                                        <span className="text-[11px] font-semibold text-white/65">
                                            {isUser ? '你' : character.name}
                                        </span>
                                        <div className="flex items-center gap-1 opacity-0 group-hover:opacity-100 transition">
                                            {!isUser && (
                                                <button
                                                    title="重新生成新 Swipe"
                                                    onClick={() => void regenerateMessage(msg.id)}
                                                    className="p-1 rounded hover:bg-white/10 text-white/65 hover:text-white"
                                                >
                                                    <RefreshCw className="w-3 h-3" />
                                                </button>
                                            )}
                                            <button
                                                title="从此处分叉剧情线"
                                                onClick={() => void forkBranchFromMessage(msg.id)}
                                                className="p-1 rounded hover:bg-white/10 text-white/65 hover:text-purple-200"
                                            >
                                                <GitBranch className="w-3 h-3" />
                                            </button>
                                            <button
                                                title="编辑消息"
                                                onClick={() => {
                                                    setEditingId(msg.id);
                                                    setEditDraft(msg.swipes[msg.swipeId] ?? msg.content);
                                                }}
                                                className="p-1 rounded hover:bg-white/10 text-white/65 hover:text-white"
                                            >
                                                <Pencil className="w-3 h-3" />
                                            </button>
                                            <button
                                                title="删除消息"
                                                onClick={() => void deleteMessage(msg.id)}
                                                className="p-1 rounded hover:bg-red-500/20 text-white/65 hover:text-red-300"
                                            >
                                                <Trash2 className="w-3 h-3" />
                                            </button>
                                        </div>
                                    </div>

                                    {isEditing ? (
                                        <div className="space-y-2">
                                            <textarea
                                                value={editDraft}
                                                onChange={(e) => setEditDraft(e.target.value)}
                                                rows={4}
                                                className="w-full min-w-[320px] rounded-xl bg-black/40 border border-white/20 p-2.5 text-sm text-white focus:outline-none focus:border-purple-400"
                                            />
                                            <div className="flex justify-end gap-2">
                                                <button
                                                    onClick={() => setEditingId(null)}
                                                    className="px-2.5 py-1 rounded-lg bg-white/10 text-xs text-white flex items-center gap-1"
                                                >
                                                    <X className="w-3 h-3" />
                                                    取消
                                                </button>
                                                <button
                                                    onClick={() => {
                                                        void editMessage(msg.id, editDraft);
                                                        setEditingId(null);
                                                    }}
                                                    className="px-2.5 py-1 rounded-lg luna-gradient-btn text-xs text-white flex items-center gap-1"
                                                >
                                                    <Check className="w-3 h-3" />
                                                    保存
                                                </button>
                                            </div>
                                        </div>
                                    ) : (
                                        renderMessageContent(msg, idxFromEnd)
                                    )}

                                    {/* Swipe Navigation Bar */}
                                    {!isUser && msg.swipes.length > 1 && (
                                        <div className="mt-2.5 pt-2 border-t border-white/10 flex items-center justify-between text-[11px] text-white/60">
                                            <div className="flex items-center gap-1.5">
                                                <button
                                                    onClick={() => void swipeMessage(msg.id, -1)}
                                                    className="p-1 rounded-md hover:bg-white/10 hover:text-white"
                                                >
                                                    <ChevronLeft className="w-3.5 h-3.5" />
                                                </button>
                                                <span>
                                                    {msg.swipeId + 1} / {msg.swipes.length}
                                                </span>
                                                <button
                                                    onClick={() => void swipeMessage(msg.id, 1)}
                                                    className="p-1 rounded-md hover:bg-white/10 hover:text-white"
                                                >
                                                    <ChevronRight className="w-3.5 h-3.5" />
                                                </button>
                                            </div>
                                            <span>{idx === 0 ? '开场白变体' : '多分支生成 Swipe'}</span>
                                        </div>
                                    )}
                                </div>
                            </div>
                        );
                    })}
                    <div ref={endRef} />
                </div>

                {/* Reply Inspiration Suggestions Bar */}
                {actionsEnabled && replyInspirations.length > 0 && (
                    <div className="px-5 pb-2 flex flex-col gap-1.5">
                        <div className="flex items-center justify-between text-[11px] text-purple-200">
                            <span className="flex items-center gap-1">
                                <Sparkles className="w-3 h-3" />
                                回复灵感 · 点击一键填入
                            </span>
                            <button
                                onClick={clearReplyInspirations}
                                className="text-white/45 hover:text-white"
                            >
                                关闭
                            </button>
                        </div>
                        <div className="grid grid-cols-1 md:grid-cols-3 gap-2">
                            {replyInspirations.map((sug, i) => (
                                <button
                                    key={i}
                                    onClick={() => {
                                        const offset = draft.current?.selectionEnd ?? input.length;
                                        if (input && !window.confirm('保留原文，在光标处插入建议？')) return;
                                        setInput(input.slice(0, offset) + sug + input.slice(offset));
                                        requestAnimationFrame(() => {
                                            draft.current?.focus();
                                            draft.current?.setSelectionRange(offset + sug.length, offset + sug.length);
                                        });
                                        clearReplyInspirations();
                                    }}
                                    className="text-left p-2.5 rounded-xl glass-card hover:border-purple-400/50 text-xs text-white/90 line-clamp-2 transition"
                                >
                                    {sug}
                                </button>
                            ))}
                        </div>
                    </div>
                )}

                {/* Bottom Frosted Composer */}
                <div className="shrink-0 p-4 glass-panel border-t border-white/10">
                    <div className="flex items-end gap-2.5">
                        <div className="flex items-center gap-1.5">
                            <label className="text-xs text-white/80" title={canSuggest ? '获取建议会额外请求一次模型' : '请先在设置中开启回复灵感插件'}>
                                <input type="checkbox" checked={actionsEnabled} disabled={!canSuggest || isGenerating}
                                    onChange={e => void setActionOptions(e.target.checked)} /> 行动选项
                            </label>
                            {actionsEnabled && <button
                                onClick={() => void generateReplyInspirations()}
                                disabled={isGeneratingInspirations || isGenerating}
                                title="获取建议 · 额外请求一次模型"
                                className="p-2.5 rounded-xl bg-white/8 hover:bg-purple-500/25 border border-white/10 text-purple-200 disabled:opacity-40 transition"
                            >
                                <Sparkles className={`w-4 h-4 ${isGeneratingInspirations ? 'animate-spin' : ''}`} />
                            </button>}
                            <button
                                onClick={() => void continueGeneration()}
                                disabled={isGenerating}
                                title="续写上一轮回复"
                                className="p-2.5 rounded-xl bg-white/8 hover:bg-white/15 border border-white/10 text-white/80 disabled:opacity-40 transition"
                            >
                                <FastForward className="w-4 h-4" />
                            </button>
                        </div>

                        <textarea
                            ref={draft}
                            value={input}
                            onChange={(e) => setInput(e.target.value)}
                            onKeyDown={(e) => {
                                if (e.key === 'Enter' && !e.shiftKey) {
                                    e.preventDefault();
                                    void handleSend();
                                }
                            }}
                            rows={1}
                            placeholder={`与 ${character.name} 对话...（Enter 发送，Shift+Enter 换行）`}
                            className="flex-1 max-h-36 resize-none rounded-xl bg-white/6 border border-white/12 px-4 py-2.5 text-sm text-white placeholder:text-white/35 focus:outline-none focus:border-purple-400/60"
                        />

                        {isGenerating ? (
                            <button
                                onClick={stopGeneration}
                                className="px-4 py-2.5 rounded-xl bg-red-500/80 hover:bg-red-500 text-white text-sm font-medium flex items-center gap-1.5 transition"
                            >
                                <Square className="w-4 h-4 fill-current" />
                                停止
                            </button>
                        ) : (
                            <button
                                onClick={() => void handleSend()}
                                disabled={!input.trim()}
                                className="px-4 py-2.5 rounded-xl luna-gradient-btn text-white text-sm font-medium flex items-center gap-1.5 shadow-glow disabled:opacity-40 transition"
                            >
                                <Send className="w-4 h-4" />
                                发送
                            </button>
                        )}
                    </div>
                </div>
            </div>

            {/* Right Slide-Over Drawer: Story Memory Book & Character Card */}
            {drawerOpen && (
                <aside className="w-80 shrink-0 h-full glass-panel border-l border-white/10 flex flex-col z-20">
                    <div className="p-3.5 border-b border-white/10 flex items-center justify-between">
                        <div className="flex gap-1 p-1 rounded-xl bg-white/5">
                            <button
                                onClick={() => setDrawerTab('memory')}
                                className={`px-3 py-1 rounded-lg text-xs font-medium transition ${
                                    drawerTab === 'memory' ? 'luna-gradient-btn text-white' : 'text-luna-muted'
                                }`}
                            >
                                剧情记忆
                            </button>
                            <button
                                onClick={() => setDrawerTab('card')}
                                className={`px-3 py-1 rounded-lg text-xs font-medium transition ${
                                    drawerTab === 'card' ? 'luna-gradient-btn text-white' : 'text-luna-muted'
                                }`}
                            >
                                角色档案
                            </button>
                        </div>
                        <button
                            onClick={() => setDrawerOpen(false)}
                            className="p-1.5 rounded-lg hover:bg-white/10 text-white/60 hover:text-white"
                        >
                            <X className="w-4 h-4" />
                        </button>
                    </div>

                    {drawerTab === 'memory' ? (
                        <div className="flex-1 overflow-y-auto p-4 space-y-4">
                            <button
                                onClick={() => void summarizeStoryMemory()}
                                disabled={isSummarizingMemory}
                                className="w-full py-2 rounded-xl luna-gradient-btn text-white text-xs font-semibold flex items-center justify-center gap-1.5 shadow-glow disabled:opacity-50"
                            >
                                <Brain className={`w-3.5 h-3.5 ${isSummarizingMemory ? 'animate-pulse' : ''}`} />
                                {isSummarizingMemory ? 'AI 提炼中...' : 'AI 一键提炼剧情记忆'}
                            </button>

                            <div className="space-y-2 p-3 rounded-xl bg-white/5 border border-white/10">
                                <input
                                    value={memTitle}
                                    onChange={(e) => setMemTitle(e.target.value)}
                                    placeholder="记忆标题（如：雨夜之约）"
                                    className="w-full px-2.5 py-1.5 rounded-lg bg-black/30 border border-white/10 text-xs text-white focus:outline-none focus:border-purple-400"
                                />
                                <textarea
                                    value={memContent}
                                    onChange={(e) => setMemContent(e.target.value)}
                                    rows={3}
                                    placeholder="输入要注入提示词的长期剧情要点..."
                                    className="w-full px-2.5 py-1.5 rounded-lg bg-black/30 border border-white/10 text-xs text-white focus:outline-none focus:border-purple-400"
                                />
                                <button
                                    onClick={() => {
                                        if (!memContent.trim()) return;
                                        void addStoryMemory(memTitle, memContent);
                                        setMemTitle('');
                                        setMemContent('');
                                    }}
                                    className="w-full py-1.5 rounded-lg bg-white/10 hover:bg-white/15 text-xs text-white flex items-center justify-center gap-1"
                                >
                                    <Plus className="w-3.5 h-3.5" />
                                    添加手动记忆
                                </button>
                            </div>

                            <div className="space-y-2">
                                {charMemories.length === 0 ? (
                                    <div className="text-center text-xs text-white/40 py-6">
                                        暂无长期剧情记忆，启用后将在每轮自动注入上下文
                                    </div>
                                ) : (
                                    charMemories.map((mem) => (
                                        <div
                                            key={mem.id}
                                            className={`p-3 rounded-xl border transition ${
                                                mem.enabled
                                                    ? 'bg-purple-500/10 border-purple-400/30'
                                                    : 'bg-white/5 border-white/5 opacity-55'
                                            }`}
                                        >
                                            <div className="flex items-center justify-between gap-2 mb-1">
                                                <span className="text-xs font-semibold text-white truncate">
                                                    {mem.title}
                                                </span>
                                                <div className="flex items-center gap-1">
                                                    <input
                                                        type="checkbox"
                                                        checked={mem.enabled}
                                                        onChange={() => void toggleStoryMemory(mem.id)}
                                                        className="accent-purple-500"
                                                    />
                                                    <button
                                                        onClick={() => void deleteStoryMemory(mem.id)}
                                                        className="text-white/40 hover:text-red-300"
                                                    >
                                                        <Trash2 className="w-3 h-3" />
                                                    </button>
                                                </div>
                                            </div>
                                            <p className="text-xs text-white/75 leading-relaxed whitespace-pre-wrap">
                                                {mem.content}
                                            </p>
                                        </div>
                                    ))
                                )}
                            </div>
                        </div>
                    ) : (
                        <div className="flex-1 overflow-y-auto p-4 space-y-4 text-xs">
                            <img
                                src={character.avatar}
                                alt={character.name}
                                className="w-full aspect-[4/3] object-cover rounded-2xl border border-white/10"
                            />
                            <div>
                                <div className="text-base font-bold text-white">{character.name}</div>
                                <div className="text-luna-muted mt-0.5">{character.tagline}</div>
                            </div>
                            <button
                                onClick={() => void exportCharacterPngFile(character)}
                                className="w-full py-2 rounded-xl bg-white/10 hover:bg-white/15 border border-white/15 text-white font-medium flex items-center justify-center gap-1.5"
                            >
                                <Download className="w-3.5 h-3.5 text-purple-300" />
                                导出 SillyTavern V2 PNG 角色卡
                            </button>
                            <div className="space-y-1">
                                <div className="font-semibold text-white/60">角色设定 (Description)</div>
                                <p className="text-white/80 whitespace-pre-wrap leading-relaxed">
                                    {character.description}
                                </p>
                            </div>
                            <div className="space-y-1">
                                <div className="font-semibold text-white/60">性格 (Personality)</div>
                                <p className="text-white/80 whitespace-pre-wrap leading-relaxed">
                                    {character.personality}
                                </p>
                            </div>
                            <div className="space-y-1">
                                <div className="font-semibold text-white/60">场景 (Scenario)</div>
                                <p className="text-white/80 whitespace-pre-wrap leading-relaxed">
                                    {character.scenario}
                                </p>
                            </div>
                        </div>
                    )}
                </aside>
            )}
        </div>
    );
};
