import { OFFICIAL_CREATOR } from '../../brand.js';
import type { GenerationMessage } from '../../contracts/modes.js';
import type { ChatMessage, LunaCharacter, StoryMemoryEntry } from '../../types/index.js';
import type { LunaPlugin } from '../types.js';

/**
 * Builds a concise prompt instructing an LLM to summarize recent conversation turns
 * into a structured long-term story memory entry.
 */
export function buildSummaryPrompt(
    messages: ChatMessage[],
    character: LunaCharacter,
    existingMemories: StoryMemoryEntry[] = [],
): GenerationMessage[] {
    const existingText = existingMemories
        .filter((m) => m.enabled)
        .map((m, idx) => `${idx + 1}. [${m.title}] ${m.content}`)
        .join('\n');

    const recentTranscript = messages
        .slice(-20)
        .map((m) => {
            const speaker = m.role === 'assistant' ? character.name : m.role === 'user' ? 'User' : 'System';
            return `${speaker}: ${m.content}`;
        })
        .join('\n\n');

    return [
        {
            role: 'system',
            content:
                '你是一位精准的剧情记忆整理助手。请根据对话片段提炼核心剧情进展、人物关系变化、关键约定或重要物品信息。' +
                '保持客观、紧凑，使用中文分点总结（不超过 200 字），避免重复已有记忆。',
        },
        {
            role: 'user',
            content: [
                `角色：${character.name}`,
                existingText ? `已有剧情记忆：\n${existingText}` : '',
                `近期对话记录：\n${recentTranscript}`,
                '请总结本段对话新增的关键记忆：',
            ]
                .filter(Boolean)
                .join('\n\n'),
        },
    ];
}

/**
 * Built-in plugin: `luna.story-memory`
 * Injects enabled character/session long-term memories into prompt via `beforePromptBuild`
 * and registers the `chat-drawer` slot for the Story Memory management panel.
 */
export const storyMemoryPlugin: LunaPlugin = {
    id: 'luna.story-memory',
    name: '剧情记忆库 (Story Memory)',
    version: '1.0.0',
    description: '将长期剧情总结注入对话上下文，并在聊天抽屉提供记忆管理与一键摘要入口。',
    author: OFFICIAL_CREATOR,
    isBuiltin: true,
    defaultEnabled: true,
    defaultSettings: {
        maxInjectedEntries: 10,
        headerLabel: '[Story Memory / 剧情记忆]',
    },
    setup(ctx) {
        ctx.registerSlot({
            id: 'story-memory-panel',
            slot: 'chat-drawer',
            title: '剧情记忆',
            icon: 'brain',
            description: '查看、编辑或由 AI 自动提炼当前故事的长期记忆。',
            order: 20,
            actionId: 'open-story-memory',
        });

        ctx.onBeforePromptBuild((promptCtx) => {
            const maxEntries = ctx.getSetting<number>('maxInjectedEntries', 10);
            const headerLabel = ctx.getSetting<string>('headerLabel', '[Story Memory / 剧情记忆]');

            const enabledMemories = promptCtx.storyMemories
                .filter((m) => m.enabled && m.content.trim().length > 0)
                .sort((a, b) => (b.importance ?? 0) - (a.importance ?? 0) || a.createdAt - b.createdAt)
                .slice(0, Math.max(1, maxEntries));

            if (enabledMemories.length === 0) return;

            const lines = enabledMemories.map((m) =>
                m.title ? `- ${m.title}: ${m.content.trim()}` : `- ${m.content.trim()}`,
            );

            promptCtx.extraInjections.push({
                role: 'system',
                position: 'before_history',
                identifier: 'luna.story-memory',
                content: `${headerLabel}\n${lines.join('\n')}`,
            });
        });
    },
};
