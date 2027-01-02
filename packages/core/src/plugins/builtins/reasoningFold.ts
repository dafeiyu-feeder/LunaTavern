import { OFFICIAL_CREATOR } from '../../brand.js';
import type { LunaPlugin } from '../types.js';

export interface ReasoningSegment {
    source: 'reasoning_content' | 'think_tag';
    content: string;
    closed: boolean;
}

export interface ExtractedReasoningResult {
    visibleText: string;
    segments: ReasoningSegment[];
    combinedReasoning: string;
}

const THINK_BLOCK_REGEX = /<(think|thinking|thought)>([\s\S]*?)(?:<\/\1>|$)/gi;

/**
 * Extracts structured reasoning segments from both provider `reasoning_content`
 * and inline `<think>...</think>` / `<thought>...</thought>` / `<thinking>...</thinking>` tags.
 * Supports streaming unclosed tags gracefully.
 */
export function extractReasoningSegments(
    text: string,
    reasoningContent?: string,
): ExtractedReasoningResult {
    const segments: ReasoningSegment[] = [];

    if (reasoningContent && reasoningContent.trim()) {
        segments.push({
            source: 'reasoning_content',
            content: reasoningContent.trim(),
            closed: true,
        });
    }

    let visibleText = text;
    if (text && /<(think|thinking|thought)>/i.test(text)) {
        visibleText = text.replace(THINK_BLOCK_REGEX, (fullMatch, tagName: string, inner: string) => {
            const closingTag = `</${tagName.toLowerCase()}>`;
            const closed = fullMatch.toLowerCase().endsWith(closingTag);
            const cleaned = inner.trim();
            if (cleaned) {
                segments.push({
                    source: 'think_tag',
                    content: cleaned,
                    closed,
                });
            }
            return '';
        });
    }

    const cleanedVisible = visibleText.replace(/^\s+/, '');
    const combinedReasoning = segments.map((s) => s.content).join('\n\n');

    return {
        visibleText: cleanedVisible,
        segments,
        combinedReasoning,
    };
}

/**
 * Built-in plugin: `luna.reasoning-fold`
 * Parses `<think>...</think>` and `reasoning_content` into structured collapsible reasoning segments.
 */
export const reasoningFoldPlugin: LunaPlugin = {
    id: 'luna.reasoning-fold',
    name: '思维链折叠 (Reasoning Fold)',
    version: '1.0.0',
    description: '自动解析 DeepSeek R1 / Claude / Gemini 的 reasoning_content 与 <think> 思考块并折叠展示。',
    author: OFFICIAL_CREATOR,
    isBuiltin: true,
    defaultEnabled: true,
    defaultSettings: {
        defaultExpanded: false,
        stripFromDisplay: true,
    },
    setup(ctx) {
        ctx.onDisplayTransform((payload) => {
            if (payload.role !== 'assistant') return;

            const extracted = extractReasoningSegments(payload.text, payload.reasoning);
            if (extracted.segments.length > 0) {
                payload.metadata.reasoningSegments = extracted.segments;
                payload.metadata.combinedReasoning = extracted.combinedReasoning;
                payload.metadata.reasoningDefaultExpanded = ctx.getSetting('defaultExpanded', false);
                if (ctx.getSetting('stripFromDisplay', true)) {
                    payload.text = extracted.visibleText;
                }
            }
        });
    },
};
