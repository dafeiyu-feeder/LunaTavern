/**
 * SillyTavern-compatible Macro Engine with extensible MacroRegistry for plugins.
 */

export interface MacroContext {
    char?: string;
    user?: string;
    persona?: string;
    description?: string;
    personality?: string;
    scenario?: string;
    lastMessage?: string;
    lastUserMessage?: string;
    lastCharMessage?: string;
    /** Optional fixed date for deterministic time/date/weekday tests */
    now?: Date;
    /** Optional RNG [0, 1) for deterministic random/roll tests */
    rng?: () => number;
    /** Arbitrary extra variables available to custom plugin macros */
    variables?: Record<string, string>;
}

export type MacroHandler = (ctx: MacroContext, arg?: string) => string;

export class MacroRegistry {
    private readonly handlers = new Map<string, MacroHandler>();

    register(name: string, handler: MacroHandler): () => void {
        const key = name.trim().toLowerCase();
        this.handlers.set(key, handler);
        return () => {
            if (this.handlers.get(key) === handler) {
                this.handlers.delete(key);
            }
        };
    }

    unregister(name: string): void {
        this.handlers.delete(name.trim().toLowerCase());
    }

    has(name: string): boolean {
        return this.handlers.has(name.trim().toLowerCase());
    }

    get(name: string): MacroHandler | undefined {
        return this.handlers.get(name.trim().toLowerCase());
    }

    listNames(): string[] {
        return Array.from(this.handlers.keys());
    }

    clone(): MacroRegistry {
        const copy = new MacroRegistry();
        for (const [key, handler] of this.handlers.entries()) {
            copy.handlers.set(key, handler);
        }
        return copy;
    }
}

const WEEKDAYS = ['Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'];

function formatTime(date: Date): string {
    const hh = String(date.getHours()).padStart(2, '0');
    const mm = String(date.getMinutes()).padStart(2, '0');
    return `${hh}:${mm}`;
}

function formatDate(date: Date): string {
    const yyyy = date.getFullYear();
    const mm = String(date.getMonth() + 1).padStart(2, '0');
    const dd = String(date.getDate()).padStart(2, '0');
    return `${yyyy}-${mm}-${dd}`;
}

function evaluateDiceRoll(expression: string, rng: () => number): string {
    const trimmed = expression.trim();
    // Matches formats like d20, 2d6, 1d100+5, 3d8-2
    const match = /^(\d*)d(\d+)([+-]\d+)?$/i.exec(trimmed);
    if (!match) {
        const max = Number.parseInt(trimmed, 10);
        if (Number.isFinite(max) && max > 0) {
            return String(Math.floor(rng() * max) + 1);
        }
        return '';
    }

    const count = Math.min(100, Math.max(1, match[1] ? Number.parseInt(match[1], 10) : 1));
    const sides = Math.max(1, Number.parseInt(match[2], 10));
    const modifier = match[3] ? Number.parseInt(match[3], 10) : 0;

    let total = 0;
    for (let i = 0; i < count; i++) {
        total += Math.floor(rng() * sides) + 1;
    }
    return String(total + modifier);
}

function evaluateRandomChoice(arg: string, rng: () => number): string {
    if (!arg) return '';
    const delimiter = arg.includes('::') ? '::' : ',';
    const items = arg.split(delimiter).map((s) => s.trim());
    if (items.length === 0) return '';
    const idx = Math.min(items.length - 1, Math.floor(rng() * items.length));
    return items[idx] ?? '';
}

/**
 * Creates a MacroRegistry pre-populated with standard SillyTavern macros.
 */
export function createDefaultMacroRegistry(): MacroRegistry {
    const registry = new MacroRegistry();

    registry.register('char', (ctx) => ctx.char ?? '');
    registry.register('user', (ctx) => ctx.user ?? 'User');
    registry.register('persona', (ctx) => ctx.persona ?? '');
    registry.register('description', (ctx) => ctx.description ?? '');
    registry.register('personality', (ctx) => ctx.personality ?? '');
    registry.register('scenario', (ctx) => ctx.scenario ?? '');
    registry.register('time', (ctx) => formatTime(ctx.now ?? new Date()));
    registry.register('date', (ctx) => formatDate(ctx.now ?? new Date()));
    registry.register('weekday', (ctx) => WEEKDAYS[(ctx.now ?? new Date()).getDay()]);
    registry.register('lastmessage', (ctx) => ctx.lastMessage ?? '');
    registry.register('lastusermessage', (ctx) => ctx.lastUserMessage ?? '');
    registry.register('lastcharmessage', (ctx) => ctx.lastCharMessage ?? '');
    registry.register('random', (ctx, arg) => evaluateRandomChoice(arg ?? '', ctx.rng ?? Math.random));
    registry.register('roll', (ctx, arg) => evaluateDiceRoll(arg ?? 'd20', ctx.rng ?? Math.random));

    return registry;
}

const DEFAULT_REGISTRY = createDefaultMacroRegistry();

/**
 * Substitutes all recognized `{{...}}` macros and strips `{{// comments}}`.
 */
export function substituteMacros(
    text: string,
    ctx: MacroContext,
    registry: MacroRegistry = DEFAULT_REGISTRY,
): string {
    if (!text || !text.includes('{{')) return text;

    // 1. Strip comment macros {{// ...}}
    let output = text.replace(/\{\{\s*\/\/[\s\S]*?\}\}/g, '');

    // 2. Replace parameterized and simple macros {{name}} / {{name:arg}} / {{name::arg}}
    output = output.replace(/\{\{([^{}]+?)\}\}/g, (fullMatch, rawInner: string) => {
        const inner = rawInner.trim();
        if (!inner) return fullMatch;

        // Check for :: or : separator
        let name = inner;
        let arg: string | undefined;

        const doubleColonIdx = inner.indexOf('::');
        const singleColonIdx = inner.indexOf(':');

        if (doubleColonIdx !== -1 && (singleColonIdx === -1 || doubleColonIdx <= singleColonIdx)) {
            name = inner.slice(0, doubleColonIdx).trim();
            arg = inner.slice(doubleColonIdx + 2);
        } else if (singleColonIdx !== -1) {
            name = inner.slice(0, singleColonIdx).trim();
            arg = inner.slice(singleColonIdx + 1);
        }

        const handler = registry.get(name);
        if (handler) {
            return handler(ctx, arg);
        }

        // Check dynamic variables map if provided
        if (ctx.variables && Object.prototype.hasOwnProperty.call(ctx.variables, name)) {
            return ctx.variables[name];
        }

        return fullMatch;
    });

    return output;
}
