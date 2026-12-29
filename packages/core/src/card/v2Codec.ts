import type {
    CharacterBookV2,
    CharacterCardV2,
    CharacterCardV2Data,
    LunaCharacter,
} from '../types/index.js';
import {
    asciiToBytes,
    base64DecodeUtf8,
    base64EncodeUtf8,
    bytesToAscii,
    crc32,
    generateId,
} from '../utils/id.js';

const PNG_SIGNATURE = new Uint8Array([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]);

function isPng(bytes: Uint8Array): boolean {
    if (bytes.length < 8) return false;
    for (let i = 0; i < 8; i++) {
        if (bytes[i] !== PNG_SIGNATURE[i]) return false;
    }
    return true;
}

function readUint32BE(bytes: Uint8Array, offset: number): number {
    return (
        ((bytes[offset] << 24) |
            (bytes[offset + 1] << 16) |
            (bytes[offset + 2] << 8) |
            bytes[offset + 3]) >>>
        0
    );
}

function writeUint32BE(target: Uint8Array, offset: number, value: number): void {
    target[offset] = (value >>> 24) & 0xff;
    target[offset + 1] = (value >>> 16) & 0xff;
    target[offset + 2] = (value >>> 8) & 0xff;
    target[offset + 3] = value & 0xff;
}

interface PngChunk {
    type: string;
    data: Uint8Array;
    rawStart: number;
    rawEnd: number;
}

function parsePngChunks(bytes: Uint8Array): PngChunk[] {
    if (!isPng(bytes)) {
        throw new Error('Invalid PNG file: missing PNG signature');
    }

    const chunks: PngChunk[] = [];
    let offset = 8;

    while (offset + 12 <= bytes.length) {
        const length = readUint32BE(bytes, offset);
        const type = bytesToAscii(bytes.subarray(offset + 4, offset + 8));
        const dataStart = offset + 8;
        const dataEnd = dataStart + length;
        const rawEnd = dataEnd + 4; // includes 4-byte CRC

        if (rawEnd > bytes.length) {
            throw new Error(`Truncated PNG chunk "${type}" at offset ${offset}`);
        }

        chunks.push({
            type,
            data: bytes.subarray(dataStart, dataEnd),
            rawStart: offset,
            rawEnd,
        });

        offset = rawEnd;
        if (type === 'IEND') break;
    }

    return chunks;
}

function buildTextChunk(keyword: string, text: string): Uint8Array {
    const keywordBytes = asciiToBytes(keyword);
    const textBytes = asciiToBytes(text);
    const dataLength = keywordBytes.length + 1 + textBytes.length;

    const chunk = new Uint8Array(12 + dataLength);
    writeUint32BE(chunk, 0, dataLength);
    chunk.set(asciiToBytes('tEXt'), 4);
    chunk.set(keywordBytes, 8);
    chunk[8 + keywordBytes.length] = 0; // null separator
    chunk.set(textBytes, 9 + keywordBytes.length);

    const crcInput = chunk.subarray(4, 8 + dataLength);
    writeUint32BE(chunk, 8 + dataLength, crc32(crcInput));
    return chunk;
}

function parseTextChunk(data: Uint8Array): { keyword: string; text: string } | null {
    const sepIdx = data.indexOf(0);
    if (sepIdx <= 0) return null;
    const keyword = bytesToAscii(data.subarray(0, sepIdx));
    const text = bytesToAscii(data.subarray(sepIdx + 1));
    return { keyword, text };
}

function normalizeString(value: unknown, fallback = ''): string {
    return typeof value === 'string' ? value : fallback;
}

function normalizeStringArray(value: unknown): string[] {
    if (!Array.isArray(value)) return [];
    return value.filter((item): item is string => typeof item === 'string');
}

function normalizeRecord(value: unknown): Record<string, unknown> {
    if (value && typeof value === 'object' && !Array.isArray(value)) {
        return { ...(value as Record<string, unknown>) };
    }
    return {};
}

function normalizeCharacterBook(raw: unknown): CharacterBookV2 | undefined {
    if (!raw || typeof raw !== 'object') return undefined;
    const obj = raw as Record<string, unknown>;
    const rawEntries = obj.entries;
    let entriesList: unknown[] = [];
    if (Array.isArray(rawEntries)) {
        entriesList = rawEntries;
    } else if (rawEntries && typeof rawEntries === 'object') {
        entriesList = Object.values(rawEntries as Record<string, unknown>);
    }

    const entries = entriesList
        .filter((e): e is Record<string, unknown> => Boolean(e && typeof e === 'object'))
        .map((e, idx) => ({
            id: (typeof e.id === 'number' || typeof e.id === 'string') ? e.id : idx,
            keys: normalizeStringArray(e.keys ?? e.key),
            secondary_keys: normalizeStringArray(e.secondary_keys ?? e.keysecondary),
            comment: normalizeString(e.comment ?? e.name),
            content: normalizeString(e.content),
            constant: Boolean(e.constant),
            selective: e.selective === undefined ? true : Boolean(e.selective),
            selectiveLogic: (typeof e.selectiveLogic === 'number' && e.selectiveLogic >= 0 && e.selectiveLogic <= 3
                ? e.selectiveLogic
                : 0) as 0 | 1 | 2 | 3,
            insertion_order: typeof e.insertion_order === 'number'
                ? e.insertion_order
                : typeof e.order === 'number'
                    ? e.order
                    : 100,
            order: typeof e.order === 'number'
                ? e.order
                : typeof e.insertion_order === 'number'
                    ? e.insertion_order
                    : 100,
            enabled: e.enabled === undefined ? !e.disable : Boolean(e.enabled),
            position: (e.position as CharacterBookV2['entries'][number]['position']) ?? 'before_char',
            depth: typeof e.depth === 'number' ? e.depth : 4,
            role: (e.role as CharacterBookV2['entries'][number]['role']) ?? 'system',
            probability: typeof e.probability === 'number' ? e.probability : 100,
            case_sensitive: typeof e.case_sensitive === 'boolean' ? e.case_sensitive : undefined,
            match_whole_words: typeof e.match_whole_words === 'boolean' ? e.match_whole_words : undefined,
            prevent_recursion: typeof e.prevent_recursion === 'boolean' ? e.prevent_recursion : undefined,
            exclude_recursion: typeof e.exclude_recursion === 'boolean' ? e.exclude_recursion : undefined,
            scan_depth: typeof e.scan_depth === 'number' ? e.scan_depth : undefined,
            extensions: normalizeRecord(e.extensions),
        }));

    return {
        name: typeof obj.name === 'string' ? obj.name : undefined,
        description: typeof obj.description === 'string' ? obj.description : undefined,
        scan_depth: typeof obj.scan_depth === 'number' ? obj.scan_depth : undefined,
        token_budget: typeof obj.token_budget === 'number' ? obj.token_budget : undefined,
        recursive_scanning: typeof obj.recursive_scanning === 'boolean' ? obj.recursive_scanning : undefined,
        extensions: normalizeRecord(obj.extensions),
        entries,
    };
}

/**
 * Parses a SillyTavern Character Card V1, V2, V3, or LunaCharacter JSON object into a normalized LunaCharacter.
 */
export function parseCharacterJson(json: unknown): LunaCharacter {
    if (!json || typeof json !== 'object') {
        throw new Error('Invalid character JSON: expected an object');
    }

    const raw = json as Record<string, unknown>;
    const isEnvelope =
        (raw.spec === 'chara_card_v2' || raw.spec === 'chara_card_v3' || Boolean(raw.data && typeof raw.data === 'object'));

    const data = (isEnvelope && raw.data && typeof raw.data === 'object'
        ? raw.data
        : raw) as Record<string, unknown>;

    const extensions = normalizeRecord(data.extensions);
    const lunaExt = normalizeRecord(extensions.luna);
    const now = Date.now();

    const name = normalizeString(data.name ?? raw.name, 'Unnamed Character');

    return {
        id: normalizeString(raw.id ?? lunaExt.id) || generateId(),
        name,
        description: normalizeString(data.description),
        personality: normalizeString(data.personality),
        scenario: normalizeString(data.scenario),
        first_mes: normalizeString(data.first_mes),
        mes_example: normalizeString(data.mes_example),
        creator_notes: normalizeString(data.creator_notes ?? data.creatorcomment),
        system_prompt: normalizeString(data.system_prompt),
        post_history_instructions: normalizeString(data.post_history_instructions),
        alternate_greetings: normalizeStringArray(data.alternate_greetings),
        character_book: normalizeCharacterBook(data.character_book),
        tags: normalizeStringArray(data.tags),
        creator: normalizeString(data.creator),
        character_version: normalizeString(data.character_version, '1.0'),
        extensions,
        avatar: normalizeString(raw.avatar ?? lunaExt.avatar),
        cover: normalizeString(raw.cover ?? lunaExt.cover) || undefined,
        category: normalizeString(raw.category ?? lunaExt.category) || undefined,
        tagline: normalizeString(raw.tagline ?? lunaExt.tagline) || undefined,
        createdAt: typeof raw.createdAt === 'number' ? raw.createdAt : now,
        updatedAt: typeof raw.updatedAt === 'number' ? raw.updatedAt : now,
        isBuiltin: typeof raw.isBuiltin === 'boolean' ? raw.isBuiltin : undefined,
        pinned: typeof raw.pinned === 'boolean' ? raw.pinned : undefined,
        worldBookIds: normalizeStringArray(raw.worldBookIds ?? lunaExt.worldBookIds),
    };
}

/**
 * Converts a LunaCharacter into a strictly compliant SillyTavern Character Card V2 envelope.
 */
export function toCharacterCardV2(character: LunaCharacter): CharacterCardV2 {
    const extensions: Record<string, unknown> = {
        ...(character.extensions ?? {}),
    };

    if (character.category || character.tagline || character.worldBookIds?.length) {
        extensions.luna = {
            ...(normalizeRecord(extensions.luna)),
            ...(character.category ? { category: character.category } : {}),
            ...(character.tagline ? { tagline: character.tagline } : {}),
            ...(character.worldBookIds?.length ? { worldBookIds: [...character.worldBookIds] } : {}),
        };
    }

    const data: CharacterCardV2Data = {
        name: character.name,
        description: character.description,
        personality: character.personality,
        scenario: character.scenario,
        first_mes: character.first_mes,
        mes_example: character.mes_example,
        creator_notes: character.creator_notes,
        system_prompt: character.system_prompt,
        post_history_instructions: character.post_history_instructions,
        alternate_greetings: [...(character.alternate_greetings ?? [])],
        ...(character.character_book ? { character_book: character.character_book } : {}),
        tags: [...(character.tags ?? [])],
        creator: character.creator,
        character_version: character.character_version || '1.0',
        extensions,
    };

    return {
        spec: 'chara_card_v2',
        spec_version: '2.0',
        data,
    };
}

/**
 * Parses a SillyTavern Character Card PNG (`tEXt` chunk keyword `ccv3` or `chara`).
 * Prefers `ccv3` if present and valid, otherwise falls back to `chara`.
 */
export function parseCharacterPng(bytes: Uint8Array): LunaCharacter {
    const chunks = parsePngChunks(bytes);
    let charaBase64: string | null = null;
    let ccv3Base64: string | null = null;

    for (const chunk of chunks) {
        if (chunk.type !== 'tEXt') continue;
        const parsed = parseTextChunk(chunk.data);
        if (!parsed) continue;
        const kw = parsed.keyword.toLowerCase();
        if (kw === 'ccv3') {
            ccv3Base64 = parsed.text;
        } else if (kw === 'chara') {
            charaBase64 = parsed.text;
        }
    }

    const encoded = ccv3Base64 ?? charaBase64;
    if (!encoded) {
        throw new Error('PNG does not contain a SillyTavern "chara" or "ccv3" tEXt chunk');
    }

    let decodedJson: unknown;
    try {
        const jsonStr = base64DecodeUtf8(encoded);
        decodedJson = JSON.parse(jsonStr);
    } catch (err) {
        throw new Error(`Failed to decode character card JSON from PNG chunk: ${(err as Error).message}`);
    }

    return parseCharacterJson(decodedJson);
}

/**
 * Injects or replaces the SillyTavern V2 `chara` tEXt chunk (with valid CRC-32)
 * immediately before the PNG `IEND` chunk.
 */
export function exportCharacterPng(pngBytes: Uint8Array, character: LunaCharacter): Uint8Array {
    const chunks = parsePngChunks(pngBytes);
    const v2Card = toCharacterCardV2(character);
    const encodedBase64 = base64EncodeUtf8(JSON.stringify(v2Card));
    const charaChunk = buildTextChunk('chara', encodedBase64);

    const parts: Uint8Array[] = [PNG_SIGNATURE];
    let inserted = false;

    for (const chunk of chunks) {
        if (chunk.type === 'tEXt') {
            const parsed = parseTextChunk(chunk.data);
            if (parsed && (parsed.keyword.toLowerCase() === 'chara' || parsed.keyword.toLowerCase() === 'ccv3')) {
                // Drop existing chara/ccv3 chunk so we replace it cleanly
                continue;
            }
        }

        if (chunk.type === 'IEND' && !inserted) {
            parts.push(charaChunk);
            inserted = true;
        }

        parts.push(pngBytes.subarray(chunk.rawStart, chunk.rawEnd));
    }

    if (!inserted) {
        throw new Error('Invalid PNG file: missing IEND chunk');
    }

    const totalLength = parts.reduce((sum, part) => sum + part.length, 0);
    const output = new Uint8Array(totalLength);
    let offset = 0;
    for (const part of parts) {
        output.set(part, offset);
        offset += part.length;
    }

    return output;
}

function buildPngChunk(type: string, data: Uint8Array): Uint8Array {
    const chunk = new Uint8Array(12 + data.length);
    writeUint32BE(chunk, 0, data.length);
    chunk.set(asciiToBytes(type), 4);
    chunk.set(data, 8);
    writeUint32BE(chunk, 8 + data.length, crc32(chunk.subarray(4, 8 + data.length)));
    return chunk;
}

/**
 * Returns a minimal valid 1x1 transparent RGBA PNG Uint8Array.
 * Useful as a fallback canvas when exporting a character without a PNG avatar.
 */
export function createMinimalPng(): Uint8Array {
    const ihdr = buildPngChunk(
        'IHDR',
        new Uint8Array([0, 0, 0, 1, 0, 0, 0, 1, 8, 6, 0, 0, 0]),
    );
    const idat = buildPngChunk(
        'IDAT',
        new Uint8Array([0x78, 0x9c, 0x63, 0x60, 0x00, 0x02, 0x00, 0x00, 0x05, 0x00, 0x01]),
    );
    const iend = buildPngChunk('IEND', new Uint8Array(0));

    const out = new Uint8Array(PNG_SIGNATURE.length + ihdr.length + idat.length + iend.length);
    let offset = 0;
    for (const part of [PNG_SIGNATURE, ihdr, idat, iend]) {
        out.set(part, offset);
        offset += part.length;
    }
    return out;
}
