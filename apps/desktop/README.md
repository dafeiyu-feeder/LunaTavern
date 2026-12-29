# LunaTavern Desktop (Tauri v2 + pnpm + Rust `luna-core`)

Cross-platform desktop client for **LunaTavern**, built with **pnpm**, **React 19 + TypeScript + Vite + Tailwind CSS**, and **Tauri v2**, directly sharing the pure Rust core engine (`crates/luna-core`) used by the Flutter Android APK and future Rust backend.

## Architecture

- **pnpm Workspace**: Root `pnpm-workspace.yaml` links `@lunatavern/core` (`packages/core`) and `@lunatavern/desktop` (`apps/desktop`) via `"@lunatavern/core": "workspace:*"`.
- **Shared Rust Core (`crates/luna-core`)**: Tauri v2 commands in `src-tauri/src/lib.rs` delegate directly to `luna-core` for SillyTavern V2 PNG codec, World Info activation, Prompt Building, Regex engine, Reasoning extraction, and HTML status bar parsing.
- **CORS-Free Native HTTP & SSE (`reqwest` + `rustls-tls`)**: `luna_http_request` and `luna_http_stream_start` emit `luna-stream-chunk` / `luna-stream-end` / `luna-stream-error` Tauri events, bridged via `src/bridge/tauriBridge.ts` with automatic browser `fetch` fallback when running in web preview mode.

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
