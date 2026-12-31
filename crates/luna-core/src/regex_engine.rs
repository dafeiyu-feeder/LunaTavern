use regex::{Captures, Regex};
use serde::{Deserialize, Serialize};
use serde_json::Value;
use std::cell::RefCell;
use std::collections::HashMap;
use std::rc::Rc;
use std::sync::OnceLock;

use crate::macros::{apply_macros, MacroContext};
use crate::models::RegexScript;
use crate::utils::generate_id;

#[derive(Debug, Clone, Serialize, Deserialize, Default)]
#[serde(rename_all = "camelCase")]
pub struct RegexApplyOptions {
    /// 1 = User Input, 2 = AI Output
    #[serde(default = "default_ai_placement")]
    pub placement: u8,
    #[serde(default, alias = "is_display")]
    pub is_display: bool,
    #[serde(default, alias = "is_prompt")]
    pub is_prompt: bool,
    /// Depth from the most recent message (0 = newest message)
    #[serde(default)]
    pub depth: Option<i64>,
    #[serde(default, alias = "macro_context")]
    pub macro_context: Option<MacroContext>,
    #[serde(default, alias = "character_id")]
    pub character_id: Option<String>,
}

fn default_ai_placement() -> u8 {
    2
}

fn match_token_regex() -> &'static Regex {
    static RE: OnceLock<Regex> = OnceLock::new();
    RE.get_or_init(|| Regex::new(r"(?i)\{\{match\}\}").expect("valid match token regex"))
}

fn capture_group_regex() -> &'static Regex {
    static RE: OnceLock<Regex> = OnceLock::new();
    RE.get_or_init(|| Regex::new(r"\$(\d+)").expect("valid capture group regex"))
}

fn escape_macro_context(ctx: &MacroContext) -> MacroContext {
    let mut escaped = ctx.clone();
    escaped.char = escaped.char.map(|s| regex::escape(&s));
    escaped.user = escaped.user.map(|s| regex::escape(&s));
    escaped.persona = escaped.persona.map(|s| regex::escape(&s));
    escaped.variables = escaped
        .variables
        .into_iter()
        .map(|(k, v)| (k, regex::escape(&v)))
        .collect::<HashMap<_, _>>();
    escaped
}

struct CompiledFindRegex {
    regex: regress::Regex,
    global: bool,
}

fn compile_find_regex(
    pattern_source: &str,
    substitute_mode: u8,
    macro_context: Option<&MacroContext>,
) -> Option<Rc<CompiledFindRegex>> {
    if pattern_source.is_empty() {
        return None;
    }

    let resolved = match (macro_context, substitute_mode) {
        (Some(ctx), 1) => apply_macros(pattern_source, ctx),
        (Some(ctx), 2) => {
            let escaped_ctx = escape_macro_context(ctx);
            apply_macros(pattern_source, &escaped_ctx)
        }
        _ => pattern_source.to_string(),
    };

    // Reuse compiled patterns across history rows without holding a global lock.
    thread_local! {
        static CACHE: RefCell<HashMap<String, Rc<CompiledFindRegex>>> = RefCell::new(HashMap::new());
    }
    if substitute_mode != 0 || resolved.len() > 16384 {
        return compile_resolved(&resolved).map(Rc::new);
    }
    CACHE.with(|cache| {
        let mut cache = cache.borrow_mut();
        if let Some(hit) = cache.get(&resolved) {
            return Some(Rc::clone(hit));
        }
        let compiled = Rc::new(compile_resolved(&resolved)?);
        if cache.len() >= 64 {
            cache.clear();
        }
        cache.insert(resolved, Rc::clone(&compiled));
        Some(compiled)
    })
}

fn compile_resolved(resolved: &str) -> Option<CompiledFindRegex> {
    if resolved.starts_with('/') {
        if let Some(last_slash) = resolved.rfind('/') {
            if last_slash > 0 {
                let body = &resolved[1..last_slash];
                let flags = &resolved[last_slash + 1..];
                let valid_flags = flags
                    .chars()
                    .all(|c| matches!(c, 'd' | 'g' | 'i' | 'm' | 's' | 'u' | 'v' | 'y'));
                if valid_flags {
                    let regex = regress::Regex::with_flags(body, flags).ok()?;
                    let global = flags.is_empty() || flags.contains('g');
                    return Some(CompiledFindRegex { regex, global });
                }
            }
        }
    }

    let regex = regress::Regex::new(resolved).ok()?;
    Some(CompiledFindRegex {
        regex,
        global: true,
    })
}

/// Imports SillyTavern Regex script JSON (single script object or array of scripts).
pub fn import_regex_scripts(raw: &Value) -> Vec<RegexScript> {
    let items: Vec<&Value> = match raw {
        Value::Array(arr) => arr.iter().collect(),
        Value::Object(_) => vec![raw],
        _ => return Vec::new(),
    };

    items
        .into_iter()
        .filter_map(|item| {
            let obj = item.as_object()?;
            let placement = obj
                .get("placement")
                .and_then(|v| v.as_array())
                .map(|arr| {
                    arr.iter()
                        .filter_map(|p| p.as_u64().map(|n| n as u8))
                        .collect::<Vec<_>>()
                })
                .filter(|v| !v.is_empty())
                .unwrap_or_else(|| vec![2]);

            let substitute_regex = match obj
                .get("substituteRegex")
                .or_else(|| obj.get("substitute_regex"))
                .and_then(|v| v.as_u64())
            {
                Some(1) => 1,
                Some(2) => 2,
                _ => 0,
            };

            let id = obj
                .get("id")
                .and_then(|v| v.as_str())
                .filter(|s| !s.is_empty())
                .map(|s| s.to_string())
                .unwrap_or_else(generate_id);

            Some(RegexScript {
                id,
                script_name: obj
                    .get("scriptName")
                    .or_else(|| obj.get("script_name"))
                    .and_then(|v| v.as_str())
                    .unwrap_or("Untitled Regex")
                    .to_string(),
                find_regex: obj
                    .get("findRegex")
                    .or_else(|| obj.get("find_regex"))
                    .and_then(|v| v.as_str())
                    .unwrap_or("")
                    .to_string(),
                replace_string: obj
                    .get("replaceString")
                    .or_else(|| obj.get("replace_string"))
                    .and_then(|v| v.as_str())
                    .unwrap_or("")
                    .to_string(),
                trim_strings: obj
                    .get("trimStrings")
                    .or_else(|| obj.get("trim_strings"))
                    .and_then(|v| v.as_array())
                    .map(|arr| {
                        arr.iter()
                            .filter_map(|s| s.as_str().map(|x| x.to_string()))
                            .collect()
                    })
                    .unwrap_or_default(),
                placement,
                disabled: obj
                    .get("disabled")
                    .and_then(|v| v.as_bool())
                    .unwrap_or(false),
                markdown_only: obj
                    .get("markdownOnly")
                    .or_else(|| obj.get("markdown_only"))
                    .and_then(|v| v.as_bool())
                    .unwrap_or(false),
                prompt_only: obj
                    .get("promptOnly")
                    .or_else(|| obj.get("prompt_only"))
                    .and_then(|v| v.as_bool())
                    .unwrap_or(false),
                run_on_edit: obj
                    .get("runOnEdit")
                    .or_else(|| obj.get("run_on_edit"))
                    .and_then(|v| v.as_bool())
                    .unwrap_or(false),
                substitute_regex,
                min_depth: obj
                    .get("minDepth")
                    .or_else(|| obj.get("min_depth"))
                    .and_then(|v| v.as_i64()),
                max_depth: obj
                    .get("maxDepth")
                    .or_else(|| obj.get("max_depth"))
                    .and_then(|v| v.as_i64()),
                scoped_character_id: obj
                    .get("scopedCharacterId")
                    .or_else(|| obj.get("scoped_character_id"))
                    .and_then(|v| v.as_str())
                    .map(|s| s.to_string()),
            })
        })
        .collect()
}

/// Applies SillyTavern-compatible Regex scripts to a message string.
pub fn apply_regex_scripts(
    text: &str,
    scripts: &[RegexScript],
    opts: &RegexApplyOptions,
) -> String {
    if text.is_empty() || scripts.is_empty() {
        return text.to_string();
    }

    let mut result = text.to_string();

    for script in scripts {
        if script.disabled || script.find_regex.is_empty() {
            continue;
        }
        if let (Some(scoped), Some(char_id)) = (&script.scoped_character_id, &opts.character_id) {
            if !scoped.is_empty() && scoped != char_id {
                continue;
            }
        }
        if !script.placement.contains(&opts.placement) {
            continue;
        }

        if (script.markdown_only || script.prompt_only)
            && !(script.markdown_only && opts.is_display || script.prompt_only && opts.is_prompt)
        {
            continue;
        }

        // Depth filtering
        if let Some(depth) = opts.depth {
            if let Some(min_d) = script.min_depth {
                if depth < min_d {
                    continue;
                }
            }
            if let Some(max_d) = script.max_depth {
                if depth > max_d {
                    continue;
                }
            }
        }

        let Some(compiled) = compile_find_regex(
            &script.find_regex,
            script.substitute_regex,
            opts.macro_context.as_ref(),
        ) else {
            continue;
        };

        let base_replace = match &opts.macro_context {
            Some(ctx) => apply_macros(&script.replace_string, ctx),
            None => script.replace_string.clone(),
        };

        let resolved_trims: Vec<String> = script
            .trim_strings
            .iter()
            .filter(|s| !s.is_empty())
            .map(|s| match &opts.macro_context {
                Some(ctx) => apply_macros(s, ctx),
                None => s.clone(),
            })
            .filter(|s| !s.is_empty())
            .collect();

        let mut output = String::new();
        let mut cursor = 0;
        for caps in compiled.regex.find_iter(&result) {
            let range = caps.range();
            output.push_str(&result[cursor..range.start]);
            cursor = range.end;
            let mut trimmed_match = result[range].to_string();
            for trim_str in &resolved_trims {
                trimmed_match = trimmed_match.replace(trim_str, "");
            }

            // Replace {{match}} token (case-insensitive)
            let after_match = match_token_regex()
                .replace_all(&base_replace, regex::NoExpand(&trimmed_match))
                .into_owned();

            // Replace $1..$n capture groups
            let replacement = capture_group_regex()
                .replace_all(&after_match, |g_caps: &Captures<'_>| {
                    let group_token = &g_caps[0];
                    let idx = g_caps[1].parse::<usize>().ok();
                    match idx.and_then(|i| caps.group(i)) {
                        Some(m) => result[m].to_string(),
                        None if idx.is_some_and(|i| i <= caps.captures.len()) => String::new(),
                        None => group_token.to_string(),
                    }
                })
                .into_owned();
            output.push_str(&replacement);
            if !compiled.global {
                break;
            }
        }
        output.push_str(&result[cursor..]);
        result = output;
    }

    result
}
