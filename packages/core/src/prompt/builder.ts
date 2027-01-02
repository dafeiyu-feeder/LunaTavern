import type {
    ChatCompletionPreset,
    ChatMessage,
    LunaCharacter,
    Persona,
    PresetPromptItem,
    PresetPromptOrderEntry,
    PromptRole,
    RegexScript,
    StoryMemoryEntry,
    WorldInfoBook,
    WorldInfoEntry,
} from '../types/index.js';
import type { MacroContext, MacroRegistry } from '../macros/engine.js';
import { substituteMacros } from '../macros/engine.js';
import { applyRegexScripts, importRegexScripts } from '../regex/engine.js';
import type { WorldInfoActivationResult } from '../worldInfo/engine.js';
import { activateWorldInfo, characterBookToWorldInfo } from '../worldInfo/engine.js';
import type { PluginManager } from '../plugins/manager.js';
import type {
    AfterPromptBuildContext,
    BeforePromptBuildContext,
    PromptInjectionItem,
    PromptMessage,
} from '../plugins/types.js';
import { estimateTokens, generateId } from '../utils/id.js';

/**
 * High-quality default bilingual Chinese/English roleplay Chat Completion preset,
 * fully compatible with SillyTavern's Chat Completion preset structure.
 */
export const DEFAULT_CHAT_PRESET: ChatCompletionPreset = {
    id: 'luna-default-rp',
    name: '门后街 沉浸角色扮演 (默认)',
    temperature: 0.85,
    top_p: 0.92,
    top_k: 40,
    max_tokens: 1024,
    max_context: 16384,
    frequency_penalty: 0.1,
    presence_penalty: 0.1,
    repetition_penalty: 1.05,
    stream: true,
    prompts: [
        {
            identifier: 'main',
            name: 'Main System Prompt',
            role: 'system',
            system_prompt: true,
            content:
                '你将扮演 {{char}} 与 {{user}} 进行沉浸式、细腻且富有画面感的互动故事演绎。\n' +
                '- 严格贴合 {{char}} 的性格、语气、动机与世界观设定，保持角色一致性。\n' +
                '- 用自然生动的动作、神态、环境细节与对话推进剧情，避免替 {{user}} 做决定或代写 {{user}} 的言行。\n' +
                '- 优先使用与 {{user}} 相同的语言回复（默认简体中文），文风自然流畅，避免机械重复和说教。',
        },
        {
            identifier: 'worldInfoBefore',
            name: 'World Info (before)',
            role: 'system',
            marker: true,
            content: '',
        },
        {
            identifier: 'personaDescription',
            name: 'Persona Description',
            role: 'system',
            marker: true,
            content: '',
        },
        {
            identifier: 'charDescription',
            name: 'Char Description',
            role: 'system',
            marker: true,
            content: '',
        },
        {
            identifier: 'charPersonality',
            name: 'Char Personality',
            role: 'system',
            marker: true,
            content: '',
        },
        {
            identifier: 'scenario',
            name: 'Scenario',
            role: 'system',
            marker: true,
            content: '',
        },
        {
            identifier: 'worldInfoAfter',
            name: 'World Info (after)',
            role: 'system',
            marker: true,
            content: '',
        },
        {
            identifier: 'dialogueExamples',
            name: 'Chat Examples',
            role: 'system',
            marker: true,
            content: '',
        },
        {
            identifier: 'chatHistory',
            name: 'Chat History',
            role: 'system',
            marker: true,
            content: '',
        },
        {
            identifier: 'jailbreak',
            name: 'Post-History Instructions',
            role: 'system',
            content:
                '[写作提醒：紧承上一轮情境，以 {{char}} 的视角自然回应 {{user}}，保持情绪张力与细节质感。]',
        },
    ],
    prompt_order: [
        { identifier: 'main', enabled: true },
        { identifier: 'worldInfoBefore', enabled: true },
        { identifier: 'personaDescription', enabled: true },
        { identifier: 'charDescription', enabled: true },
        { identifier: 'charPersonality', enabled: true },
        { identifier: 'scenario', enabled: true },
        { identifier: 'worldInfoAfter', enabled: true },
        { identifier: 'dialogueExamples', enabled: true },
        { identifier: 'chatHistory', enabled: true },
        { identifier: 'jailbreak', enabled: true },
    ],
};

function normalizeRole(raw: unknown): PromptRole {
    if (raw === 'user' || raw === 'assistant' || raw === 'system') return raw;
    return 'system';
}

function toNumber(value: unknown, fallback: number): number {
    return typeof value === 'number' && Number.isFinite(value) ? value : fallback;
}

function retainedSampling(source: Record<string, unknown>): Record<string, unknown> {
    return Object.fromEntries(['reasoning_effort', 'top_a', 'min_p', 'show_thoughts']
        .filter(key => Object.hasOwn(source, key)).map(key => [key, source[key]]));
}

/**
 * Imports a SillyTavern Chat Completion preset JSON (OpenAI / Claude / Custom preset export)
 * or an Otherlane ChatCompletionPreset into a normalized `ChatCompletionPreset`.
 */
export function importSTPresetJson(raw: unknown, name?: string): ChatCompletionPreset {
    if (!raw || typeof raw !== 'object') {
        throw new Error('Invalid preset JSON: expected an object');
    }
    const obj = raw as Record<string, unknown>;

    const rawPrompts = Array.isArray(obj.prompts) ? obj.prompts : [];
    const prompts: PresetPromptItem[] = rawPrompts
        .filter((p): p is Record<string, unknown> => Boolean(p && typeof p === 'object'))
        .map((p, idx) => ({
            ...(typeof p.injection_order === 'number' ? { injection_order: p.injection_order } : {}),
            ...(Array.isArray(p.injection_trigger) ? { injection_trigger: p.injection_trigger.filter(x => typeof x === 'string') } : {}),
            identifier:
                typeof p.identifier === 'string' && p.identifier ? p.identifier : `prompt_${idx}`,
            name: typeof p.name === 'string' ? p.name : `Prompt ${idx + 1}`,
            role: normalizeRole(p.role),
            content: typeof p.content === 'string' ? p.content : '',
            system_prompt: typeof p.system_prompt === 'boolean' ? p.system_prompt : undefined,
            marker: typeof p.marker === 'boolean' ? p.marker : undefined,
            enabled: typeof p.enabled === 'boolean' ? p.enabled : undefined,
            injection_position:
                typeof p.injection_position === 'number' ? p.injection_position : undefined,
            injection_depth: typeof p.injection_depth === 'number' ? p.injection_depth : undefined,
            forbid_overrides:
                typeof p.forbid_overrides === 'boolean' ? p.forbid_overrides : undefined,
        }));

    // SillyTavern stores prompt_order either as [{ character_id: 100001, order: [...] }] or directly as [{ identifier, enabled }]
    const otherOrders: ChatCompletionPreset['otherOrders'] = [];
    let promptOrder: PresetPromptOrderEntry[] = [];
    if (Array.isArray(obj.prompt_order)) {
        const first = obj.prompt_order[0] as Record<string, unknown> | undefined;
        if (first && Array.isArray(first.order)) {
            const globalGroup =
                (obj.prompt_order.find(
                    (g) => g && typeof g === 'object' && (g as Record<string, unknown>).character_id === 100001,
                ) as Record<string, unknown> | undefined) ?? first;
            for (const group of obj.prompt_order) {
                if (group === globalGroup || !Array.isArray(group?.order)) continue;
                const rows: PresetPromptOrderEntry[] = [];
                for (const row of group.order) {
                    if (typeof row?.identifier === 'string') rows.push({ identifier: row.identifier, enabled: row.enabled !== false });
                }
                otherOrders.push({ character_id: Number(group.character_id), order: rows });
            }
            const rawOrder = Array.isArray(globalGroup.order) ? globalGroup.order : [];
            promptOrder = rawOrder
                .filter((e): e is Record<string, unknown> => Boolean(e && typeof e === 'object'))
                .map((e) => ({
                    identifier: String(e.identifier ?? ''),
                    enabled: e.enabled !== false,
                }))
                .filter((e) => Boolean(e.identifier));
        } else {
            promptOrder = obj.prompt_order
                .filter((e): e is Record<string, unknown> => Boolean(e && typeof e === 'object'))
                .map((e) => ({
                    identifier: String(e.identifier ?? ''),
                    enabled: e.enabled !== false,
                }))
                .filter((e) => Boolean(e.identifier));
        }
    }

    const finalPrompts = prompts.length > 0 ? prompts : DEFAULT_CHAT_PRESET.prompts.map((p) => ({ ...p }));
    const finalOrder =
        promptOrder.length > 0
            ? promptOrder
            : finalPrompts.map((p) => ({ identifier: p.identifier, enabled: p.enabled !== false }));

    const now = Date.now();
    return {
        id: typeof obj.id === 'string' && obj.id ? obj.id : generateId(),
        name: name ?? (typeof obj.name === 'string' && obj.name ? obj.name : 'Imported Preset'),
        temperature: toNumber(obj.temperature ?? obj.temp, 0.85),
        top_p: toNumber(obj.top_p, 0.92),
        top_k: typeof obj.top_k === 'number' ? obj.top_k : undefined,
        max_tokens: toNumber(obj.max_tokens ?? obj.openai_max_tokens, 1024),
        max_context: toNumber(obj.max_context ?? obj.openai_max_context, 16384),
        frequency_penalty: toNumber(obj.frequency_penalty ?? obj.freq_pen, 0),
        presence_penalty: toNumber(obj.presence_penalty ?? obj.pres_pen, 0),
        repetition_penalty:
            typeof obj.repetition_penalty === 'number'
                ? obj.repetition_penalty
                : typeof obj.rep_pen === 'number'
                    ? obj.rep_pen
                    : undefined,
        stream:
            typeof obj.stream === 'boolean'
                ? obj.stream
                : typeof obj.stream_openai === 'boolean'
                    ? obj.stream_openai
                    : true,
        retainedSampling: retainedSampling(obj),
        extensions: obj.extensions && typeof obj.extensions === 'object' && !Array.isArray(obj.extensions)
            ? obj.extensions as Record<string, unknown> : undefined,
        prompts: finalPrompts,
        prompt_order: finalOrder,
        otherOrders,
        createdAt: typeof obj.createdAt === 'number' ? obj.createdAt : now,
        updatedAt: typeof obj.updatedAt === 'number' ? obj.updatedAt : now,
    };
}

/**
 * Exports a ChatCompletionPreset into SillyTavern-compatible JSON.
 */
export function exportSTPresetJson(preset: ChatCompletionPreset): Record<string, unknown> {
    return {
        ...retainedSampling(preset.retainedSampling ?? {}),
        name: preset.name,
        ...(preset.extensions ? { extensions: preset.extensions } : {}),
        temperature: preset.temperature,
        top_p: preset.top_p,
        top_k: preset.top_k,
        openai_max_tokens: preset.max_tokens,
        openai_max_context: preset.max_context,
        frequency_penalty: preset.frequency_penalty,
        presence_penalty: preset.presence_penalty,
        repetition_penalty: preset.repetition_penalty,
        stream_openai: preset.stream,
        prompts: preset.prompts,
        prompt_order: [
            ...(preset.otherOrders ?? []),
            {
                character_id: 100001,
                order: preset.prompt_order,
            },
        ],
    };
}

export function embeddedScripts(preset: ChatCompletionPreset, display = false): RegexScript[] {
    return importRegexScripts(preset.extensions?.regex_scripts).filter(script =>
        !display || ((script.markdownOnly || !script.promptOnly) && !/<\/?[a-zA-Z][\w:-]*(?:\s[^>]*)?\/?>/.test(script.replaceString)));
}

export interface PromptBuildInput {
    character: LunaCharacter;
    persona?: Persona;
    preset?: ChatCompletionPreset;
    messages: ChatMessage[];
    worldBooks?: WorldInfoBook[];
    storyMemories?: StoryMemoryEntry[];
    regexScripts?: RegexScript[];
    wordRange?: [number, number];
    pluginManager?: PluginManager;
    macroRegistry?: MacroRegistry;
    /** Optional fixed Date for deterministic macro tests */
    now?: Date;
    /** Optional RNG for deterministic macro & World Info probability tests */
    rng?: () => number;
    /** Optional Author's Note text inserted between before_an and after_an World Info */
    authorsNote?: string;
    authorsNoteDepth?: number;
}

export interface PromptBuildResult {
    messages: PromptMessage[];
    activatedWorldInfo: WorldInfoActivationResult;
    estimatedTokens: number;
    trimmedHistoryCount: number;
}

function getActiveMessageContent(msg: ChatMessage): string {
    if (Array.isArray(msg.swipes) && msg.swipes.length > 0) {
        const idx = Math.min(Math.max(0, msg.swipeId ?? 0), msg.swipes.length - 1);
        const swipeContent = msg.swipes[idx];
        if (typeof swipeContent === 'string') return swipeContent;
    }
    return msg.content;
}

function buildMacroContext(
    character: LunaCharacter,
    persona: Persona | undefined,
    messages: ChatMessage[],
    now?: Date,
    rng?: () => number,
): MacroContext {
    let lastMessage = '';
    let lastUserMessage = '';
    let lastCharMessage = '';

    for (let i = messages.length - 1; i >= 0; i--) {
        const msg = messages[i];
        const text = getActiveMessageContent(msg);
        if (!lastMessage && text) lastMessage = text;
        if (!lastUserMessage && msg.role === 'user') lastUserMessage = text;
        if (!lastCharMessage && msg.role === 'assistant') lastCharMessage = text;
        if (lastMessage && lastUserMessage && lastCharMessage) break;
    }

    return {
        char: character.name,
        user: persona?.name || 'User',
        persona: persona?.description || '',
        description: character.description,
        personality: character.personality,
        scenario: character.scenario,
        lastMessage,
        lastUserMessage,
        lastCharMessage,
        now,
        rng,
    };
}

function joinWorldInfoEntries(entries: WorldInfoEntry[]): string {
    return entries
        .map((e) => e.content.trim())
        .filter(Boolean)
        .join('\n\n');
}

function insertAtDepth(
    history: PromptMessage[],
    depth: number,
    entry: PromptMessage,
): void {
    const safeDepth = Math.max(0, Math.min(history.length, depth));
    const targetIdx = history.length - safeDepth;
    history.splice(targetIdx, 0, entry);
}

/**
 * Assembles Chat Completion messages using SillyTavern preset order, World Info activation,
 * Story Memory, Macros, Regex prompt scripts, token budget trimming, and plugin hooks.
 */
export async function buildPrompt(input: PromptBuildInput): Promise<PromptBuildResult> {
    const preset = input.preset ?? DEFAULT_CHAT_PRESET;
    const character = input.character;
    const persona = input.persona;
    const pluginManager = input.pluginManager;
    const macroRegistry = input.macroRegistry ?? pluginManager?.macros;

    const worldBooks: WorldInfoBook[] = [...(input.worldBooks ?? [])];
    if (character.character_book && character.character_book.entries.length > 0) {
        worldBooks.unshift(
            characterBookToWorldInfo(character.character_book, `${character.name} Lorebook`),
        );
    }

    const storyMemories = [...(input.storyMemories ?? [])];
    const regexScripts = [...(input.regexScripts ?? [])];
    const macroContext = buildMacroContext(
        character,
        persona,
        input.messages,
        input.now,
        input.rng,
    );

    const extraInjections: PromptInjectionItem[] = [];

    const beforeCtx: BeforePromptBuildContext = {
        character,
        persona,
        preset,
        messages: input.messages,
        worldBooks,
        storyMemories,
        regexScripts,
        macroContext,
        extraInjections,
    };

    if (pluginManager) {
        await pluginManager.runBeforePromptBuild(beforeCtx);
    } else {
        // Standalone fallback when buildPrompt is invoked without PluginManager
        const enabledMemories = storyMemories.filter((m) => m.enabled && m.content.trim());
        if (enabledMemories.length > 0) {
            const lines = enabledMemories.map((m) =>
                m.title ? `- ${m.title}: ${m.content.trim()}` : `- ${m.content.trim()}`,
            );
            extraInjections.push({
                role: 'system',
                position: 'before_history',
                identifier: 'luna.story-memory',
                content: `[Story Memory / 剧情记忆]\n${lines.join('\n')}`,
            });
        }
    }

    const sub = (text: string): string => substituteMacros(text, macroContext, macroRegistry);

    regexScripts.push(...embeddedScripts(preset));
    // Prepare raw history for World Info scanning
    const normalizedHistory = input.messages.map((msg) => ({
        role: msg.role,
        content: getActiveMessageContent(msg),
    }));

    const activatedWorldInfo = activateWorldInfo(worldBooks, normalizedHistory, {
        rng: input.rng,
    });

    // Apply prompt-stage regex scripts and macros to chat history messages
    const processedHistory: PromptMessage[] = normalizedHistory.map((msg, idx) => {
        const depth = normalizedHistory.length - 1 - idx;
        const placement: 1 | 2 = msg.role === 'user' ? 1 : 2;
        let text = sub(msg.content);
        if (regexScripts.length > 0 && (msg.role === 'user' || msg.role === 'assistant')) {
            text = applyRegexScripts(text, regexScripts, {
                placement,
                isPrompt: true,
                isDisplay: false,
                depth,
                macroContext,
                macroRegistry,
                characterId: character.id,
            });
        }
        return {
            role: msg.role,
            content: text,
            identifier: 'chatHistory',
        };
    });

    // Separate preset items by identifier
    const promptMap = new Map<string, PresetPromptItem>();
    for (const item of preset.prompts) {
        promptMap.set(item.identifier, item);
    }

    // Collect depth-injected items (World Info at_depth, Author's Note + before_an/after_an, preset in-chat prompts)
    const depthInjections: Array<{ depth: number; message: PromptMessage }> = [];

    for (const entry of activatedWorldInfo.byPosition.at_depth) {
        const text = sub(entry.content.trim());
        if (!text) continue;
        depthInjections.push({
            depth: entry.depth ?? 4,
            message: { role: entry.role, content: text, identifier: `wi:${entry.id}` },
        });
    }

    const beforeAnText = sub(joinWorldInfoEntries(activatedWorldInfo.byPosition.before_an));
    const afterAnText = sub(joinWorldInfoEntries(activatedWorldInfo.byPosition.after_an));
    const authorsNoteText = input.authorsNote ? sub(input.authorsNote.trim()) : '';
    const anCombined = [beforeAnText, authorsNoteText, afterAnText].filter(Boolean).join('\n\n');
    if (anCombined) {
        depthInjections.push({
            depth: input.authorsNoteDepth ?? 4,
            message: { role: 'system', content: anCombined, identifier: 'authorsNote' },
        });
    }

    // Build pre-history and post-history buckets around `chatHistory`
    const beforeHistory: PromptMessage[] = [];
    const afterHistory: PromptMessage[] = [];
    let seenChatHistory = false;

    const pushToCurrentBucket = (msg: PromptMessage) => {
        if (!msg.content.trim()) return;
        if (seenChatHistory) {
            afterHistory.push(msg);
        } else {
            beforeHistory.push(msg);
        }
    };

    // Inject plugin `start` items
    for (const inj of extraInjections) {
        if (inj.position === 'start') {
            const text = sub(inj.content);
            if (text.trim()) {
                beforeHistory.push({
                    role: inj.role,
                    content: text,
                    identifier: inj.identifier ?? 'plugin:start',
                });
            }
        }
    }

    const [low, high] = input.wordRange ?? [0, 0];
    let instruction = Number.isInteger(low) && Number.isInteger(high) && low > 0 && low <= high && high <= 0xffffffff
        ? `本次正文目标约 ${Math.ceil((low + high) / 2)} 字，常规范围 ${low}～${high} 字。篇幅要求以此为准。` : '';
    const hfeilong = promptMap.has('hfeilong_length_v1') && Boolean(instruction);
    const target = Math.ceil((low + high) / 2);
    const strategy = [
        '即时互动：像聊天，先回应玩家，再用一句有辨识度的对白或一个动作交还话轮。',
        '沉浸互动：像视觉小说，用一个场景细节、一轮回应和一次情绪转折写成完整片段。',
        '深度叙事：像互动小说，围绕当前事件展开环境、动机与可见后果，不替玩家连续过场。',
    ][target <= 170 ? 0 : target <= 450 ? 1 : 2];
    for (const orderItem of preset.prompt_order) {
        if (!orderItem.enabled) continue;
        let promptItem = promptMap.get(orderItem.identifier);
        const overridden = promptItem?.injection_position !== 1 && !promptItem?.forbid_overrides &&
            (orderItem.identifier === 'main' && character.system_prompt ||
             ['jailbreak', 'postHistoryInstructions'].includes(orderItem.identifier) && character.post_history_instructions);
        if (hfeilong && promptItem) {
            if (orderItem.identifier === 'hfeilong_length_v1') {
                promptItem = { ...promptItem, content: instruction };
                instruction = '';
            } else if (orderItem.identifier === 'hfeilong_reading_v1') {
                const base = promptItem.content.split('本轮表达：')[0].trimEnd();
                promptItem = { ...promptItem, content: base + '\n本轮表达：' + strategy };
            }
        } else if (instruction && !overridden && promptItem && !promptItem.marker && promptItem.content.trim() &&
            (promptItem.content.includes('<length_target>') || /篇幅|字数/.test(promptItem.name))) {
            promptItem = { ...promptItem, content: instruction + '\n' + promptItem.content };
            instruction = '';
        }
        const id = orderItem.identifier;

        // Handle in-chat depth prompts from preset
        if (promptItem && promptItem.injection_position === 1 && !promptItem.marker) {
            const content = sub(promptItem.content);
            if (content.trim()) {
                depthInjections.push({
                    depth: promptItem.injection_depth ?? 4,
                    message: {
                        role: promptItem.role,
                        content,
                        identifier: promptItem.identifier,
                    },
                });
            }
            continue;
        }

        switch (id) {
            case 'main': {
                const rawMain =
                    character.system_prompt && !promptItem?.forbid_overrides
                        ? character.system_prompt
                        : promptItem?.content ?? '';
                pushToCurrentBucket({
                    role: promptItem?.role ?? 'system',
                    content: sub(rawMain),
                    identifier: 'main',
                });
                break;
            }
            case 'worldInfoBefore': {
                const text = sub(joinWorldInfoEntries(activatedWorldInfo.byPosition.before_char));
                pushToCurrentBucket({ role: 'system', content: text, identifier: 'worldInfoBefore' });
                break;
            }
            case 'personaDescription': {
                if (persona?.description?.trim()) {
                    const text = sub(`[User Persona: ${persona.name}]\n${persona.description}`);
                    pushToCurrentBucket({
                        role: 'system',
                        content: text,
                        identifier: 'personaDescription',
                    });
                }
                break;
            }
            case 'charDescription': {
                if (character.description.trim()) {
                    const text = sub(`[Character: ${character.name}]\n${character.description}`);
                    pushToCurrentBucket({
                        role: 'system',
                        content: text,
                        identifier: 'charDescription',
                    });
                }
                break;
            }
            case 'charPersonality': {
                if (character.personality.trim()) {
                    const text = sub(`[Personality]\n${character.personality}`);
                    pushToCurrentBucket({
                        role: 'system',
                        content: text,
                        identifier: 'charPersonality',
                    });
                }
                break;
            }
            case 'scenario': {
                if (character.scenario.trim()) {
                    const text = sub(`[Scenario]\n${character.scenario}`);
                    pushToCurrentBucket({ role: 'system', content: text, identifier: 'scenario' });
                }
                break;
            }
            case 'worldInfoAfter': {
                const text = sub(joinWorldInfoEntries(activatedWorldInfo.byPosition.after_char));
                pushToCurrentBucket({ role: 'system', content: text, identifier: 'worldInfoAfter' });
                break;
            }
            case 'dialogueExamples': {
                if (character.mes_example.trim()) {
                    const text = sub(`[Example Dialogue]\n${character.mes_example}`);
                    pushToCurrentBucket({
                        role: 'system',
                        content: text,
                        identifier: 'dialogueExamples',
                    });
                }
                break;
            }
            case 'chatHistory': {
                // Inject plugin `before_history` items right before history
                for (const inj of extraInjections) {
                    if (inj.position === 'before_history') {
                        const text = sub(inj.content);
                        if (text.trim()) {
                            beforeHistory.push({
                                role: inj.role,
                                content: text,
                                identifier: inj.identifier ?? 'plugin:before_history',
                            });
                        }
                    }
                }
                seenChatHistory = true;
                break;
            }
            case 'jailbreak':
            case 'postHistoryInstructions': {
                const rawPost =
                    character.post_history_instructions && !promptItem?.forbid_overrides
                        ? character.post_history_instructions
                        : promptItem?.content ?? '';
                pushToCurrentBucket({
                    role: promptItem?.role ?? 'system',
                    content: sub(rawPost),
                    identifier: id,
                });
                break;
            }
            default: {
                if (promptItem && !promptItem.marker) {
                    pushToCurrentBucket({
                        role: promptItem.role,
                        content: sub(promptItem.content),
                        identifier: promptItem.identifier,
                    });
                }
                break;
            }
        }
    }

    // If `chatHistory` wasn't in prompt_order, still include plugin `before_history` items before history
    if (!seenChatHistory) {
        for (const inj of extraInjections) {
            if (inj.position === 'before_history') {
                const text = sub(inj.content);
                if (text.trim()) {
                    beforeHistory.push({
                        role: inj.role,
                        content: text,
                        identifier: inj.identifier ?? 'plugin:before_history',
                    });
                }
            }
        }
    }

    // Inject plugin `end` items
    for (const inj of extraInjections) {
        if (inj.position === 'end') {
            const text = sub(inj.content);
            if (text.trim()) {
                afterHistory.push({
                    role: inj.role,
                    content: text,
                    identifier: inj.identifier ?? 'plugin:end',
                });
            }
        }
    }

    if (instruction) afterHistory.push({ role: 'system', content: instruction, identifier: 'luna:wordRange' });

    // Token budget trimming for chat history
    const maxInputTokens = Math.max(256, preset.max_context - preset.max_tokens);
    const fixedTokens =
        beforeHistory.reduce((sum, m) => sum + estimateTokens(m.content) + 4, 0) +
        afterHistory.reduce((sum, m) => sum + estimateTokens(m.content) + 4, 0) +
        depthInjections.reduce((sum, d) => sum + estimateTokens(d.message.content) + 4, 0);

    const historyBudget = Math.max(0, maxInputTokens - fixedTokens);
    const keptHistory: PromptMessage[] = [];
    let historyTokens = 0;

    // Keep newest messages first within budget; always keep at least the newest message
    for (let i = processedHistory.length - 1; i >= 0; i--) {
        const msg = processedHistory[i];
        const msgTokens = estimateTokens(msg.content) + 4;
        if (keptHistory.length === 0 || historyTokens + msgTokens <= historyBudget) {
            keptHistory.unshift(msg);
            historyTokens += msgTokens;
        } else {
            break;
        }
    }

    const trimmedHistoryCount = processedHistory.length - keptHistory.length;

    // Apply in-chat depth injections onto keptHistory
    for (const item of depthInjections) {
        insertAtDepth(keptHistory, item.depth, item.message);
    }

    const promptMessages: PromptMessage[] = [
        ...beforeHistory,
        ...keptHistory,
        ...afterHistory,
    ];

    const estimatedTokens = promptMessages.reduce(
        (sum, m) => sum + estimateTokens(m.content) + 4,
        0,
    );

    const afterCtx: AfterPromptBuildContext = {
        character,
        persona,
        preset,
        promptMessages,
        estimatedTokens,
    };

    if (pluginManager) {
        await pluginManager.runAfterPromptBuild(afterCtx);
    }

    const finalEstimatedTokens = afterCtx.promptMessages.reduce(
        (sum, m) => sum + estimateTokens(m.content) + 4,
        0,
    );

    return {
        messages: afterCtx.promptMessages,
        activatedWorldInfo,
        estimatedTokens: finalEstimatedTokens,
        trimmedHistoryCount,
    };
}
