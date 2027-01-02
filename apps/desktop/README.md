# Otherlane Desktop

门后街打造的跨平台沉浸式 AI 角色扮演客户端。桌面端采用 **React 19 + TypeScript + Vite + Tailwind CSS** 与 **Tauri v2**，共享 Android 客户端使用的 Rust 核心。

## Architecture

- **pnpm Workspace**: Root `pnpm-workspace.yaml` links `@lunatavern/core` (`packages/core`) and `@lunatavern/desktop` (`apps/desktop`) via `"@lunatavern/core": "workspace:*"`. 包名沿用既有标识，确保本地依赖与现有数据兼容。
- **Shared Rust Core (`crates/luna-core`)**: Tauri v2 commands in `src-tauri/src/lib.rs` delegate directly to `luna-core` for SillyTavern V2 PNG codec, World Info activation, Prompt Building, Regex engine, Reasoning extraction, and HTML status bar parsing.
- **CORS-Free Native HTTP & SSE (`reqwest` + `rustls-tls`)**: `luna_http_request` and `luna_http_stream_start` emit `luna-stream-chunk` / `luna-stream-end` / `luna-stream-error` Tauri events, bridged via `src/bridge/tauriBridge.ts` with automatic browser `fetch` fallback when running in web preview mode.
- **品牌资源**: 桌面启动图标来自仓库根目录 `design/brand/otherlane/desktop/`，应用名称为 Otherlane。

## Commands

```bash
# From repository root:
pnpm install --filter @lunatavern/desktop...

# Build web frontend bundle (dist/):
pnpm --filter @lunatavern/desktop build

# Run Vite dev server (browser preview):
pnpm --filter @lunatavern/desktop dev

# Check Tauri v2 Rust wrapper & shared luna-core:
cargo check --manifest-path apps/desktop/src-tauri/Cargo.toml

# Launch Tauri desktop dev window / build native installer:
pnpm --filter @lunatavern/desktop tauri:dev
pnpm --filter @lunatavern/desktop tauri:build
```
