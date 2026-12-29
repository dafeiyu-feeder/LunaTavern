use std::ffi::{CStr, CString};
use std::os::raw::c_char;

use luna_engine::card::{
    export_character_png_b64, parse_character_json_str, parse_character_png_b64,
};
use luna_engine::macros::{apply_macros, MacroContext};
use luna_engine::models::{RegexScript, WorldInfoBook};
use luna_engine::plugins_helper::{extract_html_status, extract_reasoning};
use luna_engine::prompt::{build_prompt, import_st_preset_json_str, PromptBuildInput};
use luna_engine::regex_engine::{apply_regex_scripts, RegexApplyOptions};
use luna_engine::world_info::{
    activate_world_info, import_world_info_json_str, SimpleMessage, WorldInfoActivationOptions,
};
use serde::{Deserialize, Serialize};
use serde_json::json;

#[derive(Serialize)]
struct OkEnvelope<T: Serialize> {
    ok: bool,
    data: T,
}

#[derive(Serialize)]
struct ErrEnvelope {
    ok: bool,
    error: String,
}

fn to_c_string(s: String) -> *mut c_char {
    // Strip any interior NUL bytes to guarantee CString creation cannot fail.
    let sanitized = if s.as_bytes().contains(&0) {
        s.replace('\0', "")
    } else {
        s
    };
    CString::new(sanitized)
        .expect("sanitized string contains no interior NUL")
        .into_raw()
}

fn ok_json<T: Serialize>(data: T) -> *mut c_char {
    match serde_json::to_string(&OkEnvelope { ok: true, data }) {
        Ok(s) => to_c_string(s),
        Err(e) => err_json(format!("Failed to serialize response: {}", e)),
    }
}

fn err_json(msg: impl Into<String>) -> *mut c_char {
    let payload = serde_json::to_string(&ErrEnvelope {
        ok: false,
        error: msg.into(),
    })
    .unwrap_or_else(|_| r#"{"ok":false,"error":"serialization error"}"#.to_string());
    to_c_string(payload)
}

unsafe fn read_c_str(ptr: *const c_char, field: &str) -> Result<String, String> {
    if ptr.is_null() {
        return Err(format!("Null pointer passed for argument '{}'", field));
    }
    CStr::from_ptr(ptr)
        .to_str()
        .map(|s| s.to_string())
        .map_err(|e| format!("Invalid UTF-8 in argument '{}': {}", field, e))
}

unsafe fn read_opt_c_str(ptr: *const c_char) -> Result<Option<String>, String> {
    if ptr.is_null() {
        return Ok(None);
    }
    let s = CStr::from_ptr(ptr)
        .to_str()
        .map_err(|e| format!("Invalid UTF-8 string: {}", e))?;
    if s.is_empty() {
        Ok(None)
    } else {
        Ok(Some(s.to_string()))
    }
}

#[derive(Deserialize)]
#[serde(rename_all = "camelCase")]
struct ActivateWorldInfoPayload {
    #[serde(default)]
    books: Vec<WorldInfoBook>,
    #[serde(default)]
    messages: Vec<SimpleMessage>,
    #[serde(default)]
    options: Option<WorldInfoActivationOptions>,
    // Also accept flattened option fields for convenience
    #[serde(default, alias = "max_budget_tokens")]
    max_budget_tokens: Option<usize>,
    #[serde(default, alias = "max_recursion_steps")]
    max_recursion_steps: Option<usize>,
    #[serde(default, alias = "default_scan_depth")]
    default_scan_depth: Option<usize>,
    #[serde(default, alias = "default_case_sensitive")]
    default_case_sensitive: Option<bool>,
    #[serde(default, alias = "default_match_whole_words")]
    default_match_whole_words: Option<bool>,
    #[serde(default)]
    seed: Option<u64>,
}

#[derive(Deserialize)]
#[serde(rename_all = "camelCase")]
struct ApplyRegexPayload {
    #[serde(default)]
    text: String,
    #[serde(default)]
    scripts: Vec<RegexScript>,
    #[serde(default)]
    options: Option<RegexApplyOptions>,
    // Also accept flattened option fields for convenience
    #[serde(default)]
    placement: Option<u8>,
    #[serde(default, alias = "is_display")]
    is_display: Option<bool>,
    #[serde(default, alias = "is_prompt")]
    is_prompt: Option<bool>,
    #[serde(default)]
    depth: Option<i64>,
    #[serde(default, alias = "macro_context")]
    macro_context: Option<MacroContext>,
    #[serde(default, alias = "character_id")]
    character_id: Option<String>,
}

/// Returns `{"ok":true,"data":"<version>"}`.
#[no_mangle]
pub extern "C" fn luna_core_version() -> *mut c_char {
    ok_json(luna_engine::version())
}

/// Parses a Base64-encoded SillyTavern V2/V3 Character Card PNG.
#[no_mangle]
pub extern "C" fn luna_parse_character_png_b64(png_base64: *const c_char) -> *mut c_char {
    let b64 = match unsafe { read_c_str(png_base64, "png_base64") } {
        Ok(s) => s,
        Err(e) => return err_json(e),
    };
    match parse_character_png_b64(&b64) {
        Ok(character) => ok_json(character),
        Err(e) => err_json(e.to_string()),
    }
}

/// Embeds a character JSON (LunaCharacter or V2 card) into a Base64-encoded PNG and returns Base64 PNG.
#[no_mangle]
pub extern "C" fn luna_export_character_png_b64(
    png_base64: *const c_char,
    character_json: *const c_char,
) -> *mut c_char {
    let b64 = match unsafe { read_opt_c_str(png_base64) } {
        Ok(opt) => opt.unwrap_or_default(),
        Err(e) => return err_json(e),
    };
    let char_str = match unsafe { read_c_str(character_json, "character_json") } {
        Ok(s) => s,
        Err(e) => return err_json(e),
    };
    let character = match parse_character_json_str(&char_str) {
        Ok(c) => c,
        Err(e) => return err_json(e.to_string()),
    };
    match export_character_png_b64(&b64, &character) {
        Ok(out_b64) => ok_json(out_b64),
        Err(e) => err_json(e.to_string()),
    }
}

/// Parses a SillyTavern V1/V2/V3 or LunaCharacter JSON string into a normalized LunaCharacter.
#[no_mangle]
pub extern "C" fn luna_parse_character_json(raw_json: *const c_char) -> *mut c_char {
    let raw = match unsafe { read_c_str(raw_json, "raw_json") } {
        Ok(s) => s,
        Err(e) => return err_json(e),
    };
    match parse_character_json_str(&raw) {
        Ok(character) => ok_json(character),
        Err(e) => err_json(e.to_string()),
    }
}

/// Imports a SillyTavern World Info JSON string into a normalized WorldInfoBook.
#[no_mangle]
pub extern "C" fn luna_import_world_info_json(
    raw_json: *const c_char,
    name: *const c_char,
) -> *mut c_char {
    let raw = match unsafe { read_c_str(raw_json, "raw_json") } {
        Ok(s) => s,
        Err(e) => return err_json(e),
    };
    let opt_name = match unsafe { read_opt_c_str(name) } {
        Ok(o) => o,
        Err(e) => return err_json(e),
    };
    match import_world_info_json_str(&raw, opt_name.as_deref()) {
        Ok(book) => ok_json(book),
        Err(e) => err_json(e.to_string()),
    }
}

/// Evaluates and activates matching World Info entries across lorebooks.
#[no_mangle]
pub extern "C" fn luna_activate_world_info(payload_json: *const c_char) -> *mut c_char {
    let raw = match unsafe { read_c_str(payload_json, "payload_json") } {
        Ok(s) => s,
        Err(e) => return err_json(e),
    };
    let payload: ActivateWorldInfoPayload = match serde_json::from_str(&raw) {
        Ok(p) => p,
        Err(e) => return err_json(format!("Invalid payload JSON: {}", e)),
    };

    let mut opts = payload.options.unwrap_or_default();
    if opts.max_budget_tokens.is_none() {
        opts.max_budget_tokens = payload.max_budget_tokens;
    }
    if opts.max_recursion_steps.is_none() {
        opts.max_recursion_steps = payload.max_recursion_steps;
    }
    if opts.default_scan_depth.is_none() {
        opts.default_scan_depth = payload.default_scan_depth;
    }
    if opts.default_case_sensitive.is_none() {
        opts.default_case_sensitive = payload.default_case_sensitive;
    }
    if opts.default_match_whole_words.is_none() {
        opts.default_match_whole_words = payload.default_match_whole_words;
    }
    if opts.seed.is_none() {
        opts.seed = payload.seed;
    }

    let result = activate_world_info(&payload.books, &payload.messages, &opts);
    ok_json(result)
}

/// Substitutes SillyTavern macros in `text` using JSON `MacroContext`.
#[no_mangle]
pub extern "C" fn luna_apply_macros(
    text: *const c_char,
    context_json: *const c_char,
) -> *mut c_char {
    let text_str = match unsafe { read_c_str(text, "text") } {
        Ok(s) => s,
        Err(e) => return err_json(e),
    };
    let ctx_str = match unsafe { read_opt_c_str(context_json) } {
        Ok(o) => o,
        Err(e) => return err_json(e),
    };
    let ctx: MacroContext = match ctx_str {
        Some(s) => match serde_json::from_str(&s) {
            Ok(c) => c,
            Err(e) => return err_json(format!("Invalid MacroContext JSON: {}", e)),
        },
        None => MacroContext::default(),
    };
    ok_json(apply_macros(&text_str, &ctx))
}

/// Applies SillyTavern regex scripts to `text`.
#[no_mangle]
pub extern "C" fn luna_apply_regex(payload_json: *const c_char) -> *mut c_char {
    let raw = match unsafe { read_c_str(payload_json, "payload_json") } {
        Ok(s) => s,
        Err(e) => return err_json(e),
    };
    let payload: ApplyRegexPayload = match serde_json::from_str(&raw) {
        Ok(p) => p,
        Err(e) => return err_json(format!("Invalid regex payload JSON: {}", e)),
    };

    let opts = match payload.options {
        Some(o) => o,
        None => RegexApplyOptions {
            placement: payload.placement.unwrap_or(2),
            is_display: payload.is_display.unwrap_or(false),
            is_prompt: payload.is_prompt.unwrap_or(false),
            depth: payload.depth,
            macro_context: payload.macro_context,
            character_id: payload.character_id,
        },
    };

    let output = apply_regex_scripts(&payload.text, &payload.scripts, &opts);
    ok_json(output)
}

/// Assembles Chat Completion prompt messages honoring preset order, World Info, Story Memory, Macros, Regex, and token budget.
#[no_mangle]
pub extern "C" fn luna_build_prompt(payload_json: *const c_char) -> *mut c_char {
    let raw = match unsafe { read_c_str(payload_json, "payload_json") } {
        Ok(s) => s,
        Err(e) => return err_json(e),
    };
    let input: PromptBuildInput = match serde_json::from_str(&raw) {
        Ok(i) => i,
        Err(e) => return err_json(format!("Invalid PromptBuildInput JSON: {}", e)),
    };
    let result = build_prompt(&input);
    ok_json(result)
}

/// Imports a SillyTavern Chat Completion preset JSON string.
#[no_mangle]
pub extern "C" fn luna_import_preset_json(
    raw_json: *const c_char,
    name: *const c_char,
) -> *mut c_char {
    let raw = match unsafe { read_c_str(raw_json, "raw_json") } {
        Ok(s) => s,
        Err(e) => return err_json(e),
    };
    let opt_name = match unsafe { read_opt_c_str(name) } {
        Ok(o) => o,
        Err(e) => return err_json(e),
    };
    match import_st_preset_json_str(&raw, opt_name.as_deref()) {
        Ok(preset) => ok_json(preset),
        Err(e) => err_json(e.to_string()),
    }
}

/// Extracts `<think>` / `<thought>` / `<thinking>` reasoning blocks from text (including unclosed streaming blocks).
#[no_mangle]
pub extern "C" fn luna_extract_reasoning(text: *const c_char) -> *mut c_char {
    let text_str = match unsafe { read_c_str(text, "text") } {
        Ok(s) => s,
        Err(e) => return err_json(e),
    };
    let res = extract_reasoning(&text_str);
    ok_json(json!({
        "reasoning": res.reasoning,
        "content": res.content,
        "closed": res.closed,
    }))
}

/// Extracts HTML/CSS status blocks (` ```html `, `<div ...>`, `<details>`, `<style>`) from text.
#[no_mangle]
pub extern "C" fn luna_extract_html_status(text: *const c_char) -> *mut c_char {
    let text_str = match unsafe { read_c_str(text, "text") } {
        Ok(s) => s,
        Err(e) => return err_json(e),
    };
    let res = extract_html_status(&text_str);
    ok_json(res)
}

/// Frees a UTF-8 C string previously allocated and returned by any `luna_*` FFI function.
#[no_mangle]
pub extern "C" fn luna_free_string(ptr: *mut c_char) {
    if ptr.is_null() {
        return;
    }
    unsafe {
        let _ = CString::from_raw(ptr);
    }
}
