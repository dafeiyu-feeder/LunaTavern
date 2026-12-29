import type {
    CharacterBookV2,
    WorldInfoBook,
    WorldInfoEntry,
    WorldInfoPosition,
    WorldInfoRole,
    WorldInfoSelectiveLogic,
} from '../types/index.js';
import { estimateTokens, generateId } from '../utils/id.js';

export interface WorldInfoActivationOptions {
    maxBudgetTokens?: number;
    maxRecursionSteps?: number;
    defaultScanDepth?: number;
    defaultCaseSensitive?: boolean;
    defaultMatchWholeWords?: boolean;
    /** Optional random number generator [0, 1) for deterministic probability tests */
    rng?: () => number;
}

export interface WorldInfoActivationResult {
    activated: WorldInfoEntry[];
    byPosition: {
        before_char: WorldInfoEntry[];
        after_char: WorldInfoEntry[];
        before_an: WorldInfoEntry[];
        after_an: WorldInfoEntry[];
        at_depth: WorldInfoEntry[];
    };
    totalTokens: number;
    budgetTrimmedCount: number;
}

const POSITION_FROM_NUMBER: Record<number, WorldInfoPosition> = {
    0: 'before_char',
    1: 'after_char',
    2: 'before_an',
    3: 'after_an',
    4: 'at_depth',
};

const POSITION_TO_NUMBER: Record<WorldInfoPosition, number> = {
    before_char: 0,
    after_char: 1,
    before_an: 2,
    after_an: 3,
    at_depth: 4,
};

const ROLE_FROM_NUMBER: Record<number, WorldInfoRole> = {
    0: 'system',
    1: 'user',
    2: 'assistant',
};

const ROLE_TO_NUMBER: Record<WorldInfoRole, number> = {
    system: 0,
    user: 1,
    assistant: 2,
};

function normalizePosition(raw: unknown): WorldInfoPosition {
    if (typeof raw === 'number') {
        return POSITION_FROM_NUMBER[raw] ?? 'before_char';
    }
    if (
        raw === 'before_char' ||
        raw === 'after_char' ||
        raw === 'before_an' ||
        raw === 'after_an' ||
        raw === 'at_depth'
    ) {
        return raw;
    }
    return 'before_char';
}

function normalizeRole(raw: unknown): WorldInfoRole {
    if (typeof raw === 'number') {
        return ROLE_FROM_NUMBER[raw] ?? 'system';
    }
    if (raw === 'system' || raw === 'user' || raw === 'assistant') {
        return raw;
    }
    return 'system';
}

function normalizeKeys(raw: unknown): string[] {
    if (Array.isArray(raw)) {
        return raw
            .filter((k): k is string => typeof k === 'string')
            .map((k) => k.trim())
            .filter(Boolean);
    }
    if (typeof raw === 'string') {
        return raw
            .split(',')
            .map((k) => k.trim())
            .filter(Boolean);
    }
    return [];
}

function normalizeSelectiveLogic(raw: unknown): WorldInfoSelectiveLogic {
    if (raw === 0 || raw === 1 || raw === 2 || raw === 3) {
        return raw;
    }
    return 0;
}

function normalizeEntry(raw: Record<string, unknown>, idx: number): WorldInfoEntry {
    const ext =
        raw.extensions && typeof raw.extensions === 'object' && !Array.isArray(raw.extensions)
            ? (raw.extensions as Record<string, unknown>)
            : {};

    // ST V2 character_book often stores ST-specific fields under extensions
    const position = normalizePosition(raw.position ?? ext.position);
    const depth =
        typeof raw.depth === 'number'
            ? raw.depth
            : typeof ext.depth === 'number'
                ? ext.depth
                : 4;
    const role = normalizeRole(raw.role ?? ext.role);
    const probability =
        typeof raw.probability === 'number'
            ? raw.probability
            : typeof ext.probability === 'number'
                ? ext.probability
                : 100;
    const enabled =
        typeof raw.enabled === 'boolean'
            ? raw.enabled
            : typeof raw.disable === 'boolean'
                ? !raw.disable
                : true;
    const order =
        typeof raw.order === 'number'
            ? raw.order
            : typeof raw.insertion_order === 'number'
                ? raw.insertion_order
                : typeof raw.priority === 'number'
                    ? raw.priority
                    : 100;

    return {
        id:
            typeof raw.id === 'string' && raw.id.length > 0
                ? raw.id
                : typeof raw.uid === 'number'
                    ? `wi_${raw.uid}`
                    : generateId(),
        uid: typeof raw.uid === 'number' ? raw.uid : idx,
        keys: normalizeKeys(raw.keys ?? raw.key),
        secondary_keys: normalizeKeys(raw.secondary_keys ?? raw.keysecondary),
        content: typeof raw.content === 'string' ? raw.content : '',
        comment: typeof raw.comment === 'string'
            ? raw.comment
            : typeof raw.name === 'string'
                ? raw.name
                : '',
        enabled,
        constant: Boolean(raw.constant),
        selective: raw.selective === undefined ? true : Boolean(raw.selective),
        selectiveLogic: normalizeSelectiveLogic(raw.selectiveLogic ?? ext.selectiveLogic),
        order,
        position,
        depth,
        role,
        probability,
        case_sensitive:
            typeof raw.case_sensitive === 'boolean'
                ? raw.case_sensitive
                : typeof raw.caseSensitive === 'boolean'
                    ? raw.caseSensitive
                    : typeof ext.case_sensitive === 'boolean'
                        ? ext.case_sensitive
                        : undefined,
        match_whole_words:
            typeof raw.match_whole_words === 'boolean'
                ? raw.match_whole_words
                : typeof raw.matchWholeWords === 'boolean'
                    ? raw.matchWholeWords
                    : typeof ext.match_whole_words === 'boolean'
                        ? ext.match_whole_words
                        : undefined,
        prevent_recursion:
            typeof raw.prevent_recursion === 'boolean'
                ? raw.prevent_recursion
                : typeof raw.preventRecursion === 'boolean'
                    ? raw.preventRecursion
                    : typeof ext.prevent_recursion === 'boolean'
                        ? ext.prevent_recursion
                        : undefined,
        exclude_recursion:
            typeof raw.exclude_recursion === 'boolean'
                ? raw.exclude_recursion
                : typeof raw.excludeRecursion === 'boolean'
                    ? raw.excludeRecursion
                    : typeof ext.exclude_recursion === 'boolean'
                        ? ext.exclude_recursion
                        : undefined,
        scan_depth:
            typeof raw.scan_depth === 'number'
                ? raw.scan_depth
                : typeof raw.scanDepth === 'number'
                    ? raw.scanDepth
                    : typeof ext.scan_depth === 'number'
                        ? ext.scan_depth
                        : undefined,
        extensions: ext,
    };
}

/**
 * Imports SillyTavern World Info JSON (`{ entries: { "0": {...} } }`),
 * array format, or an embedded V2 `character_book`.
 */
export function importWorldInfoJson(raw: unknown, name?: string): WorldInfoBook {
    const now = Date.now();
    if (!raw || typeof raw !== 'object') {
        throw new Error('Invalid World Info JSON: expected an object or array');
    }

    let rawEntries: unknown[] = [];
    let obj: Record<string, unknown> = {};

    if (Array.isArray(raw)) {
        rawEntries = raw;
    } else {
        obj = raw as Record<string, unknown>;
        if (Array.isArray(obj.entries)) {
            rawEntries = obj.entries;
        } else if (obj.entries && typeof obj.entries === 'object') {
            rawEntries = Object.values(obj.entries as Record<string, unknown>);
        } else {
            throw new Error('Invalid World Info JSON: missing "entries" field');
        }
    }

    const entries = rawEntries
        .filter((e): e is Record<string, unknown> => Boolean(e && typeof e === 'object'))
        .map((e, idx) => normalizeEntry(e, idx));

    return {
        id: typeof obj.id === 'string' && obj.id ? obj.id : generateId(),
        name: name ?? (typeof obj.name === 'string' && obj.name ? obj.name : 'Imported Lorebook'),
        description: typeof obj.description === 'string' ? obj.description : undefined,
        scan_depth: typeof obj.scan_depth === 'number' ? obj.scan_depth : undefined,
        tokenBudget:
            typeof obj.tokenBudget === 'number'
                ? obj.tokenBudget
                : typeof obj.token_budget === 'number'
                    ? obj.token_budget
                    : undefined,
        recursive_scanning:
            typeof obj.recursive_scanning === 'boolean' ? obj.recursive_scanning : true,
        entries,
        extensions:
            obj.extensions && typeof obj.extensions === 'object'
                ? (obj.extensions as Record<string, unknown>)
                : undefined,
        createdAt: typeof obj.createdAt === 'number' ? obj.createdAt : now,
        updatedAt: typeof obj.updatedAt === 'number' ? obj.updatedAt : now,
    };
}

/**
 * Converts a CharacterBookV2 into a WorldInfoBook for runtime activation.
 */
export function characterBookToWorldInfo(book: CharacterBookV2, fallbackName = 'Character Lorebook'): WorldInfoBook {
    return importWorldInfoJson(book, book.name || fallbackName);
}

/**
 * Exports a WorldInfoBook into standard SillyTavern Lorebook JSON format (`{ entries: { "0": ... } }`).
 */
export function exportWorldInfoJson(book: WorldInfoBook): Record<string, unknown> {
    const entriesMap: Record<string, Record<string, unknown>> = {};

    book.entries.forEach((entry, idx) => {
        const uid = entry.uid ?? idx;
        entriesMap[String(uid)] = {
            uid,
            key: [...entry.keys],
            keysecondary: [...entry.secondary_keys],
            comment: entry.comment,
            content: entry.content,
            constant: entry.constant,
            selective: entry.selective,
            selectiveLogic: entry.selectiveLogic,
            order: entry.order,
            position: POSITION_TO_NUMBER[entry.position] ?? 0,
            disable: !entry.enabled,
            depth: entry.depth,
            role: ROLE_TO_NUMBER[entry.role] ?? 0,
            probability: entry.probability,
            useProbability: entry.probability < 100,
            caseSensitive: entry.case_sensitive ?? null,
            matchWholeWords: entry.match_whole_words ?? null,
            preventRecursion: Boolean(entry.prevent_recursion),
            excludeRecursion: Boolean(entry.exclude_recursion),
            scanDepth: entry.scan_depth ?? null,
            extensions: entry.extensions ?? {},
        };
    });

    return {
        name: book.name,
        description: book.description ?? '',
        scan_depth: book.scan_depth,
        token_budget: book.tokenBudget,
        recursive_scanning: book.recursive_scanning ?? true,
        entries: entriesMap,
    };
}

function escapeRegExp(str: string): string {
    return str.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
}

function parseRegexLiteral(key: string): RegExp | null {
    if (!key.startsWith('/')) return null;
    const lastSlash = key.lastIndexOf('/');
    if (lastSlash <= 0) return null;
    const pattern = key.slice(1, lastSlash);
    const flags = key.slice(lastSlash + 1);
    if (!/^[dgimsuvy]*$/.test(flags)) return null;
    try {
        // Strip 'g' and 'y' so repeated .test() calls remain stateless
        return new RegExp(pattern, flags.replace(/[gy]/g, ''));
    } catch {
        return null;
    }
}

function matchKey(
    haystack: string,
    key: string,
    caseSensitive: boolean,
    matchWholeWords: boolean,
): boolean {
    if (!key) return false;

    const regexLiteral = parseRegexLiteral(key);
    if (regexLiteral) {
        return regexLiteral.test(haystack);
    }

    if (matchWholeWords) {
        const escaped = escapeRegExp(key);
        // Use boundary check for word characters (Latin/digits); for CJK substrings fallback to plain match
        const isAsciiWord = /^[A-Za-z0-9_]+$/.test(key);
        const pattern = isAsciiWord ? `\\b${escaped}\\b` : `(?:^|[\\s\\p{P}])${escaped}(?:$|[\\s\\p{P}])`;
        const flags = caseSensitive ? 'u' : 'iu';
        try {
            return new RegExp(pattern, flags).test(haystack);
        } catch {
            // Fallback to substring match
        }
    }

    if (caseSensitive) {
        return haystack.includes(key);
    }
    return haystack.toLowerCase().includes(key.toLowerCase());
}

function matchSecondaryKeys(
    haystack: string,
    secondaryKeys: string[],
    logic: WorldInfoSelectiveLogic,
    caseSensitive: boolean,
    matchWholeWords: boolean,
): boolean {
    if (secondaryKeys.length === 0) return true;

    const results = secondaryKeys.map((k) => matchKey(haystack, k, caseSensitive, matchWholeWords));

    switch (logic) {
        case 0: // AND_ANY
            return results.some(Boolean);
        case 1: // NOT_ALL
            return !results.every(Boolean);
        case 2: // NOT_ANY
            return !results.some(Boolean);
        case 3: // AND_ALL
            return results.every(Boolean);
        default:
            return results.some(Boolean);
    }
}

/**
 * Evaluates and activates matching World Info entries across one or more lorebooks.
 * Supports constant entries, regex/keyword matching, selective logic (0..3),
 * recursion with prevent_recursion / exclude_recursion, priority ordering, and token budget cutoff.
 */
export function activateWorldInfo(
    books: WorldInfoBook[],
    messages: Array<{ role: string; content: string }>,
    options: WorldInfoActivationOptions = {},
): WorldInfoActivationResult {
    const maxRecursionSteps = options.maxRecursionSteps ?? 3;
    const defaultScanDepth = options.defaultScanDepth ?? 4;
    const defaultCaseSensitive = options.defaultCaseSensitive ?? false;
    const defaultMatchWholeWords = options.defaultMatchWholeWords ?? false;
    const rng = options.rng ?? Math.random;

    // Flatten enabled entries with their book-level defaults
    const candidates: Array<{ entry: WorldInfoEntry; bookScanDepth?: number; bookRecursive: boolean }> = [];
    let effectiveBudget = options.maxBudgetTokens;

    for (const book of books) {
        if (effectiveBudget === undefined && typeof book.tokenBudget === 'number' && book.tokenBudget > 0) {
            effectiveBudget = book.tokenBudget;
        }
        for (const entry of book.entries) {
            if (!entry.enabled) continue;
            candidates.push({
                entry,
                bookScanDepth: book.scan_depth,
                bookRecursive: book.recursive_scanning !== false,
            });
        }
    }

    const activatedSet = new Set<WorldInfoEntry>();
    const activatedOrder: WorldInfoEntry[] = [];

    const buildScanText = (depth: number, extraRecursionTexts: string[]): string => {
        const effectiveDepth = Math.max(0, depth);
        const recent = effectiveDepth > 0 ? messages.slice(-effectiveDepth) : [];
        const base = recent.map((m) => m.content).join('\n');
        if (extraRecursionTexts.length === 0) return base;
        return `${base}\n${extraRecursionTexts.join('\n')}`;
    };

    const tryActivate = (entry: WorldInfoEntry): boolean => {
        if (activatedSet.has(entry)) return false;
        const prob = entry.probability ?? 100;
        if (prob < 100) {
            if (prob <= 0 || rng() * 100 >= prob) {
                return false;
            }
        }
        activatedSet.add(entry);
        activatedOrder.push(entry);
        return true;
    };

    // Pass 0: Constant entries + direct message scan
    let newlyActivatedForRecursion: WorldInfoEntry[] = [];

    for (const item of candidates) {
        const { entry, bookScanDepth } = item;
        if (entry.constant) {
            if (tryActivate(entry) && !entry.prevent_recursion) {
                newlyActivatedForRecursion.push(entry);
            }
            continue;
        }

        if (entry.keys.length === 0) continue;

        const scanDepth = entry.scan_depth ?? bookScanDepth ?? defaultScanDepth;
        const haystack = buildScanText(scanDepth, []);
        const caseSensitive = entry.case_sensitive ?? defaultCaseSensitive;
        const matchWholeWords = entry.match_whole_words ?? defaultMatchWholeWords;

        const primaryMatched = entry.keys.some((k) =>
            matchKey(haystack, k, caseSensitive, matchWholeWords),
        );
        if (!primaryMatched) continue;

        const secondaryOk = entry.selective
            ? matchSecondaryKeys(
                haystack,
                entry.secondary_keys,
                entry.selectiveLogic,
                caseSensitive,
                matchWholeWords,
            )
            : true;

        if (secondaryOk && tryActivate(entry) && !entry.prevent_recursion) {
            newlyActivatedForRecursion.push(entry);
        }
    }

    // Recursion passes: scan newly activated entry contents
    let step = 0;
    while (step < maxRecursionSteps && newlyActivatedForRecursion.length > 0) {
        step++;
        const recursionBuffer = newlyActivatedForRecursion.map((e) => e.content).join('\n');
        const nextWave: WorldInfoEntry[] = [];

        for (const item of candidates) {
            const { entry, bookRecursive } = item;
            if (!bookRecursive) continue;
            if (activatedSet.has(entry)) continue;
            if (entry.exclude_recursion) continue;
            if (entry.keys.length === 0) continue;

            const caseSensitive = entry.case_sensitive ?? defaultCaseSensitive;
            const matchWholeWords = entry.match_whole_words ?? defaultMatchWholeWords;

            const primaryMatched = entry.keys.some((k) =>
                matchKey(recursionBuffer, k, caseSensitive, matchWholeWords),
            );
            if (!primaryMatched) continue;

            const secondaryOk = entry.selective
                ? matchSecondaryKeys(
                    recursionBuffer,
                    entry.secondary_keys,
                    entry.selectiveLogic,
                    caseSensitive,
                    matchWholeWords,
                )
                : true;

            if (secondaryOk && tryActivate(entry) && !entry.prevent_recursion) {
                nextWave.push(entry);
            }
        }

        newlyActivatedForRecursion = nextWave;
    }

    // Sort by priority/order (higher order = higher priority in ST for budget retention;
    // within insertion groups we sort ascending by order so higher order appears closer to bottom/prompt)
    const budgetSorted = [...activatedOrder].sort((a, b) => {
        if (a.constant !== b.constant) return a.constant ? -1 : 1;
        return b.order - a.order;
    });

    const kept: WorldInfoEntry[] = [];
    let totalTokens = 0;
    let budgetTrimmedCount = 0;

    for (const entry of budgetSorted) {
        const entryTokens = estimateTokens(entry.content);
        if (effectiveBudget !== undefined && effectiveBudget > 0 && totalTokens + entryTokens > effectiveBudget) {
            budgetTrimmedCount++;
            continue;
        }
        kept.push(entry);
        totalTokens += entryTokens;
    }

    // Final presentation order within each insertion slot: ascending by `order`
    kept.sort((a, b) => a.order - b.order);

    const byPosition: WorldInfoActivationResult['byPosition'] = {
        before_char: [],
        after_char: [],
        before_an: [],
        after_an: [],
        at_depth: [],
    };

    for (const entry of kept) {
        byPosition[entry.position].push(entry);
    }

    return {
        activated: kept,
        byPosition,
        totalTokens,
        budgetTrimmedCount,
    };
}
