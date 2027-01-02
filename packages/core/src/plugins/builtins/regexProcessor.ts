import { OFFICIAL_CREATOR } from '../../brand.js';
import { applyRegexScripts } from '../../regex/engine.js';
import type { LunaPlugin } from '../types.js';

/**
 * Built-in plugin: `luna.regex-processor`
 * Applies SillyTavern-compatible Regex scripts on user input, AI display output, and prompt hooks.
 */
export const regexProcessorPlugin: LunaPlugin = {
    id: 'luna.regex-processor',
    name: '正则美化引擎 (Regex Processor)',
    version: '1.0.0',
    description: '兼容 SillyTavern 正则脚本，支持在消息显示、用户输入和提示词构建阶段自动替换文本。',
    author: OFFICIAL_CREATOR,
    isBuiltin: true,
    defaultEnabled: true,
    defaultSettings: {
        applyToDisplay: true,
        applyToPrompt: true,
    },
    setup(ctx) {
        ctx.onBeforeSend((payload) => {
            if (!ctx.getSetting('applyToPrompt', true)) return;
            const scripts = payload.regexScripts ?? [];
            if (scripts.length === 0) return;

            payload.text = applyRegexScripts(payload.text, scripts, {
                placement: 1,
                isPrompt: true,
                isDisplay: false,
                depth: payload.depth ?? 0,
                macroContext: payload.macroContext,
                characterId: payload.character?.id,
            });
            payload.metadata.regexApplied = true;
        });

        ctx.onDisplayTransform((payload) => {
            if (!ctx.getSetting('applyToDisplay', true)) return;
            const scripts = payload.regexScripts ?? [];
            if (scripts.length === 0) return;

            const placement = payload.role === 'user' ? 1 : 2;
            payload.text = applyRegexScripts(payload.text, scripts, {
                placement,
                isDisplay: true,
                isPrompt: false,
                depth: payload.depth,
                macroContext: payload.macroContext,
                characterId: payload.character?.id,
            });
            payload.metadata.regexApplied = true;
        });
    },
};
