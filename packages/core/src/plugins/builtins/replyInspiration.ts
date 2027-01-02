import { OFFICIAL_CREATOR } from '../../brand.js';
import type { GenerationMessage } from '../../contracts/modes.js';
import type { ChatMessage, LunaCharacter, Persona } from '../../types/index.js';
import type { LunaPlugin } from '../types.js';

/**
 * Builds a generation prompt requesting 3 contextual roleplay reply inspirations
 * tailored to the user's persona and recent scene.
 */
export function buildInspirationPrompt(
    character: LunaCharacter,
    persona: Persona | undefined,
    recentMessages: ChatMessage[],
): GenerationMessage[] {
    const userName = persona?.name || 'User';
    const transcript = recentMessages
        .slice(-8)
        .map((m) => `${m.role === 'assistant' ? character.name : userName}: ${m.content}`)
        .join('\n');

    return [
        {
            role: 'system',
            content:
                '你是一个沉浸式角色扮演灵感助手。请站在用户角色的角度，提供 3 条不同风格（如：推进剧情 / 情感互动 / 轻松反问）的简短回复建议。' +
                '请严格以 JSON 字符串数组格式输出，例如：["建议一", "建议二", "建议三"]，不要包含其他多余解释。',
        },
        {
            role: 'user',
            content: [
                `角色：${character.name}`,
                character.scenario ? `场景：${character.scenario}` : '',
                persona?.description ? `用户设定 (${userName})：${persona.description}` : `用户：${userName}`,
                transcript ? `最近对话：\n${transcript}` : `角色开场白：${character.first_mes}`,
                '请生成 3 条下一句回复灵感：',
            ]
                .filter(Boolean)
                .join('\n\n'),
        },
    ];
}

/**
 * Parses LLM output into up to 3 clean reply suggestion strings.
 * Handles JSON arrays, fenced JSON blocks, numbered lists (`1. ...`), and bullet lists.
 */
export function parseInspirationReplies(rawText: string, maxCount = 3): string[] {
    if (!rawText || !rawText.trim()) return [];
    const trimmed = rawText.trim();

    // 1. Try parsing JSON array directly or inside a markdown code fence
    const fenceMatch = /```(?:json)?\s*([\s\S]*?)```/i.exec(trimmed);
    const jsonCandidate = fenceMatch ? fenceMatch[1].trim() : trimmed;
    const arrayBracketStart = jsonCandidate.indexOf('[');
    const arrayBracketEnd = jsonCandidate.lastIndexOf(']');

    if (arrayBracketStart !== -1 && arrayBracketEnd > arrayBracketStart) {
        try {
            const parsed = JSON.parse(jsonCandidate.slice(arrayBracketStart, arrayBracketEnd + 1));
            if (Array.isArray(parsed)) {
                const items = parsed
                    .map((item) => (typeof item === 'string' ? item.trim() : ''))
                    .filter(Boolean)
                    .slice(0, maxCount);
                if (items.length > 0) return items;
            }
        } catch {
            // Fall through to line-based parsing
        }
    }

    // 2. Fallback: numbered / bulleted / newline-separated list
    const lines = trimmed
        .split(/\r?\n/)
        .map((line) =>
            line
                .trim()
                .replace(/^(?:\d+[.)、]\s*|[-*•]\s*)/, '')
                .replace(/^["'「『]|["'」』]$/g, '')
                .trim(),
        )
        .filter((line) => line.length > 0 && !line.startsWith('```'));

    return lines.slice(0, maxCount);
}

/**
 * Built-in plugin: `luna.reply-inspiration`
 * Registers the `chat-toolbar` slot for one-tap contextual reply suggestions.
 */
export const replyInspirationPlugin: LunaPlugin = {
    id: 'luna.reply-inspiration',
    name: '回复灵感 (Reply Inspiration)',
    version: '1.0.0',
    description: '在聊天输入栏提供一键灵感按钮，结合当前剧情生成 3 条不同风格的候选回复。',
    author: OFFICIAL_CREATOR,
    isBuiltin: true,
    defaultEnabled: true,
    defaultSettings: {
        suggestionCount: 3,
    },
    setup(ctx) {
        ctx.registerSlot({
            id: 'reply-inspiration-btn',
            slot: 'chat-toolbar',
            title: '灵感',
            icon: 'sparkles',
            description: '生成 3 条契合当前场景的回复建议',
            order: 10,
            actionId: 'trigger-reply-inspiration',
        });
    },
};
