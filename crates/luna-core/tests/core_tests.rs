use std::collections::HashMap;

use luna_core::card::{
    create_minimal_png, export_character_png, export_character_png_b64, parse_character_json,
    parse_character_png, parse_character_png_b64, to_character_card_v2,
};
use luna_core::macros::{apply_macros, MacroContext};
use luna_core::models::{
    AppMode, CharacterBookV2, CharacterBookV2Entry, ChatMessage, LunaCharacter, Persona,
    PromptRole, RegexScript, StoryMemoryEntry, WorldInfoEntry, WorldInfoPosition,
};
use luna_core::plugins_helper::{
    extract_html_status, extract_reasoning, provider_presets, provider_presets_json,
};
use luna_core::prompt::{
    build_prompt, default_chat_preset, export_st_preset_json, import_st_preset_json,
    PromptBuildInput,
};
use luna_core::regex_engine::{apply_regex_scripts, import_regex_scripts, RegexApplyOptions};
use luna_core::world_info::{
    activate_world_info, export_world_info_json, import_world_info_json, SimpleMessage,
    WorldInfoActivationOptions,
};
use serde_json::json;

fn sample_character() -> LunaCharacter {
    LunaCharacter {
        id: "char-shen".to_string(),
        name: "沈清河".to_string(),
        description: "江南烟雨中的执伞书生，实为天机阁阁主。".to_string(),
        personality: "温润如玉，腹黑深沉".to_string(),
        scenario: "初春雨夜的青石巷茶馆".to_string(),
        first_mes: "伞檐倾斜，露出一双含笑的桃花眼：「{{user}}，避雨么？」".to_string(),
        mes_example: "<START>\n{{user}}: 你是谁？\n{{char}}: 不过一介听雨人。".to_string(),
        creator_notes: "LunaTavern V2 test card".to_string(),
        system_prompt: String::new(),
        post_history_instructions: String::new(),
        alternate_greetings: vec!["雨势渐大，茶已温好。".to_string()],
        character_book: Some(CharacterBookV2 {
            name: Some("天机阁秘录".to_string()),
            description: Some("内嵌世界书".to_string()),
            scan_depth: Some(4),
            token_budget: None,
            recursive_scanning: Some(true),
            extensions: Default::default(),
            entries: vec![CharacterBookV2Entry {
                id: Some(json!(0)),
                keys: vec!["天机阁".to_string()],
                secondary_keys: vec![],
                comment: "天机阁设定".to_string(),
                content: "天机阁隐于江南水乡，掌握天下情报。".to_string(),
                constant: false,
                selective: true,
                selective_logic: 0,
                insertion_order: 50,
                enabled: true,
                position: WorldInfoPosition::BeforeChar,
                depth: 4,
                role: PromptRole::System,
                probability: 100.0,
                case_sensitive: None,
                match_whole_words: None,
                prevent_recursion: None,
                exclude_recursion: None,
                scan_depth: None,
                sticky: None,
                cooldown: None,
                delay: None,
                extensions: Default::default(),
            }],
        }),
        tags: vec!["古风".to_string(), "权谋".to_string()],
        creator: "Luna".to_string(),
        character_version: "2.0".to_string(),
        extensions: Default::default(),
        avatar: "assets/characters/char_shen.jpg".to_string(),
        cover: None,
        category: Some("古风仙侠".to_string()),
        tagline: Some("听雨楼前执伞人".to_string()),
        created_at: 1700000000000,
        updated_at: 1700000000000,
        is_builtin: Some(true),
        pinned: Some(false),
        world_book_ids: vec!["wb-1".to_string()],
    }
}

#[test]
fn test_app_mode_and_dual_case_serde() {
    let local: AppMode = serde_json::from_str("\"local\"").unwrap();
    let self_hosted: AppMode = serde_json::from_str("\"self-hosted\"").unwrap();
    let cloud: AppMode = serde_json::from_str("\"cloud\"").unwrap();
    assert_eq!(local, AppMode::Local);
    assert_eq!(self_hosted, AppMode::SelfHosted);
    assert_eq!(cloud, AppMode::Cloud);
    assert_eq!(serde_json::to_string(&self_hosted).unwrap(), "\"self-hosted\"");

    // Snake_case ST fields deserialize cleanly into camelCase Rust structs
    let entry: WorldInfoEntry = serde_json::from_value(json!({
        "id": "e1",
        "key": ["dragon"],
        "keysecondary": ["fire"],
        "insertion_order": 77,
        "case_sensitive": true,
        "match_whole_words": true,
        "prevent_recursion": true,
        "exclude_recursion": false,
        "content": "Dragons breathe fire.",
        "position": 1
    }))
    .unwrap();
    assert_eq!(entry.keys, vec!["dragon"]);
    assert_eq!(entry.secondary_keys, vec!["fire"]);
    assert_eq!(entry.order, 77);
    assert_eq!(entry.case_sensitive, Some(true));
    assert_eq!(entry.match_whole_words, Some(true));
    assert_eq!(entry.prevent_recursion, Some(true));
    assert_eq!(entry.exclude_recursion, Some(false));
    assert_eq!(entry.position, WorldInfoPosition::AfterChar);
}

#[test]
fn test_v2_png_roundtrip_and_replace() {
    let char_orig = sample_character();
    let base_png = create_minimal_png();

    let exported = export_character_png(&base_png, &char_orig).expect("export PNG");
    // Export again to make sure old chara chunk is replaced without duplication
    let exported_twice = export_character_png(&exported, &char_orig).expect("re-export PNG");
    assert_eq!(exported, exported_twice);

    let parsed = parse_character_png(&exported_twice).expect("parse exported PNG");
    assert_eq!(parsed.name, char_orig.name);
    assert_eq!(parsed.description, char_orig.description);
    assert_eq!(parsed.first_mes, char_orig.first_mes);
    assert_eq!(parsed.alternate_greetings, char_orig.alternate_greetings);
    assert_eq!(parsed.category, char_orig.category);
    assert_eq!(parsed.tagline, char_orig.tagline);
    assert_eq!(parsed.world_book_ids, char_orig.world_book_ids);
    assert_eq!(
        parsed.character_book.as_ref().unwrap().entries.len(),
        1
    );

    // Base64 wrapper with empty PNG fallback and data URI prefix
    let b64 = export_character_png_b64("", &char_orig).expect("export b64");
    let data_uri = format!("data:image/png;base64,{}", b64);
    let parsed_b64 = parse_character_png_b64(&data_uri).expect("parse b64");
    assert_eq!(parsed_b64.name, "沈清河");

    // V2 JSON envelope verification
    let v2 = to_character_card_v2(&char_orig);
    assert_eq!(v2.spec, "chara_card_v2");
    assert_eq!(v2.spec_version, "2.0");
    let v2_val = serde_json::to_value(&v2).unwrap();
    assert_eq!(v2_val["data"]["first_mes"], char_orig.first_mes);

    // V1 flat JSON parsing
    let v1 = parse_character_json(&json!({
        "name": "Alice",
        "description": "Wonderland traveler",
        "first_mes": "Hello!"
    }))
    .unwrap();
    assert_eq!(v1.name, "Alice");
    assert_eq!(v1.first_mes, "Hello!");
}

#[test]
fn test_world_info_import_export_selective_recursion_and_budget() {
    let raw_st = json!({
        "name": "Test Lorebook",
        "recursive_scanning": true,
        "entries": {
            "0": {
                "uid": 0,
                "key": ["moon"],
                "keysecondary": ["silver", "eclipse"],
                "selective": true,
                "selectiveLogic": 0,
                "content": "The silver moon illuminates the Obsidian Tower.",
                "comment": "Moon",
                "order": 100,
                "position": 0,
                "disable": false,
                "constant": false
            },
            "1": {
                "uid": 1,
                "key": ["/obsidian\\s+tower/i"],
                "content": "Inside the Obsidian Tower rests the Starlight Relic.",
                "comment": "Tower (recursive)",
                "order": 200,
                "position": 1,
                "disable": false,
                "preventRecursion": false
            },
            "2": {
                "uid": 2,
                "key": ["Starlight Relic"],
                "content": "Should not activate because excluded from recursion.",
                "comment": "Excluded",
                "order": 300,
                "position": 4,
                "depth": 2,
                "excludeRecursion": true
            },
            "3": {
                "uid": 3,
                "key": [],
                "content": "Always active world rule.",
                "comment": "Constant",
                "order": 10,
                "position": 0,
                "constant": true,
                "preventRecursion": true
            },
            "4": {
                "uid": 4,
                "key": ["moon"],
                "keysecondary": ["sun", "dawn"],
                "selective": true,
                "selectiveLogic": 2,
                "content": "Nighttime lore (NOT_ANY sun/dawn).",
                "comment": "NotAny",
                "order": 150,
                "position": 4,
                "depth": 1,
                "role": 0
            },
            "5": {
                "uid": 5,
                "key": ["cat"],
                "matchWholeWords": true,
                "content": "Should not match 'caterpillar'.",
                "order": 90,
                "position": 0
            }
        }
    });

    let book = import_world_info_json(&raw_st, None).expect("import WI");
    assert_eq!(book.name, "Test Lorebook");
    assert_eq!(book.entries.len(), 6);

    let exported = export_world_info_json(&book);
    let reimported = import_world_info_json(&exported, None).expect("reimport WI");
    assert_eq!(reimported.entries.len(), 6);

    let messages = vec![SimpleMessage {
        role: "user".to_string(),
        content: "We watch the silver moon rise near a caterpillar.".to_string(),
    }];

    let res = activate_world_info(
        &[book.clone()],
        &messages,
        &WorldInfoActivationOptions::default(),
    );

    let comments: Vec<&str> = res.activated.iter().map(|e| e.comment.as_str()).collect();
    // Constant(10), Moon(100), NotAny(150), Tower(200) — sorted ascending by order
    assert_eq!(comments, vec!["Constant", "Moon", "NotAny", "Tower (recursive)"]);
    assert_eq!(res.by_position.before_char.len(), 2);
    assert_eq!(res.by_position.after_char.len(), 1);
    assert_eq!(res.by_position.at_depth.len(), 1);

    // Budget cutoff: allow only ~15 tokens -> Constant + highest order entry
    let budgeted = activate_world_info(
        &[book],
        &messages,
        &WorldInfoActivationOptions {
            max_budget_tokens: Some(20),
            ..Default::default()
        },
    );
    assert!(budgeted.budget_trimmed_count >= 2);
    assert!(budgeted.activated.iter().any(|e| e.constant));
}

#[test]
fn test_macros_engine_and_custom_overrides() {
    let mut vars = HashMap::new();
    vars.insert("guild".to_string(), "月影阁".to_string());
    vars.insert("customOverride".to_string(), "override-ok".to_string());

    let ctx = MacroContext {
        char: Some("沈清河".to_string()),
        user: Some("林晚".to_string()),
        persona: Some("一位旅人".to_string()),
        description: Some("青衣书生".to_string()),
        personality: Some("从容".to_string()),
        scenario: Some("雨夜茶馆".to_string()),
        last_message: Some("请坐".to_string()),
        last_user_message: Some("你好".to_string()),
        last_char_message: Some("请坐".to_string()),
        now_rfc3339: Some("2026-12-29T14:30:00Z".to_string()),
        seed: Some(42),
        variables: vars,
        ..Default::default()
    };

    let template = concat!(
        "{{// hidden comment\nspanning lines}}",
        "{{char}}对{{user}}({{persona}})说：今天是{{date}} {{time}} {{weekday}}，",
        "地点：{{scenario}}，帮派：{{guild}}，掷骰：{{roll:2d6+3}}，随机：{{random:茶,酒,剑}}，",
        "上句：{{lastUserMessage}}/{{lastCharMessage}}"
    );

    let out = apply_macros(template, &ctx);
    assert!(!out.contains("hidden comment"));
    assert!(out.contains("沈清河对林晚(一位旅人)说：今天是2026-12-29 14:30 Tuesday"));
    assert!(out.contains("地点：雨夜茶馆，帮派：月影阁"));
    assert!(out.contains("上句：你好/请坐"));

    // Verify deterministic roll is within [5, 15]
    let roll_val: i32 = apply_macros("{{roll:2d6+3}}", &ctx).parse().unwrap();
    assert!((5..=15).contains(&roll_val));

    // Verify random picks one of the choices
    let choice = apply_macros("{{random:茶,酒,剑}}", &ctx);
    assert!(["茶", "酒", "剑"].contains(&choice.as_str()));
}

#[test]
fn test_regex_engine() {
    let scripts = import_regex_scripts(&json!([
        {
            "id": "r1",
            "scriptName": "Strip OOC for prompt",
            "findRegex": "/\\(OOC:.*?\\)/gi",
            "replaceString": "",
            "placement": [1, 2],
            "promptOnly": true,
            "markdownOnly": false,
            "disabled": false
        },
        {
            "id": "r2",
            "scriptName": "Format action with trim and match",
            "findRegex": "/\\*([^*]+)\\*/g",
            "replaceString": "【{{match}}】($1)",
            "trimStrings": ["*"],
            "placement": [2],
            "markdownOnly": true,
            "minDepth": 0,
            "maxDepth": 2
        }
    ]));

    assert_eq!(scripts.len(), 2);

    // Prompt pass strips OOC, skips markdownOnly script
    let prompt_out = apply_regex_scripts(
        "*微笑* 你好 (OOC: test note)",
        &scripts,
        &RegexApplyOptions {
            placement: 2,
            is_display: false,
            is_prompt: true,
            depth: Some(0),
            ..Default::default()
        },
    );
    assert_eq!(prompt_out, "*微笑* 你好 ");

    // Display pass runs markdownOnly script, skips promptOnly script
    let display_out = apply_regex_scripts(
        "*微笑* 你好 (OOC: test note)",
        &scripts,
        &RegexApplyOptions {
            placement: 2,
            is_display: true,
            is_prompt: false,
            depth: Some(1),
            ..Default::default()
        },
    );
    assert_eq!(display_out, "【微笑】(微笑) 你好 (OOC: test note)");

    // Depth outside maxDepth skips r2
    let deep_out = apply_regex_scripts(
        "*微笑*",
        &scripts,
        &RegexApplyOptions {
            placement: 2,
            is_display: true,
            is_prompt: false,
            depth: Some(5),
            ..Default::default()
        },
    );
    assert_eq!(deep_out, "*微笑*");
}

#[test]
fn test_prompt_builder_and_preset_import() {
    let raw_st_preset = json!({
        "name": "ST Custom",
        "temp": 0.9,
        "top_p": 0.95,
        "openai_max_tokens": 512,
        "openai_max_context": 8192,
        "stream_openai": true,
        "prompts": default_chat_preset().prompts,
        "prompt_order": [
            {
                "character_id": 100001,
                "order": default_chat_preset().prompt_order
            }
        ]
    });

    let preset = import_st_preset_json(&raw_st_preset, None).expect("import preset");
    assert_eq!(preset.name, "ST Custom");
    assert_eq!(preset.max_tokens, 512);
    assert_eq!(preset.max_context, 8192);
    let exported = export_st_preset_json(&preset);
    assert_eq!(exported["openai_max_tokens"], 512);

    let character = sample_character();
    let persona = Persona {
        id: "p1".to_string(),
        name: "林晚".to_string(),
        description: "手提灯笼的江湖画师".to_string(),
        ..Default::default()
    };

    let messages = vec![
        ChatMessage {
            id: "m1".to_string(),
            role: PromptRole::Assistant,
            content: "旧回复".to_string(),
            swipes: vec!["旧回复".to_string(), "你好，{{user}}，听说你查过天机阁？".to_string()],
            swipe_id: 1,
            ..Default::default()
        },
        ChatMessage {
            id: "m2".to_string(),
            role: PromptRole::User,
            content: "是的，我想了解天机阁。 (OOC: keep it brief)".to_string(),
            ..Default::default()
        },
    ];

    let story_memories = vec![
        StoryMemoryEntry {
            id: "mem1".to_string(),
            character_id: character.id.clone(),
            title: "初遇".to_string(),
            content: "林晚在雨夜借了沈清河一把油纸伞。".to_string(),
            enabled: true,
            ..Default::default()
        },
        StoryMemoryEntry {
            id: "mem2".to_string(),
            character_id: character.id.clone(),
            title: "已禁用".to_string(),
            content: "不应注入".to_string(),
            enabled: false,
            ..Default::default()
        },
    ];

    let regex_scripts = vec![RegexScript {
        id: "rx1".to_string(),
        script_name: "Strip OOC".to_string(),
        find_regex: "/\\s*\\(OOC:.*?\\)/gi".to_string(),
        replace_string: String::new(),
        placement: vec![1],
        prompt_only: true,
        ..Default::default()
    }];

    let result = build_prompt(&PromptBuildInput {
        character,
        persona: Some(persona),
        preset: Some(preset),
        messages,
        world_books: vec![],
        story_memories,
        regex_scripts,
        ..Default::default()
    });

    // Embedded character_book entry "天机阁设定" should activate!
    assert_eq!(result.activated_world_info.activated.len(), 1);
    assert!(result
        .messages
        .iter()
        .any(|m| m.identifier.as_deref() == Some("worldInfoBefore")
            && m.content.contains("天机阁隐于江南水乡")));
    // Story memory injected, disabled memory excluded
    assert!(result
        .messages
        .iter()
        .any(|m| m.identifier.as_deref() == Some("luna.story-memory")
            && m.content.contains("油纸伞")
            && !m.content.contains("不应注入")));
    // Active swipe used with macro substituted
    assert!(result
        .messages
        .iter()
        .any(|m| m.role == PromptRole::Assistant && m.content.contains("林晚")));
    // Prompt regex stripped OOC from user message
    assert!(result
        .messages
        .iter()
        .any(|m| m.role == PromptRole::User && !m.content.contains("OOC")));
    assert_eq!(result.trimmed_history_count, 0);
}

#[test]
fn test_reasoning_html_and_provider_presets() {
    // Closed Chinese <think> block
    let r1 = extract_reasoning("<think>先分析角色语气与雨夜氛围</think>\n他轻轻收拢油纸伞。");
    assert_eq!(
        r1.reasoning.as_deref(),
        Some("先分析角色语气与雨夜氛围")
    );
    assert_eq!(r1.content, "他轻轻收拢油纸伞。");
    assert!(r1.closed);

    // Unclosed streaming <thought> block
    let r2 = extract_reasoning("<thought>正在推演下一句台词...");
    assert_eq!(r2.reasoning.as_deref(), Some("正在推演下一句台词..."));
    assert_eq!(r2.content, "");
    assert!(!r2.closed);

    // HTML status extraction (fenced + nested div + details)
    let html_input = concat!(
        "夜色渐深。\n\n",
        "<style>.status-card { color: #fff; }</style>\n",
        "<div class=\"status-card\"><div>好感度：85</div></div>\n\n",
        "<details><summary>背包</summary><p>油纸伞</p></details>\n\n",
        "```html\n<div class=\"hud\">HP: 100</div>\n```\n",
        "他微微一笑。"
    );
    let extracted = extract_html_status(html_input);
    assert_eq!(extracted.html_blocks.len(), 3);
    assert!(extracted.clean_content.contains("夜色渐深。"));
    assert!(extracted.clean_content.contains("他微微一笑。"));
    assert!(!extracted.clean_content.contains("好感度"));
    assert!(!extracted.clean_content.contains("HP: 100"));

    // Provider presets
    let presets = provider_presets();
    assert_eq!(presets.len(), 8);
    let keys: Vec<&str> = presets.iter().map(|p| p.key.as_str()).collect();
    assert!(keys.contains(&"deepseek"));
    assert!(keys.contains(&"siliconflow"));
    assert!(keys.contains(&"doubao"));
    assert!(keys.contains(&"minimax"));
    assert!(keys.contains(&"custom-openai"));
    let json_str = provider_presets_json();
    assert!(json_str.contains("DeepSeek"));
    assert!(json_str.contains("硅基流动"));
}

#[test]
fn test_world_info_selective_logic_not_all_and_all_and_prevent_recursion() {
    let raw = json!({
        "entries": [
            {
                "id": "and_all",
                "keys": ["blade"],
                "secondary_keys": ["ice", "ancient"],
                "selective": true,
                "selectiveLogic": 3,
                "content": "Triggers only if BOTH ice and ancient match.",
                "order": 100
            },
            {
                "id": "not_all",
                "keys": ["blade"],
                "secondary_keys": ["ice", "fire"],
                "selective": true,
                "selectiveLogic": 1,
                "content": "Triggers when NOT ALL of ice+fire are present.",
                "order": 110
            },
            {
                "id": "blocker",
                "keys": ["portal"],
                "content": "Mentions secret_vault but prevents recursion.",
                "prevent_recursion": true,
                "order": 120
            },
            {
                "id": "vault",
                "keys": ["secret_vault"],
                "content": "Must NOT be triggered by blocker.",
                "order": 130
            }
        ]
    });

    let book = import_world_info_json(&raw, Some("LogicTest")).unwrap();
    let msgs = vec![SimpleMessage {
        role: "user".to_string(),
        content: "He drew an ancient ice blade near the portal.".to_string(),
    }];

    let res = activate_world_info(&[book], &msgs, &WorldInfoActivationOptions::default());
    let ids: Vec<&str> = res.activated.iter().map(|e| e.id.as_str()).collect();
    assert_eq!(ids, vec!["and_all", "not_all", "blocker"]);
}

#[test]
fn test_prompt_history_trimming_and_authors_note_depth() {
    let mut preset = default_chat_preset();
    // Small context window so old messages get trimmed
    preset.max_context = 420;
    preset.max_tokens = 120;

    let mut messages = Vec::new();
    for i in 0..15 {
        messages.push(ChatMessage {
            id: format!("m{}", i),
            role: if i % 2 == 0 {
                PromptRole::User
            } else {
                PromptRole::Assistant
            },
            content: format!("这是第 {} 轮对话，包含一段较长的中文剧情描述用来测试上下文预算裁剪逻辑。", i),
            ..Default::default()
        });
    }

    let result = build_prompt(&PromptBuildInput {
        character: sample_character(),
        preset: Some(preset),
        messages,
        authors_note: Some("[Author Note: 保持悬疑氛围]".to_string()),
        authors_note_depth: Some(1),
        ..Default::default()
    });

    assert!(result.trimmed_history_count > 0);
    // Newest message (m14) must always be kept
    assert!(result.messages.iter().any(|m| m.content.contains("第 14 轮")));
    // Author's Note must be injected
    assert!(result
        .messages
        .iter()
        .any(|m| m.identifier.as_deref() == Some("authorsNote")
            && m.content.contains("保持悬疑氛围")));
}

#[test]
fn test_regex_substitute_modes_and_invalid_png_error() {
    let scripts = vec![RegexScript {
        id: "sub_escaped".to_string(),
        script_name: "Match escaped char name".to_string(),
        find_regex: "/{{char}}/g".to_string(),
        replace_string: "[HERO]".to_string(),
        placement: vec![2],
        substitute_regex: 2,
        ..Default::default()
    }];

    let out = apply_regex_scripts(
        "Unit (A+B) arrived.",
        &scripts,
        &RegexApplyOptions {
            placement: 2,
            is_display: true,
            is_prompt: false,
            macro_context: Some(MacroContext {
                char: Some("Unit (A+B)".to_string()),
                ..Default::default()
            }),
            ..Default::default()
        },
    );
    assert_eq!(out, "[HERO] arrived.");

    // Invalid PNG bytes should error cleanly
    assert!(parse_character_png(b"not a png").is_err());
    // Valid PNG without chara/ccv3 chunk should error cleanly
    let bare_png = create_minimal_png();
    assert!(parse_character_png(&bare_png).is_err());
}

#[test]
fn test_world_info_timed_effects_delay_sticky_cooldown() {
    let raw = json!({
        "name": "TimedLore",
        "scan_depth": 1,
        "entries": [
            {
                "id": "delayed_const",
                "keys": [],
                "content": "Revealed only after turn 3.",
                "constant": true,
                "delay": 3,
                "order": 10
            },
            {
                "id": "sticky_cool",
                "keys": ["dragon"],
                "content": "The red dragon awakens.",
                "sticky": 2,
                "cooldown": 2,
                "order": 20
            }
        ]
    });

    let book = import_world_info_json(&raw, None).unwrap();
    let opts = WorldInfoActivationOptions::default();

    // Turn 1: "dragon" triggers sticky_cool; delayed_const is still delayed (len=1 < 3)
    let m1 = vec![SimpleMessage { role: "user".into(), content: "A dragon flew by.".into() }];
    let r1 = activate_world_info(&[book.clone()], &m1, &opts);
    let ids1: Vec<&str> = r1.activated.iter().map(|e| e.id.as_str()).collect();
    assert_eq!(ids1, vec!["sticky_cool"]);

    // Turn 2: no keyword, but sticky=2 keeps sticky_cool active (elapsed=1 < 2); delayed_const still delayed
    let mut m2 = m1.clone();
    m2.push(SimpleMessage { role: "assistant".into(), content: "The sky grows quiet.".into() });
    let r2 = activate_world_info(&[book.clone()], &m2, &opts);
    let ids2: Vec<&str> = r2.activated.iter().map(|e| e.id.as_str()).collect();
    assert_eq!(ids2, vec!["sticky_cool"]);

    // Turn 3: keyword appears again, but elapsed=2 is inside cooldown [2, 4) -> blocked!
    // Meanwhile len=3 >= delay(3) -> delayed_const activates!
    let mut m3 = m2.clone();
    m3.push(SimpleMessage { role: "user".into(), content: "dragon again!".into() });
    let r3 = activate_world_info(&[book.clone()], &m3, &opts);
    let ids3: Vec<&str> = r3.activated.iter().map(|e| e.id.as_str()).collect();
    assert_eq!(ids3, vec!["delayed_const"]);

    // Turn 4: elapsed=3 is still inside cooldown [2, 4) -> blocked!
    let mut m4 = m3.clone();
    m4.push(SimpleMessage { role: "user".into(), content: "dragon thrice!".into() });
    let r4 = activate_world_info(&[book.clone()], &m4, &opts);
    let ids4: Vec<&str> = r4.activated.iter().map(|e| e.id.as_str()).collect();
    assert_eq!(ids4, vec!["delayed_const"]);

    // Turn 5: elapsed=4 >= sticky(2) + cooldown(2) -> cooldown finished, re-triggers!
    let mut m5 = m4.clone();
    m5.push(SimpleMessage { role: "user".into(), content: "The dragon returns!".into() });
    let r5 = activate_world_info(&[book], &m5, &opts);
    let ids5: Vec<&str> = r5.activated.iter().map(|e| e.id.as_str()).collect();
    assert_eq!(ids5, vec!["delayed_const", "sticky_cool"]);
}

#[test]
fn test_prefix_cache_friendly_and_reroll_directive() {
    let raw = json!({
        "name": "CacheBook",
        "entries": [
            {
                "id": "static_rule",
                "keys": [],
                "content": "STATIC_WORLD_RULE",
                "constant": true,
                "position": "before_char",
                "order": 10
            },
            {
                "id": "dynamic_sword",
                "keys": ["blade"],
                "content": "DYNAMIC_BLADE_LORE",
                "constant": false,
                "position": "after_char",
                "order": 20
            }
        ]
    });
    let book = import_world_info_json(&raw, None).unwrap();
    let msgs = vec![
        ChatMessage { id: "m1".into(), role: PromptRole::User, content: "Hello.".into(), ..Default::default() },
        ChatMessage { id: "m2".into(), role: PromptRole::Assistant, content: "Welcome.".into(), ..Default::default() },
        ChatMessage { id: "m3".into(), role: PromptRole::User, content: "Tell me about the blade.".into(), ..Default::default() },
    ];

    let res = build_prompt(&PromptBuildInput {
        character: sample_character(),
        messages: msgs,
        world_books: vec![book],
        prefix_cache_friendly: true,
        reroll_directive: Some("保持冷淡语气，不要替{{user}}做动作。".into()),
        ..Default::default()
    });

    // Static constant entry stays in worldInfoBefore
    assert!(res.messages.iter().any(|m| {
        m.identifier.as_deref() == Some("worldInfoBefore") && m.content.contains("STATIC_WORLD_RULE")
    }));
    // Dynamic entry is rerouted out of worldInfoAfter into wi:dynamic_tail inside chatHistory
    assert!(!res.messages.iter().any(|m| {
        m.identifier.as_deref() == Some("worldInfoAfter") && m.content.contains("DYNAMIC_BLADE_LORE")
    }));
    let tail_pos = res
        .messages
        .iter()
        .position(|m| m.identifier.as_deref() == Some("wi:dynamic_tail") && m.content.contains("DYNAMIC_BLADE_LORE"))
        .expect("dynamic lore should be routed to wi:dynamic_tail");
    let first_history_pos = res
        .messages
        .iter()
        .position(|m| m.identifier.as_deref() == Some("chatHistory"))
        .unwrap();
    assert!(tail_pos > first_history_pos, "wi:dynamic_tail must land after history prefix");

    // Reroll directive lands at the very end with macro substitution
    let last = res.messages.last().unwrap();
    assert_eq!(last.identifier.as_deref(), Some("luna:reroll_directive"));
    assert!(last.content.contains("不要替User做动作"));
}
