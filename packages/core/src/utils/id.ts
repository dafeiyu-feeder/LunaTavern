/**
 * Pure runtime utilities with zero Node-only dependencies.
 * Works identically in Android WebView/Capacitor, browsers, Node.js, and Edge runtimes.
 */

const textEncoder = new TextEncoder();
const textDecoder = new TextDecoder('utf-8');

/**
 * Generates a unique UUID v4 string using Web Crypto with a Math.random fallback.
 */
export function generateId(): string {
    const cryptoObj = globalThis.crypto;
    if (cryptoObj && typeof cryptoObj.randomUUID === 'function') {
        return cryptoObj.randomUUID();
    }
    if (cryptoObj && typeof cryptoObj.getRandomValues === 'function') {
        const bytes = new Uint8Array(16);
        cryptoObj.getRandomValues(bytes);
        bytes[6] = (bytes[6] & 0x0f) | 0x40;
        bytes[8] = (bytes[8] & 0x3f) | 0x80;
        const hex = Array.from(bytes, (b) => b.toString(16).padStart(2, '0')).join('');
        return `${hex.slice(0, 8)}-${hex.slice(8, 12)}-${hex.slice(12, 16)}-${hex.slice(16, 20)}-${hex.slice(20)}`;
    }
    return 'xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx'.replace(/[xy]/g, (c) => {
        const r = (Math.random() * 16) | 0;
        const v = c === 'x' ? r : (r & 0x3) | 0x8;
        return v.toString(16);
    });
}

/**
 * Estimates token count for mixed CJK and Latin text without heavy tokenizer tables.
 * CJK characters average ~1.5 tokens/char (or ~0.7-1.2 depending on model); we conservatively
 * count ~1.0 token per CJK char and ~0.25 token per ASCII/Latin char to avoid context overflows.
 */
export function estimateTokens(text: string): number {
    if (!text) return 0;
    let cjkChars = 0;
    let otherChars = 0;
    for (let i = 0; i < text.length; i++) {
        const code = text.charCodeAt(i);
        if (
            (code >= 0x4e00 && code <= 0x9fff) ||
            (code >= 0x3400 && code <= 0x4dbf) ||
            (code >= 0x3000 && code <= 0x303f) ||
            (code >= 0xff00 && code <= 0xffef) ||
            (code >= 0x3040 && code <= 0x30ff) ||
            (code >= 0xac00 && code <= 0xd7af)
        ) {
            cjkChars++;
        } else {
            otherChars++;
        }
    }
    return Math.ceil(cjkChars * 1.0 + otherChars * 0.28);
}

const BASE64_ALPHABET = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/';

/**
 * Encodes a Uint8Array into a standard Base64 string without relying on Node Buffer or btoa stack limits.
 */
export function bytesToBase64(bytes: Uint8Array): string {
    let result = '';
    const len = bytes.length;
    for (let i = 0; i < len; i += 3) {
        const b0 = bytes[i];
        const hasB1 = i + 1 < len;
        const hasB2 = i + 2 < len;
        const b1 = hasB1 ? bytes[i + 1] : 0;
        const b2 = hasB2 ? bytes[i + 2] : 0;

        const triplet = (b0 << 16) | (b1 << 8) | b2;
        result += BASE64_ALPHABET[(triplet >> 18) & 0x3f];
        result += BASE64_ALPHABET[(triplet >> 12) & 0x3f];
        result += hasB1 ? BASE64_ALPHABET[(triplet >> 6) & 0x3f] : '=';
        result += hasB2 ? BASE64_ALPHABET[triplet & 0x3f] : '=';
    }
    return result;
}

const BASE64_LOOKUP = (() => {
    const table = new Int16Array(128).fill(-1);
    for (let i = 0; i < BASE64_ALPHABET.length; i++) {
        table[BASE64_ALPHABET.charCodeAt(i)] = i;
    }
    return table;
})();

/**
 * Decodes a Base64 string (standard or URL-safe, ignoring whitespace) into a Uint8Array.
 */
export function base64ToBytes(base64: string): Uint8Array {
    const cleaned = base64.replace(/[\r\n\s]/g, '').replace(/-/g, '+').replace(/_/g, '/');
    const padLen = cleaned.endsWith('==') ? 2 : cleaned.endsWith('=') ? 1 : 0;
    const effectiveLen = cleaned.length;
    const outLen = Math.floor((effectiveLen * 3) / 4) - padLen;
    const out = new Uint8Array(Math.max(0, outLen));

    let outIdx = 0;
    for (let i = 0; i < effectiveLen; i += 4) {
        const c0 = cleaned.charCodeAt(i);
        const c1 = i + 1 < effectiveLen ? cleaned.charCodeAt(i + 1) : 61;
        const c2 = i + 2 < effectiveLen ? cleaned.charCodeAt(i + 2) : 61;
        const c3 = i + 3 < effectiveLen ? cleaned.charCodeAt(i + 3) : 61;

        const v0 = c0 < 128 ? BASE64_LOOKUP[c0] : -1;
        const v1 = c1 < 128 ? BASE64_LOOKUP[c1] : -1;
        const v2 = c2 === 61 ? 0 : c2 < 128 ? BASE64_LOOKUP[c2] : -1;
        const v3 = c3 === 61 ? 0 : c3 < 128 ? BASE64_LOOKUP[c3] : -1;

        if (v0 < 0 || v1 < 0 || (c2 !== 61 && v2 < 0) || (c3 !== 61 && v3 < 0)) {
            throw new Error('Invalid base64 character encountered');
        }

        const triplet = (v0 << 18) | (v1 << 12) | (v2 << 6) | v3;
        if (outIdx < out.length) out[outIdx++] = (triplet >> 16) & 0xff;
        if (outIdx < out.length) out[outIdx++] = (triplet >> 8) & 0xff;
        if (outIdx < out.length) out[outIdx++] = triplet & 0xff;
    }

    return out;
}

/**
 * Encodes a UTF-8 string to Base64.
 */
export function base64EncodeUtf8(str: string): string {
    return bytesToBase64(textEncoder.encode(str));
}

/**
 * Decodes a Base64 string into UTF-8 text.
 */
export function base64DecodeUtf8(base64: string): string {
    return textDecoder.decode(base64ToBytes(base64));
}

const CRC32_TABLE = (() => {
    const table = new Uint32Array(256);
    for (let n = 0; n < 256; n++) {
        let c = n;
        for (let k = 0; k < 8; k++) {
            c = (c & 1) !== 0 ? 0xedb88320 ^ (c >>> 1) : c >>> 1;
        }
        table[n] = c >>> 0;
    }
    return table;
})();

/**
 * Computes IEEE 802.3 CRC-32 (used by PNG chunks).
 */
export function crc32(bytes: Uint8Array): number {
    let c = 0xffffffff;
    for (let i = 0; i < bytes.length; i++) {
        c = CRC32_TABLE[(c ^ bytes[i]) & 0xff] ^ (c >>> 8);
    }
    return (c ^ 0xffffffff) >>> 0;
}

/**
 * Encodes an ASCII string into Uint8Array.
 */
export function asciiToBytes(str: string): Uint8Array {
    const out = new Uint8Array(str.length);
    for (let i = 0; i < str.length; i++) {
        out[i] = str.charCodeAt(i) & 0xff;
    }
    return out;
}

/**
 * Decodes ASCII/Latin-1 bytes into string.
 */
export function bytesToAscii(bytes: Uint8Array): string {
    let out = '';
    for (let i = 0; i < bytes.length; i++) {
        out += String.fromCharCode(bytes[i]);
    }
    return out;
}
