import type { ExternalPluginManifest, ThemePack } from '../types/index.js';
import { MacroRegistry, createDefaultMacroRegistry } from '../macros/engine.js';
import { ProviderRegistry, createDefaultProviderRegistry } from '../providers/registry.js';
import { applyRegexScripts } from '../regex/engine.js';
import { EventBus } from './eventBus.js';
import type {
    AfterPromptBuildContext,
    AfterPromptBuildHook,
    BeforePromptBuildContext,
    BeforePromptBuildHook,
    LunaPlugin,
    LunaPluginContext,
    MessageHookPayload,
    MessageTransformHook,
    PluginErrorRecord,
    PluginInfoSnapshot,
    PluginSlotName,
    PluginSlotRegistration,
    PluginStorage,
} from './types.js';

interface ManagedPluginEntry {
    plugin: LunaPlugin;
    enabled: boolean;
    settings: Record<string, unknown>;
    storageData: Record<string, unknown>;
    disposables: Array<() => void>;
    lastError?: string;
}

export interface PluginManagerOptions {
    macroRegistry?: MacroRegistry;
    providerRegistry?: ProviderRegistry;
    eventBus?: EventBus;
    onError?: (record: PluginErrorRecord) => void;
}

/**
 * Central plugin runtime with lifecycle management, scoped storage,
 * prompt/message pipeline hooks, UI slot registry, macro/provider/theme extension points,
 * and strict per-plugin error isolation.
 */
export class PluginManager {
    readonly events: EventBus;
    readonly macros: MacroRegistry;
    readonly providers: ProviderRegistry;

    private readonly plugins = new Map<string, ManagedPluginEntry>();
    private readonly slots = new Map<string, PluginSlotRegistration>();
    private readonly themes = new Map<string, ThemePack>();
    private readonly beforePromptHooks: Array<{ pluginId: string; hook: BeforePromptBuildHook }> = [];
    private readonly afterPromptHooks: Array<{ pluginId: string; hook: AfterPromptBuildHook }> = [];
    private readonly beforeSendHooks: Array<{ pluginId: string; hook: MessageTransformHook }> = [];
    private readonly afterReceiveHooks: Array<{ pluginId: string; hook: MessageTransformHook }> = [];
    private readonly displayHooks: Array<{ pluginId: string; hook: MessageTransformHook }> = [];
    private readonly errors: PluginErrorRecord[] = [];
    private readonly onError?: (record: PluginErrorRecord) => void;

    constructor(options: PluginManagerOptions = {}) {
        this.macros = options.macroRegistry ?? createDefaultMacroRegistry();
        this.providers = options.providerRegistry ?? createDefaultProviderRegistry();
        this.onError = options.onError;
        this.events =
            options.eventBus ??
            new EventBus({
                onError: (event, err) => this.recordError('event-bus', `event:${event}`, err),
            });
    }

    private recordError(pluginId: string, phase: string, error: unknown): void {
        const message = error instanceof Error ? error.message : String(error);
        const record: PluginErrorRecord = {
            pluginId,
            phase,
            message,
            timestamp: Date.now(),
        };
        this.errors.push(record);
        const entry = this.plugins.get(pluginId);
        if (entry) {
            entry.lastError = `[${phase}] ${message}`;
        }
        this.onError?.(record);
    }

    private createScopedStorage(entry: ManagedPluginEntry): PluginStorage {
        return {
            get<T = unknown>(key: string): T | undefined {
                return entry.storageData[key] as T | undefined;
            },
            set(key: string, value: unknown): void {
                entry.storageData[key] = value;
            },
            remove(key: string): void {
                delete entry.storageData[key];
            },
            getAll(): Record<string, unknown> {
                return { ...entry.storageData };
            },
        };
    }

    private createPluginContext(entry: ManagedPluginEntry): LunaPluginContext {
        const pluginId = entry.plugin.id;
        const track = (dispose: () => void): (() => void) => {
            let called = false;
            const wrapped = () => {
                if (called) return;
                called = true;
                dispose();
            };
            entry.disposables.push(wrapped);
            return wrapped;
        };

        return {
            pluginId,
            storage: this.createScopedStorage(entry),
            events: this.events,

            getSetting: <T>(key: string, fallback: T): T => {
                if (Object.prototype.hasOwnProperty.call(entry.settings, key)) {
                    return entry.settings[key] as T;
                }
                return fallback;
            },

            setSetting: (key: string, value: unknown): void => {
                entry.settings[key] = value;
                this.events.emitSync('plugin:settings-changed', { pluginId, key, value });
            },

            registerSlot: (slotDef) => {
                const fullKey = `${pluginId}:${slotDef.id}`;
                const registration: PluginSlotRegistration = { ...slotDef, pluginId };
                this.slots.set(fullKey, registration);
                return track(() => {
                    this.slots.delete(fullKey);
                });
            },

            registerMacro: (name, handler) => {
                const dispose = this.macros.register(name, handler);
                return track(dispose);
            },

            registerProvider: (adapter) => {
                const dispose = this.providers.register(adapter);
                return track(dispose);
            },

            registerTheme: (theme) => {
                this.themes.set(theme.id, theme);
                return track(() => {
                    this.themes.delete(theme.id);
                });
            },

            onBeforePromptBuild: (hook) => {
                const item = { pluginId, hook };
                this.beforePromptHooks.push(item);
                return track(() => {
                    const idx = this.beforePromptHooks.indexOf(item);
                    if (idx !== -1) this.beforePromptHooks.splice(idx, 1);
                });
            },

            onAfterPromptBuild: (hook) => {
                const item = { pluginId, hook };
                this.afterPromptHooks.push(item);
                return track(() => {
                    const idx = this.afterPromptHooks.indexOf(item);
                    if (idx !== -1) this.afterPromptHooks.splice(idx, 1);
                });
            },

            onBeforeSend: (hook) => {
                const item = { pluginId, hook };
                this.beforeSendHooks.push(item);
                return track(() => {
                    const idx = this.beforeSendHooks.indexOf(item);
                    if (idx !== -1) this.beforeSendHooks.splice(idx, 1);
                });
            },

            onAfterReceive: (hook) => {
                const item = { pluginId, hook };
                this.afterReceiveHooks.push(item);
                return track(() => {
                    const idx = this.afterReceiveHooks.indexOf(item);
                    if (idx !== -1) this.afterReceiveHooks.splice(idx, 1);
                });
            },

            onDisplayTransform: (hook) => {
                const item = { pluginId, hook };
                this.displayHooks.push(item);
                return track(() => {
                    const idx = this.displayHooks.indexOf(item);
                    if (idx !== -1) this.displayHooks.splice(idx, 1);
                });
            },
        };
    }

    async register(
        plugin: LunaPlugin,
        initialConfig?: { enabled?: boolean; settings?: Record<string, unknown> },
    ): Promise<void> {
        if (this.plugins.has(plugin.id)) {
            await this.unregister(plugin.id);
        }

        const enabled = initialConfig?.enabled ?? plugin.defaultEnabled ?? true;
        const entry: ManagedPluginEntry = {
            plugin,
            enabled: false,
            settings: {
                ...(plugin.defaultSettings ?? {}),
                ...(initialConfig?.settings ?? {}),
            },
            storageData: {},
            disposables: [],
        };

        this.plugins.set(plugin.id, entry);

        if (enabled) {
            await this.enable(plugin.id);
        }
    }

    async enable(pluginId: string): Promise<void> {
        const entry = this.plugins.get(pluginId);
        if (!entry || entry.enabled) return;

        entry.lastError = undefined;
        try {
            const ctx = this.createPluginContext(entry);
            await entry.plugin.setup(ctx);
            entry.enabled = true;
            await this.events.emit('plugin:enabled', { pluginId });
        } catch (err) {
            // Roll back partial registrations on setup failure
            this.cleanupEntryDisposables(entry);
            entry.enabled = false;
            this.recordError(pluginId, 'setup', err);
        }
    }

    async disable(pluginId: string): Promise<void> {
        const entry = this.plugins.get(pluginId);
        if (!entry || !entry.enabled) return;

        try {
            await entry.plugin.teardown?.();
        } catch (err) {
            this.recordError(pluginId, 'teardown', err);
        } finally {
            this.cleanupEntryDisposables(entry);
            entry.enabled = false;
            await this.events.emit('plugin:disabled', { pluginId });
        }
    }

    async unregister(pluginId: string): Promise<void> {
        const entry = this.plugins.get(pluginId);
        if (!entry) return;
        if (entry.enabled) {
            await this.disable(pluginId);
        }
        this.plugins.delete(pluginId);
    }

    private cleanupEntryDisposables(entry: ManagedPluginEntry): void {
        while (entry.disposables.length > 0) {
            const dispose = entry.disposables.pop();
            try {
                dispose?.();
            } catch {
                // Ignore cleanup errors
            }
        }
    }

    updateSettings(pluginId: string, patch: Record<string, unknown>): void {
        const entry = this.plugins.get(pluginId);
        if (!entry) return;
        entry.settings = { ...entry.settings, ...patch };
        this.events.emitSync('plugin:settings-changed', { pluginId, settings: entry.settings });
    }

    listPlugins(): PluginInfoSnapshot[] {
        return Array.from(this.plugins.values()).map((entry) => ({
            id: entry.plugin.id,
            name: entry.plugin.name,
            version: entry.plugin.version,
            description: entry.plugin.description,
            author: entry.plugin.author,
            isBuiltin: Boolean(entry.plugin.isBuiltin),
            enabled: entry.enabled,
            settings: { ...entry.settings },
            lastError: entry.lastError,
        }));
    }

    getSlots(slotName?: PluginSlotName): PluginSlotRegistration[] {
        const list = Array.from(this.slots.values());
        const filtered = slotName ? list.filter((s) => s.slot === slotName) : list;
        return filtered.sort((a, b) => (a.order ?? 100) - (b.order ?? 100));
    }

    getThemes(): ThemePack[] {
        return Array.from(this.themes.values());
    }

    getErrors(): PluginErrorRecord[] {
        return [...this.errors];
    }

    // --- Pipeline Hooks (with per-plugin error isolation) ---

    async runBeforePromptBuild(ctx: BeforePromptBuildContext): Promise<void> {
        for (const { pluginId, hook } of [...this.beforePromptHooks]) {
            try {
                await hook(ctx);
            } catch (err) {
                this.recordError(pluginId, 'beforePromptBuild', err);
            }
        }
    }

    async runAfterPromptBuild(ctx: AfterPromptBuildContext): Promise<void> {
        for (const { pluginId, hook } of [...this.afterPromptHooks]) {
            try {
                await hook(ctx);
            } catch (err) {
                this.recordError(pluginId, 'afterPromptBuild', err);
            }
        }
    }

    async runBeforeSend(payload: MessageHookPayload): Promise<MessageHookPayload> {
        for (const { pluginId, hook } of [...this.beforeSendHooks]) {
            try {
                await hook(payload);
            } catch (err) {
                this.recordError(pluginId, 'beforeSend', err);
            }
        }
        return payload;
    }

    async runAfterReceive(payload: MessageHookPayload): Promise<MessageHookPayload> {
        for (const { pluginId, hook } of [...this.afterReceiveHooks]) {
            try {
                await hook(payload);
            } catch (err) {
                this.recordError(pluginId, 'afterReceive', err);
            }
        }
        return payload;
    }

    async runDisplayTransform(payload: MessageHookPayload): Promise<MessageHookPayload> {
        for (const { pluginId, hook } of [...this.displayHooks]) {
            try {
                await hook(payload);
            } catch (err) {
                this.recordError(pluginId, 'displayTransform', err);
            }
        }
        return payload;
    }
}

/**
 * Loads a user-imported external plugin package (JSON declarative manifest or sandboxed JS code)
 * into a safe, error-isolated `LunaPlugin`.
 */
export function loadExternalPluginPackage(source: string | ExternalPluginManifest): LunaPlugin {
    let manifest: ExternalPluginManifest;
    if (typeof source === 'string') {
        const trimmed = source.trim();
        try {
            manifest = JSON.parse(trimmed) as ExternalPluginManifest;
        } catch (err) {
            throw new Error(`Invalid external plugin JSON: ${(err as Error).message}`);
        }
    } else {
        manifest = source;
    }

    if (!manifest || typeof manifest !== 'object') {
        throw new Error('External plugin manifest must be an object');
    }
    if (!manifest.id || typeof manifest.id !== 'string') {
        throw new Error('External plugin manifest requires a string "id"');
    }
    if (!manifest.name || typeof manifest.name !== 'string') {
        throw new Error('External plugin manifest requires a string "name"');
    }

    return {
        id: manifest.id,
        name: manifest.name,
        version: manifest.version || '1.0.0',
        description: manifest.description || '',
        author: manifest.author,
        isBuiltin: false,
        defaultEnabled: manifest.enabled ?? true,
        setup(ctx: LunaPluginContext) {
            // 1. Declarative custom macros
            if (manifest.macros && typeof manifest.macros === 'object') {
                for (const [macroName, macroValue] of Object.entries(manifest.macros)) {
                    if (typeof macroValue === 'string') {
                        ctx.registerMacro(macroName, () => macroValue);
                    }
                }
            }

            // 2. Declarative prompt injections
            if (Array.isArray(manifest.promptInjections) && manifest.promptInjections.length > 0) {
                ctx.onBeforePromptBuild((promptCtx) => {
                    for (const inj of manifest.promptInjections ?? []) {
                        if (!inj.content) continue;
                        promptCtx.extraInjections.push({
                            role: inj.role ?? 'system',
                            content: inj.content,
                            position: inj.position ?? 'before_history',
                            identifier: `plugin:${manifest.id}`,
                        });
                    }
                });
            }

            // 3. Declarative regex scripts
            if (Array.isArray(manifest.regexScripts) && manifest.regexScripts.length > 0) {
                const scripts = manifest.regexScripts;
                ctx.onDisplayTransform((payload) => {
                    const placement = payload.role === 'user' ? 1 : 2;
                    payload.text = applyRegexScripts(payload.text, scripts, {
                        placement,
                        isDisplay: true,
                        depth: payload.depth,
                        macroContext: payload.macroContext,
                        characterId: payload.character?.id,
                    });
                });
                ctx.onBeforePromptBuild((promptCtx) => {
                    promptCtx.regexScripts.push(...scripts);
                });
            }

            // 4. Declarative themes
            if (Array.isArray(manifest.themes)) {
                for (const theme of manifest.themes) {
                    if (theme && theme.id && theme.cssVariables) {
                        ctx.registerTheme(theme);
                    }
                }
            }

            // 5. Optional sandboxed JS plugin code
            if (typeof manifest.code === 'string' && manifest.code.trim()) {
                if (/\b(?:eval|importScripts)\s*\(|\bnew\s+Function\b/.test(manifest.code)) {
                    throw new Error('Disallowed dynamic code execution inside external plugin');
                }
                // Shadow browser/network globals so user scripts only interact through `ctx`
                const sandboxRunner = new Function(
                    'ctx',
                    'window',
                    'document',
                    'globalThis',
                    'self',
                    'fetch',
                    'XMLHttpRequest',
                    'localStorage',
                    'sessionStorage',
                    'Function',
                    `"use strict";\n${manifest.code}`,
                );
                sandboxRunner(
                    ctx,
                    undefined,
                    undefined,
                    undefined,
                    undefined,
                    undefined,
                    undefined,
                    undefined,
                    undefined,
                    undefined,
                );
            }
        },
    };
}
