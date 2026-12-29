import React, { useMemo } from 'react';
import type { HtmlStatusBlock } from '@lunatavern/core';

interface Props {
    block: HtmlStatusBlock;
    allowScripts?: boolean;
}

/**
 * Isolated sandboxed iframe renderer for AI-generated HTML/CSS status bars and HUD panels.
 */
export const HtmlSandboxFrame: React.FC<Props> = ({ block, allowScripts = false }) => {
    const srcDoc = useMemo(() => {
        const extraCss = block.css ? `<style>${block.css}</style>` : '';
        return `<!doctype html>
<html>
<head>
<meta charset="utf-8" />
<style>
  html, body {
    margin: 0;
    padding: 0;
    background: transparent;
    color: #f5f3ff;
    font-family: -apple-system, BlinkMacSystemFont, "PingFang SC", "Inter", sans-serif;
    overflow-x: hidden;
  }
</style>
${extraCss}
</head>
<body>${block.html}</body>
</html>`;
    }, [block.html, block.css]);

    return (
        <div className="my-2 rounded-xl overflow-hidden border border-purple-400/25 bg-black/30">
            <div className="px-3 py-1 text-[10px] uppercase tracking-wider text-purple-200/75 bg-purple-500/10 border-b border-white/10 flex items-center justify-between">
                <span>HTML 状态栏沙箱 · {block.kind}</span>
                <span>sandboxed</span>
            </div>
            <iframe
                title={block.id}
                srcDoc={srcDoc}
                sandbox={allowScripts ? 'allow-scripts' : ''}
                className="w-full min-h-[110px] bg-transparent border-0"
            />
        </div>
    );
};
