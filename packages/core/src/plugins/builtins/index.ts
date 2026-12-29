import { reasoningFoldPlugin } from './reasoningFold.js';
import { regexProcessorPlugin } from './regexProcessor.js';
import { htmlStatusBarPlugin } from './htmlStatusBar.js';
import { storyMemoryPlugin } from './storyMemory.js';
import { replyInspirationPlugin } from './replyInspiration.js';
import type { LunaPlugin } from '../types.js';

export * from './reasoningFold.js';
export * from './regexProcessor.js';
export * from './htmlStatusBar.js';
export * from './storyMemory.js';
export * from './replyInspiration.js';

/**
 * All 5 standard built-in LunaTavern plugins.
 */
export const BUILTIN_PLUGINS: LunaPlugin[] = [
    reasoningFoldPlugin,
    regexProcessorPlugin,
    htmlStatusBarPlugin,
    storyMemoryPlugin,
    replyInspirationPlugin,
];
