use std::ffi::{CStr, CString};
use std::os::raw::c_char;

use luna_core::{
    luna_activate_world_info, luna_apply_macros, luna_apply_regex, luna_build_prompt,
    luna_core_version, luna_export_character_png_b64, luna_extract_html_status,
    luna_extract_reasoning, luna_free_string, luna_import_preset_json,
    luna_import_world_info_json, luna_parse_character_json, luna_parse_character_png_b64,
};
use serde_json::{json, Value};

fn call_and_free(ptr: *mut c_char) -> Value {
    assert!(!ptr.is_null(), "FFI function returned null pointer");
    let json_str = unsafe { CStr::from_ptr(ptr).to_str().expect("valid UTF-8").to_string() };
    luna_free_string(ptr);
    serde_json::from_str(&json_str).expect("valid JSON envelope")
}

fn cstr(s: &str) -> CString {
    CString::new(s).expect("CString")
}

#[test]
fn test_ffi_full_contract_roundtrip() {
    // 1. version
    let ver = call_and_free(luna_core_version());
    assert_eq!(ver["ok"], true);
    assert_eq!(ver["data"], "1.0.0");

    // 2. parse character json
    let raw_char = json!({
        "spec": "chara_card_v2",
        "spec_version": "2.0",
        "data": {
            "name": "林汐 Zero-7",
            "description": "赛博义体少女",
            "first_mes": "你好，{{user}}。",
            "tags": ["赛博朋克"]
        }
    })
    .to_string();
    let c_raw = cstr(&raw_char);
    let parsed_char = call_and_free(luna_parse_character_json(c_raw.as_ptr()));
    assert_eq!(parsed_char["ok"], true);
    assert_eq!(parsed_char["data"]["name"], "林汐 Zero-7");
    assert_eq!(parsed_char["data"]["firstMes"], "你好，{{user}}。");

    // 3. export & parse character PNG b64
    let empty_png = cstr("");
    let char_json = cstr(&parsed_char["data"].to_string());
    let exported = call_and_free(luna_export_character_png_b64(
        empty_png.as_ptr(),
        char_json.as_ptr(),
    ));
    assert_eq!(exported["ok"], true);
    let png_b64 = exported["data"].as_str().expect("base64 png");
    let c_png_b64 = cstr(png_b64);
    let parsed_png = call_and_free(luna_parse_character_png_b64(c_png_b64.as_ptr()));
    assert_eq!(parsed_png["ok"], true);
    assert_eq!(parsed_png["data"]["name"], "林汐 Zero-7");

    // 4. import & activate world info
    let wi_raw = cstr(
        &json!({
            "entries": {
                "0": {
                    "key": ["霓虹城"],
                    "content": "霓虹城终年酸雨绵绵。",
                    "order": 100,
                    "position": 0
                }
            }
        })
        .to_string(),
    );
    let wi_name = cstr("赛博设定集");
    let imported_wi = call_and_free(luna_import_world_info_json(
        wi_raw.as_ptr(),
        wi_name.as_ptr(),
    ));
    assert_eq!(imported_wi["ok"], true);
    assert_eq!(imported_wi["data"]["name"], "赛博设定集");

    let wi_payload = cstr(
        &json!({
            "books": [imported_wi["data"]],
            "messages": [{"role": "user", "content": "欢迎来到霓虹城"}]
        })
        .to_string(),
    );
    let activated = call_and_free(luna_activate_world_info(wi_payload.as_ptr()));
    assert_eq!(activated["ok"], true);
    assert_eq!(activated["data"]["activated"].as_array().unwrap().len(), 1);

    // 5. macros
    let macro_text = cstr("{{char}}对{{user}}挥手{{// ignore}} [{{customTag}}]");
    let macro_ctx = cstr(
        &json!({
            "char": "林汐",
            "user": "旅人",
            "variables": { "customTag": "OK" }
        })
        .to_string(),
    );
    let macro_res = call_and_free(luna_apply_macros(macro_text.as_ptr(), macro_ctx.as_ptr()));
    assert_eq!(macro_res["ok"], true);
    assert_eq!(macro_res["data"], "林汐对旅人挥手 [OK]");

    // 6. regex
    let rx_payload = cstr(
        &json!({
            "text": "Hello [secret] world",
            "scripts": [{
                "id": "s1",
                "scriptName": "Hide secret",
                "findRegex": "/\\[secret\\]/g",
                "replaceString": "***",
                "placement": [2],
                "disabled": false,
                "markdownOnly": false,
                "promptOnly": false
            }],
            "placement": 2,
            "isDisplay": true
        })
        .to_string(),
    );
    let rx_res = call_and_free(luna_apply_regex(rx_payload.as_ptr()));
    assert_eq!(rx_res["ok"], true);
    assert_eq!(rx_res["data"], "Hello *** world");

    // 7. import preset & build prompt
    let preset_raw = cstr(&json!({ "temp": 0.75, "openai_max_tokens": 512 }).to_string());
    let preset_name = cstr("FFI Preset");
    let imported_preset = call_and_free(luna_import_preset_json(
        preset_raw.as_ptr(),
        preset_name.as_ptr(),
    ));
    assert_eq!(imported_preset["ok"], true);
    assert_eq!(imported_preset["data"]["name"], "FFI Preset");

    let build_payload = cstr(
        &json!({
            "character": parsed_char["data"],
            "preset": imported_preset["data"],
            "worldBooks": [imported_wi["data"]],
            "messages": [{"id": "1", "role": "user", "content": "霓虹城今天下雨吗？"}]
        })
        .to_string(),
    );
    let prompt_res = call_and_free(luna_build_prompt(build_payload.as_ptr()));
    assert_eq!(prompt_res["ok"], true);
    assert!(prompt_res["data"]["messages"].as_array().unwrap().len() >= 3);

    // 8. extract reasoning & html status
    let think_text = cstr("<think>推理过程</think>正式回复");
    let think_res = call_and_free(luna_extract_reasoning(think_text.as_ptr()));
    assert_eq!(think_res["ok"], true);
    assert_eq!(think_res["data"]["reasoning"], "推理过程");
    assert_eq!(think_res["data"]["content"], "正式回复");

    let html_text = cstr("剧情文本\n```html\n<div class=\"status\">HP 99</div>\n```");
    let html_res = call_and_free(luna_extract_html_status(html_text.as_ptr()));
    assert_eq!(html_res["ok"], true);
    assert_eq!(html_res["data"]["cleanContent"], "剧情文本");
    assert_eq!(html_res["data"]["htmlBlocks"].as_array().unwrap().len(), 1);

    // 9. Error envelope on null pointer & null free safety
    let err_res = call_and_free(luna_parse_character_json(std::ptr::null()));
    assert_eq!(err_res["ok"], false);
    assert!(err_res["error"].as_str().unwrap().contains("Null pointer"));
    luna_free_string(std::ptr::null_mut());
}
