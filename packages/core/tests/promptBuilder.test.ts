import { readFileSync } from 'node:fs';
import { describe, expect, it } from 'vitest';
import {
    BUILTIN_PLUGINS,
    DEFAULT_CHAT_PRESET,
    PluginManager,
    buildPrompt,
    exportSTPresetJson,
    importSTPresetJson,
    importRegexScripts,
} from '../src/index.js';
import type { ChatMessage, LunaCharacter, Persona, StoryMemoryEntry } from '../src/index.js';

function makeCharacter(): LunaCharacter {
    return {
        id: 'char_linxi',
        name: '林汐',
        description: '赛博霓虹城中的义体黑客少女。',
        personality: '机敏、嘴硬心软。',
        scenario: '雨夜天台，{{char}}正在破解财团终端。',
        first_mes: '「别靠太近，{{user}}，防火墙还在追踪。」',
        mes_example: '{{user}}: 需要帮忙吗？\n{{char}}: 帮我盯住楼梯口。',
        creator_notes: '',
        system_prompt: '',
        post_history_instructions: '',
        alternate_greetings: [],
        character_book: {
            name: 'NeoCity',
            entries: [
                {
                    id: 1,
                    keys: ['防火墙'],
                    content: '星环财团的黑冰防火墙会反噬非法接入者。',
                    enabled: true,
                    position: 'before_char',
                    order: 50,
                },
                {
                    id: 2,
                    keys: ['天台'],
                    content: '天台边缘有一台老式无人机充能站。',
                    enabled: true,
                    position: 'at_depth',
                    depth: 1,
                    role: 'system',
                    order: 60,
                },
            ],
        },
        tags: ['科幻'],
        creator: 'Luna',
        character_version: '1.0',
        extensions: {},
        avatar: './presets/characters/char_linxi.jpg',
        createdAt: 1,
        updatedAt: 1,
        worldBookIds: [],
    };
}

describe('Chat Completion Prompt Builder & Preset Codec', () => {
    it('imports and exports SillyTavern Chat Completion preset JSON with character_id prompt_order', () => {
        const stPreset = {
            name: 'ST RP Preset',
            temperature: 0.9,
            top_p: 0.95,
            openai_max_tokens: 1500,
            openai_max_context: 32000,
            freq_pen: 0.2,
            pres_pen: 0.15,
            stream_openai: true,
            prompts: [
                { identifier: 'main', name: 'Main', role: 'system', content: 'You are {{char}}.' },
                { identifier: 'chatHistory', name: 'History', role: 'system', marker: true, content: '' },
            ],
            prompt_order: [
                {
                    character_id: 100001,
                    order: [
                        { identifier: 'main', enabled: true },
                        { identifier: 'chatHistory', enabled: true },
                    ],
                },
            ],
        };

        const imported = importSTPresetJson(stPreset);
        expect(imported.name).toBe('ST RP Preset');
        expect(imported.max_tokens).toBe(1500);
        expect(imported.max_context).toBe(32000);
        expect(imported.frequency_penalty).toBe(0.2);
        expect(imported.prompt_order).toHaveLength(2);

        const exported = exportSTPresetJson(imported);
        const roundtrip = importSTPresetJson(exported);
        expect(roundtrip.max_tokens).toBe(1500);
        expect(roundtrip.prompt_order.map((p) => p.identifier)).toEqual(['main', 'chatHistory']);
    });

    it('assembles prompts with World Info, Story Memory plugin, Macros, Regex, and plugin hooks', async () => {
        const pm = new PluginManager();
        for (const plugin of BUILTIN_PLUGINS) {
            await pm.register(plugin);
        }

        let afterHookCalled = false;
        await pm.register({
            id: 'test.hook-observer',
            name: 'Hook Observer',
            version: '1.0.0',
            description: 'Verifies before/after prompt hooks',
            setup(ctx) {
                ctx.onBeforePromptBuild((pCtx) => {
                    pCtx.extraInjections.push({
                        role: 'system',
                        position: 'end',
                        identifier: 'test.end-note',
                        content: '[HookEnd for {{char}}]',
                    });
                });
                ctx.onAfterPromptBuild((aCtx) => {
                    afterHookCalled = aCtx.promptMessages.length > 0;
                });
            },
        });

        const character = makeCharacter();
        const persona: Persona = {
            id: 'p1',
            name: '陆川',
            description: '熟悉黑市渠道的赏金猎人。',
            createdAt: 1,
            updatedAt: 1,
        };
        const messages: ChatMessage[] = [
            {
                id: 'm1',
                sessionId: 's1',
                role: 'assistant',
                content: character.first_mes,
                swipes: [character.first_mes],
                swipeId: 0,
                timestamp: 100,
            },
            {
                id: 'm2',
                sessionId: 's1',
                role: 'user',
                content: '我守住天台楼梯口，你专心攻破防火墙。(OOC:测试移除)',
                swipes: ['我守住天台楼梯口，你专心攻破防火墙。(OOC:测试移除)'],
                swipeId: 0,
                timestamp: 200,
            },
        ];
        const memories: StoryMemoryEntry[] = [
            {
                id: 'mem1',
                characterId: character.id,
                title: '初次合作',
                content: '两人在旧港口达成协议，共同窃取星环核心芯片。',
                enabled: true,
                importance: 10,
                createdAt: 10,
                updatedAt: 10,
            },
        ];

        const result = await buildPrompt({
            character,
            persona,
            preset: DEFAULT_CHAT_PRESET,
            messages,
            storyMemories: memories,
            regexScripts: [
                {
                    id: 'rx_ooc',
                    scriptName: 'Drop OOC',
                    findRegex: '/\\(OOC:.*?\\)/g',
                    replaceString: '',
                    trimStrings: [],
                    placement: [1],
                    disabled: false,
                    markdownOnly: false,
                    promptOnly: true,
                    runOnEdit: false,
                    substituteRegex: 0,
                },
            ],
            pluginManager: pm,
        });

        expect(afterHookCalled).toBe(true);
        expect(result.activatedWorldInfo.activated).toHaveLength(2);

        const joined = result.messages.map((m) => m.content).join('\n---\n');
        expect(joined).toContain('林汐');
        expect(joined).toContain('陆川');
        expect(joined).toContain('星环财团的黑冰防火墙');
        expect(joined).toContain('老式无人机充能站');
        expect(joined).toContain('共同窃取星环核心芯片');
        expect(joined).toContain('[HookEnd for 林汐]');
        expect(joined).not.toContain('(OOC:测试移除)');

        // Check depth=1 World Info entry is inserted right before the last user message
        const lastUserIdx = result.messages.findIndex((m) => m.role === 'user');
        expect(result.messages[lastUserIdx - 1].content).toContain('老式无人机充能站');
    });

    it('trims oldest chat history when exceeding max_context budget while preserving newest turn', async () => {
        const character = makeCharacter();
        const messages: ChatMessage[] = Array.from({ length: 12 }, (_, i) => ({
            id: `m_${i}`,
            sessionId: 's1',
            role: i % 2 === 0 ? 'user' : 'assistant',
            content: `Turn ${i}: ` + '这是一段比较长的对话历史记录用于测试上下文裁剪。'.repeat(6),
            swipes: [`Turn ${i}: ` + '这是一段比较长的对话历史记录用于测试上下文裁剪。'.repeat(6)],
            swipeId: 0,
            timestamp: i * 1000,
        }));

        const smallBudgetPreset = {
            ...DEFAULT_CHAT_PRESET,
            max_context: 1200,
            max_tokens: 400,
        };

        const result = await buildPrompt({
            character,
            preset: smallBudgetPreset,
            messages,
        });

        expect(result.trimmedHistoryCount).toBeGreaterThan(0);
        const historyContents = result.messages
            .filter((m) => m.identifier === 'chatHistory')
            .map((m) => m.content);
        expect(historyContents[historyContents.length - 1]).toContain('Turn 11');
        expect(historyContents[0]).not.toContain('Turn 0');
    });
});

it('runs embedded rules last and prepends the length instruction without editing the preset', async () => {
    const extensions = { regex_scripts: [{ findRegex: '/(?<=a)b/g', replaceString: '!', promptOnly: true, markdownOnly: true }], tavern_helper: { scripts: [] } };
    const preset = importSTPresetJson({
        extensions, reasoning_effort: 'low',
        prompts: [{ identifier: 'length', name: '字数', content: 'original' }, { identifier: 'chatHistory', marker: true }],
        prompt_order: [{ identifier: 'length', enabled: true }, { identifier: 'chatHistory', enabled: true }],
    });
    const result = await buildPrompt({
        character: makeCharacter(), preset, wordRange: [100, 201],
        regexScripts: importRegexScripts([{ findRegex: 'x', replaceString: 'ab' }]),
        messages: [{ id: 'm', sessionId: 's', role: 'assistant', content: 'x', swipes: ['x'], swipeId: 0, timestamp: 1 }],
    });
    expect(result.messages.map(m => m.content)).toContain('a!');
    expect(result.messages.some(m => m.content.includes('151 字') && m.content.endsWith('original'))).toBe(true);
    expect(preset.prompts[0].content).toBe('original');
    expect(exportSTPresetJson(preset).reasoning_effort).toBe('low');
    expect(exportSTPresetJson(preset).extensions).toEqual(extensions);
});

it('keeps both hfeilong orders and replaces the medium instruction for custom ranges', async () => {
    const url = new URL('../../../apps/flutter_app/assets/presets/hfeilong.json', import.meta.url);
    const raw = JSON.parse(readFileSync(url, 'utf8'));
    const preset = importSTPresetJson(raw);
    const out = exportSTPresetJson(preset);
    expect(out.prompt_order).toEqual(raw.prompt_order);
    expect(preset.prompts.filter(p => p.identifier.startsWith('hemini_r18')))
        .toEqual(raw.prompts.filter((p: {identifier: string}) => p.identifier.startsWith('hemini_r18')));
    const result = await buildPrompt({character: makeCharacter(), preset, messages: [], wordRange: [100, 201]});
    const text = result.messages.map(m => m.content).join('\n');
    expect(text.match(/本次正文目标/g)).toHaveLength(1);
    expect(text).toContain('151 字');
    expect(text).toContain('即时互动');
    expect(text).not.toContain('180～320');
});
