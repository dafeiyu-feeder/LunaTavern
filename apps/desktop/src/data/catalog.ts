import type { LunaCharacter } from '@lunatavern/core';
import { SEED_CHARACTERS } from './seedCharacters';

// Match only the unedited bundled records from 89ce3ee81.
const legacy: Record<string, string> = {
    'char_shenqinghe': 'bdda16832604fa839e6cf0e35f09413063af4d3230f158c28c8c5fd9a1bddc95',
    'char_linxi': '51f3f175f60885d4c9669572c3a3f89e009c361f04c0b5f443155570b60521f2',
    'char_guyan': '370b8051d18918557f4c0a6743918858ea9f9f3807026e2146edff71b44ac98f',
    'char_seraphina': 'b85d87022c53f9f0886de25168eca81415a8d51e54402f0630d804797f94df85',
    'char_suxiaonuan': '24402f2833b4d71a03452b4496140b4eba656ffa0a3a8ec79ffcdf56f89938aa',
    'char_luochen': '8265d1632080b2887901d44b5142463a462db76544e26cc98f73634d238eddbc',
};

export function retired(c: LunaCharacter) {
    return c.isBuiltin && Object.hasOwn(legacy, c.id) && !SEED_CHARACTERS.some(s => s.id === c.id);
}

export async function catalogCharacter(c: LunaCharacter): Promise<LunaCharacter> {
    if (!c.isBuiltin || !Object.hasOwn(legacy, c.id)) return c;
    const seed = SEED_CHARACTERS.find(s => s.id === c.id) as LunaCharacter | undefined;
    const { pinned, updatedAt, ...fields } = c;
    if (seed && JSON.stringify({ ...seed, pinned, updatedAt }) === JSON.stringify(c)) return c;
    if (seed && c.creator === 'LunaTavern 官方精选') {
        const previous = { ...seed, pinned, updatedAt, creator: c.creator };
        if (JSON.stringify(previous) === JSON.stringify(c)) return { ...seed, pinned, updatedAt };
    }
    const bytes = new TextEncoder().encode(JSON.stringify(fields));
    const digest = new Uint8Array(await crypto.subtle.digest('SHA-256', bytes));
    const hash = Array.from(digest, b => b.toString(16).padStart(2, '0')).join('');
    if (hash !== legacy[c.id]) return { ...c, isBuiltin: false };
    return seed ? { ...seed, pinned, updatedAt } : c;
}
