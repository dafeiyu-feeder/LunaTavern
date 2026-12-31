//! Preset orchestration tests for `build_prompt`: prompt_order enablement and
//! ordering, roles, `forbid_overrides`, in-chat depth injection, chat-history
//! gating, token trimming, and per-message source identifiers.

use luna_core::models::{
    ChatCompletionPreset, ChatMessage, LunaCharacter, PromptRole, WorldInfoBook, WorldInfoEntry,
    WorldInfoPosition,
};
use luna_core::prompt::{
    build_prompt, default_chat_preset, import_st_preset_json_str, PromptBuildInput,
    PromptBuildResult,
};
use serde_json::json;

fn test_character() -> LunaCharacter {
    LunaCharacter {
        id: "char-test".to_string(),
        name: "沈清河".to_string(),
        description: "测试角色描述".to_string(),
        personality: "温和沉稳".to_string(),
        scenario: "测试场景".to_string(),
        system_prompt: "角色自带主提示词".to_string(),
        post_history_instructions: "角色自带越狱提示词".to_string(),
        ..Default::default()
    }
}

fn history(n: usize) -> Vec<ChatMessage> {
    (0..n)
        .map(|i| ChatMessage {
            id: format!("m{}", i),
            role: if i % 2 == 0 {
                PromptRole::User
            } else {
                PromptRole::Assistant
            },
            content: format!("历史消息 {} 内容", i),
            ..Default::default()
        })
        .collect()
}

fn identifiers(result: &PromptBuildResult) -> Vec<&str> {
    result
        .messages
        .iter()
        .map(|m| m.identifier.as_deref().unwrap_or(""))
        .collect()
}

fn preset_without_chat_history() -> ChatCompletionPreset {
    let mut preset = default_chat_preset();
    preset
        .prompt_order
        .retain(|e| e.identifier != "chatHistory");
    preset
}

fn preset_with_chat_history_disabled() -> ChatCompletionPreset {
    let mut preset = default_chat_preset();
    for entry in preset.prompt_order.iter_mut() {
        if entry.identifier == "chatHistory" {
            entry.enabled = false;
        }
    }
    preset
}

#[test]
fn default_preset_injects_history_with_chat_history_identifier() {
    let input = PromptBuildInput {
        character: test_character(),
        messages: history(4),
        preset: Some(default_chat_preset()),
        ..Default::default()
    };
    let result = build_prompt(&input);
    let ids = identifiers(&result);

    let history_count = result
        .messages
        .iter()
        .filter(|m| m.identifier.as_deref() == Some("chatHistory"))
        .count();
    assert_eq!(history_count, 4);
    assert_eq!(result.trimmed_history_count, 0);

    // Prompt order: main before history, jailbreak after history.
    let main_idx = ids.iter().position(|id| *id == "main").unwrap();
    let last_history_idx = ids.iter().rposition(|id| *id == "chatHistory").unwrap();
    let jailbreak_idx = ids.iter().position(|id| *id == "jailbreak").unwrap();
    assert!(main_idx < last_history_idx);
    assert!(last_history_idx < jailbreak_idx);
}

#[test]
fn disabled_chat_history_omits_history() {
    let input = PromptBuildInput {
        character: test_character(),
        messages: history(4),
        preset: Some(preset_with_chat_history_disabled()),
        ..Default::default()
    };
    let result = build_prompt(&input);
    assert!(result
        .messages
        .iter()
        .all(|m| m.identifier.as_deref() != Some("chatHistory")));
    assert_eq!(result.trimmed_history_count, 4);
}

#[test]
fn removed_chat_history_omits_history() {
    let input = PromptBuildInput {
        character: test_character(),
        messages: history(4),
        preset: Some(preset_without_chat_history()),
        ..Default::default()
    };
    let result = build_prompt(&input);
    assert!(result
        .messages
        .iter()
        .all(|m| m.identifier.as_deref() != Some("chatHistory")));
    assert_eq!(result.trimmed_history_count, 4);
}

#[test]
fn prompt_order_roles_and_forbid_overrides_are_honored() {
    let preset = import_st_preset_json_str(
        &json!({
            "name": "编排测试",
            "prompts": [
                {
                    "identifier": "main",
                    "name": "Main",
                    "role": "user",
                    "content": "预设主提示",
                    "forbid_overrides": true
                },
                {
                    "identifier": "jailbreak",
                    "name": "JB",
                    "role": "assistant",
                    "content": "预设越狱"
                },
                {
                    "identifier": "customBlock",
                    "name": "Custom",
                    "role": "user",
                    "content": "自定义块"
                }
            ],
            "prompt_order": [
                { "identifier": "chatHistory", "enabled": true },
                { "identifier": "customBlock", "enabled": true },
                { "identifier": "jailbreak", "enabled": true },
                { "identifier": "main", "enabled": true }
            ]
        })
        .to_string(),
        None,
    )
    .expect("import preset");

    let input = PromptBuildInput {
        character: test_character(),
        messages: history(4),
        preset: Some(preset),
        ..Default::default()
    };
    let result = build_prompt(&input);
    let ids = identifiers(&result);

    // Character field overrides the preset item unless forbid_overrides is set.
    let main_msg = result
        .messages
        .iter()
        .find(|m| m.identifier.as_deref() == Some("main"))
        .unwrap();
    assert_eq!(main_msg.role, PromptRole::User);
    assert_eq!(main_msg.content, "预设主提示");

    let jailbreak_msg = result
        .messages
        .iter()
        .find(|m| m.identifier.as_deref() == Some("jailbreak"))
        .unwrap();
    assert_eq!(jailbreak_msg.role, PromptRole::Assistant);
    assert_eq!(jailbreak_msg.content, "角色自带越狱提示词");

    let custom_msg = result
        .messages
        .iter()
        .find(|m| m.identifier.as_deref() == Some("customBlock"))
        .unwrap();
    assert_eq!(custom_msg.role, PromptRole::User);
    assert_eq!(custom_msg.content, "自定义块");

    // Enabled order entries keep their relative positions.
    let history_idx = ids.iter().position(|id| *id == "chatHistory").unwrap();
    let custom_idx = ids.iter().position(|id| *id == "customBlock").unwrap();
    let jailbreak_idx = ids.iter().position(|id| *id == "jailbreak").unwrap();
    let main_idx = ids.iter().position(|id| *id == "main").unwrap();
    assert!(history_idx < custom_idx);
    assert!(custom_idx < jailbreak_idx);
    assert!(jailbreak_idx < main_idx);
}

#[test]
fn in_chat_prompt_injects_into_history_at_depth() {
    let preset = import_st_preset_json_str(
        &json!({
            "name": "深度注入测试",
            "prompts": [
                {
                    "identifier": "main",
                    "name": "Main",
                    "role": "system",
                    "content": "主提示"
                },
                {
                    "identifier": "depthNote",
                    "name": "Depth Note",
                    "role": "system",
                    "content": "深度注入内容",
                    "injection_position": 1,
                    "injection_depth": 2
                }
            ],
            "prompt_order": [
                { "identifier": "main", "enabled": true },
                { "identifier": "depthNote", "enabled": true },
                { "identifier": "chatHistory", "enabled": true }
            ]
        })
        .to_string(),
        None,
    )
    .expect("import preset");

    let input = PromptBuildInput {
        character: test_character(),
        messages: history(4),
        preset: Some(preset),
        ..Default::default()
    };
    let result = build_prompt(&input);
    let ids = identifiers(&result);

    // Depth 2 means two history messages follow the injected block.
    let note_idx = ids.iter().position(|id| *id == "depthNote").unwrap();
    let after_note = ids
        .iter()
        .skip(note_idx + 1)
        .filter(|id| **id == "chatHistory")
        .count();
    assert_eq!(after_note, 2);

    let note_msg = result
        .messages
        .iter()
        .find(|m| m.identifier.as_deref() == Some("depthNote"))
        .unwrap();
    assert_eq!(note_msg.content, "深度注入内容");
}

#[test]
fn token_budget_trims_oldest_history() {
    let mut preset = default_chat_preset();
    preset.max_context = 600;
    preset.max_tokens = 500;

    let input = PromptBuildInput {
        character: test_character(),
        messages: history(30),
        preset: Some(preset),
        ..Default::default()
    };
    let result = build_prompt(&input);

    assert!(result.trimmed_history_count > 0);
    assert!(result.trimmed_history_count < 30);

    // The newest message survives; the oldest is trimmed.
    let history_msgs: Vec<&str> = result
        .messages
        .iter()
        .filter(|m| m.identifier.as_deref() == Some("chatHistory"))
        .map(|m| m.content.as_str())
        .collect();
    assert!(history_msgs.contains(&"历史消息 29 内容"));
    assert!(!history_msgs.contains(&"历史消息 0 内容"));
}

#[test]
fn world_info_positions_carry_source_identifiers() {
    let book = WorldInfoBook {
        id: "wb-test".to_string(),
        name: "测试世界书".to_string(),
        entries: vec![
            WorldInfoEntry {
                id: "wi-before".to_string(),
                content: "前置设定内容".to_string(),
                constant: true,
                position: WorldInfoPosition::BeforeChar,
                ..Default::default()
            },
            WorldInfoEntry {
                id: "wi-after".to_string(),
                content: "后置设定内容".to_string(),
                constant: true,
                position: WorldInfoPosition::AfterChar,
                ..Default::default()
            },
            WorldInfoEntry {
                id: "wi-depth".to_string(),
                content: "深度设定内容".to_string(),
                constant: true,
                position: WorldInfoPosition::AtDepth,
                depth: 1,
                ..Default::default()
            },
        ],
        ..Default::default()
    };

    let input = PromptBuildInput {
        character: test_character(),
        messages: history(4),
        world_books: vec![book],
        preset: Some(default_chat_preset()),
        ..Default::default()
    };
    let result = build_prompt(&input);
    let ids = identifiers(&result);

    assert!(ids.contains(&"worldInfoBefore"));
    assert!(ids.contains(&"worldInfoAfter"));

    // The at-depth entry is injected into the history with the `wi:` prefix,
    // one message above the bottom at depth 1.
    let depth_idx = ids.iter().position(|id| *id == "wi:wi-depth").unwrap();
    let after_depth = ids
        .iter()
        .skip(depth_idx + 1)
        .filter(|id| **id == "chatHistory")
        .count();
    assert_eq!(after_depth, 1);
}

#[test]
fn import_rejects_non_preset_json() {
    assert!(import_st_preset_json_str("[1, 2, 3]", None).is_err());
    assert!(import_st_preset_json_str("42", None).is_err());
}

#[test]
fn dart_shaped_ffi_payload_parses_and_builds() {
    // Exact JSON shape emitted by Dart ChatCompletionPreset.toJson +
    // RustBridge.buildPrompt (snake_case preset keys, string roles).
    let payload = json!({
        "character": {
            "id": "c1",
            "name": "沈清河",
            "description": "测试角色描述",
            "personality": "温和沉稳",
            "scenario": "测试场景",
            "systemPrompt": "",
            "postHistoryInstructions": ""
        },
        "preset": {
            "id": "preset-ffi",
            "name": "FFI 预设",
            "temperature": 0.7,
            "top_p": 0.9,
            "max_tokens": 300,
            "max_context": 4096,
            "frequency_penalty": 0.1,
            "presence_penalty": 0.1,
            "stream": true,
            "prompts": [
                {
                    "identifier": "main",
                    "name": "Main",
                    "role": "system",
                    "content": "预设主提示",
                    "system_prompt": true,
                    "forbid_overrides": true
                },
                {
                    "identifier": "depthNote",
                    "name": "Depth Note",
                    "role": "system",
                    "content": "深度注入内容",
                    "injection_position": 1,
                    "injection_depth": 2
                }
            ],
            "prompt_order": [
                { "identifier": "main", "enabled": true },
                { "identifier": "chatHistory", "enabled": true }
            ],
            "createdAt": 1_700_000_000_000_i64,
            "updatedAt": 1_700_000_000_000_i64
        },
        "messages": [
            { "id": "m0", "role": "user", "content": "历史消息 0 内容" },
            { "id": "m1", "role": "assistant", "content": "历史消息 1 内容" },
            { "id": "m2", "role": "user", "content": "历史消息 2 内容" }
        ]
    });

    let input: PromptBuildInput = serde_json::from_value(payload).expect("parse Dart FFI payload");
    let preset = input.preset.as_ref().unwrap();
    assert_eq!(preset.id, "preset-ffi");
    assert_eq!(preset.max_tokens, 300);
    assert_eq!(preset.prompts[0].forbid_overrides, Some(true));
    assert_eq!(preset.prompts[1].injection_depth, Some(2));
    assert_eq!(preset.prompt_order.len(), 2);

    let result = build_prompt(&input);
    let ids = identifiers(&result);
    assert!(ids.contains(&"main"));
    assert_eq!(
        result
            .messages
            .iter()
            .filter(|m| m.identifier.as_deref() == Some("chatHistory"))
            .count(),
        3
    );
}

#[test]
fn dual_scope_lookaround_runs_in_both_views() {
    use luna_core::regex_engine::*;
    let scripts = import_regex_scripts(&json!([{
        "findRegex": "/(?<=a)(b)(?=c)/g", "replaceString": "$1!",
        "promptOnly":true, "markdownOnly":true
    }]));
    for display in [true, false] {
        let opts = RegexApplyOptions {
            placement: 2,
            is_display: display,
            is_prompt: !display,
            ..Default::default()
        };
        assert_eq!(apply_regex_scripts("abc", &scripts, &opts), "ab!c");
    }
}

#[test]
fn embedded_scripts_follow_globals_and_preserve_extensions() {
    let raw = json!({"extensions":{"other":42,"regex_scripts":[{
        "findRegex":"/(?<=new) 内容/g","replaceString":"!","promptOnly":true
    }]}});
    let preset = import_st_preset_json_str(&raw.to_string(), None).unwrap();
    assert_eq!(
        luna_core::prompt::export_st_preset_json(&preset)["extensions"],
        raw["extensions"]
    );
    let result = build_prompt(&PromptBuildInput {
        character: test_character(),
        preset: Some(preset),
        messages: history(2),
        regex_scripts: luna_core::regex_engine::import_regex_scripts(
            &json!({"findRegex":"历史消息 1","replaceString":"new"}),
        ),
        word_range: Some([700, 1100]),
        ..Default::default()
    });
    assert!(result.messages.iter().any(|m| m.content == "new!"));
    assert!(result.messages.last().unwrap().content.contains("900 字"));
}

#[test]
fn local_hemini_import_and_build() {
    let Ok(path) = std::env::var("HEMINI_PRESET") else {
        return;
    };
    let preset = import_st_preset_json_str(&std::fs::read_to_string(path).unwrap(), None).unwrap();
    let scripts =
        luna_core::regex_engine::import_regex_scripts(&preset.extensions["regex_scripts"]);
    assert_eq!(scripts.len(), 34);
    for script in scripts {
        let (pattern, flags) = script.find_regex[1..].rsplit_once('/').unwrap();
        let re = regress::Regex::with_flags(pattern, flags).unwrap();
        let _ = re.find("<think>隐藏</think>正文");
    }
    let mut messages = history(3);
    messages[1].content =
        "<think>隐藏</think>正文<mind>隐藏</mind><options><option>隐藏</option></options>".into();
    let result = build_prompt(&PromptBuildInput {
        character: test_character(),
        preset: Some(preset),
        messages,
        word_range: Some([700, 1100]),
        ..Default::default()
    });
    assert!(result.messages.iter().any(|m| m.content.trim() == "正文"));
    assert!(result
        .messages
        .iter()
        .any(|m| m.content.starts_with("本次正文目标约 900 字")
            && m.content.contains("<length_target>")));
}

#[test]
fn hfeilong_preserves_protected_rows_and_switches_style() {
    let raw = include_str!("../../../apps/flutter_app/assets/presets/hfeilong.json");
    let source: serde_json::Value = serde_json::from_str(raw).unwrap();
    let preset = import_st_preset_json_str(raw, None).unwrap();
    let exported = luna_core::prompt::export_st_preset_json(&preset);
    assert_eq!(source["prompt_order"], exported["prompt_order"]);
    for (index, row) in source["prompts"].as_array().unwrap().iter().enumerate() {
        if row["identifier"]
            .as_str()
            .unwrap()
            .starts_with("hemini_r18")
        {
            assert_eq!(row, &exported["prompts"][index]);
        }
    }
    for (range, style) in [
        ([60, 120], "即时互动"),
        ([350, 450], "沉浸互动"),
        ([500, 800], "深度叙事"),
    ] {
        let built = build_prompt(&PromptBuildInput {
            character: test_character(),
            preset: Some(preset.clone()),
            messages: history(2),
            word_range: Some(range),
            ..Default::default()
        });
        let text = built
            .messages
            .iter()
            .map(|m| m.content.as_str())
            .collect::<String>();
        assert!(text.contains(style) && text.contains("在玩家需要作出决定的位置自然停笔"));
        assert_eq!(text.matches("本轮表达：").count(), 1);
        assert_eq!(text.matches("本次正文目标").count(), 1);
        assert!(!text.contains("180～320"));
    }
}

#[test]
fn custom_overlay_and_bracket_style_inject_cleanly() {
    let book = WorldInfoBook {
        id: "wb-overlay".to_string(),
        name: "后置世界书".to_string(),
        entries: vec![WorldInfoEntry {
            id: "wi-after".to_string(),
            content: "后置世界书内容".to_string(),
            constant: true,
            position: WorldInfoPosition::AfterChar,
            ..Default::default()
        }],
        ..Default::default()
    };

    let result = build_prompt(&PromptBuildInput {
        character: test_character(),
        messages: history(2),
        world_books: vec![book],
        preset: Some(default_chat_preset()),
        custom_overlay: Some("{{char}}对{{user}}格外耐心，喜欢在下雨天递热茶。".into()),
        bracket_style: Some("high".into()),
        ..Default::default()
    });
    let ids = identifiers(&result);
    let scenario_idx = ids.iter().position(|id| *id == "scenario").unwrap();
    let overlay_idx = ids
        .iter()
        .position(|id| *id == "luna:custom_overlay")
        .unwrap();
    let wi_after_idx = ids.iter().position(|id| *id == "worldInfoAfter").unwrap();
    let bracket_idx = ids
        .iter()
        .position(|id| *id == "luna:bracket_style")
        .unwrap();

    assert!(scenario_idx < overlay_idx);
    assert!(overlay_idx < wi_after_idx);
    assert!(bracket_idx > wi_after_idx);

    let overlay_msg = &result.messages[overlay_idx];
    assert!(overlay_msg.content.contains("沈清河对User格外耐心"));

    let bracket_msg = &result.messages[bracket_idx];
    assert!(bracket_msg.content.contains("增加细腻的"));

    let default_style = build_prompt(&PromptBuildInput {
        character: test_character(),
        messages: history(2),
        preset: Some(default_chat_preset()),
        bracket_style: Some("default".into()),
        ..Default::default()
    });
    assert!(default_style
        .messages
        .iter()
        .all(|m| m.identifier.as_deref() != Some("luna:bracket_style")));
}
