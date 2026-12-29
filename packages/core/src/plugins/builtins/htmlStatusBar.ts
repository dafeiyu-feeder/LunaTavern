import type { LunaPlugin } from '../types.js';

export interface HtmlStatusBlock {
    id: string;
    kind: 'fenced_html' | 'status_div' | 'details_block' | 'styled_html';
    html: string;
    css?: string;
    placeholder: string;
}

export interface ExtractedHtmlResult {
    cleanedText: string;
    blocks: HtmlStatusBlock[];
}

const FENCED_HTML_REGEX = /```(?:html|htm)\s*\n([\s\S]*?)```/gi;
const STYLE_TAG_REGEX = /<style\b[^>]*>([\s\S]*?)<\/style>/gi;
const STATUS_DIV_REGEX =
    /(?:<style\b[^>]*>[\s\S]*?<\/style>\s*)?<div\b[^>]*class=["'][^"']*(?:status|panel|hud|card|luna-status)[^"']*["'][^>]*>[\s\S]*?<\/div>/gi;
const DETAILS_BLOCK_REGEX =
    /(?:<style\b[^>]*>[\s\S]*?<\/style>\s*)?<details\b[^>]*>[\s\S]*?<\/details>/gi;

function splitStyleAndHtml(raw: string): { html: string; css?: string } {
    const cssParts: string[] = [];
    const html = raw
        .replace(STYLE_TAG_REGEX, (_, css: string) => {
            if (css.trim()) cssParts.push(css.trim());
            return '';
        })
        .trim();
    return {
        html,
        ...(cssParts.length > 0 ? { css: cssParts.join('\n') } : {}),
    };
}

/**
 * Extracts HTML/CSS status bars, fenced ```html blocks, and `<details>` widgets
 * so the mobile UI can render them inside an isolated sandboxed container/iframe.
 */
export function extractHtmlBlocks(text: string): ExtractedHtmlResult {
    if (!text) return { cleanedText: text, blocks: [] };

    const blocks: HtmlStatusBlock[] = [];
    let working = text;

    const pushBlock = (kind: HtmlStatusBlock['kind'], rawHtml: string): string => {
        const index = blocks.length;
        const id = `luna_html_${index}`;
        const placeholder = `[[LUNA_HTML_BLOCK:${id}]]`;
        const { html, css } = splitStyleAndHtml(rawHtml);
        blocks.push({ id, kind, html, css, placeholder });
        return placeholder;
    };

    // 1. Fenced ```html ... ``` blocks
    working = working.replace(FENCED_HTML_REGEX, (_, inner: string) => {
        if (!inner.trim()) return '';
        return pushBlock('fenced_html', inner);
    });

    // 2. Inline <div class="status-..."> blocks (optionally preceded by <style>)
    working = working.replace(STATUS_DIV_REGEX, (match) => pushBlock('status_div', match));

    // 3. Inline <details>...</details> status cards (optionally preceded by <style>)
    working = working.replace(DETAILS_BLOCK_REGEX, (match) => pushBlock('details_block', match));

    // 4. Standalone <style>...</style> followed by HTML markup if any remains
    if (/<style\b[^>]*>[\s\S]*?<\/style>/i.test(working)) {
        const styledFragmentRegex = /<style\b[^>]*>[\s\S]*?<\/style>\s*<[a-z][^>]*>[\s\S]*?<\/[a-z]+>/gi;
        working = working.replace(styledFragmentRegex, (match) => pushBlock('styled_html', match));
    }

    return {
        cleanedText: working.trim(),
        blocks,
    };
}

/**
 * Built-in plugin: `luna.html-status-bar`
 * Extracts HTML/CSS status bar widgets from AI messages for sandboxed rendering.
 */
export const htmlStatusBarPlugin: LunaPlugin = {
    id: 'luna.html-status-bar',
    name: 'HTML 状态栏渲染 (HTML Status Bar)',
    version: '1.0.0',
    description: '提取角色回复中的 HTML/CSS 状态栏、属性面板与折叠卡片，交由安全沙箱独立渲染。',
    author: 'LunaTavern',
    isBuiltin: true,
    defaultEnabled: true,
    defaultSettings: {
        sandboxAllowScripts: false,
        replaceWithPlaceholder: true,
    },
    setup(ctx) {
        ctx.onDisplayTransform((payload) => {
            if (payload.role !== 'assistant') return;

            const { cleanedText, blocks } = extractHtmlBlocks(payload.text);
            if (blocks.length > 0) {
                payload.metadata.htmlBlocks = blocks;
                payload.metadata.htmlSandboxAllowScripts = ctx.getSetting('sandboxAllowScripts', false);
                if (ctx.getSetting('replaceWithPlaceholder', true)) {
                    payload.text = cleanedText;
                }
            }
        });
    },
};
