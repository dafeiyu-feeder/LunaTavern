import type { ChatMessage, LunaCharacter } from '@lunatavern/core';

const panel = /status-card|st-goth|st-xh-|st-gt-|寒竹剑心|夜宴录|角色状态栏|luna-status|status-panel/i;
const rule = /(?:3\. )?每次回复末尾请?附带一个 ```html 代码块，使用[^。\n]*\.status-card[^。\n]*。|，(?:每次回复结尾务必附带|并在每次回复末尾输出)更新后的 ```html [^。\n]*状态栏卡片/g;

export function storyText(text: string): string {
    const clean = text.replace(/```html\b([\s\S]*?)```/gi, (block, inner) => panel.test(inner) ? '' : block);
    let start = 0, depth = 0, offset = 0, result = '';
    for (const tag of clean.matchAll(/<\/?div\b[^>]*>/gi)) {
        const end = tag[0].startsWith('</');
        if (depth === 0) {
            if (end || !panel.test(tag[0])) continue;
            start = tag.index;
        }
        depth += end ? -1 : 1;
        if (depth === 0) {
            result += clean.slice(offset, start);
            offset = tag.index + tag[0].length;
        }
    }
    return (result + clean.slice(offset)).trim();
}

export function storyHistory(messages: ChatMessage[]) {
    return messages.flatMap(m => {
        if (m.role !== 'assistant') return [m];
        const content = storyText(m.swipes[m.swipeId] ?? m.content);
        return content ? [{ ...m, content, swipes: [content], swipeId: 0 }] : [];
    });
}

export function storyCharacter(c: LunaCharacter) {
    const copy = { ...c };
    for (const field of ['description', 'personality', 'scenario', 'system_prompt', 'post_history_instructions', 'first_mes', 'mes_example'] as const) {
        copy[field] = storyText((c[field] ?? '').replace(rule, ''));
    }
    copy.alternate_greetings = c.alternate_greetings?.map(storyText) ?? [];
    return copy;
}
