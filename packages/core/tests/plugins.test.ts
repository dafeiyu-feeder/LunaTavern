import { describe, expect, it } from 'vitest';
import {
    BUILTIN_PLUGINS,
    PluginManager,
    buildInspirationPrompt,
    buildSummaryPrompt,
    extractHtmlBlocks,
    extractReasoningSegments,
    htmlStatusBarPlugin,
    loadExternalPluginPackage,
    parseInspirationReplies,
    reasoningFoldPlugin,
    regexProcessorPlugin,
    replyInspirationPlugin,
    storyMemoryPlugin,
    substituteMacros,
} from '../src/index.js';
import type { LunaCharacter } from '../src/index.js';

const MOCK_CHAR: LunaCharacter = {
    id: 'c1',
    name: '塞拉菲娜',
    description: '银发血族女伯爵',
    personality: '优雅神秘',
    scenario: '哥特教堂露台',
    first_mes: '血月之下，欢迎赴约。',
    mes_example: '',
    creator_notes: '',
    system_prompt: '',
    post_history_instructions: '',
    alternate_greetings: [],
    tags: ['奇幻'],
    creator: 'Luna',
    character_version: '1.0',
    extensions: {},
    avatar: '',
    createdAt: 1,
    updatedAt: 1,
    worldBookIds: [],
};

describe('PluginManager, External Plugins & 5 Built-in Plugins', () => {
    it('isolates failing plugins without breaking other plugins', async () => {
        const pm = new PluginManager();

        await pm.register({
            id: 'bad.plugin',
            name: 'Faulty Plugin',
            version: '1.0.0',
            description: 'Throws in displayTransform',
            setup(ctx) {
                ctx.onDisplayTransform(() => {
                    throw new Error('boom!');
                });
            },
        });

        await pm.register({
            id: 'good.plugin',
            name: 'Good Plugin',
            version: '1.0.0',
            description: 'Appends marker',
            setup(ctx) {
                ctx.onDisplayTransform((payload) => {
                    payload.text += ' [ok]';
                });
            },
        });

        const result = await pm.runDisplayTransform({
            role: 'assistant',
            text: 'Hello',
            metadata: {},
        });

        expect(result.text).toBe('Hello [ok]');
        expect(pm.getErrors()).toHaveLength(1);
        expect(pm.getErrors()[0].pluginId).toBe('bad.plugin');
    });

    it('loads external JSON declarative & sandboxed JS plugins safely', async () => {
        const pm = new PluginManager();

        const externalJson = JSON.stringify({
            id: 'user.custom-pack',
            name: 'Custom RP Pack',
            version: '1.2.0',
            macros: {
                guild: '星月酒馆',
            },
            themes: [
                {
                    id: 'theme-crimson',
                    name: 'Crimson Moon',
                    base: 'dark',
                    cssVariables: { '--luna-accent': '#dc2626' },
                },
            ],
            code: `
                // window and fetch must be shadowed as undefined inside sandbox
                if (typeof window !== 'undefined' || typeof fetch !== 'undefined') {
                    throw new Error('Sandbox escape detected');
                }
                ctx.storage.set('initialized', true);
                ctx.onDisplayTransform((payload) => {
                    payload.metadata.sandboxTag = ctx.storage.get('initialized');
                });
            `,
        });

        const plugin = loadExternalPluginPackage(externalJson);
        await pm.register(plugin);

        expect(substituteMacros('欢迎来到{{guild}}', {}, pm.macros)).toBe('欢迎来到星月酒馆');
        expect(pm.getThemes().map((t) => t.id)).toContain('theme-crimson');

        const display = await pm.runDisplayTransform({
            role: 'assistant',
            text: '测试',
            metadata: {},
        });
        expect(display.metadata.sandboxTag).toBe(true);

        // Disabling cleanly removes macro & theme
        await pm.disable('user.custom-pack');
        expect(pm.getThemes()).toHaveLength(0);
        expect(substituteMacros('{{guild}}', {}, pm.macros)).toBe('{{guild}}');
    });

    it('verifies Built-in #1 reasoningFoldPlugin (luna.reasoning-fold)', async () => {
        const pm = new PluginManager();
        await pm.register(reasoningFoldPlugin);

        const transformed = await pm.runDisplayTransform({
            role: 'assistant',
            text: '<think>分析血月氛围</think>\n她轻举红酒杯望向你。',
            reasoning: '来自 reasoning_content 的思考',
            metadata: {},
        });

        expect(transformed.text).toBe('她轻举红酒杯望向你。');
        const segments = transformed.metadata.reasoningSegments as ReturnType<
            typeof extractReasoningSegments
        >['segments'];
        expect(segments).toHaveLength(2);
        expect(segments[0].source).toBe('reasoning_content');
        expect(segments[1].source).toBe('think_tag');
        expect(segments[1].content).toBe('分析血月氛围');
    });

    it('verifies Built-in #2 regexProcessorPlugin (luna.regex-processor)', async () => {
        const pm = new PluginManager();
        await pm.register(regexProcessorPlugin);

        const display = await pm.runDisplayTransform({
            role: 'assistant',
            text: '血月升起 [sfx:风声]',
            regexScripts: [
                {
                    id: 'rx1',
                    scriptName: 'Format SFX',
                    findRegex: '/\\[sfx:(.*?)\\]/g',
                    replaceString: '*($1)*',
                    trimStrings: [],
                    placement: [2],
                    disabled: false,
                    markdownOnly: true,
                    promptOnly: false,
                    runOnEdit: false,
                    substituteRegex: 0,
                },
            ],
            metadata: {},
        });

        expect(display.text).toBe('血月升起 *(风声)*');
        expect(display.metadata.regexApplied).toBe(true);
    });

    it('verifies Built-in #3 htmlStatusBarPlugin (luna.html-status-bar)', async () => {
        const pm = new PluginManager();
        await pm.register(htmlStatusBarPlugin);

        const sample =
            '夜风微凉。\n```html\n<style>.bar{color:#fff}</style><div class="bar">好感度: 75</div>\n```\n<details><summary>状态</summary>月相：满月</details>';

        const direct = extractHtmlBlocks(sample);
        expect(direct.blocks).toHaveLength(2);
        expect(direct.blocks[0].css).toContain('.bar{color:#fff}');
        expect(direct.blocks[0].html).toContain('好感度: 75');
        expect(direct.blocks[1].kind).toBe('details_block');

        const transformed = await pm.runDisplayTransform({
            role: 'assistant',
            text: sample,
            metadata: {},
        });
        expect(htmlStatusBarPlugin.defaultEnabled).toBe(false);
        expect(transformed.metadata.htmlBlocks).toBeUndefined();
        expect(transformed.text).toBe(sample);
    });

    it('verifies Built-in #4 storyMemoryPlugin (luna.story-memory)', async () => {
        const pm = new PluginManager();
        await pm.register(storyMemoryPlugin);

        const drawerSlots = pm.getSlots('chat-drawer');
        expect(drawerSlots.some((s) => s.id === 'story-memory-panel')).toBe(true);

        const summaryPrompt = buildSummaryPrompt(
            [
                {
                    id: 'm1',
                    sessionId: 's1',
                    role: 'user',
                    content: '我答应在午夜前帮你寻回猩红徽章。',
                    swipes: ['我答应在午夜前帮你寻回猩红徽章。'],
                    swipeId: 0,
                    timestamp: 1,
                },
            ],
            MOCK_CHAR,
        );
        expect(summaryPrompt).toHaveLength(2);
        expect(summaryPrompt[1].content).toContain('猩红徽章');
    });

    it('verifies Built-in #5 replyInspirationPlugin (luna.reply-inspiration)', async () => {
        const pm = new PluginManager();
        await pm.register(replyInspirationPlugin);

        const toolbarSlots = pm.getSlots('chat-toolbar');
        expect(toolbarSlots.some((s) => s.id === 'reply-inspiration-btn')).toBe(true);

        const prompt = buildInspirationPrompt(MOCK_CHAR, undefined, []);
        expect(prompt).toHaveLength(2);
        expect(prompt[1].content).toContain('塞拉菲娜');

        const parsedJson = parseInspirationReplies('```json\n["轻声回应她", "试探她的真实目的", "举杯邀月"]\n```');
        expect(parsedJson).toEqual(['轻声回应她', '试探她的真实目的', '举杯邀月']);

        const parsedList = parseInspirationReplies('1. 微微颔首\n2. 询问徽章下落\n3. 笑着转移话题');
        expect(parsedList).toEqual(['微微颔首', '询问徽章下落', '笑着转移话题']);

        expect(BUILTIN_PLUGINS).toHaveLength(5);
    });
});
