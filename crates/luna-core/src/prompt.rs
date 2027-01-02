use serde::{Deserialize, Serialize};
use serde_json::{json, Value};
use std::collections::HashMap;

use crate::error::{LunaError, LunaResult};
use crate::macros::{apply_macros, MacroContext};
use crate::models::{
    ChatCompletionPreset, ChatMessage, LunaCharacter, Persona, PluginPromptInjection, PromptItem,
    PromptMessage, PromptOrderEntry, PromptRole, RegexScript, StoryMemoryEntry, WorldInfoBook,
    WorldInfoEntry,
};
use crate::regex_engine::{apply_regex_scripts, RegexApplyOptions};
use crate::utils::{estimate_tokens, generate_id, now_millis};
use crate::world_info::{
    activate_world_info, character_book_to_world_info, SimpleMessage, WorldInfoActivationOptions,
    WorldInfoActivationResult,
};

/// Returns the default bilingual Chinese/English roleplay Chat Completion preset,
/// compatible with SillyTavern's Chat Completion preset structure.
pub fn default_chat_preset() -> ChatCompletionPreset {
    ChatCompletionPreset {
        other_orders: vec![],
        retained_sampling: Default::default(),
        extensions: Default::default(),
        id: "luna-default-rp".to_string(),
        name: "门后街 沉浸角色扮演 (默认)".to_string(),
        temperature: 0.85,
        top_p: 0.92,
        top_k: Some(40),
        max_tokens: 1024,
        max_context: 16384,
        frequency_penalty: 0.1,
        presence_penalty: 0.1,
        repetition_penalty: Some(1.05),
        stream: true,
        prompts: vec![
            PromptItem {
                identifier: "main".to_string(),
                name: "Main System Prompt".to_string(),
                role: PromptRole::System,
                system_prompt: Some(true),
                content: concat!(
                    "你将扮演 {{char}} 与 {{user}} 进行沉浸式、细腻且富有画面感的互动故事演绎。\n",
                    "- 严格贴合 {{char}} 的性格、语气、动机与世界观设定，保持角色一致性。\n",
                    "- 用自然生动的动作、神态、环境细节与对话推进剧情，避免替 {{user}} 做决定或代写 {{user}} 的言行。\n",
                    "- 优先使用与 {{user}} 相同的语言回复（默认简体中文），文风自然流畅，避免机械重复和说教。"
                )
                .to_string(),
                ..Default::default()
            },
            PromptItem {
                identifier: "worldInfoBefore".to_string(),
                name: "World Info (before)".to_string(),
                role: PromptRole::System,
                marker: Some(true),
                ..Default::default()
            },
            PromptItem {
                identifier: "personaDescription".to_string(),
                name: "Persona Description".to_string(),
                role: PromptRole::System,
                marker: Some(true),
                ..Default::default()
            },
            PromptItem {
                identifier: "charDescription".to_string(),
                name: "Char Description".to_string(),
                role: PromptRole::System,
                marker: Some(true),
                ..Default::default()
            },
            PromptItem {
                identifier: "charPersonality".to_string(),
                name: "Char Personality".to_string(),
                role: PromptRole::System,
                marker: Some(true),
                ..Default::default()
            },
            PromptItem {
                identifier: "scenario".to_string(),
                name: "Scenario".to_string(),
                role: PromptRole::System,
                marker: Some(true),
                ..Default::default()
            },
            PromptItem {
                identifier: "worldInfoAfter".to_string(),
                name: "World Info (after)".to_string(),
                role: PromptRole::System,
                marker: Some(true),
                ..Default::default()
            },
            PromptItem {
                identifier: "dialogueExamples".to_string(),
                name: "Chat Examples".to_string(),
                role: PromptRole::System,
                marker: Some(true),
                ..Default::default()
            },
            PromptItem {
                identifier: "chatHistory".to_string(),
                name: "Chat History".to_string(),
                role: PromptRole::System,
                marker: Some(true),
                ..Default::default()
            },
            PromptItem {
                identifier: "jailbreak".to_string(),
                name: "Post-History Instructions".to_string(),
                role: PromptRole::System,
                content: "[写作提醒：紧承上一轮情境，以 {{char}} 的视角自然回应 {{user}}，保持情绪张力与细节质感。]"
                    .to_string(),
                ..Default::default()
            },
        ],
        prompt_order: vec![
            PromptOrderEntry { identifier: "main".to_string(), enabled: true },
            PromptOrderEntry { identifier: "worldInfoBefore".to_string(), enabled: true },
            PromptOrderEntry { identifier: "personaDescription".to_string(), enabled: true },
            PromptOrderEntry { identifier: "charDescription".to_string(), enabled: true },
            PromptOrderEntry { identifier: "charPersonality".to_string(), enabled: true },
            PromptOrderEntry { identifier: "scenario".to_string(), enabled: true },
            PromptOrderEntry { identifier: "worldInfoAfter".to_string(), enabled: true },
            PromptOrderEntry { identifier: "dialogueExamples".to_string(), enabled: true },
            PromptOrderEntry { identifier: "chatHistory".to_string(), enabled: true },
            PromptOrderEntry { identifier: "jailbreak".to_string(), enabled: true },
        ],
        created_at: None,
        updated_at: None,
    }
}

fn to_f64(val: Option<&Value>, fallback: f64) -> f64 {
    val.and_then(|v| v.as_f64())
        .filter(|n| n.is_finite())
        .unwrap_or(fallback)
}

fn to_usize(val: Option<&Value>, fallback: usize) -> usize {
    val.and_then(|v| v.as_u64())
        .map(|n| n as usize)
        .unwrap_or(fallback)
}

/// Imports a SillyTavern Chat Completion preset JSON (OpenAI/Claude/Custom export)
/// or an Otherlane `ChatCompletionPreset` into a normalized `ChatCompletionPreset`.
pub fn import_st_preset_json(raw: &Value, name: Option<&str>) -> LunaResult<ChatCompletionPreset> {
    let obj = raw
        .as_object()
        .ok_or_else(|| LunaError::InvalidPreset("expected a JSON object for preset".to_string()))?;

    let prompts: Vec<PromptItem> = obj
        .get("prompts")
        .and_then(|v| v.as_array())
        .map(|arr| {
            arr.iter()
                .enumerate()
                .filter_map(|(idx, p)| {
                    let po = p.as_object()?;
                    let identifier = po
                        .get("identifier")
                        .and_then(|v| v.as_str())
                        .filter(|s| !s.is_empty())
                        .map(|s| s.to_string())
                        .unwrap_or_else(|| format!("prompt_{}", idx));
                    let item_name = po
                        .get("name")
                        .and_then(|v| v.as_str())
                        .map(|s| s.to_string())
                        .unwrap_or_else(|| format!("Prompt {}", idx + 1));
                    let role = match po.get("role") {
                        Some(Value::String(s)) => PromptRole::from_str_lossy(s),
                        Some(Value::Number(n)) => PromptRole::from_number(n.as_i64().unwrap_or(0)),
                        _ => PromptRole::System,
                    };
                    Some(PromptItem {
                        identifier,
                        name: item_name,
                        role,
                        content: po
                            .get("content")
                            .and_then(|v| v.as_str())
                            .unwrap_or("")
                            .to_string(),
                        system_prompt: po
                            .get("system_prompt")
                            .or_else(|| po.get("systemPrompt"))
                            .and_then(|v| v.as_bool()),
                        marker: po.get("marker").and_then(|v| v.as_bool()),
                        enabled: po.get("enabled").and_then(|v| v.as_bool()),
                        injection_position: po
                            .get("injection_position")
                            .or_else(|| po.get("injectionPosition"))
                            .and_then(|v| v.as_i64()),
                        injection_depth: po
                            .get("injection_depth")
                            .or_else(|| po.get("injectionDepth"))
                            .and_then(|v| v.as_u64())
                            .map(|n| n as usize),
                        injection_order: po.get("injection_order").and_then(Value::as_i64),
                        injection_trigger: po
                            .get("injection_trigger")
                            .and_then(|v| serde_json::from_value(v.clone()).ok()),
                        forbid_overrides: po
                            .get("forbid_overrides")
                            .or_else(|| po.get("forbidOverrides"))
                            .and_then(|v| v.as_bool()),
                    })
                })
                .collect()
        })
        .unwrap_or_default();

    let mut prompt_order: Vec<PromptOrderEntry> = Vec::new();
    let mut other_orders = Vec::new();
    let raw_order_val = obj.get("prompt_order").or_else(|| obj.get("promptOrder"));
    if let Some(Value::Array(arr)) = raw_order_val {
        let first_has_nested = arr
            .first()
            .and_then(|v| v.as_object())
            .and_then(|o| o.get("order"))
            .map(|v| v.is_array())
            .unwrap_or(false);

        let entries_slice: Option<&Vec<Value>> = if first_has_nested {
            let group = arr
                .iter()
                .find(|g| {
                    g.as_object()
                        .and_then(|o| o.get("character_id"))
                        .and_then(|v| v.as_i64())
                        == Some(100001)
                })
                .or_else(|| arr.first());
            other_orders = arr
                .iter()
                .filter(|g| Some(*g) != group)
                .filter_map(|g| serde_json::from_value(g.clone()).ok())
                .collect();
            group
                .and_then(|g| g.as_object())
                .and_then(|o| o.get("order"))
                .and_then(|v| v.as_array())
        } else {
            Some(arr)
        };

        if let Some(entries) = entries_slice {
            for e in entries {
                if let Some(eo) = e.as_object() {
                    if let Some(id) = eo.get("identifier").and_then(|v| v.as_str()) {
                        if !id.is_empty() {
                            let enabled =
                                eo.get("enabled").and_then(|v| v.as_bool()).unwrap_or(true);
                            prompt_order.push(PromptOrderEntry {
                                identifier: id.to_string(),
                                enabled,
                            });
                        }
                    }
                }
            }
        }
    }

    let default_preset = default_chat_preset();
    let final_prompts = if !prompts.is_empty() {
        prompts
    } else {
        default_preset.prompts
    };
    let final_order = if !prompt_order.is_empty() {
        prompt_order
    } else {
        final_prompts
            .iter()
            .map(|p| PromptOrderEntry {
                identifier: p.identifier.clone(),
                enabled: p.enabled.unwrap_or(true),
            })
            .collect()
    };

    let now = now_millis();
    let id = obj
        .get("id")
        .and_then(|v| v.as_str())
        .filter(|s| !s.is_empty())
        .map(|s| s.to_string())
        .unwrap_or_else(generate_id);

    let resolved_name = name
        .filter(|s| !s.trim().is_empty())
        .map(|s| s.to_string())
        .or_else(|| {
            obj.get("name")
                .and_then(|v| v.as_str())
                .filter(|s| !s.is_empty())
                .map(|s| s.to_string())
        })
        .unwrap_or_else(|| "Imported Preset".to_string());

    Ok(ChatCompletionPreset {
        other_orders,
        retained_sampling: ["reasoning_effort", "top_a", "min_p", "show_thoughts"]
            .into_iter()
            .filter_map(|key| obj.get(key).map(|value| (key.to_owned(), value.clone())))
            .collect(),
        extensions: obj
            .get("extensions")
            .and_then(Value::as_object)
            .cloned()
            .unwrap_or_default(),
        id,
        name: resolved_name,
        temperature: to_f64(obj.get("temperature").or_else(|| obj.get("temp")), 0.85),
        top_p: to_f64(obj.get("top_p").or_else(|| obj.get("topP")), 0.92),
        top_k: obj
            .get("top_k")
            .or_else(|| obj.get("topK"))
            .and_then(|v| v.as_i64()),
        max_tokens: to_usize(
            obj.get("max_tokens")
                .or_else(|| obj.get("maxTokens"))
                .or_else(|| obj.get("openai_max_tokens")),
            1024,
        ),
        max_context: to_usize(
            obj.get("max_context")
                .or_else(|| obj.get("maxContext"))
                .or_else(|| obj.get("openai_max_context")),
            16384,
        ),
        frequency_penalty: to_f64(
            obj.get("frequency_penalty")
                .or_else(|| obj.get("frequencyPenalty"))
                .or_else(|| obj.get("freq_pen")),
            0.0,
        ),
        presence_penalty: to_f64(
            obj.get("presence_penalty")
                .or_else(|| obj.get("presencePenalty"))
                .or_else(|| obj.get("pres_pen")),
            0.0,
        ),
        repetition_penalty: obj
            .get("repetition_penalty")
            .or_else(|| obj.get("repetitionPenalty"))
            .or_else(|| obj.get("rep_pen"))
            .and_then(|v| v.as_f64()),
        stream: obj
            .get("stream")
            .or_else(|| obj.get("stream_openai"))
            .and_then(|v| v.as_bool())
            .unwrap_or(true),
        prompts: final_prompts,
        prompt_order: final_order,
        created_at: Some(
            obj.get("createdAt")
                .or_else(|| obj.get("created_at"))
                .and_then(|v| v.as_i64())
                .unwrap_or(now),
        ),
        updated_at: Some(
            obj.get("updatedAt")
                .or_else(|| obj.get("updated_at"))
                .and_then(|v| v.as_i64())
                .unwrap_or(now),
        ),
    })
}

/// Parses a JSON string into a `ChatCompletionPreset`.
pub fn import_st_preset_json_str(
    raw_json: &str,
    name: Option<&str>,
) -> LunaResult<ChatCompletionPreset> {
    let val: Value =
        serde_json::from_str(raw_json).map_err(|e| LunaError::InvalidJson(e.to_string()))?;
    import_st_preset_json(&val, name)
}

/// Exports a `ChatCompletionPreset` into SillyTavern-compatible JSON.
pub fn export_st_preset_json(preset: &ChatCompletionPreset) -> Value {
    let prompts: Vec<_> = preset
        .prompts
        .iter()
        .map(|p| {
            let mut item = json!(p);
            if let Some(fields) = item.as_object_mut() {
                for (local, external) in [
                    ("systemPrompt", "system_prompt"),
                    ("injectionDepth", "injection_depth"),
                    ("injectionPosition", "injection_position"),
                    ("forbidOverrides", "forbid_overrides"),
                    ("injectionOrder", "injection_order"),
                    ("injectionTrigger", "injection_trigger"),
                ] {
                    if let Some(value) = fields.remove(local) {
                        fields.insert(external.into(), value);
                    }
                }
            }
            item
        })
        .collect();
    let mut groups: Vec<_> = preset.other_orders.iter().map(|g| json!(g)).collect();
    groups.push(json!({"character_id": 100001, "order": preset.prompt_order}));
    let mut result = json!({
        "name": preset.name,
        "extensions": preset.extensions,
        "temperature": preset.temperature,
        "top_p": preset.top_p,
        "top_k": preset.top_k,
        "openai_max_tokens": preset.max_tokens,
        "openai_max_context": preset.max_context,
        "frequency_penalty": preset.frequency_penalty,
        "presence_penalty": preset.presence_penalty,
        "repetition_penalty": preset.repetition_penalty,
        "stream_openai": preset.stream,
        "prompts": prompts,
        "prompt_order": groups,
    });
    for key in ["reasoning_effort", "top_a", "min_p", "show_thoughts"] {
        if let Some(value) = preset.retained_sampling.get(key) {
            result[key] = value.clone();
        }
    }
    result
}

#[derive(Debug, Clone, Serialize, Deserialize, Default)]
#[serde(rename_all = "camelCase")]
pub struct PromptBuildInput {
    #[serde(default)]
    pub word_range: Option<[u32; 2]>,
    #[serde(default, alias = "custom_overlay")]
    pub custom_overlay: Option<String>,
    #[serde(default, alias = "bracket_style")]
    pub bracket_style: Option<String>,
    #[serde(default, alias = "reroll_directive")]
    pub reroll_directive: Option<String>,
    #[serde(default, alias = "prefix_cache_friendly")]
    pub prefix_cache_friendly: bool,
    pub character: LunaCharacter,
    #[serde(default)]
    pub persona: Option<Persona>,
    #[serde(default)]
    pub preset: Option<ChatCompletionPreset>,
    #[serde(default)]
    pub messages: Vec<ChatMessage>,
    #[serde(default, alias = "world_books")]
    pub world_books: Vec<WorldInfoBook>,
    #[serde(default, alias = "story_memories")]
    pub story_memories: Vec<StoryMemoryEntry>,
    #[serde(default, alias = "regex_scripts")]
    pub regex_scripts: Vec<RegexScript>,
    #[serde(default, alias = "extra_injections")]
    pub extra_injections: Vec<PluginPromptInjection>,
    #[serde(default, alias = "custom_macros", alias = "variables")]
    pub custom_macros: HashMap<String, String>,
    #[serde(default, alias = "authors_note")]
    pub authors_note: Option<String>,
    #[serde(default, alias = "authors_note_depth")]
    pub authors_note_depth: Option<usize>,
    #[serde(default, alias = "now_ms")]
    pub now_ms: Option<i64>,
    #[serde(default, alias = "now")]
    pub now_rfc3339: Option<String>,
    #[serde(default)]
    pub seed: Option<u64>,
}

#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct PromptBuildResult {
    pub messages: Vec<PromptMessage>,
    pub activated_world_info: WorldInfoActivationResult,
    pub estimated_tokens: usize,
    pub trimmed_history_count: usize,
}

fn build_macro_context(input: &PromptBuildInput) -> MacroContext {
    let mut last_message = String::new();
    let mut last_user_message = String::new();
    let mut last_char_message = String::new();

    for msg in input.messages.iter().rev() {
        let text = msg.active_content();
        if last_message.is_empty() && !text.is_empty() {
            last_message = text.to_string();
        }
        if last_user_message.is_empty() && msg.role == PromptRole::User {
            last_user_message = text.to_string();
        }
        if last_char_message.is_empty() && msg.role == PromptRole::Assistant {
            last_char_message = text.to_string();
        }
        if !last_message.is_empty()
            && !last_user_message.is_empty()
            && !last_char_message.is_empty()
        {
            break;
        }
    }

    let user_name = input
        .persona
        .as_ref()
        .map(|p| p.name.clone())
        .filter(|s| !s.is_empty())
        .unwrap_or_else(|| "User".to_string());

    MacroContext {
        char: Some(input.character.name.clone()),
        user: Some(user_name),
        persona: input.persona.as_ref().map(|p| p.description.clone()),
        description: Some(input.character.description.clone()),
        personality: Some(input.character.personality.clone()),
        scenario: Some(input.character.scenario.clone()),
        last_message: Some(last_message),
        last_user_message: Some(last_user_message),
        last_char_message: Some(last_char_message),
        now_ms: input.now_ms,
        now_rfc3339: input.now_rfc3339.clone(),
        seed: input.seed,
        variables: input.custom_macros.clone(),
    }
}

fn join_world_info_entries(entries: &[WorldInfoEntry]) -> String {
    entries
        .iter()
        .map(|e| e.content.trim())
        .filter(|s| !s.is_empty())
        .collect::<Vec<_>>()
        .join("\n\n")
}

fn insert_at_depth(history: &mut Vec<PromptMessage>, depth: usize, entry: PromptMessage) {
    let safe_depth = depth.min(history.len());
    let target_idx = history.len() - safe_depth;
    history.insert(target_idx, entry);
}

/// Assembles Chat Completion messages using SillyTavern preset `prompt_order`,
/// World Info activation, Story Memory, Macros, prompt-stage Regex, and token budget trimming.
pub fn build_prompt(input: &PromptBuildInput) -> PromptBuildResult {
    let mut preset = input.preset.clone().unwrap_or_else(default_chat_preset);
    let mut scripts = input.regex_scripts.clone();
    if let Some(raw) = preset.extensions.get("regex_scripts") {
        scripts.extend(crate::regex_engine::import_regex_scripts(raw));
    }
    let mut fallback = None;
    if let Some([min, max]) = input.word_range.filter(|[a, b]| *a > 0 && a <= b) {
        let target = min + (max - min).div_ceil(2);
        let instruction =
            format!("本次正文目标约 {target} 字，常规范围 {min}～{max} 字。篇幅要求以此为准。");
        let hfeilong = preset
            .prompts
            .iter()
            .any(|p| p.identifier == "hfeilong_length_v1");
        if hfeilong {
            let strategy = match target {
                ..=170 => {
                    "即时互动：像聊天，先回应玩家，再用一句有辨识度的对白或一个动作交还话轮。"
                }
                171..=450 => {
                    "沉浸互动：像视觉小说，用一个场景细节、一轮回应和一次情绪转折写成完整片段。"
                }
                _ => {
                    "深度叙事：像互动小说，围绕当前事件展开环境、动机与可见后果，不替玩家连续过场。"
                }
            };
            for p in &mut preset.prompts {
                if p.identifier == "hfeilong_reading_v1" {
                    let base = p
                        .content
                        .split("本轮表达：")
                        .next()
                        .unwrap_or_default()
                        .trim_end();
                    p.content = format!("{base}\n本轮表达：{strategy}");
                }
            }
        }
        let candidate = preset
            .prompt_order
            .iter()
            .filter(|o| o.enabled)
            .find_map(|o| {
                preset.prompts.iter().position(|p| {
                    if hfeilong {
                        return p.identifier == "hfeilong_length_v1"
                            && p.identifier == o.identifier;
                    }
                    let overridden = p.injection_position != Some(1)
                        && !p.forbid_overrides.unwrap_or(false)
                        && match p.identifier.as_str() {
                            "main" => !input.character.system_prompt.is_empty(),
                            "jailbreak" | "postHistoryInstructions" => {
                                !input.character.post_history_instructions.is_empty()
                            }
                            _ => false,
                        };
                    !overridden
                        && p.identifier == o.identifier
                        && !p.marker.unwrap_or(false)
                        && !p.content.trim().is_empty()
                        && (p.content.contains("<length_target>")
                            || p.name.contains("篇幅")
                            || p.name.contains("字数"))
                })
            });
        if let Some(index) = candidate {
            if hfeilong {
                preset.prompts[index].content = instruction;
            } else {
                preset.prompts[index]
                    .content
                    .insert_str(0, &format!("{instruction}\n"));
            }
        } else {
            fallback = Some(instruction);
        }
    }
    let character = &input.character;
    let persona = input.persona.as_ref();

    let mut world_books = input.world_books.clone();
    if let Some(cb) = &character.character_book {
        if !cb.entries.is_empty() {
            world_books.insert(
                0,
                character_book_to_world_info(cb, &format!("{} Lorebook", character.name)),
            );
        }
    }

    let macro_ctx = build_macro_context(input);
    let sub = |text: &str| apply_macros(text, &macro_ctx);

    // Combine explicit plugin injections with enabled story memories
    let mut extra_injections = input.extra_injections.clone();
    let memory_lines: Vec<String> = input
        .story_memories
        .iter()
        .filter(|m| m.enabled && !m.content.trim().is_empty())
        .map(|m| {
            if !m.title.trim().is_empty() {
                format!("- {}: {}", m.title.trim(), m.content.trim())
            } else {
                format!("- {}", m.content.trim())
            }
        })
        .collect();
    if !memory_lines.is_empty() {
        extra_injections.push(PluginPromptInjection {
            role: PromptRole::System,
            content: format!("[Story Memory / 剧情记忆]\n{}", memory_lines.join("\n")),
            position: Some("before_history".to_string()),
            identifier: Some("luna.story-memory".to_string()),
        });
    }

    // Prepare raw history for World Info scanning
    let normalized_history: Vec<(PromptRole, String)> = input
        .messages
        .iter()
        .map(|m| (m.role, m.active_content().to_string()))
        .collect();

    let simple_history: Vec<SimpleMessage> = normalized_history
        .iter()
        .map(|(role, content)| SimpleMessage {
            role: role.as_str().to_string(),
            content: content.clone(),
        })
        .collect();

    let wi_opts = WorldInfoActivationOptions {
        seed: input.seed,
        ..Default::default()
    };
    let activated_world_info = activate_world_info(&world_books, &simple_history, &wi_opts);

    // Apply macros and prompt-stage regex scripts to chat history messages
    let total_msgs = normalized_history.len();
    let processed_history: Vec<PromptMessage> = normalized_history
        .iter()
        .enumerate()
        .map(|(idx, (role, content))| {
            let depth = (total_msgs - 1 - idx) as i64;
            let mut text = sub(content);
            if !scripts.is_empty() && (*role == PromptRole::User || *role == PromptRole::Assistant)
            {
                let placement = if *role == PromptRole::User { 1 } else { 2 };
                text = apply_regex_scripts(
                    &text,
                    &scripts,
                    &RegexApplyOptions {
                        placement,
                        is_display: false,
                        is_prompt: true,
                        depth: Some(depth),
                        macro_context: Some(macro_ctx.clone()),
                        character_id: Some(character.id.clone()),
                    },
                );
            }
            PromptMessage {
                role: *role,
                content: text,
                identifier: Some("chatHistory".to_string()),
            }
        })
        .collect();

    let mut prompt_map: HashMap<&str, &PromptItem> = HashMap::new();
    for item in &preset.prompts {
        prompt_map.insert(item.identifier.as_str(), item);
    }

    // Collect depth-injected items (World Info at_depth, optional prefix-cache dynamic tail,
    // Author's Note + before_an/after_an, preset in-chat prompts)
    let mut depth_injections: Vec<(usize, PromptMessage)> = Vec::new();

    let (before_char_entries, after_char_entries): (Vec<WorldInfoEntry>, Vec<WorldInfoEntry>) =
        if input.prefix_cache_friendly {
            let mut dynamic_entries: Vec<WorldInfoEntry> = Vec::new();
            let mut static_before: Vec<WorldInfoEntry> = Vec::new();
            let mut static_after: Vec<WorldInfoEntry> = Vec::new();
            for e in &activated_world_info.by_position.before_char {
                if e.constant {
                    static_before.push(e.clone());
                } else {
                    dynamic_entries.push(e.clone());
                }
            }
            for e in &activated_world_info.by_position.after_char {
                if e.constant {
                    static_after.push(e.clone());
                } else {
                    dynamic_entries.push(e.clone());
                }
            }
            dynamic_entries.sort_by(|a, b| a.order.cmp(&b.order));
            let dynamic_text = sub(&join_world_info_entries(&dynamic_entries));
            if !dynamic_text.trim().is_empty() {
                depth_injections.push((
                    2,
                    PromptMessage {
                        role: PromptRole::System,
                        content: format!("<lorebook_context>\n{}\n</lorebook_context>", dynamic_text),
                        identifier: Some("wi:dynamic_tail".to_string()),
                    },
                ));
            }
            (static_before, static_after)
        } else {
            (
                activated_world_info.by_position.before_char.clone(),
                activated_world_info.by_position.after_char.clone(),
            )
        };

    for entry in &activated_world_info.by_position.at_depth {
        let text = sub(entry.content.trim());
        if !text.trim().is_empty() {
            depth_injections.push((
                entry.depth,
                PromptMessage {
                    role: entry.role,
                    content: text,
                    identifier: Some(format!("wi:{}", entry.id)),
                },
            ));
        }
    }

    let before_an_text = sub(&join_world_info_entries(
        &activated_world_info.by_position.before_an,
    ));
    let after_an_text = sub(&join_world_info_entries(
        &activated_world_info.by_position.after_an,
    ));
    let authors_note_text = input
        .authors_note
        .as_deref()
        .map(|s| sub(s.trim()))
        .unwrap_or_default();
    let an_parts: Vec<&str> = [
        before_an_text.as_str(),
        authors_note_text.as_str(),
        after_an_text.as_str(),
    ]
    .into_iter()
    .filter(|s| !s.trim().is_empty())
    .collect();
    if !an_parts.is_empty() {
        depth_injections.push((
            input.authors_note_depth.unwrap_or(4),
            PromptMessage {
                role: PromptRole::System,
                content: an_parts.join("\n\n"),
                identifier: Some("authorsNote".to_string()),
            },
        ));
    }

    // Build pre-history and post-history buckets around `chatHistory`
    let mut before_history: Vec<PromptMessage> = Vec::new();
    let mut after_history: Vec<PromptMessage> = Vec::new();
    let mut seen_chat_history = false;
    let custom_overlay_text = input
        .custom_overlay
        .as_deref()
        .map(str::trim)
        .filter(|s| !s.is_empty())
        .map(|s| sub(&format!("[用户专属补充设定（仅对本次互动生效）]\n{s}")));
    let mut overlay_injected = false;

    let push_to_bucket = |seen: bool,
                          before: &mut Vec<PromptMessage>,
                          after: &mut Vec<PromptMessage>,
                          msg: PromptMessage| {
        if msg.content.trim().is_empty() {
            return;
        }
        if seen {
            after.push(msg);
        } else {
            before.push(msg);
        }
    };

    // Plugin `start` injections
    for inj in &extra_injections {
        if inj.position.as_deref() == Some("start") {
            let text = sub(&inj.content);
            if !text.trim().is_empty() {
                before_history.push(PromptMessage {
                    role: inj.role,
                    content: text,
                    identifier: Some(
                        inj.identifier
                            .clone()
                            .unwrap_or_else(|| "plugin:start".to_string()),
                    ),
                });
            }
        }
    }

    for order_item in &preset.prompt_order {
        if !order_item.enabled {
            continue;
        }
        let id = order_item.identifier.as_str();
        let prompt_item = prompt_map.get(id).copied();

        // Handle in-chat depth prompts from preset
        if let Some(pi) = prompt_item {
            if pi.injection_position == Some(1) && !pi.marker.unwrap_or(false) {
                let content = sub(&pi.content);
                if !content.trim().is_empty() {
                    depth_injections.push((
                        pi.injection_depth.unwrap_or(4),
                        PromptMessage {
                            role: pi.role,
                            content,
                            identifier: Some(pi.identifier.clone()),
                        },
                    ));
                }
                continue;
            }
        }

        match id {
            "main" => {
                let forbid = prompt_item
                    .and_then(|p| p.forbid_overrides)
                    .unwrap_or(false);
                let raw_main = if !character.system_prompt.is_empty() && !forbid {
                    character.system_prompt.as_str()
                } else {
                    prompt_item.map(|p| p.content.as_str()).unwrap_or("")
                };
                push_to_bucket(
                    seen_chat_history,
                    &mut before_history,
                    &mut after_history,
                    PromptMessage {
                        role: prompt_item.map(|p| p.role).unwrap_or(PromptRole::System),
                        content: sub(raw_main),
                        identifier: Some("main".to_string()),
                    },
                );
            }
            "worldInfoBefore" => {
                let text = sub(&join_world_info_entries(&before_char_entries));
                push_to_bucket(
                    seen_chat_history,
                    &mut before_history,
                    &mut after_history,
                    PromptMessage {
                        role: PromptRole::System,
                        content: text,
                        identifier: Some("worldInfoBefore".to_string()),
                    },
                );
            }
            "personaDescription" => {
                if let Some(p) = persona {
                    if !p.description.trim().is_empty() {
                        let text = sub(&format!("[User Persona: {}]\n{}", p.name, p.description));
                        push_to_bucket(
                            seen_chat_history,
                            &mut before_history,
                            &mut after_history,
                            PromptMessage {
                                role: PromptRole::System,
                                content: text,
                                identifier: Some("personaDescription".to_string()),
                            },
                        );
                    }
                }
            }
            "charDescription" => {
                if !character.description.trim().is_empty() {
                    let text = sub(&format!(
                        "[Character: {}]\n{}",
                        character.name, character.description
                    ));
                    push_to_bucket(
                        seen_chat_history,
                        &mut before_history,
                        &mut after_history,
                        PromptMessage {
                            role: PromptRole::System,
                            content: text,
                            identifier: Some("charDescription".to_string()),
                        },
                    );
                }
            }
            "charPersonality" => {
                if !character.personality.trim().is_empty() {
                    let text = sub(&format!("[Personality]\n{}", character.personality));
                    push_to_bucket(
                        seen_chat_history,
                        &mut before_history,
                        &mut after_history,
                        PromptMessage {
                            role: PromptRole::System,
                            content: text,
                            identifier: Some("charPersonality".to_string()),
                        },
                    );
                }
            }
            "scenario" => {
                if !character.scenario.trim().is_empty() {
                    let text = sub(&format!("[Scenario]\n{}", character.scenario));
                    push_to_bucket(
                        seen_chat_history,
                        &mut before_history,
                        &mut after_history,
                        PromptMessage {
                            role: PromptRole::System,
                            content: text,
                            identifier: Some("scenario".to_string()),
                        },
                    );
                }
            }
            "worldInfoAfter" => {
                if !overlay_injected {
                    if let Some(ref overlay) = custom_overlay_text {
                        push_to_bucket(
                            seen_chat_history,
                            &mut before_history,
                            &mut after_history,
                            PromptMessage {
                                role: PromptRole::System,
                                content: overlay.clone(),
                                identifier: Some("luna:custom_overlay".to_string()),
                            },
                        );
                        overlay_injected = true;
                    }
                }
                let text = sub(&join_world_info_entries(&after_char_entries));
                push_to_bucket(
                    seen_chat_history,
                    &mut before_history,
                    &mut after_history,
                    PromptMessage {
                        role: PromptRole::System,
                        content: text,
                        identifier: Some("worldInfoAfter".to_string()),
                    },
                );
            }
            "dialogueExamples" => {
                if !overlay_injected {
                    if let Some(ref overlay) = custom_overlay_text {
                        push_to_bucket(
                            seen_chat_history,
                            &mut before_history,
                            &mut after_history,
                            PromptMessage {
                                role: PromptRole::System,
                                content: overlay.clone(),
                                identifier: Some("luna:custom_overlay".to_string()),
                            },
                        );
                        overlay_injected = true;
                    }
                }
                if !character.mes_example.trim().is_empty() {
                    let text = sub(&format!("[Example Dialogue]\n{}", character.mes_example));
                    push_to_bucket(
                        seen_chat_history,
                        &mut before_history,
                        &mut after_history,
                        PromptMessage {
                            role: PromptRole::System,
                            content: text,
                            identifier: Some("dialogueExamples".to_string()),
                        },
                    );
                }
            }
            "chatHistory" => {
                if !overlay_injected {
                    if let Some(ref overlay) = custom_overlay_text {
                        before_history.push(PromptMessage {
                            role: PromptRole::System,
                            content: overlay.clone(),
                            identifier: Some("luna:custom_overlay".to_string()),
                        });
                        overlay_injected = true;
                    }
                }
                for inj in &extra_injections {
                    if inj.position.as_deref() == Some("before_history") || inj.position.is_none() {
                        let text = sub(&inj.content);
                        if !text.trim().is_empty() {
                            before_history.push(PromptMessage {
                                role: inj.role,
                                content: text,
                                identifier: Some(
                                    inj.identifier
                                        .clone()
                                        .unwrap_or_else(|| "plugin:before_history".to_string()),
                                ),
                            });
                        }
                    }
                }
                seen_chat_history = true;
            }
            "jailbreak" | "postHistoryInstructions" => {
                let forbid = prompt_item
                    .and_then(|p| p.forbid_overrides)
                    .unwrap_or(false);
                let raw_post = if !character.post_history_instructions.is_empty() && !forbid {
                    character.post_history_instructions.as_str()
                } else {
                    prompt_item.map(|p| p.content.as_str()).unwrap_or("")
                };
                push_to_bucket(
                    seen_chat_history,
                    &mut before_history,
                    &mut after_history,
                    PromptMessage {
                        role: prompt_item.map(|p| p.role).unwrap_or(PromptRole::System),
                        content: sub(raw_post),
                        identifier: Some(id.to_string()),
                    },
                );
            }
            _ => {
                if let Some(pi) = prompt_item {
                    if !pi.marker.unwrap_or(false) {
                        push_to_bucket(
                            seen_chat_history,
                            &mut before_history,
                            &mut after_history,
                            PromptMessage {
                                role: pi.role,
                                content: sub(&pi.content),
                                identifier: Some(pi.identifier.clone()),
                            },
                        );
                    }
                }
            }
        }
    }

    if !overlay_injected {
        if let Some(overlay) = custom_overlay_text {
            before_history.push(PromptMessage {
                role: PromptRole::System,
                content: overlay,
                identifier: Some("luna:custom_overlay".to_string()),
            });
        }
    }

    if !seen_chat_history {
        for inj in &extra_injections {
            if inj.position.as_deref() == Some("before_history") || inj.position.is_none() {
                let text = sub(&inj.content);
                if !text.trim().is_empty() {
                    before_history.push(PromptMessage {
                        role: inj.role,
                        content: text,
                        identifier: Some(
                            inj.identifier
                                .clone()
                                .unwrap_or_else(|| "plugin:before_history".to_string()),
                        ),
                    });
                }
            }
        }
    }

    for inj in &extra_injections {
        if inj.position.as_deref() == Some("end") {
            let text = sub(&inj.content);
            if !text.trim().is_empty() {
                after_history.push(PromptMessage {
                    role: inj.role,
                    content: text,
                    identifier: Some(
                        inj.identifier
                            .clone()
                            .unwrap_or_else(|| "plugin:end".to_string()),
                    ),
                });
            }
        }
    }

    if let Some(content) = fallback {
        after_history.push(PromptMessage {
            role: PromptRole::System,
            content,
            identifier: Some("luna:wordRange".into()),
        });
    }

    match input.bracket_style.as_deref().map(str::trim) {
        Some("high") => {
            after_history.push(PromptMessage {
                role: PromptRole::System,
                content: "[描写风格偏好：请增加细腻的（动作、神态与环境细节）括号描写比重，丰富画面感与情绪张力。]".into(),
                identifier: Some("luna:bracket_style".into()),
            });
        }
        Some("low") => {
            after_history.push(PromptMessage {
                role: PromptRole::System,
                content: "[描写风格偏好：请减少括号动作与环境描写，保持精炼，以更直接紧凑的对白推进剧情节奏。]".into(),
                identifier: Some("luna:bracket_style".into()),
            });
        }
        _ => {}
    }

    if let Some(directive) = input
        .reroll_directive
        .as_deref()
        .map(str::trim)
        .filter(|s| !s.is_empty())
    {
        after_history.push(PromptMessage {
            role: PromptRole::System,
            content: sub(&format!(
                "[本轮重说导演要求（仅对当前这次重新生成生效）]\n{directive}"
            )),
            identifier: Some("luna:reroll_directive".into()),
        });
    }

    // Token budget trimming for chat history
    let max_input_tokens = preset
        .max_context
        .saturating_sub(preset.max_tokens)
        .max(256);
    let fixed_tokens: usize = before_history
        .iter()
        .map(|m| estimate_tokens(&m.content) + 4)
        .sum::<usize>()
        + after_history
            .iter()
            .map(|m| estimate_tokens(&m.content) + 4)
            .sum::<usize>()
        + depth_injections
            .iter()
            .map(|(_, m)| estimate_tokens(&m.content) + 4)
            .sum::<usize>();

    let history_budget = max_input_tokens.saturating_sub(fixed_tokens);
    let mut kept_history: Vec<PromptMessage> = Vec::new();
    let mut history_tokens = 0usize;

    // Chat history is injected only when the preset enables a `chatHistory`
    // order entry; disabling or removing it drops the history from the prompt.
    if seen_chat_history {
        // Keep newest messages first within budget; always keep at least the newest message
        for msg in processed_history.iter().rev() {
            let msg_tokens = estimate_tokens(&msg.content) + 4;
            if kept_history.is_empty() || history_tokens + msg_tokens <= history_budget {
                kept_history.push(msg.clone());
                history_tokens += msg_tokens;
            } else {
                break;
            }
        }
        kept_history.reverse();
    }

    let trimmed_history_count = processed_history.len().saturating_sub(kept_history.len());

    // Apply in-chat depth injections onto kept_history
    if seen_chat_history {
        for (depth, msg) in depth_injections {
            insert_at_depth(&mut kept_history, depth, msg);
        }
    } else {
        // Without chat history, in-chat injections fall to the bottom of the prompt.
        after_history.extend(depth_injections.into_iter().map(|(_, m)| m));
    }

    let mut prompt_messages =
        Vec::with_capacity(before_history.len() + kept_history.len() + after_history.len());
    prompt_messages.extend(before_history);
    prompt_messages.extend(kept_history);
    prompt_messages.extend(after_history);

    let estimated_tokens: usize = prompt_messages
        .iter()
        .map(|m| estimate_tokens(&m.content) + 4)
        .sum();

    PromptBuildResult {
        messages: prompt_messages,
        activated_world_info,
        estimated_tokens,
        trimmed_history_count,
    }
}
