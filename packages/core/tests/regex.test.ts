import { describe, expect, it } from 'vitest';
import { applyRegexScripts, importRegexScripts } from '../src/index.js';

describe('SillyTavern Regex Script Engine', () => {
    it('imports ST regex scripts and applies placement, display/prompt scope, trimStrings, and depth filters', () => {
        const scripts = importRegexScripts([
            {
                id: 'r1',
                scriptName: 'Highlight Whisper',
                findRegex: '/\\[whisper:(.*?)\\]/g',
                replaceString: '<em>($1)</em>',
                trimStrings: [],
                placement: [2],
                disabled: false,
                markdownOnly: true,
                promptOnly: false,
                runOnEdit: false,
                substituteRegex: 0,
            },
            {
                id: 'r2',
                scriptName: 'Strip OOC in Prompt',
                findRegex: '/\\(OOC:.*?\\)/gi',
                replaceString: '',
                trimStrings: [],
                placement: [1, 2],
                disabled: false,
                markdownOnly: false,
                promptOnly: true,
                runOnEdit: false,
                substituteRegex: 0,
            },
            {
                id: 'r3',
                scriptName: 'Match & Trim',
                findRegex: '/【.*?】/g',
                replaceString: '「{{match}}」',
                trimStrings: ['【', '】'],
                placement: [2],
                disabled: false,
                markdownOnly: false,
                promptOnly: false,
                runOnEdit: false,
                substituteRegex: 0,
                minDepth: 0,
                maxDepth: 2,
            },
        ]);

        // Display mode (AI output, depth 0): r1 and r3 run, r2 (promptOnly) does NOT run
        const displayOut = applyRegexScripts('你好 [whisper:轻声] 【剑意】 (OOC:keep)', scripts, {
            placement: 2,
            isDisplay: true,
            isPrompt: false,
            depth: 0,
        });
        expect(displayOut).toBe('你好 <em>(轻声)</em> 「剑意」 (OOC:keep)');

        // Prompt mode (AI output, depth 5): r2 runs, r1 (markdownOnly) skipped, r3 (maxDepth 2) skipped
        const promptOut = applyRegexScripts('你好 [whisper:轻声] 【剑意】 (OOC:drop)', scripts, {
            placement: 2,
            isDisplay: false,
            isPrompt: true,
            depth: 5,
        });
        expect(promptOut).toBe('你好 [whisper:轻声] 【剑意】 ');
    });

    it('supports macro substitution in findRegex and replaceString', () => {
        const scripts = importRegexScripts([
            {
                id: 'r_macro',
                scriptName: 'Replace Char Tag',
                findRegex: '/{{char}}/g',
                replaceString: '【{{char}}】',
                trimStrings: [],
                placement: [2],
                disabled: false,
                markdownOnly: false,
                promptOnly: false,
                runOnEdit: false,
                substituteRegex: 2,
            },
        ]);

        const out = applyRegexScripts('沈清河抬眸。', scripts, {
            placement: 2,
            isDisplay: true,
            macroContext: { char: '沈清河' },
        });
        expect(out).toBe('【沈清河】抬眸。');
    });
});
