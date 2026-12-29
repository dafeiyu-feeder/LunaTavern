/**
 * Lightweight typed EventBus with per-listener error isolation.
 */

export type EventListener<T = unknown> = (payload: T) => void | Promise<void>;

export class EventBus {
    private readonly listeners = new Map<string, Set<EventListener>>();
    private readonly onError?: (event: string, error: unknown) => void;

    constructor(options?: { onError?: (event: string, error: unknown) => void }) {
        this.onError = options?.onError;
    }

    on<T = unknown>(event: string, listener: EventListener<T>): () => void {
        let set = this.listeners.get(event);
        if (!set) {
            set = new Set();
            this.listeners.set(event, set);
        }
        const wrapped = listener as EventListener;
        set.add(wrapped);
        return () => this.off(event, wrapped);
    }

    once<T = unknown>(event: string, listener: EventListener<T>): () => void {
        const off = this.on<T>(event, (payload) => {
            off();
            return listener(payload);
        });
        return off;
    }

    off<T = unknown>(event: string, listener: EventListener<T>): void {
        const set = this.listeners.get(event);
        if (!set) return;
        set.delete(listener as EventListener);
        if (set.size === 0) {
            this.listeners.delete(event);
        }
    }

    async emit<T = unknown>(event: string, payload: T): Promise<void> {
        const set = this.listeners.get(event);
        if (!set || set.size === 0) return;

        for (const listener of Array.from(set)) {
            try {
                await listener(payload);
            } catch (err) {
                if (this.onError) {
                    this.onError(event, err);
                }
            }
        }
    }

    emitSync<T = unknown>(event: string, payload: T): void {
        const set = this.listeners.get(event);
        if (!set || set.size === 0) return;

        for (const listener of Array.from(set)) {
            try {
                void listener(payload);
            } catch (err) {
                if (this.onError) {
                    this.onError(event, err);
                }
            }
        }
    }

    listenerCount(event: string): number {
        return this.listeners.get(event)?.size ?? 0;
    }

    clear(event?: string): void {
        if (event) {
            this.listeners.delete(event);
        } else {
            this.listeners.clear();
        }
    }
}
