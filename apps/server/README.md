# LunaTavern Server Architecture (Mode 2 & Mode 3 Blueprint)

`apps/server` is the future rewritten **Rust** backend for **LunaTavern**, designed to share the exact core engine (`crates/luna-core`) — models, SillyTavern V2 PNG codec, World Info activation, Macro & Regex engines, Prompt Builder, and plugin helpers — alongside:

- **Android (Flagship APK)**: Flutter (Dart) calling `crates/luna-ffi` (`libluna_core.so`) via `dart:ffi`
- **Desktop (Windows / macOS / Linux)**: Tauri v2 (`pnpm` + React + Rust) linking `crates/luna-core` directly
- **Backend (Mode 2 Self-Hosted / Mode 3 Cloud)**: Rust HTTP/WebSocket server linking `crates/luna-core` directly (with `@lunatavern/core` TypeScript parity kept in `packages/core` for browser/WebView fallbacks)

> **Note:** Legacy SillyTavern files at the repository root (`server.js`, `src/`, `public/`) remain untouched for upstream reference. `apps/server` is a clean-slate Rust service designed around LunaTavern's three-mode architecture.

---

## Three-Mode Architecture Overview

LunaTavern clients (`apps/flutter_app` Android, `apps/desktop` Tauri v2, and web clients) program strictly against three interfaces (`IDataRepository`, `IGenerationProvider`, `ISyncProvider`):

| Mode | Name | `IDataRepository` | `IGenerationProvider` | `ISyncProvider` |
| --- | --- | --- | --- | --- |
| **Mode 1** | `local` (Phase 1 APK & Desktop) | On-device local storage (`crates/luna-core` + local JSON/SQLite) | Direct device-to-LLM HTTP/SSE (Dart `HttpClient` / Rust `reqwest`) | Offline no-op |
| **Mode 2** | `self-hosted` | Remote REST + local cache | Optional Rust server-side LLM proxy (protects API keys on LAN/VPS) | Bidirectional delta sync (`syncNow`) |
| **Mode 3** | `cloud` | Managed multi-device cloud store | Managed / BYOK gateway with rate limiting & metering | Cloud sync + Community Character/Preset/Plugin Hub |

Because all domain types (`LunaCharacter`, `WorldInfoBook`, `ChatCompletionPreset`, `ChatSession`, `ChatMessage`, `StoryMemoryEntry`, `RegexScript`, `ConnectionProfile`, `ThemePack`, `PluginManifest`) and prompt pipelines live in `crates/luna-core`, the clients and server share identical behavior across `local`, `self-hosted`, and `cloud` modes without duplicating engine logic.

---

## Recommended Server Stack (Rust)

- **Core Engine**: `luna-core = { path = "../../crates/luna-core" }` (single source of truth for V2 PNG cards, World Info, Macros, Regex, Prompt Builder, Reasoning/HTML helpers).
- **HTTP & WebSocket Framework**: `axum` + `tokio` + `tower-http` (first-class SSE streaming, WebSockets, and zero-overhead concurrency).
- **HTTP Client (LLM Proxy)**: `reqwest` with `rustls-tls` and streaming SSE pass-through.
- **Database**:
  - **Mode 2 (Self-Hosted)**: SQLite (via `sqlx`) for zero-config single-binary / single-container deployment (`docker compose up`).
  - **Mode 3 (Cloud Community)**: PostgreSQL + `pgvector` (semantic memory search) + S3/R2 object storage for V2 PNG character cards and generated images.
- **Auth**:
  - **Mode 2**: Single-user API token / Passkey / JWT issued on login.
  - **Mode 3**: OAuth2 / Passkey / Email OTP + JWT access/refresh tokens + scoped device tokens.

---

## Planned Directory Layout

```text
apps/server/
├── README.md               # This architecture overview
├── API_CONTRACT.md         # Canonical REST, SSE, and WebSocket specification
├── Cargo.toml              # Depends on `luna-core = { path = "../../crates/luna-core" }`
└── src/
    ├── main.rs             # Axum server bootstrap & mode selection (self-hosted | cloud)
    ├── routes/
    │   ├── auth.rs         # Session & token auth
    │   ├── repository.rs   # IDataRepository CRUD & backup endpoints
    │   ├── sync.rs         # ISyncProvider delta sync endpoints
    │   ├── generate.rs     # IGenerationProvider SSE chat & image proxy
    │   └── community.rs    # Mode 3 character/preset/plugin marketplace
    ├── realtime/
    │   └── ws_hub.rs       # Multi-device live sync & generation streaming over WS
    └── storage/
        ├── sqlite_repo.rs  # Mode 2 persistence
        └── pg_repo.rs      # Mode 3 persistence
```

---

## Security & Privacy Guarantees

1. **Zero Secret Leakage**: `ConnectionProfile.apiKey` values in Mode 2/3 are encrypted at rest (AES-256-GCM) and never returned in plaintext once stored (returned masked as `sk-****abcd`).
2. **V2 Card Compatibility**: Uploading a SillyTavern V2 PNG uses `parseCharacterPng()` from `@lunatavern/core` server-side to validate metadata, extract embedded `character_book`, and store the original portrait image cleanly.
3. **Sandboxed Plugin Distribution**: Mode 3 community plugins are validated against `ExternalPluginManifest` and signed before publication; declarative-only plugins are preferred over JS code plugins.
