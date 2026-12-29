# LunaTavern Server API Contract (v1)

This specification defines the REST, Server-Sent Events (SSE), and WebSocket contracts that implement `@lunatavern/core`'s `IDataRepository`, `IGenerationProvider`, and `ISyncProvider` for **Mode 2 (Self-Hosted)** and **Mode 3 (Cloud Community)**.

All request/response payloads use JSON (`application/json; charset=utf-8`) unless otherwise specified (e.g., `image/png` for V2 character card import/export or `text/event-stream` for SSE streaming).

---

## 1. Conventions & Authentication

- **Base Path**: `/api/v1`
- **Authentication Header**: `Authorization: Bearer <access_token>`
- **Client Identification Headers**:
  - `X-Luna-Client-Version: 1.0.0`
  - `X-Luna-Device-Id: <uuid>`
  - `X-Luna-Mode: self-hosted | cloud`
- **Standard Error Envelope**:

```json
{
  "error": {
    "code": "UNAUTHORIZED | NOT_FOUND | VALIDATION_ERROR | CONFLICT | RATE_LIMITED | UPSTREAM_ERROR",
    "message": "Human-readable error description",
    "details": {}
  }
}
```

### Health & Capabilities

`GET /api/v1/health`

```json
{
  "status": "ok",
  "mode": "self-hosted",
  "version": "1.0.0",
  "capabilities": {
    "proxyGeneration": true,
    "imageGeneration": true,
    "deltaSync": true,
    "communityHub": false
  }
}
```

---

## 2. Repository REST Endpoints (`IDataRepository`)

Every entity schema matches the corresponding TypeScript interface in `packages/core/src/types/index.ts`.

### Characters (`LunaCharacter`)
- `GET /api/v1/characters` — List all characters (`LunaCharacter[]`).
- `GET /api/v1/characters/:id` — Fetch a single character.
- `PUT /api/v1/characters/:id` — Create or update a character (`LunaCharacter`).
- `DELETE /api/v1/characters/:id` — Delete a character and optionally cascade chats (`?deleteChats=true`).
- `POST /api/v1/characters/import-png` — `multipart/form-data` (`file`: SillyTavern V2 PNG) -> parsed `LunaCharacter`.
- `GET /api/v1/characters/:id/export-png` — Returns `image/png` with injected V2 `chara` tEXt chunk.

### Chat Sessions & Messages (`ChatSession`, `ChatMessage`)
- `GET /api/v1/chats?characterId=<optional>` — List sessions sorted by `updatedAt DESC`.
- `GET /api/v1/chats/:id` — Fetch single `ChatSession`.
- `PUT /api/v1/chats/:id` — Create or update `ChatSession`.
- `DELETE /api/v1/chats/:id` — Delete session and its messages.
- `GET /api/v1/chats/:sessionId/messages?branchId=<optional>&limit=200&before=<timestamp>` — List `ChatMessage[]`.
- `PUT /api/v1/chats/:sessionId/messages/:messageId` — Upsert single `ChatMessage` (including `swipes`, `swipeId`, `reasoningSwipes`).
- `POST /api/v1/chats/:sessionId/messages/batch` — Upsert `ChatMessage[]`.
- `DELETE /api/v1/chats/:sessionId/messages/:messageId` — Delete message.

### World Info Books, Presets, Personas, Regex, Memories, Profiles, Plugins & Themes
- `GET / PUT / DELETE /api/v1/world-books[/:id]` (`WorldInfoBook`)
- `GET / PUT / DELETE /api/v1/presets[/:id]` (`ChatCompletionPreset`)
- `GET / PUT / DELETE /api/v1/personas[/:id]` (`Persona`)
- `GET / PUT / DELETE /api/v1/regex-scripts[/:id]` (`RegexScript`)
- `GET / PUT / DELETE /api/v1/story-memories[/:id]` (supports `?characterId=&sessionId=`) (`StoryMemoryEntry`)
- `GET / PUT / DELETE /api/v1/connection-profiles[/:id]` (`ConnectionProfile`, `apiKey` masked in GET responses)
- `GET / PUT /api/v1/plugin-configs[/:pluginId]` (`PluginConfigRecord`)
- `GET / PUT / DELETE /api/v1/custom-plugins[/:pluginId]` (`ExternalPluginManifest`)
- `GET / PUT / DELETE /api/v1/themes[/:id]` (`ThemePack`)

### Full Backup Export / Import (`LunaBackupPayload`)
- `GET /api/v1/backup/export` — Downloads complete `LunaBackupPayload` JSON.
- `POST /api/v1/backup/import?merge=true|false` — Restores `LunaBackupPayload` transactionally.

---

## 3. Generation Proxy Endpoints (`IGenerationProvider`)

Allows Mode 2 self-hosted servers or Mode 3 cloud gateways to execute LLM and image generation server-side using the same `@lunatavern/core` provider adapters.

### Streaming Chat Completion (SSE)

`POST /api/v1/generate/chat/stream`

**Request Body** (`ChatGenerationRequest` + `profileId`):
```json
{
  "profileId": "prof_deepseek",
  "messages": [
    { "role": "system", "content": "..." },
    { "role": "user", "content": "..." }
  ],
  "model": "deepseek-reasoner",
  "temperature": 0.85,
  "top_p": 0.92,
  "max_tokens": 1024,
  "stream": true
}
```

**Response**: `Content-Type: text/event-stream; charset=utf-8`

Each SSE event maps directly to `StreamChunk` in `@lunatavern/core`:

```text
event: chunk
data: {"delta":"","reasoningDelta":"思考角色当前的情绪..."}

event: chunk
data: {"delta":"月色落在青石阶上，他微微抬眸。"}

event: done
data: {"delta":"","done":true,"finishReason":"stop","usage":{"promptTokens":1420,"completionTokens":218,"totalTokens":1638}}
```

Error during stream:
```text
event: error
data: {"code":"UPSTREAM_ERROR","message":"Upstream rate limit exceeded"}
```

### Non-Streaming Chat Completion

`POST /api/v1/generate/chat` -> returns `ChatCompletionResult`.

### Model Discovery

`GET /api/v1/generate/models?profileId=<id>` -> returns `ModelInfo[]`.

### Image Generation

`POST /api/v1/generate/image`

**Request Body**: `{ "profileId": "...", ...ImageGenerationRequest }`
**Response**: `ImageGenerationResult[]`.

---

## 4. Sync Endpoints (`ISyncProvider`, Mode 2 & Mode 3)

### Sync Status

`GET /api/v1/sync/status` -> returns `SyncStatus`.

### Delta Sync

`POST /api/v1/sync/delta`

**Request Body**:
```json
{
  "cursor": "2026-12-29T15:00:00.000Z",
  "direction": "both",
  "changes": [
    {
      "entityType": "character | chat | message | worldBook | preset | persona | regexScript | storyMemory | pluginConfig | themePack",
      "entityId": "uuid",
      "operation": "upsert | delete",
      "updatedAt": 1767020400000,
      "payload": {}
    }
  ]
}
```

**Response**:
```json
{
  "nextCursor": "2026-12-29T15:05:12.000Z",
  "pushed": 3,
  "pulled": 5,
  "remoteChanges": [],
  "conflicts": [
    { "entityType": "chat", "entityId": "chat_1", "resolution": "remote" }
  ],
  "syncedAt": 1767020712000
}
```

Conflict resolution defaults to **Last-Write-Wins (LWW)** based on monotonic `updatedAt` timestamps, with message swipes merged by `id` whenever possible.

---

## 5. Community Discovery Hub (Mode 3 Cloud Only)

Implements optional `ISyncProvider` discovery methods:

- `GET /api/v1/community/characters?search=&category=&tags=&sort=trending|newest|popular&page=1&pageSize=20`
  - Returns `{ items: CommunityCardSummary[], total: number, page: number }`.
- `GET /api/v1/community/characters/:cardId`
  - Returns full `LunaCharacter` (with embedded `character_book` & CDN portrait URLs).
- `POST /api/v1/community/characters`
  - Publishes a `LunaCharacter` with `{ character, visibility: "public" | "unlisted" }` -> `{ remoteId, url }`.
- `GET /api/v1/community/plugins` / `GET /api/v1/community/themes` / `GET /api/v1/community/presets`
  - Curated marketplace feeds for community extensions, themes, and presets.

---

## 6. WebSocket Protocol (Real-Time Multi-Device Sync)

**Endpoint**: `wss://<host>/api/v1/ws?token=<access_token>&deviceId=<uuid>`

### Server -> Client Events
```json
{ "type": "sync.entity_changed", "entityType": "message", "entityId": "msg_9", "sessionId": "chat_1", "updatedAt": 1767020712000 }
{ "type": "sync.entity_deleted", "entityType": "chat", "entityId": "chat_2", "updatedAt": 1767020713000 }
{ "type": "pong", "ts": 1767020714000 }
```

### Client -> Server Events
```json
{ "type": "subscribe", "channels": ["user:sync", "session:chat_1"] }
{ "type": "ping", "ts": 1767020714000 }
```

When a device receives `sync.entity_changed`, it triggers an incremental `POST /api/v1/sync/delta` pull to stay consistent across Android phones, tablets, and web browsers.
