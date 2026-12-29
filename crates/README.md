# LunaTavern Rust Core (`crates/`)

Shared cross-platform Rust engine for LunaTavern:

- **`crates/luna-core`**: Pure Rust library with zero GUI dependencies. Used directly by the Tauri v2 Desktop app (`apps/desktop/src-tauri`) and the future Mode 2/3 Rust server (`apps/server`).
- **`crates/luna-ffi`**: C-ABI shared/static library (`libluna_core.so`) exposing `luna-core` to the Flutter Android app (`apps/flutter_app`) via `dart:ffi`.

## Modules in `luna-core`

- `models`: `AppMode`, `CharacterCardV2`, `LunaCharacter`, `WorldInfoBook`, `WorldInfoEntry`, `ChatCompletionPreset`, `PromptItem`, `PromptOrderEntry`, `Persona`, `ChatMessage`, `StoryMemoryEntry`, `RegexScript`, `ConnectionProfile`, `ThemePack`, `PluginManifest`. Serializes in `camelCase` and deserializes both `camelCase` and SillyTavern `snake_case` aliases.
- `card`: Pure Rust SillyTavern V2 PNG (`tEXt` chunk `chara` / `ccv3`, IEEE CRC-32, Base64 UTF-8 JSON, V1/V2/V3 import, V2 PNG export before `IEND`).
- `world_info`: Import/export SillyTavern World Info JSON (`{ entries: { "0": ... } }`, array, `character_book`) and `activate_world_info` (constants, primary/secondary keys, `/regex/flags`, `selectiveLogic` 0..3, case sensitivity, whole words, recursion loop with `prevent_recursion`/`exclude_recursion`, priority ordering, token budget cutoff, position grouping).
- `macros`: `{{char}}`, `{{user}}`, `{{persona}}`, `{{description}}`, `{{personality}}`, `{{scenario}}`, `{{time}}`, `{{date}}`, `{{weekday}}`, `{{lastMessage}}`, `{{lastUserMessage}}`, `{{lastCharMessage}}`, `{{random:...}}`, `{{roll:...}}`, `{{// comment}}`, and custom plugin overrides.
- `regex_engine`: ST Regex script import & execution (`placement`, `markdownOnly`/`promptOnly`, `minDepth`/`maxDepth`, `trimStrings`, `/pattern/flags`, `{{match}}`, `$1..$n`, `substituteRegex`).
- `prompt`: `default_chat_preset`, `import_st_preset_json`, `export_st_preset_json`, and `build_prompt`.
- `plugins_helper`: `extract_reasoning`, `extract_html_status`, and `provider_presets`.

## C-ABI Contract (`libluna_core.so`)

Every function returns a newly allocated UTF-8 JSON string (`{"ok":true,"data":...}` or `{"ok":false,"error":"..."}`) that **must** be freed via `luna_free_string(ptr)`:

- `luna_core_version() -> *mut c_char`
- `luna_parse_character_png_b64(png_base64: *const c_char) -> *mut c_char`
- `luna_export_character_png_b64(png_base64: *const c_char, character_json: *const c_char) -> *mut c_char`
- `luna_parse_character_json(raw_json: *const c_char) -> *mut c_char`
- `luna_import_world_info_json(raw_json: *const c_char, name: *const c_char) -> *mut c_char`
- `luna_activate_world_info(payload_json: *const c_char) -> *mut c_char`
- `luna_apply_macros(text: *const c_char, context_json: *const c_char) -> *mut c_char`
- `luna_apply_regex(payload_json: *const c_char) -> *mut c_char`
- `luna_build_prompt(payload_json: *const c_char) -> *mut c_char`
- `luna_import_preset_json(raw_json: *const c_char, name: *const c_char) -> *mut c_char`
- `luna_extract_reasoning(text: *const c_char) -> *mut c_char`
- `luna_extract_html_status(text: *const c_char) -> *mut c_char`
- `luna_free_string(ptr: *mut c_char)`

## Building & Testing

```sh
cargo test --manifest-path crates/Cargo.toml
cargo build --manifest-path crates/Cargo.toml -p luna-ffi --release
```

Prebuilt stripped Android JNI libraries are placed under `crates/luna-ffi/dist/jniLibs/`:
- `arm64-v8a/libluna_core.so` (`aarch64-linux-android`, API 24+, 16KB page aligned)
- `armeabi-v7a/libluna_core.so` (`armv7-linux-androideabi`, API 24+)
