import { bytesToBase64 } from '../utils/id.js';

export interface HttpRequestOptions {
    url: string;
    method?: 'GET' | 'POST' | 'PUT' | 'DELETE' | 'PATCH';
    headers?: Record<string, string>;
    body?: string;
    responseType?: 'text' | 'base64';
    signal?: AbortSignal;
}

export interface HttpResponse {
    status: number;
    headers: Record<string, string>;
    body: string;
}

export interface HttpStreamOptions {
    url: string;
    method?: 'GET' | 'POST';
    headers?: Record<string, string>;
    body?: string;
    signal?: AbortSignal;
    /** Receives raw text chunks as bytes arrive from the HTTP stream */
    onChunk: (chunk: string) => void;
}

/**
 * Pluggable HTTP & SSE transport abstraction.
 * Browser/Node uses `FetchHttpTransport`; Android Capacitor injects native OkHttp transport
 * to bypass WebView CORS restrictions while supporting true streaming SSE.
 */
export interface IHttpTransport {
    request(options: HttpRequestOptions): Promise<HttpResponse>;
    streamSSE(options: HttpStreamOptions): Promise<{ status: number }>;
}

export interface SSEEvent {
    event?: string;
    data: string;
}

/**
 * Stateful incremental Server-Sent Events parser that safely handles arbitrary
 * chunk splits across UTF-8 / CRLF / LF boundaries.
 */
export function createSSEParser(onEvent: (event: SSEEvent) => void): {
    feed: (chunk: string) => void;
    flush: () => void;
} {
    let buffer = '';
    let currentEvent: string | undefined;
    let dataLines: string[] = [];

    const dispatch = () => {
        if (dataLines.length === 0) {
            currentEvent = undefined;
            return;
        }
        const data = dataLines.join('\n');
        const evt: SSEEvent = currentEvent ? { event: currentEvent, data } : { data };
        currentEvent = undefined;
        dataLines = [];
        onEvent(evt);
    };

    const processLine = (rawLine: string) => {
        const line = rawLine.endsWith('\r') ? rawLine.slice(0, -1) : rawLine;
        if (line === '') {
            dispatch();
            return;
        }
        if (line.startsWith(':')) {
            return; // SSE comment / keep-alive
        }
        const colonIdx = line.indexOf(':');
        const field = colonIdx === -1 ? line : line.slice(0, colonIdx);
        let value = colonIdx === -1 ? '' : line.slice(colonIdx + 1);
        if (value.startsWith(' ')) {
            value = value.slice(1);
        }

        if (field === 'event') {
            currentEvent = value;
        } else if (field === 'data') {
            dataLines.push(value);
        }
    };

    return {
        feed(chunk: string) {
            buffer += chunk;
            let newlineIdx = buffer.indexOf('\n');
            while (newlineIdx !== -1) {
                const line = buffer.slice(0, newlineIdx);
                buffer = buffer.slice(newlineIdx + 1);
                processLine(line);
                newlineIdx = buffer.indexOf('\n');
            }
        },
        flush() {
            if (buffer.length > 0) {
                processLine(buffer);
                buffer = '';
            }
            dispatch();
        },
    };
}

/**
 * Default Web `fetch()` implementation of `IHttpTransport`.
 */
export class FetchHttpTransport implements IHttpTransport {
    async request(options: HttpRequestOptions): Promise<HttpResponse> {
        const response = await fetch(options.url, {
            method: options.method ?? 'GET',
            headers: options.headers,
            body: options.body,
            signal: options.signal,
        });

        const headers: Record<string, string> = {};
        response.headers.forEach((value, key) => {
            headers[key.toLowerCase()] = value;
        });

        let body: string;
        if (options.responseType === 'base64') {
            const buf = await response.arrayBuffer();
            body = bytesToBase64(new Uint8Array(buf));
        } else {
            body = await response.text();
        }

        return {
            status: response.status,
            headers,
            body,
        };
    }

    async streamSSE(options: HttpStreamOptions): Promise<{ status: number }> {
        const response = await fetch(options.url, {
            method: options.method ?? 'POST',
            headers: options.headers,
            body: options.body,
            signal: options.signal,
        });

        if (!response.ok) {
            const errText = await response.text().catch(() => '');
            throw new Error(`HTTP ${response.status}: ${errText || response.statusText}`);
        }

        if (!response.body) {
            const fullText = await response.text();
            if (fullText) options.onChunk(fullText);
            return { status: response.status };
        }

        const reader = response.body.getReader();
        const decoder = new TextDecoder('utf-8');
        try {
            while (true) {
                const { done, value } = await reader.read();
                if (done) break;
                if (value) {
                    const text = decoder.decode(value, { stream: true });
                    if (text) options.onChunk(text);
                }
            }
            const trailing = decoder.decode();
            if (trailing) options.onChunk(trailing);
        } finally {
            reader.releaseLock();
        }

        return { status: response.status };
    }
}

export function createFetchHttpTransport(): IHttpTransport {
    return new FetchHttpTransport();
}
