import { describe, expect, it } from 'vitest';
import { createDefaultMacroRegistry, substituteMacros } from '../src/index.js';

describe('Macro Engine & MacroRegistry', () => {
    it('substitutes all built-in macros and strips comment macros', () => {
        const fixedDate = new Date(2026, 11, 29, 9, 5, 0); // Tue 2026-12-29 09:05
        const ctx = {
            char: '沈清河',
            user: '阿月',
            persona: '雪山旅人',
            description: '白衣剑尊',
            personality: '清冷',
            scenario: '月夜竹林',
            lastMessage: '请进。',
            lastUserMessage: '夜深了。',
            lastCharMessage: '请进。',
            now: fixedDate,
            rng: () => 0.5,
        };

        const input =
            '{{// this comment must vanish}}' +
            'Char={{char}}, User={{user}}, Persona={{persona}}, Desc={{description}}, ' +
            'Pers={{personality}}, Scen={{scenario}}, Date={{date}}, Time={{time}}, Day={{weekday}}, ' +
            'Last={{lastMessage}}, LastU={{lastUserMessage}}, LastC={{lastCharMessage}}, ' +
            'Pick={{random:雪,月,花}}, Roll={{roll:2d6+3}}';

        const output = substituteMacros(input, ctx);
        expect(output).toBe(
            'Char=沈清河, User=阿月, Persona=雪山旅人, Desc=白衣剑尊, ' +
                'Pers=清冷, Scen=月夜竹林, Date=2026-12-29, Time=09:05, Day=Tuesday, ' +
                'Last=请进。, LastU=夜深了。, LastC=请进。, ' +
                'Pick=月, Roll=11',
        );
    });

    it('supports custom plugin macros via MacroRegistry', () => {
        const registry = createDefaultMacroRegistry();
        const dispose = registry.register('weather', (_ctx, arg) => `晴朗(${arg ?? '默认'})`);

        expect(substituteMacros('今日天气：{{weather:雪峰}}', { char: '沈清河' }, registry)).toBe(
            '今日天气：晴朗(雪峰)',
        );

        dispose();
        expect(substituteMacros('今日天气：{{weather:雪峰}}', { char: '沈清河' }, registry)).toBe(
            '今日天气：{{weather:雪峰}}',
        );
    });
});
