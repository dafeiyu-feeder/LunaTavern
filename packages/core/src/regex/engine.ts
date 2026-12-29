import type { RegexScript } from '../types/index.js';
import type { MacroContext, MacroRegistry } from '../macros/engine.js';
import { substituteMacros } from '../macros/engine.js';
import { generateId } from '../utils/id.js';

export interface RegexApplyOptions {
    /** 1 = User Input, 2 = AI Output */
    placement: 1 | 2;
    isDisplay?: boolean;
    isPrompt?: boolean;
    /** Depth from the most recent message (0 = newest message) */
    depth?: number;
    macroContext?: MacroContext;
    macroRegistry?: MacroRegistry;
    characterId?: string;
}

function escapeRegexReplacementSource(value: string): string {
    return value.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
}

function compileFindRegex(
    patternSource: string,
    substituteMode: 0 | 1 | 2,
    macroContext?: MacroContext,
    macroRegistry?: MacroRegistry,
): RegExp | null {
    if (!patternSource) return null;

    let resolved = patternSource;
    if (macroContext && (substituteMode === 1 || substituteMode === 2)) {
        if (substituteMode === 1) {
            resolved = substituteMacros(resolved, macroContext, macroRegistry);
        } else {
            // Mode 2: substitute macros, then escape the substituted values inside pattern
            const escapedCtx: MacroContext = {
                ...macroContext,
                char: macroContext.char ? escapeRegexReplacementSource(macroContext.char) : macroContext.char,
                user: macroContext.user ? escapeRegexReplacementSource(macroContext.user) : macroContext.user,
            };
            resolved = substituteMacros(resolved, escapedCtx, macroRegistry);
        }
    }

    // Parse `/pattern/flags` format used by SillyTavern
    if (resolved.startsWith('/')) {
        const lastSlash = resolved.lastIndexOf('/');
        if (lastSlash > 0) {
            const body = resolved.slice(1, lastSlash);
            const flags = resolved.slice(lastSlash + 1);
            try {
                return new RegExp(body, flags || 'g');
            } catch {
                return null;
            }
        }
    }

    try {
        return new RegExp(resolved, 'g');
    } catch {
        return null;
    }
}

/**
 * Imports SillyTavern Regex script JSON (single script object or array of scripts).
 */
export function importRegexScripts(raw: unknown): RegexScript[] {
    const items = Array.isArray(raw)
        ? raw
        : raw && typeof raw === 'object'
            ? [raw]
            : [];

    return items
        .filter((item): item is Record<string, unknown> => Boolean(item && typeof item === 'object'))
        .map((item) => {
            const placement = Array.isArray(item.placement)
                ? item.placement.filter((p): p is number => typeof p === 'number')
                : [2];

            const subMode = item.substituteRegex === 1 || item.substituteRegex === 2 ? item.substituteRegex : 0;

            return {
                id: typeof item.id === 'string' && item.id ? item.id : generateId(),
                scriptName: typeof item.scriptName === 'string' ? item.scriptName : 'Untitled Regex',
                findRegex: typeof item.findRegex === 'string' ? item.findRegex : '',
                replaceString: typeof item.replaceString === 'string' ? item.replaceString : '',
                trimStrings: Array.isArray(item.trimStrings)
                    ? item.trimStrings.filter((s): s is string => typeof s === 'string')
                    : [],
                placement,
                disabled: Boolean(item.disabled),
                markdownOnly: Boolean(item.markdownOnly),
                promptOnly: Boolean(item.promptOnly),
                runOnEdit: Boolean(item.runOnEdit),
                substituteRegex: subMode,
                minDepth: typeof item.minDepth === 'number' ? item.minDepth : null,
                maxDepth: typeof item.maxDepth === 'number' ? item.maxDepth : null,
                scopedCharacterId:
                    typeof item.scopedCharacterId === 'string' ? item.scopedCharacterId : undefined,
            };
        });
}

/**
 * Applies SillyTavern-compatible Regex scripts to a message string.
 */
export function applyRegexScripts(
    text: string,
    scripts: RegexScript[],
    opts: RegexApplyOptions,
): string {
    if (!text || scripts.length === 0) return text;

    let result = text;

    for (const script of scripts) {
        if (script.disabled) continue;
        if (!script.findRegex) continue;
        if (script.scopedCharacterId && opts.characterId && script.scopedCharacterId !== opts.characterId) {
            continue;
        }
        if (!script.placement.includes(opts.placement)) continue;

        // Scope filtering: markdownOnly applies only to display; promptOnly applies only to prompt
        if (script.markdownOnly && !opts.isDisplay) continue;
        if (script.promptOnly && !opts.isPrompt) continue;

        // Depth filtering
        if (opts.depth !== undefined) {
            if (script.minDepth !== null && script.minDepth !== undefined && opts.depth < script.minDepth) {
                continue;
            }
            if (script.maxDepth !== null && script.maxDepth !== undefined && opts.depth > script.maxDepth) {
                continue;
            }
        }

        const regex = compileFindRegex(
            script.findRegex,
            script.substituteRegex,
            opts.macroContext,
            opts.macroRegistry,
        );
        if (!regex) continue;

        const baseReplace = opts.macroContext
            ? substituteMacros(script.replaceString, opts.macroContext, opts.macroRegistry)
            : script.replaceString;

        result = result.replace(regex, (fullMatch, ...args: unknown[]) => {
            let trimmedMatch = fullMatch;
            for (const trimStr of script.trimStrings) {
                if (!trimStr) continue;
                const resolvedTrim = opts.macroContext
                    ? substituteMacros(trimStr, opts.macroContext, opts.macroRegistry)
                    : trimStr;
                if (resolvedTrim) {
                    trimmedMatch = trimmedMatch.split(resolvedTrim).join('');
                }
            }

            // Support SillyTavern's {{match}} token and standard $1..$n capture groups
            let out = baseReplace.replace(/\{\{match\}\}/gi, trimmedMatch);
            out = out.replace(/\$(\d+)/g, (groupToken, indexStr: string) => {
                const idx = Number.parseInt(indexStr, 10) - 1;
                const captured = args[idx];
                return typeof captured === 'string' ? captured : groupToken;
            });
            return out;
        });
    }

    return result;
}
