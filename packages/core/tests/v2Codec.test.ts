import { describe, expect, it } from 'vitest';
import {
    createMinimalPng,
    crc32,
    exportCharacterPng,
    parseCharacterJson,
    parseCharacterPng,
    toCharacterCardV2,
} from '../src/index.js';
import type { LunaCharacter } from '../src/index.js';

function makeSampleCharacter(): LunaCharacter {
    return {
        id: 'char_shenqinghe',
        name: '沈清河',
        description: '雪峰之巅的清冷剑尊，白衣银纹，手持寒霜剑。',
        personality: '清冷克制，外冷内热，重诺守信。',
        scenario: '月夜雪竹林，{{user}}误入剑尊闭关之地。',
        first_mes: '风雪骤停，他收剑回鞘，眸光清寒地望向{{user}}：「深夜至此，所为何事？」',
        mes_example: '<START>\n{{user}}: 剑尊可愿指点一二？\n{{char}}: 拔剑。',
        creator_notes: '古风仙侠测试角色卡',
        system_prompt: '保持古风雅致文风。',
        post_history_instructions: '以沈清河的口吻继续描写。',
        alternate_greetings: [
            '茶香袅袅，他在竹轩中抬头望你一眼。',
            '「外头风大，进来避雪吧。」',
        ],
        character_book: {
            name: '雪峰剑宗设定集',
            scan_depth: 5,
            token_budget: 1024,
            entries: [
                {
                    id: 1,
                    keys: ['寒霜剑', '佩剑'],
                    secondary_keys: [],
                    comment: '佩剑设定',
                    content: '寒霜剑乃千年玄冰所铸，出鞘时百步飘雪。',
                    constant: false,
                    selective: true,
                    selectiveLogic: 0,
                    order: 100,
                    enabled: true,
                    position: 'before_char',
                    depth: 4,
                    role: 'system',
                    probability: 100,
                },
            ],
        },
        tags: ['古风', '仙侠', '清冷'],
        creator: 'LunaTeam',
        character_version: '2.1',
        extensions: { customFlag: true },
        avatar: './presets/characters/char_shenqinghe.jpg',
        cover: './presets/characters/char_shenqinghe.jpg',
        category: '古风',
        tagline: '雪峰孤月，一剑霜寒十四州',
        createdAt: 1700000000000,
        updatedAt: 1700000000000,
        isBuiltin: true,
        pinned: true,
        worldBookIds: ['wb_1'],
    };
}

describe('SillyTavern V2 Character Card PNG & JSON Codec', () => {
    it('exports and parses a V2 PNG roundtrip with UTF-8 Chinese text, character_book, and alternate_greetings', () => {
        const basePng = createMinimalPng();
        const original = makeSampleCharacter();

        const exportedPng = exportCharacterPng(basePng, original);
        expect(exportedPng.length).toBeGreaterThan(basePng.length);

        // Verify valid PNG CRC32 on every chunk in the exported file
        let offset = 8;
        let sawCharaChunk = false;
        let sawIend = false;
        while (offset + 12 <= exportedPng.length) {
            const len =
                ((exportedPng[offset] << 24) |
                    (exportedPng[offset + 1] << 16) |
                    (exportedPng[offset + 2] << 8) |
                    exportedPng[offset + 3]) >>>
                0;
            const type = String.fromCharCode(
                exportedPng[offset + 4],
                exportedPng[offset + 5],
                exportedPng[offset + 6],
                exportedPng[offset + 7],
            );
            const expectedCrc =
                ((exportedPng[offset + 8 + len] << 24) |
                    (exportedPng[offset + 9 + len] << 16) |
                    (exportedPng[offset + 10 + len] << 8) |
                    exportedPng[offset + 11 + len]) >>>
                0;
            const actualCrc = crc32(exportedPng.subarray(offset + 4, offset + 8 + len));
            expect(actualCrc).toBe(expectedCrc);

            if (type === 'tEXt') sawCharaChunk = true;
            if (type === 'IEND') sawIend = true;
            offset += 12 + len;
        }
        expect(sawCharaChunk).toBe(true);
        expect(sawIend).toBe(true);

        const parsed = parseCharacterPng(exportedPng);
        expect(parsed.name).toBe('沈清河');
        expect(parsed.description).toBe(original.description);
        expect(parsed.personality).toBe(original.personality);
        expect(parsed.alternate_greetings).toEqual(original.alternate_greetings);
        expect(parsed.character_book?.name).toBe('雪峰剑宗设定集');
        expect(parsed.character_book?.entries).toHaveLength(1);
        expect(parsed.character_book?.entries[0].keys).toEqual(['寒霜剑', '佩剑']);
        expect(parsed.category).toBe('古风');
        expect(parsed.tagline).toBe(original.tagline);
        expect(parsed.worldBookIds).toEqual(['wb_1']);
        expect(parsed.extensions.customFlag).toBe(true);
    });

    it('replaces existing chara chunk cleanly when re-exporting an already tagged PNG', () => {
        const basePng = createMinimalPng();
        const char1 = makeSampleCharacter();
        const firstPng = exportCharacterPng(basePng, char1);

        const char2: LunaCharacter = {
            ...char1,
            name: '林汐 (Zero-7)',
            tagline: '霓虹雨夜里的义体黑客',
        };
        const secondPng = exportCharacterPng(firstPng, char2);

        const parsed = parseCharacterPng(secondPng);
        expect(parsed.name).toBe('林汐 (Zero-7)');
        expect(parsed.tagline).toBe('霓虹雨夜里的义体黑客');
    });

    it('supports parsing legacy V1 flat character JSON and converting to V2 envelope', () => {
        const v1 = {
            name: 'Legacy Hero',
            description: 'A brave traveler',
            personality: 'Kind',
            scenario: 'Tavern',
            first_mes: 'Hello!',
            mes_example: '',
        };

        const parsed = parseCharacterJson(v1);
        expect(parsed.name).toBe('Legacy Hero');
        expect(parsed.description).toBe('A brave traveler');

        const v2 = toCharacterCardV2(parsed);
        expect(v2.spec).toBe('chara_card_v2');
        expect(v2.spec_version).toBe('2.0');
        expect(v2.data.name).toBe('Legacy Hero');
    });

    it('throws helpful error when PNG has no chara chunk', () => {
        expect(() => parseCharacterPng(createMinimalPng())).toThrow(/chara/i);
    });
});
