use regex::Regex;
use serde::{Deserialize, Serialize};
use std::sync::OnceLock;

#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct ReasoningExtraction {
    pub reasoning: Option<String>,
    pub content: String,
    pub closed: bool,
}

#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct HtmlStatusExtraction {
    pub clean_content: String,
    pub html_blocks: Vec<String>,
}

#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct ProviderPreset {
    pub key: String,
    pub name: String,
    pub provider: String,
    pub base_url: String,
    pub default_model: String,
    pub suggested_models: Vec<String>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub supports_image_gen: Option<bool>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub default_image_model: Option<String>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub api_key_placeholder: Option<String>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub docs_url: Option<String>,
}

const THINK_TAGS: [&[u8]; 3] = [b"think", b"thinking", b"thought"];

fn find_next_open_think_tag(lower: &[u8], from: usize) -> Option<(usize, usize, &'static [u8])> {
    let mut best: Option<(usize, usize, &'static [u8])> = None;
    for &tag in &THINK_TAGS {
        let mut needle = Vec::with_capacity(tag.len() + 2);
        needle.push(b'<');
        needle.extend_from_slice(tag);
        needle.push(b'>');
        if let Some(abs_start) = find_bytes(lower, &needle, from) {
            let abs_end = abs_start + needle.len();
            if best.is_none() || abs_start < best.unwrap().0 {
                best = Some((abs_start, abs_end, tag));
            }
        }
    }
    best
}

/// Extracts `<think>...</think>`, `<thought>...</thought>`, and `<thinking>...</thinking>` blocks
/// from model output, including unclosed streaming blocks.
pub fn extract_reasoning(text: &str) -> ReasoningExtraction {
    if text.is_empty() {
        return ReasoningExtraction {
            reasoning: None,
            content: String::new(),
            closed: true,
        };
    }

    // ASCII-lowercased byte buffer preserves exact UTF-8 byte offsets for ASCII tags
    let lower_bytes = ascii_lowercase_bytes(text);
    let mut cursor = 0usize;
    let mut visible = String::with_capacity(text.len());
    let mut reasoning_parts: Vec<String> = Vec::new();
    let mut all_closed = true;

    while let Some((open_start, open_end, tag)) = find_next_open_think_tag(&lower_bytes, cursor) {
        visible.push_str(&text[cursor..open_start]);
        let mut close_needle = Vec::with_capacity(tag.len() + 3);
        close_needle.extend_from_slice(b"</");
        close_needle.extend_from_slice(tag);
        close_needle.push(b'>');

        if let Some(close_start) = find_bytes(&lower_bytes, &close_needle, open_end) {
            let close_end = close_start + close_needle.len();
            let inner = text[open_end..close_start].trim();
            if !inner.is_empty() {
                reasoning_parts.push(inner.to_string());
            }
            cursor = close_end;
        } else {
            // Unclosed streaming tag extends to end of string
            all_closed = false;
            let inner = text[open_end..].trim();
            if !inner.is_empty() {
                reasoning_parts.push(inner.to_string());
            }
            cursor = text.len();
            break;
        }
    }

    if cursor < text.len() {
        visible.push_str(&text[cursor..]);
    }

    let reasoning = if reasoning_parts.is_empty() {
        None
    } else {
        Some(reasoning_parts.join("\n\n"))
    };

    let content = visible.trim_start().to_string();

    ReasoningExtraction {
        reasoning,
        content,
        closed: all_closed,
    }
}

fn fenced_html_regex() -> &'static Regex {
    static RE: OnceLock<Regex> = OnceLock::new();
    RE.get_or_init(|| {
        Regex::new(r"(?is)```(?:html|htm)\s*\r?\n(.*?)```").expect("valid fenced html regex")
    })
}

fn style_block_regex() -> &'static Regex {
    static RE: OnceLock<Regex> = OnceLock::new();
    RE.get_or_init(|| {
        Regex::new(r"(?is)<style\b[^>]*>.*?</style>").expect("valid style block regex")
    })
}

fn ascii_lowercase_bytes(text: &str) -> Vec<u8> {
    text.bytes().map(|b| b.to_ascii_lowercase()).collect()
}

fn find_bytes(haystack: &[u8], needle: &[u8], from: usize) -> Option<usize> {
    if needle.is_empty() || from + needle.len() > haystack.len() {
        return None;
    }
    haystack[from..]
        .windows(needle.len())
        .position(|w| w == needle)
        .map(|pos| from + pos)
}

fn is_tag_boundary(byte: u8) -> bool {
    byte == b'>' || byte == b'/' || byte.is_ascii_whitespace()
}

/// Finds the end byte index (exclusive) of a balanced `<tag ...>...</tag>` starting at `open_pos`.
fn find_balanced_tag_end(lower: &[u8], open_pos: usize, tag: &[u8]) -> Option<usize> {
    let open_prefix = [b"<", tag].concat();
    let close_prefix = [b"</", tag].concat();

    // Find end of initial opening tag `>`
    let first_gt = lower[open_pos..].iter().position(|&b| b == b'>')? + open_pos;
    let mut depth = 1usize;
    let mut pos = first_gt + 1;

    while pos < lower.len() && depth > 0 {
        let next_lt = match lower[pos..].iter().position(|&b| b == b'<') {
            Some(rel) => pos + rel,
            None => return None,
        };

        if lower[next_lt..].starts_with(&close_prefix) {
            let after = next_lt + close_prefix.len();
            if after < lower.len() && (lower[after] == b'>' || lower[after].is_ascii_whitespace()) {
                let end_gt = lower[after..].iter().position(|&b| b == b'>')? + after;
                depth -= 1;
                pos = end_gt + 1;
                if depth == 0 {
                    return Some(pos);
                }
                continue;
            }
        } else if lower[next_lt..].starts_with(&open_prefix) {
            let after = next_lt + open_prefix.len();
            if after < lower.len() && is_tag_boundary(lower[after]) {
                let end_gt = lower[after..].iter().position(|&b| b == b'>')? + after;
                // Check self-closing `/>`
                let self_closing = end_gt > next_lt && lower[end_gt - 1] == b'/';
                if !self_closing {
                    depth += 1;
                }
                pos = end_gt + 1;
                continue;
            }
        }

        pos = next_lt + 1;
    }

    None
}

fn find_preceding_style_start(lower: &[u8], elem_start: usize) -> usize {
    let prefix = &lower[..elem_start];
    let trimmed_end = prefix
        .iter()
        .rposition(|b| !b.is_ascii_whitespace())
        .map(|i| i + 1)
        .unwrap_or(0);
    if trimmed_end >= 8 && &prefix[trimmed_end - 8..trimmed_end] == b"</style>" {
        // Search backward for matching `<style`
        let mut search_end = trimmed_end - 8;
        while let Some(pos) = prefix[..search_end].windows(6).rposition(|w| w == b"<style") {
            let after = pos + 6;
            if after < trimmed_end && is_tag_boundary(prefix[after]) {
                return pos;
            }
            if pos == 0 {
                break;
            }
            search_end = pos;
        }
    }
    elem_start
}

fn extract_balanced_elements(
    text: &str,
    tag: &[u8],
    require_status_hint: bool,
    blocks: &mut Vec<String>,
) -> String {
    let lower = ascii_lowercase_bytes(text);
    let open_prefix = [b"<", tag].concat();
    let mut out = String::with_capacity(text.len());
    let mut cursor = 0usize;
    let mut scan = 0usize;

    while let Some(open_pos) = find_bytes(&lower, &open_prefix, scan) {
        let after = open_pos + open_prefix.len();
        if after >= lower.len() || !is_tag_boundary(lower[after]) {
            scan = open_pos + 1;
            continue;
        }

        let Some(open_gt) = lower[open_pos..].iter().position(|&b| b == b'>').map(|r| open_pos + r)
        else {
            break;
        };

        let block_start = find_preceding_style_start(&lower, open_pos);
        let has_preceding_style = block_start < open_pos;

        if require_status_hint && !has_preceding_style {
            let open_tag_str = String::from_utf8_lossy(&lower[open_pos..=open_gt]);
            let looks_like_status = open_tag_str.contains("status")
                || open_tag_str.contains("panel")
                || open_tag_str.contains("hud")
                || open_tag_str.contains("card")
                || open_tag_str.contains("style=");
            if !looks_like_status {
                scan = open_gt + 1;
                continue;
            }
        }

        if let Some(end_pos) = find_balanced_tag_end(&lower, open_pos, tag) {
            let effective_start = block_start.max(cursor);
            out.push_str(&text[cursor..effective_start]);
            let block = text[effective_start..end_pos].trim();
            if !block.is_empty() {
                blocks.push(block.to_string());
            }
            cursor = end_pos;
            scan = end_pos;
        } else {
            scan = open_gt + 1;
        }
    }

    if cursor < text.len() {
        out.push_str(&text[cursor..]);
    }
    out
}

/// Detects and extracts fenced ```` ```html ... ``` ```` blocks, `<div ...>` status panels,
/// `<details>...</details>` cards, and `<style>...</style>` HTML status blocks from AI output.
pub fn extract_html_status(text: &str) -> HtmlStatusExtraction {
    if text.is_empty() {
        return HtmlStatusExtraction {
            clean_content: String::new(),
            html_blocks: Vec::new(),
        };
    }

    let mut html_blocks: Vec<String> = Vec::new();

    // 1. Fenced ```html / ```htm blocks
    let mut working = fenced_html_regex()
        .replace_all(text, |caps: &regex::Captures<'_>| {
            let inner = caps[1].trim();
            if !inner.is_empty() {
                html_blocks.push(inner.to_string());
            }
            ""
        })
        .into_owned();

    // 2. Inline <div class="status/panel/hud/card..."> or <div style="..."> (with optional preceding <style>)
    working = extract_balanced_elements(&working, b"div", true, &mut html_blocks);

    // 3. Inline <details>...</details> status cards (with optional preceding <style>)
    working = extract_balanced_elements(&working, b"details", false, &mut html_blocks);

    // 4. Any remaining <style>...</style> blocks (e.g. paired with <table>/<section>)
    working = extract_balanced_elements(&working, b"table", true, &mut html_blocks);
    working = extract_balanced_elements(&working, b"section", true, &mut html_blocks);
    if style_block_regex().is_match(&working) {
        working = style_block_regex()
            .replace_all(&working, |caps: &regex::Captures<'_>| {
                let raw = caps[0].trim();
                if !raw.is_empty() {
                    html_blocks.push(raw.to_string());
                }
                ""
            })
            .into_owned();
    }

    // Collapse excessive blank lines left after removing blocks
    let collapsed = Regex::new(r"\n{3,}")
        .expect("valid newline regex")
        .replace_all(working.trim(), "\n\n")
        .into_owned();

    HtmlStatusExtraction {
        clean_content: collapsed,
        html_blocks,
    }
}

/// Returns built-in provider presets (DeepSeek, OpenAI, Claude, Gemini, 硅基流动, 豆包, MiniMax, 自定义 OpenAI 兼容).
pub fn provider_presets() -> Vec<ProviderPreset> {
    vec![
        ProviderPreset {
            key: "deepseek".to_string(),
            name: "DeepSeek".to_string(),
            provider: "openai-compatible".to_string(),
            base_url: "https://api.deepseek.com/v1".to_string(),
            default_model: "deepseek-chat".to_string(),
            suggested_models: vec!["deepseek-chat".to_string(), "deepseek-reasoner".to_string()],
            supports_image_gen: None,
            default_image_model: None,
            api_key_placeholder: Some("sk-...".to_string()),
            docs_url: Some("https://platform.deepseek.com/".to_string()),
        },
        ProviderPreset {
            key: "openai".to_string(),
            name: "OpenAI".to_string(),
            provider: "openai-compatible".to_string(),
            base_url: "https://api.openai.com/v1".to_string(),
            default_model: "gpt-4o-mini".to_string(),
            suggested_models: vec![
                "gpt-4o".to_string(),
                "gpt-4o-mini".to_string(),
                "gpt-4.1".to_string(),
                "o3-mini".to_string(),
            ],
            supports_image_gen: Some(true),
            default_image_model: Some("gpt-image-1".to_string()),
            api_key_placeholder: Some("sk-...".to_string()),
            docs_url: Some("https://platform.openai.com/".to_string()),
        },
        ProviderPreset {
            key: "anthropic".to_string(),
            name: "Anthropic Claude".to_string(),
            provider: "anthropic".to_string(),
            base_url: "https://api.anthropic.com".to_string(),
            default_model: "claude-3-7-sonnet-latest".to_string(),
            suggested_models: vec![
                "claude-sonnet-4-20250514".to_string(),
                "claude-3-7-sonnet-latest".to_string(),
                "claude-3-5-haiku-latest".to_string(),
            ],
            supports_image_gen: None,
            default_image_model: None,
            api_key_placeholder: Some("sk-ant-...".to_string()),
            docs_url: Some("https://console.anthropic.com/".to_string()),
        },
        ProviderPreset {
            key: "gemini".to_string(),
            name: "Google Gemini".to_string(),
            provider: "gemini".to_string(),
            base_url: "https://generativelanguage.googleapis.com".to_string(),
            default_model: "gemini-2.5-flash".to_string(),
            suggested_models: vec![
                "gemini-2.5-pro".to_string(),
                "gemini-2.5-flash".to_string(),
                "gemini-2.0-flash".to_string(),
            ],
            supports_image_gen: None,
            default_image_model: None,
            api_key_placeholder: Some("AIza...".to_string()),
            docs_url: Some("https://aistudio.google.com/".to_string()),
        },
        ProviderPreset {
            key: "siliconflow".to_string(),
            name: "硅基流动 (SiliconFlow)".to_string(),
            provider: "openai-compatible".to_string(),
            base_url: "https://api.siliconflow.cn/v1".to_string(),
            default_model: "deepseek-ai/DeepSeek-V3".to_string(),
            suggested_models: vec![
                "deepseek-ai/DeepSeek-V3".to_string(),
                "deepseek-ai/DeepSeek-R1".to_string(),
                "Qwen/Qwen2.5-72B-Instruct".to_string(),
            ],
            supports_image_gen: Some(true),
            default_image_model: Some("black-forest-labs/FLUX.1-schnell".to_string()),
            api_key_placeholder: Some("sk-...".to_string()),
            docs_url: Some("https://cloud.siliconflow.cn/".to_string()),
        },
        ProviderPreset {
            key: "doubao".to_string(),
            name: "豆包 (Volcengine Ark)".to_string(),
            provider: "openai-compatible".to_string(),
            base_url: "https://ark.cn-beijing.volces.com/api/v3".to_string(),
            default_model: "doubao-1-5-pro-32k-250115".to_string(),
            suggested_models: vec![
                "doubao-1-5-pro-32k-250115".to_string(),
                "doubao-1-5-thinking-pro-250415".to_string(),
                "deepseek-r1-250120".to_string(),
            ],
            supports_image_gen: None,
            default_image_model: None,
            api_key_placeholder: Some("Ark API Key".to_string()),
            docs_url: Some("https://console.volcengine.com/ark".to_string()),
        },
        ProviderPreset {
            key: "minimax".to_string(),
            name: "MiniMax".to_string(),
            provider: "openai-compatible".to_string(),
            base_url: "https://api.minimax.chat/v1".to_string(),
            default_model: "MiniMax-Text-01".to_string(),
            suggested_models: vec![
                "MiniMax-Text-01".to_string(),
                "abab6.5s-chat".to_string(),
            ],
            supports_image_gen: None,
            default_image_model: None,
            api_key_placeholder: Some("eyJ...".to_string()),
            docs_url: Some("https://platform.minimaxi.com/".to_string()),
        },
        ProviderPreset {
            key: "custom-openai".to_string(),
            name: "自定义 OpenAI 兼容".to_string(),
            provider: "openai-compatible".to_string(),
            base_url: "https://your-proxy.example.com/v1".to_string(),
            default_model: "gpt-4o-mini".to_string(),
            suggested_models: vec![],
            supports_image_gen: Some(true),
            default_image_model: None,
            api_key_placeholder: Some("sk-...".to_string()),
            docs_url: None,
        },
    ]
}

/// Serializes `provider_presets()` to a JSON array string.
pub fn provider_presets_json() -> String {
    serde_json::to_string(&provider_presets()).unwrap_or_else(|_| "[]".to_string())
}
