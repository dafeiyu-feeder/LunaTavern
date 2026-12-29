import { describe, expect, it } from 'vitest';
import {
    activateWorldInfo,
    exportWorldInfoJson,
    importWorldInfoJson,
} from '../src/index.js';
import type { WorldInfoBook } from '../src/index.js';

describe('World Info / Lorebook Engine', () => {
    it('imports and exports SillyTavern object-map Lorebook JSON', () => {
        const stRaw = {
            name: 'Cyberpunk Lore',
            entries: {
                '0': {
                    uid: 0,
                    key: ['Arasaka', '/cyberdeck/i'],
                    keysecondary: ['netrunner'],
                    comment: 'MegaCorp',
                    content: 'Arasaka controls the orbital elevators.',
                    constant: false,
                    selective: true,
                    selectiveLogic: 0,
                    order: 50,
                    position: 0,
                    disable: false,
                    depth: 4,
                    role: 0,
                    probability: 100,
                },
                '1': {
                    uid: 1,
                    key: [],
                    comment: 'Global World Rule',
                    content: 'Rain never stops in Neo-Shanghai.',
                    constant: true,
                    order: 10,
                    position: 1,
                    disable: false,
                },
            },
        };

        const book = importWorldInfoJson(stRaw);
        expect(book.name).toBe('Cyberpunk Lore');
        expect(book.entries).toHaveLength(2);
        expect(book.entries[0].position).toBe('before_char');
        expect(book.entries[1].position).toBe('after_char');
        expect(book.entries[1].constant).toBe(true);

        const exported = exportWorldInfoJson(book);
        const reimported = importWorldInfoJson(exported);
        expect(reimported.entries).toHaveLength(2);
        expect(reimported.entries[0].keys).toEqual(['Arasaka', '/cyberdeck/i']);
        expect(reimported.entries[1].constant).toBe(true);
    });

    it('supports constant entries, regex keys, case sensitivity, whole words, and all selectiveLogic modes (0..3)', () => {
        const book: WorldInfoBook = {
            id: 'wb_logic',
            name: 'Logic Test',
            entries: [
                {
                    id: 'const',
                    keys: [],
                    secondary_keys: [],
                    comment: 'Constant',
                    content: 'Constant lore.',
                    enabled: true,
                    constant: true,
                    selective: false,
                    selectiveLogic: 0,
                    order: 1,
                    position: 'before_char',
                    depth: 4,
                    role: 'system',
                    probability: 100,
                },
                {
                    id: 'regex_and_any',
                    keys: ['/dragon\\s+fire/i'],
                    secondary_keys: ['ice', 'flame'],
                    comment: 'AND_ANY',
                    content: 'Dragon fire lore.',
                    enabled: true,
                    constant: false,
                    selective: true,
                    selectiveLogic: 0, // AND_ANY
                    order: 10,
                    position: 'after_char',
                    depth: 4,
                    role: 'system',
                    probability: 100,
                },
                {
                    id: 'not_any',
                    keys: ['sword'],
                    secondary_keys: ['broken'],
                    comment: 'NOT_ANY',
                    content: 'Pristine sword.',
                    enabled: true,
                    constant: false,
                    selective: true,
                    selectiveLogic: 2, // NOT_ANY
                    order: 20,
                    position: 'at_depth',
                    depth: 2,
                    role: 'system',
                    probability: 100,
                },
                {
                    id: 'and_all',
                    keys: ['ritual'],
                    secondary_keys: ['moon', 'blood'],
                    comment: 'AND_ALL',
                    content: 'Blood moon ritual.',
                    enabled: true,
                    constant: false,
                    selective: true,
                    selectiveLogic: 3, // AND_ALL
                    order: 30,
                    position: 'before_an',
                    depth: 4,
                    role: 'system',
                    probability: 100,
                },
                {
                    id: 'whole_word_case',
                    keys: ['Cat'],
                    secondary_keys: [],
                    comment: 'Whole word + Case sensitive',
                    content: 'Feline lore.',
                    enabled: true,
                    constant: false,
                    selective: false,
                    selectiveLogic: 0,
                    order: 40,
                    position: 'after_an',
                    depth: 4,
                    role: 'system',
                    probability: 100,
                    case_sensitive: true,
                    match_whole_words: true,
                },
            ],
        };

        const res = activateWorldInfo([book], [
            { role: 'user', content: 'The DRAGON   FIRE burned with flame! My sword is sharp. Ritual under moon and blood. Catastrophe!' },
        ]);

        const ids = res.activated.map((e) => e.id);
        expect(ids).toContain('const');
        expect(ids).toContain('regex_and_any');
        expect(ids).toContain('not_any');
        expect(ids).toContain('and_all');
        // "Catastrophe" should NOT match whole-word "Cat"
        expect(ids).not.toContain('whole_word_case');

        expect(res.byPosition.before_char.map((e) => e.id)).toEqual(['const']);
        expect(res.byPosition.after_char.map((e) => e.id)).toEqual(['regex_and_any']);
        expect(res.byPosition.at_depth.map((e) => e.id)).toEqual(['not_any']);
        expect(res.byPosition.before_an.map((e) => e.id)).toEqual(['and_all']);
    });

    it('handles recursive activation while honoring prevent_recursion and exclude_recursion', () => {
        const book: WorldInfoBook = {
            id: 'wb_rec',
            name: 'Recursion Test',
            recursive_scanning: true,
            entries: [
                {
                    id: 'entry_a',
                    keys: ['寒霜剑'],
                    secondary_keys: [],
                    comment: 'A',
                    content: '寒霜剑源自玄冰秘境。',
                    enabled: true,
                    constant: false,
                    selective: false,
                    selectiveLogic: 0,
                    order: 10,
                    position: 'before_char',
                    depth: 4,
                    role: 'system',
                    probability: 100,
                },
                {
                    id: 'entry_b',
                    keys: ['玄冰秘境'],
                    secondary_keys: [],
                    comment: 'B (triggered by A, prevents further recursion)',
                    content: '玄冰秘境深处藏着太古阵法。',
                    enabled: true,
                    constant: false,
                    selective: false,
                    selectiveLogic: 0,
                    order: 20,
                    position: 'before_char',
                    depth: 4,
                    role: 'system',
                    probability: 100,
                    prevent_recursion: true,
                },
                {
                    id: 'entry_c',
                    keys: ['太古阵法'],
                    secondary_keys: [],
                    comment: 'C (should NOT trigger because B has prevent_recursion)',
                    content: '太古阵法说明。',
                    enabled: true,
                    constant: false,
                    selective: false,
                    selectiveLogic: 0,
                    order: 30,
                    position: 'before_char',
                    depth: 4,
                    role: 'system',
                    probability: 100,
                },
                {
                    id: 'entry_excluded',
                    keys: ['玄冰秘境'],
                    secondary_keys: [],
                    comment: 'Excluded from recursion',
                    content: '不应被递归激活。',
                    enabled: true,
                    constant: false,
                    selective: false,
                    selectiveLogic: 0,
                    order: 40,
                    position: 'before_char',
                    depth: 4,
                    role: 'system',
                    probability: 100,
                    exclude_recursion: true,
                },
            ],
        };

        const result = activateWorldInfo([book], [{ role: 'user', content: '你拔出了寒霜剑。' }]);
        expect(result.activated.map((e) => e.id)).toEqual(['entry_a', 'entry_b']);
    });

    it('enforces token budget cutoff favoring higher-order entries', () => {
        const book: WorldInfoBook = {
            id: 'wb_budget',
            name: 'Budget Test',
            entries: [
                {
                    id: 'low_priority',
                    keys: ['trigger'],
                    secondary_keys: [],
                    comment: 'Low',
                    content: '低优先级设定内容'.repeat(10),
                    enabled: true,
                    constant: false,
                    selective: false,
                    selectiveLogic: 0,
                    order: 10,
                    position: 'before_char',
                    depth: 4,
                    role: 'system',
                    probability: 100,
                },
                {
                    id: 'high_priority',
                    keys: ['trigger'],
                    secondary_keys: [],
                    comment: 'High',
                    content: '高优先级短内容',
                    enabled: true,
                    constant: false,
                    selective: false,
                    selectiveLogic: 0,
                    order: 200,
                    position: 'before_char',
                    depth: 4,
                    role: 'system',
                    probability: 100,
                },
            ],
        };

        const res = activateWorldInfo([book], [{ role: 'user', content: 'trigger' }], {
            maxBudgetTokens: 20,
        });
        expect(res.activated.map((e) => e.id)).toEqual(['high_priority']);
        expect(res.budgetTrimmedCount).toBe(1);
    });
});
