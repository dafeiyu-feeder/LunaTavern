use base64::engine::general_purpose::STANDARD;
use base64::Engine;
use futures_util::StreamExt;
use luna_core::card::{export_character_png_b64, parse_character_png_b64};
use luna_core::models::{LunaCharacter, RegexScript, WorldInfoBook};
use luna_core::plugins_helper::{
    extract_html_status, extract_reasoning, HtmlStatusExtraction, ReasoningExtraction,
};
use luna_core::prompt::{build_prompt, PromptBuildInput, PromptBuildResult};
use luna_core::regex_engine::{apply_regex_scripts, RegexApplyOptions};
use luna_core::world_info::{
    activate_world_info, SimpleMessage, WorldInfoActivationOptions, WorldInfoActivationResult,
};
use reqwest::header::{HeaderMap, HeaderName, HeaderValue};
use reqwest::Method;
use serde::{Deserialize, Serialize};
use std::collections::HashMap;
use std::str::FromStr;
use std::sync::OnceLock;
use tauri::{AppHandle, Emitter};

fn http_client() -> &'static reqwest::Client {
    static CLIENT: OnceLock<reqwest::Client> = OnceLock::new();
    CLIENT.get_or_init(|| {
        reqwest::Client::builder()
            .user_agent(format!("LunaTavern-Desktop/{}", luna_core::version()))
            .build()
            .expect("failed to build reqwest client")
    })
}

fn build_headers(map: &HashMap<String, String>) -> Result<HeaderMap, String> {
    let mut headers = HeaderMap::new();
    for (k, v) in map {
        let name = HeaderName::from_str(k.trim())
            .map_err(|e| format!("Invalid header name '{}': {}", k, e))?;
        let value = HeaderValue::from_str(v)
            .map_err(|e| format!("Invalid header value for '{}': {}", k, e))?;
        headers.insert(name, value);
    }
    Ok(headers)
}

// ============================================================================
// Shared luna-core Rust commands
// ============================================================================

#[tauri::command]
fn luna_core_version() -> String {
    luna_core::version().to_string()
}

#[tauri::command]
fn luna_parse_character_png(png_base64: String) -> Result<String, String> {
    let character = parse_character_png_b64(&png_base64).map_err(|e| e.to_string())?;
    serde_json::to_string(&character).map_err(|e| e.to_string())
}

#[tauri::command]
fn luna_export_character_png(
    png_base64: String,
    character_json: String,
) -> Result<String, String> {
    let character: LunaCharacter =
        serde_json::from_str(&character_json).map_err(|e| format!("Invalid character JSON: {}", e))?;
    export_character_png_b64(&png_base64, &character).map_err(|e| e.to_string())
}

#[derive(Debug, Deserialize)]
#[serde(rename_all = "camelCase")]
struct ActivateWorldInfoPayload {
    books: Vec<WorldInfoBook>,
    messages: Vec<SimpleMessage>,
    #[serde(default)]
    options: WorldInfoActivationOptions,
}

#[tauri::command]
fn luna_activate_world_info(
    payload: ActivateWorldInfoPayload,
) -> Result<WorldInfoActivationResult, String> {
    Ok(activate_world_info(
        &payload.books,
        &payload.messages,
        &payload.options,
    ))
}

#[tauri::command]
fn luna_build_prompt(payload: PromptBuildInput) -> Result<PromptBuildResult, String> {
    Ok(build_prompt(&payload))
}

#[derive(Debug, Deserialize)]
#[serde(rename_all = "camelCase")]
struct ApplyRegexPayload {
    text: String,
    scripts: Vec<RegexScript>,
    #[serde(default)]
    options: RegexApplyOptions,
}

#[tauri::command]
fn luna_apply_regex(payload: ApplyRegexPayload) -> Result<String, String> {
    Ok(apply_regex_scripts(
        &payload.text,
        &payload.scripts,
        &payload.options,
    ))
}

#[tauri::command]
fn luna_extract_reasoning(text: String) -> ReasoningExtraction {
    extract_reasoning(&text)
}

#[tauri::command]
fn luna_extract_html_status(text: String) -> HtmlStatusExtraction {
    extract_html_status(&text)
}

// ============================================================================
// CORS-free Rust reqwest HTTP & SSE Streaming commands
// ============================================================================

#[derive(Debug, Deserialize)]
#[serde(rename_all = "camelCase")]
struct LunaHttpRequest {
    url: String,
    #[serde(default = "default_get_method")]
    method: String,
    #[serde(default)]
    headers: HashMap<String, String>,
    #[serde(default)]
    body: Option<String>,
    #[serde(default = "default_response_type")]
    response_type: String,
}

fn default_get_method() -> String {
    "GET".to_string()
}

fn default_response_type() -> String {
    "text".to_string()
}

#[derive(Debug, Serialize)]
#[serde(rename_all = "camelCase")]
struct LunaHttpResponse {
    status: u16,
    headers: HashMap<String, String>,
    body: String,
}

#[tauri::command]
async fn luna_http_request(req: LunaHttpRequest) -> Result<LunaHttpResponse, String> {
    let method = Method::from_str(&req.method.to_uppercase())
        .map_err(|e| format!("Invalid HTTP method '{}': {}", req.method, e))?;
    let headers = build_headers(&req.headers)?;

    let mut builder = http_client().request(method, &req.url).headers(headers);
    if let Some(body) = req.body {
        builder = builder.body(body);
    }

    let response = builder
        .send()
        .await
        .map_err(|e| format!("HTTP request failed: {}", e))?;

    let status = response.status().as_u16();
    let mut resp_headers = HashMap::new();
    for (k, v) in response.headers() {
        if let Ok(val) = v.to_str() {
            resp_headers.insert(k.as_str().to_ascii_lowercase(), val.to_string());
        }
    }

    let body = if req.response_type.eq_ignore_ascii_case("base64") {
        let bytes = response
            .bytes()
            .await
            .map_err(|e| format!("Failed reading response bytes: {}", e))?;
        STANDARD.encode(&bytes)
    } else {
        response
            .text()
            .await
            .map_err(|e| format!("Failed reading response text: {}", e))?
    };

    Ok(LunaHttpResponse {
        status,
        headers: resp_headers,
        body,
    })
}

#[derive(Debug, Deserialize)]
#[serde(rename_all = "camelCase")]
struct LunaHttpStreamRequest {
    request_id: String,
    url: String,
    #[serde(default = "default_post_method")]
    method: String,
    #[serde(default)]
    headers: HashMap<String, String>,
    #[serde(default)]
    body: Option<String>,
}

fn default_post_method() -> String {
    "POST".to_string()
}

#[derive(Debug, Clone, Serialize)]
#[serde(rename_all = "camelCase")]
struct StreamChunkPayload {
    request_id: String,
    chunk: String,
}

#[derive(Debug, Clone, Serialize)]
#[serde(rename_all = "camelCase")]
struct StreamEndPayload {
    request_id: String,
    status: u16,
}

#[derive(Debug, Clone, Serialize)]
#[serde(rename_all = "camelCase")]
struct StreamErrorPayload {
    request_id: String,
    error: String,
}

#[tauri::command]
async fn luna_http_stream_start(
    app: AppHandle,
    req: LunaHttpStreamRequest,
) -> Result<(), String> {
    let method = Method::from_str(&req.method.to_uppercase())
        .map_err(|e| format!("Invalid HTTP method '{}': {}", req.method, e))?;
    let headers = build_headers(&req.headers)?;
    let request_id = req.request_id.clone();

    tauri::async_runtime::spawn(async move {
        let mut builder = http_client().request(method, &req.url).headers(headers);
        if let Some(body) = req.body {
            builder = builder.body(body);
        }

        match builder.send().await {
            Ok(response) => {
                let status = response.status();
                if !status.is_success() {
                    let err_text = response.text().await.unwrap_or_default();
                    let _ = app.emit(
                        "luna-stream-error",
                        StreamErrorPayload {
                            request_id,
                            error: format!("HTTP {}: {}", status.as_u16(), err_text),
                        },
                    );
                    return;
                }

                let mut stream = response.bytes_stream();
                while let Some(item) = stream.next().await {
                    match item {
                        Ok(bytes) => {
                            let chunk = String::from_utf8_lossy(&bytes).into_owned();
                            if !chunk.is_empty() {
                                let _ = app.emit(
                                    "luna-stream-chunk",
                                    StreamChunkPayload {
                                        request_id: request_id.clone(),
                                        chunk,
                                    },
                                );
                            }
                        }
                        Err(err) => {
                            let _ = app.emit(
                                "luna-stream-error",
                                StreamErrorPayload {
                                    request_id: request_id.clone(),
                                    error: format!("Stream read error: {}", err),
                                },
                            );
                            return;
                        }
                    }
                }

                let _ = app.emit(
                    "luna-stream-end",
                    StreamEndPayload {
                        request_id,
                        status: status.as_u16(),
                    },
                );
            }
            Err(err) => {
                let _ = app.emit(
                    "luna-stream-error",
                    StreamErrorPayload {
                        request_id,
                        error: format!("HTTP stream connection failed: {}", err),
                    },
                );
            }
        }
    });

    Ok(())
}

#[cfg_attr(mobile, tauri::mobile_entry_point)]
pub fn run() {
    tauri::Builder::default()
        .plugin(tauri_plugin_shell::init())
        .invoke_handler(tauri::generate_handler![
            luna_core_version,
            luna_parse_character_png,
            luna_export_character_png,
            luna_activate_world_info,
            luna_build_prompt,
            luna_apply_regex,
            luna_extract_reasoning,
            luna_extract_html_status,
            luna_http_request,
            luna_http_stream_start
        ])
        .run(tauri::generate_context!())
        .expect("error while running LunaTavern Tauri application");
}
