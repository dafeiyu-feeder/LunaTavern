import {
    base64ToBytes,
    bytesToBase64,
    createFetchHttpTransport,
    exportCharacterPng,
    extractHtmlBlocks,
    extractReasoningSegments,
    generateId,
    parseCharacterPng,
    type ExtractedHtmlResult,
    type ExtractedReasoningResult,
    type HttpRequestOptions,
    type HttpResponse,
    type HttpStreamOptions,
    type IHttpTransport,
    type LunaCharacter,
} from '@lunatavern/core';
import { invoke } from '@tauri-apps/api/core';
import { listen, type UnlistenFn } from '@tauri-apps/api/event';

declare global {
    interface Window {
        __TAURI__?: unknown;
        __TAURI_INTERNALS__?: unknown;
    }
}

export function isTauriRuntime(): boolean {
    if (typeof window === 'undefined') return false;
    return Boolean(window.__TAURI_INTERNALS__ || window.__TAURI__);
}

interface TauriHttpResponse {
    status: number;
    headers: Record<string, string>;
    body: string;
}

interface TauriStreamChunkEvent {
    requestId: string;
    chunk: string;
}

interface TauriStreamEndEvent {
    requestId: string;
    status: number;
}

interface TauriStreamErrorEvent {
    requestId: string;
    error: string;
}

/**
 * CORS-free Tauri v2 HTTP & SSE transport backed by Rust `reqwest` commands
 * (`luna_http_request` and `luna_http_stream_start`).
 */
export class TauriHttpTransport implements IHttpTransport {
    async request(options: HttpRequestOptions): Promise<HttpResponse> {
        if (options.signal?.aborted) {
            throw new DOMException('Request aborted', 'AbortError');
        }
        const res = await invoke<TauriHttpResponse>('luna_http_request', {
            req: {
                url: options.url,
                method: options.method ?? 'GET',
                headers: options.headers ?? {},
                body: options.body ?? null,
                responseType: options.responseType ?? 'text',
            },
        });
        return {
            status: res.status,
            headers: res.headers ?? {},
            body: res.body ?? '',
        };
    }

    async streamSSE(options: HttpStreamOptions): Promise<{ status: number }> {
        if (options.signal?.aborted) {
            throw new DOMException('Stream aborted', 'AbortError');
        }

        const requestId = `stream_${generateId()}`;
        let settled = false;
        let unlistenChunk: UnlistenFn | null = null;
        let unlistenEnd: UnlistenFn | null = null;
        let unlistenError: UnlistenFn | null = null;

        const cleanup = () => {
            unlistenChunk?.();
            unlistenEnd?.();
            unlistenError?.();
            unlistenChunk = null;
            unlistenEnd = null;
            unlistenError = null;
        };

        return new Promise<{ status: number }>(async (resolve, reject) => {
            const onAbort = () => {
                if (settled) return;
                settled = true;
                cleanup();
                reject(new DOMException('Stream aborted', 'AbortError'));
            };
            options.signal?.addEventListener('abort', onAbort, { once: true });

            try {
                unlistenChunk = await listen<TauriStreamChunkEvent>('luna-stream-chunk', (evt) => {
                    if (settled || evt.payload.requestId !== requestId) return;
                    if (evt.payload.chunk) {
                        options.onChunk(evt.payload.chunk);
                    }
                });

                unlistenEnd = await listen<TauriStreamEndEvent>('luna-stream-end', (evt) => {
                    if (settled || evt.payload.requestId !== requestId) return;
                    settled = true;
                    options.signal?.removeEventListener('abort', onAbort);
                    cleanup();
                    resolve({ status: evt.payload.status ?? 200 });
                });

                unlistenError = await listen<TauriStreamErrorEvent>('luna-stream-error', (evt) => {
                    if (settled || evt.payload.requestId !== requestId) return;
                    settled = true;
                    options.signal?.removeEventListener('abort', onAbort);
                    cleanup();
                    reject(new Error(evt.payload.error || 'Tauri HTTP stream failed'));
                });

                await invoke('luna_http_stream_start', {
                    req: {
                        requestId,
                        url: options.url,
                        method: options.method ?? 'POST',
                        headers: options.headers ?? {},
                        body: options.body ?? null,
                    },
                });
            } catch (err) {
                if (!settled) {
                    settled = true;
                    options.signal?.removeEventListener('abort', onAbort);
                    cleanup();
                    reject(err instanceof Error ? err : new Error(String(err)));
                }
            }
        });
    }
}

export function createDesktopHttpTransport(): IHttpTransport {
    if (isTauriRuntime()) {
        return new TauriHttpTransport();
    }
    return createFetchHttpTransport();
}

export interface CoreRuntimeInfo {
    isTauri: boolean;
    engineLabel: string;
    rustCoreVersion?: string;
}

export async function getCoreRuntimeInfo(): Promise<CoreRuntimeInfo> {
    if (isTauriRuntime()) {
        try {
            const version = await invoke<string>('luna_core_version');
            return {
                isTauri: true,
                engineLabel: `Tauri v2 · Rust luna-core v${version}`,
                rustCoreVersion: version,
            };
        } catch {
            return {
                isTauri: true,
                engineLabel: 'Tauri v2 Desktop',
            };
        }
    }
    return {
        isTauri: false,
        engineLabel: 'Web Preview · @lunatavern/core',
    };
}

/**
 * Parses a SillyTavern V2 PNG card via Rust `luna-core` when inside Tauri,
 * falling back cleanly to `@lunatavern/core` TypeScript codec in browser mode.
 */
export async function parseCharacterPngSmart(bytes: Uint8Array): Promise<LunaCharacter> {
    if (isTauriRuntime()) {
        try {
            const pngBase64 = bytesToBase64(bytes);
            const jsonStr = await invoke<string>('luna_parse_character_png', { pngBase64 });
            const parsed = JSON.parse(jsonStr) as LunaCharacter;
            if (parsed && parsed.name) {
                return parsed;
            }
        } catch {
            // Fall through to TypeScript codec
        }
    }
    return parseCharacterPng(bytes);
}

/**
 * Exports a SillyTavern V2 PNG card via Rust `luna-core` when inside Tauri,
 * falling back cleanly to `@lunatavern/core` TypeScript codec in browser mode.
 */
export async function exportCharacterPngSmart(
    pngBytes: Uint8Array,
    character: LunaCharacter,
): Promise<Uint8Array> {
    if (isTauriRuntime()) {
        try {
            const pngBase64 = bytesToBase64(pngBytes);
            const exportedBase64 = await invoke<string>('luna_export_character_png', {
                pngBase64,
                characterJson: JSON.stringify(character),
            });
            return base64ToBytes(exportedBase64);
        } catch {
            // Fall through to TypeScript codec
        }
    }
    return exportCharacterPng(pngBytes, character);
}

export async function extractReasoningSmart(
    text: string,
    reasoningContent?: string,
): Promise<ExtractedReasoningResult> {
    if (isTauriRuntime() && !reasoningContent) {
        try {
            const res = await invoke<{ reasoning?: string | null; content: string }>(
                'luna_extract_reasoning',
                { text },
            );
            if (res && typeof res.content === 'string') {
                return {
                    visibleText: res.content,
                    combinedReasoning: res.reasoning ?? '',
                    segments: res.reasoning
                        ? [{ source: 'think_tag', content: res.reasoning, closed: true }]
                        : [],
                };
            }
        } catch {
            // Fall back to TS parser
        }
    }
    return extractReasoningSegments(text, reasoningContent);
}

export async function extractHtmlStatusSmart(text: string): Promise<ExtractedHtmlResult> {
    if (isTauriRuntime()) {
        try {
            const res = await invoke<{ cleanContent: string; htmlBlocks: string[] }>(
                'luna_extract_html_status',
                { text },
            );
            if (res && Array.isArray(res.htmlBlocks) && res.htmlBlocks.length > 0) {
                return {
                    cleanedText: res.cleanContent,
                    blocks: res.htmlBlocks.map((html, idx) => ({
                        id: `rust_html_${idx}`,
                        kind: 'styled_html',
                        html,
                        placeholder: `[[LUNA_HTML_BLOCK:rust_html_${idx}]]`,
                    })),
                };
            }
        } catch {
            // Fall back to TS extractor
        }
    }
    return extractHtmlBlocks(text);
}
