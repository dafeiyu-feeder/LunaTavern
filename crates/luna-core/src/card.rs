use base64::engine::general_purpose::{STANDARD, STANDARD_NO_PAD, URL_SAFE, URL_SAFE_NO_PAD};
use base64::Engine;
use serde_json::{Map, Value};

use crate::error::{LunaError, LunaResult};
use crate::models::{
    CharacterBookV2, CharacterBookV2Entry, CharacterCardV2, CharacterCardV2Data, LunaCharacter,
    PromptRole, WorldInfoPosition,
};
use crate::utils::{generate_id, now_millis};

const PNG_SIGNATURE: [u8; 8] = [0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a];

struct PngChunk<'a> {
    chunk_type: [u8; 4],
    data: &'a [u8],
    raw: &'a [u8],
}

fn is_png(bytes: &[u8]) -> bool {
    bytes.len() >= 8 && bytes[..8] == PNG_SIGNATURE
}

fn parse_png_chunks(bytes: &[u8]) -> LunaResult<Vec<PngChunk<'_>>> {
    if !is_png(bytes) {
        return Err(LunaError::InvalidPng(
            "missing 8-byte PNG signature".to_string(),
        ));
    }

    let mut chunks = Vec::new();
    let mut offset = 8usize;

    while offset + 12 <= bytes.len() {
        let length = u32::from_be_bytes([
            bytes[offset],
            bytes[offset + 1],
            bytes[offset + 2],
            bytes[offset + 3],
        ]) as usize;
        let chunk_type = [
            bytes[offset + 4],
            bytes[offset + 5],
            bytes[offset + 6],
            bytes[offset + 7],
        ];
        let data_start = offset + 8;
        let data_end = data_start
            .checked_add(length)
            .ok_or_else(|| LunaError::InvalidPng("chunk length overflow".to_string()))?;
        let raw_end = data_end
            .checked_add(4)
            .ok_or_else(|| LunaError::InvalidPng("chunk CRC offset overflow".to_string()))?;

        if raw_end > bytes.len() {
            let type_str = String::from_utf8_lossy(&chunk_type);
            return Err(LunaError::InvalidPng(format!(
                "truncated PNG chunk \"{}\" at offset {}",
                type_str, offset
            )));
        }

        chunks.push(PngChunk {
            chunk_type,
            data: &bytes[data_start..data_end],
            raw: &bytes[offset..raw_end],
        });

        offset = raw_end;
        if &chunk_type == b"IEND" {
            break;
        }
    }

    Ok(chunks)
}

fn build_png_chunk(chunk_type: &[u8; 4], data: &[u8]) -> Vec<u8> {
    let mut out = Vec::with_capacity(12 + data.len());
    out.extend_from_slice(&(data.len() as u32).to_be_bytes());
    out.extend_from_slice(chunk_type);
    out.extend_from_slice(data);
    let crc = crc32fast::hash(&out[4..]);
    out.extend_from_slice(&crc.to_be_bytes());
    out
}

fn build_text_chunk(keyword: &str, text: &str) -> Vec<u8> {
    let mut data = Vec::with_capacity(keyword.len() + 1 + text.len());
    data.extend_from_slice(keyword.as_bytes());
    data.push(0);
    data.extend_from_slice(text.as_bytes());
    build_png_chunk(b"tEXt", &data)
}

fn parse_text_chunk(data: &[u8]) -> Option<(String, String)> {
    let sep = data.iter().position(|&b| b == 0)?;
    if sep == 0 {
        return None;
    }
    let keyword = String::from_utf8_lossy(&data[..sep]).into_owned();
    let text = String::from_utf8_lossy(&data[sep + 1..]).into_owned();
    Some((keyword, text))
}

/// Decodes a Base64 string tolerating whitespace, data-URI prefixes, URL-safe alphabet, and optional padding.
pub fn decode_base64_flexible(input: &str) -> LunaResult<Vec<u8>> {
    let trimmed = input.trim();
    let payload = if let Some(comma_idx) = trimmed.find(',') {
        if trimmed[..comma_idx].starts_with("data:") {
            &trimmed[comma_idx + 1..]
        } else {
            trimmed
        }
    } else {
        trimmed
    };

    let cleaned: String = payload.chars().filter(|c| !c.is_whitespace()).collect();
    if cleaned.is_empty() {
        return Ok(Vec::new());
    }

    if let Ok(bytes) = STANDARD.decode(&cleaned) {
        return Ok(bytes);
    }
    if let Ok(bytes) = STANDARD_NO_PAD.decode(cleaned.trim_end_matches('=')) {
        return Ok(bytes);
    }
    if let Ok(bytes) = URL_SAFE.decode(&cleaned) {
        return Ok(bytes);
    }
    URL_SAFE_NO_PAD
        .decode(cleaned.trim_end_matches('='))
        .map_err(|e| LunaError::InvalidBase64(e.to_string()))
}

fn value_as_string(v: Option<&Value>, fallback: &str) -> String {
    v.and_then(|val| val.as_str())
        .map(|s| s.to_string())
        .unwrap_or_else(|| fallback.to_string())
}

fn value_as_opt_string(v: Option<&Value>) -> Option<String> {
    v.and_then(|val| val.as_str())
        .filter(|s| !s.is_empty())
        .map(|s| s.to_string())
}

fn value_as_string_vec(v: Option<&Value>) -> Vec<String> {
    match v.and_then(|val| val.as_array()) {
        Some(arr) => arr
            .iter()
            .filter_map(|item| item.as_str().map(|s| s.to_string()))
            .collect(),
        None => Vec::new(),
    }
}

fn value_as_object_map(v: Option<&Value>) -> Map<String, Value> {
    v.and_then(|val| val.as_object())
        .cloned()
        .unwrap_or_default()
}

fn first_present<'a>(obj: &'a Map<String, Value>, keys: &[&str]) -> Option<&'a Value> {
    for &key in keys {
        if let Some(val) = obj.get(key) {
            if !val.is_null() {
                return Some(val);
            }
        }
    }
    None
}

fn normalize_character_book(raw: Option<&Value>) -> Option<CharacterBookV2> {
    let obj = raw.and_then(|v| v.as_object())?;
    let raw_entries: Vec<&Value> = match obj.get("entries") {
        Some(Value::Array(arr)) => arr.iter().collect(),
        Some(Value::Object(map)) => map.values().collect(),
        _ => Vec::new(),
    };

    let entries = raw_entries
        .into_iter()
        .enumerate()
        .filter_map(|(idx, item)| {
            let e = item.as_object()?;
            let ext = value_as_object_map(e.get("extensions"));

            let keys = value_as_string_vec(first_present(e, &["keys", "key"]));
            let secondary_keys =
                value_as_string_vec(first_present(e, &["secondary_keys", "secondaryKeys", "keysecondary"]));
            let comment = value_as_string(first_present(e, &["comment", "name"]), "");
            let content = value_as_string(e.get("content"), "");
            let constant = e.get("constant").and_then(|v| v.as_bool()).unwrap_or(false);
            let selective = e.get("selective").and_then(|v| v.as_bool()).unwrap_or(true);
            let selective_logic = first_present(e, &["selectiveLogic", "selective_logic"])
                .or_else(|| first_present(&ext, &["selectiveLogic", "selective_logic"]))
                .and_then(|v| v.as_u64())
                .filter(|&n| n <= 3)
                .unwrap_or(0) as u8;
            let insertion_order = first_present(e, &["insertion_order", "insertionOrder", "order", "priority"])
                .and_then(|v| v.as_i64())
                .unwrap_or(100);
            let enabled = if let Some(b) = e.get("enabled").and_then(|v| v.as_bool()) {
                b
            } else if let Some(d) = e.get("disable").and_then(|v| v.as_bool()) {
                !d
            } else {
                true
            };
            let position = match first_present(e, &["position"]).or_else(|| ext.get("position")) {
                Some(Value::Number(n)) => WorldInfoPosition::from_number(n.as_i64().unwrap_or(0)),
                Some(Value::String(s)) => WorldInfoPosition::from_str_lossy(s),
                _ => WorldInfoPosition::BeforeChar,
            };
            let depth = e
                .get("depth")
                .or_else(|| ext.get("depth"))
                .and_then(|v| v.as_u64())
                .unwrap_or(4) as usize;
            let role = match e.get("role").or_else(|| ext.get("role")) {
                Some(Value::Number(n)) => PromptRole::from_number(n.as_i64().unwrap_or(0)),
                Some(Value::String(s)) => PromptRole::from_str_lossy(s),
                _ => PromptRole::System,
            };
            let probability = e
                .get("probability")
                .or_else(|| ext.get("probability"))
                .and_then(|v| v.as_f64())
                .unwrap_or(100.0);

            Some(CharacterBookV2Entry {
                id: e.get("id").cloned().or_else(|| Some(Value::from(idx as i64))),
                keys,
                secondary_keys,
                comment,
                content,
                constant,
                selective,
                selective_logic,
                insertion_order,
                enabled,
                position,
                depth,
                role,
                probability,
                case_sensitive: first_present(e, &["case_sensitive", "caseSensitive"])
                    .or_else(|| first_present(&ext, &["case_sensitive", "caseSensitive"]))
                    .and_then(|v| v.as_bool()),
                match_whole_words: first_present(e, &["match_whole_words", "matchWholeWords"])
                    .or_else(|| first_present(&ext, &["match_whole_words", "matchWholeWords"]))
                    .and_then(|v| v.as_bool()),
                prevent_recursion: first_present(e, &["prevent_recursion", "preventRecursion"])
                    .or_else(|| first_present(&ext, &["prevent_recursion", "preventRecursion"]))
                    .and_then(|v| v.as_bool()),
                exclude_recursion: first_present(e, &["exclude_recursion", "excludeRecursion"])
                    .or_else(|| first_present(&ext, &["exclude_recursion", "excludeRecursion"]))
                    .and_then(|v| v.as_bool()),
                scan_depth: first_present(e, &["scan_depth", "scanDepth"])
                    .or_else(|| first_present(&ext, &["scan_depth", "scanDepth"]))
                    .and_then(|v| v.as_u64())
                    .map(|n| n as usize),
                sticky: first_present(e, &["sticky"])
                    .or_else(|| first_present(&ext, &["sticky"]))
                    .and_then(|v| v.as_u64())
                    .filter(|&n| n > 0)
                    .map(|n| n as usize),
                cooldown: first_present(e, &["cooldown"])
                    .or_else(|| first_present(&ext, &["cooldown"]))
                    .and_then(|v| v.as_u64())
                    .filter(|&n| n > 0)
                    .map(|n| n as usize),
                delay: first_present(e, &["delay"])
                    .or_else(|| first_present(&ext, &["delay"]))
                    .and_then(|v| v.as_u64())
                    .filter(|&n| n > 0)
                    .map(|n| n as usize),
                extensions: ext,
            })
        })
        .collect();

    Some(CharacterBookV2 {
        name: value_as_opt_string(obj.get("name")),
        description: value_as_opt_string(obj.get("description")),
        scan_depth: first_present(obj, &["scan_depth", "scanDepth"])
            .and_then(|v| v.as_u64())
            .map(|n| n as usize),
        token_budget: first_present(obj, &["token_budget", "tokenBudget"])
            .and_then(|v| v.as_u64())
            .map(|n| n as usize),
        recursive_scanning: first_present(obj, &["recursive_scanning", "recursiveScanning"])
            .and_then(|v| v.as_bool()),
        extensions: value_as_object_map(obj.get("extensions")),
        entries,
    })
}

/// Parses a SillyTavern Character Card V1, V2, V3, or LunaCharacter JSON `Value` into a normalized `LunaCharacter`.
pub fn parse_character_json(raw: &Value) -> LunaResult<LunaCharacter> {
    let root = raw.as_object().ok_or_else(|| {
        LunaError::InvalidCharacter("expected a JSON object for character card".to_string())
    })?;

    let spec = root.get("spec").and_then(|v| v.as_str()).unwrap_or("");
    let has_data_obj = root.get("data").and_then(|v| v.as_object()).is_some();
    let is_envelope = spec == "chara_card_v2" || spec == "chara_card_v3" || has_data_obj;

    let data = if is_envelope {
        root.get("data").and_then(|v| v.as_object()).unwrap_or(root)
    } else {
        root
    };

    let extensions = value_as_object_map(data.get("extensions"));
    let luna_ext = value_as_object_map(extensions.get("luna"));
    let now = now_millis();

    let id = value_as_opt_string(root.get("id"))
        .or_else(|| value_as_opt_string(luna_ext.get("id")))
        .unwrap_or_else(generate_id);

    let name = value_as_opt_string(data.get("name"))
        .or_else(|| value_as_opt_string(root.get("name")))
        .unwrap_or_else(|| "Unnamed Character".to_string());

    let world_book_ids = {
        let from_root = value_as_string_vec(first_present(root, &["worldBookIds", "world_book_ids"]));
        if !from_root.is_empty() {
            from_root
        } else {
            value_as_string_vec(first_present(&luna_ext, &["worldBookIds", "world_book_ids"]))
        }
    };

    Ok(LunaCharacter {
        id,
        name,
        description: value_as_string(data.get("description"), ""),
        personality: value_as_string(data.get("personality"), ""),
        scenario: value_as_string(data.get("scenario"), ""),
        first_mes: value_as_string(first_present(data, &["first_mes", "firstMes"]), ""),
        mes_example: value_as_string(first_present(data, &["mes_example", "mesExample"]), ""),
        creator_notes: value_as_string(
            first_present(data, &["creator_notes", "creatorNotes", "creatorcomment"]),
            "",
        ),
        system_prompt: value_as_string(first_present(data, &["system_prompt", "systemPrompt"]), ""),
        post_history_instructions: value_as_string(
            first_present(
                data,
                &["post_history_instructions", "postHistoryInstructions"],
            ),
            "",
        ),
        alternate_greetings: value_as_string_vec(first_present(
            data,
            &["alternate_greetings", "alternateGreetings"],
        )),
        character_book: normalize_character_book(first_present(
            data,
            &["character_book", "characterBook"],
        )),
        tags: value_as_string_vec(data.get("tags")),
        creator: value_as_string(data.get("creator"), ""),
        character_version: value_as_string(
            first_present(data, &["character_version", "characterVersion"]),
            "1.0",
        ),
        extensions,
        avatar: value_as_opt_string(root.get("avatar"))
            .or_else(|| value_as_opt_string(luna_ext.get("avatar")))
            .unwrap_or_default(),
        cover: value_as_opt_string(root.get("cover"))
            .or_else(|| value_as_opt_string(luna_ext.get("cover"))),
        category: value_as_opt_string(root.get("category"))
            .or_else(|| value_as_opt_string(luna_ext.get("category"))),
        tagline: value_as_opt_string(root.get("tagline"))
            .or_else(|| value_as_opt_string(luna_ext.get("tagline"))),
        created_at: first_present(root, &["createdAt", "created_at"])
            .and_then(|v| v.as_i64())
            .unwrap_or(now),
        updated_at: first_present(root, &["updatedAt", "updated_at"])
            .and_then(|v| v.as_i64())
            .unwrap_or(now),
        is_builtin: first_present(root, &["isBuiltin", "is_builtin"]).and_then(|v| v.as_bool()),
        pinned: root.get("pinned").and_then(|v| v.as_bool()),
        world_book_ids,
    })
}

/// Parses a raw JSON string into a normalized `LunaCharacter`.
pub fn parse_character_json_str(raw_json: &str) -> LunaResult<LunaCharacter> {
    let val: Value =
        serde_json::from_str(raw_json).map_err(|e| LunaError::InvalidJson(e.to_string()))?;
    parse_character_json(&val)
}

/// Converts a `LunaCharacter` into a strictly compliant SillyTavern Character Card V2 envelope.
pub fn to_character_card_v2(character: &LunaCharacter) -> CharacterCardV2 {
    let mut extensions = character.extensions.clone();

    if character.category.is_some()
        || character.tagline.is_some()
        || !character.world_book_ids.is_empty()
    {
        let mut luna_obj = extensions
            .get("luna")
            .and_then(|v| v.as_object())
            .cloned()
            .unwrap_or_default();
        if let Some(cat) = &character.category {
            if !cat.is_empty() {
                luna_obj.insert("category".to_string(), Value::String(cat.clone()));
            }
        }
        if let Some(tag) = &character.tagline {
            if !tag.is_empty() {
                luna_obj.insert("tagline".to_string(), Value::String(tag.clone()));
            }
        }
        if !character.world_book_ids.is_empty() {
            luna_obj.insert(
                "worldBookIds".to_string(),
                Value::Array(
                    character
                        .world_book_ids
                        .iter()
                        .cloned()
                        .map(Value::String)
                        .collect(),
                ),
            );
        }
        extensions.insert("luna".to_string(), Value::Object(luna_obj));
    }

    let character_version = if character.character_version.is_empty() {
        "1.0".to_string()
    } else {
        character.character_version.clone()
    };

    CharacterCardV2 {
        spec: "chara_card_v2".to_string(),
        spec_version: "2.0".to_string(),
        data: CharacterCardV2Data {
            name: character.name.clone(),
            description: character.description.clone(),
            personality: character.personality.clone(),
            scenario: character.scenario.clone(),
            first_mes: character.first_mes.clone(),
            mes_example: character.mes_example.clone(),
            creator_notes: character.creator_notes.clone(),
            system_prompt: character.system_prompt.clone(),
            post_history_instructions: character.post_history_instructions.clone(),
            alternate_greetings: character.alternate_greetings.clone(),
            character_book: character.character_book.clone(),
            tags: character.tags.clone(),
            creator: character.creator.clone(),
            character_version,
            extensions,
        },
    }
}

/// Parses a SillyTavern Character Card PNG (`tEXt` chunk keyword `ccv3` or `chara`).
/// Prefers `ccv3` if present, otherwise falls back to `chara`.
pub fn parse_character_png(bytes: &[u8]) -> LunaResult<LunaCharacter> {
    let chunks = parse_png_chunks(bytes)?;
    let mut chara_b64: Option<String> = None;
    let mut ccv3_b64: Option<String> = None;

    for chunk in chunks {
        if &chunk.chunk_type != b"tEXt" {
            continue;
        }
        if let Some((kw, text)) = parse_text_chunk(chunk.data) {
            let lower = kw.to_ascii_lowercase();
            if lower == "ccv3" && !text.trim().is_empty() {
                ccv3_b64 = Some(text);
            } else if lower == "chara" && !text.trim().is_empty() {
                chara_b64 = Some(text);
            }
        }
    }

    let encoded = ccv3_b64.or(chara_b64).ok_or_else(|| {
        LunaError::MissingChunk(
            "PNG does not contain a SillyTavern \"chara\" or \"ccv3\" tEXt chunk".to_string(),
        )
    })?;

    let decoded_bytes = decode_base64_flexible(&encoded)?;
    let json_str =
        String::from_utf8(decoded_bytes).map_err(|e| LunaError::InvalidUtf8(e.to_string()))?;
    parse_character_json_str(&json_str)
}

/// Base64 wrapper for `parse_character_png`.
pub fn parse_character_png_b64(png_base64: &str) -> LunaResult<LunaCharacter> {
    let png_bytes = decode_base64_flexible(png_base64)?;
    parse_character_png(&png_bytes)
}

/// Injects or replaces the SillyTavern V2 `chara` `tEXt` chunk (with valid IEEE CRC-32)
/// immediately before the PNG `IEND` chunk.
pub fn export_character_png(png_bytes: &[u8], character: &LunaCharacter) -> LunaResult<Vec<u8>> {
    let chunks = parse_png_chunks(png_bytes)?;
    let v2_card = to_character_card_v2(character);
    let json_str =
        serde_json::to_string(&v2_card).map_err(|e| LunaError::InvalidJson(e.to_string()))?;
    let encoded_b64 = STANDARD.encode(json_str.as_bytes());
    let chara_chunk = build_text_chunk("chara", &encoded_b64);

    let mut out = Vec::with_capacity(png_bytes.len() + chara_chunk.len());
    out.extend_from_slice(&PNG_SIGNATURE);

    let mut inserted = false;
    for chunk in chunks {
        if &chunk.chunk_type == b"tEXt" {
            if let Some((kw, _)) = parse_text_chunk(chunk.data) {
                let lower = kw.to_ascii_lowercase();
                if lower == "chara" || lower == "ccv3" {
                    continue;
                }
            }
        }

        if &chunk.chunk_type == b"IEND" && !inserted {
            out.extend_from_slice(&chara_chunk);
            inserted = true;
        }

        out.extend_from_slice(chunk.raw);
    }

    if !inserted {
        return Err(LunaError::InvalidPng("missing IEND chunk".to_string()));
    }

    Ok(out)
}

/// Base64 wrapper for `export_character_png`. If `png_base64` is empty, uses `create_minimal_png()`.
pub fn export_character_png_b64(
    png_base64: &str,
    character: &LunaCharacter,
) -> LunaResult<String> {
    let png_bytes = if png_base64.trim().is_empty() {
        create_minimal_png()
    } else {
        decode_base64_flexible(png_base64)?
    };
    let exported = export_character_png(&png_bytes, character)?;
    Ok(STANDARD.encode(&exported))
}

/// Returns a minimal valid 1x1 transparent RGBA PNG byte buffer.
pub fn create_minimal_png() -> Vec<u8> {
    let ihdr = build_png_chunk(b"IHDR", &[0, 0, 0, 1, 0, 0, 0, 1, 8, 6, 0, 0, 0]);
    let idat = build_png_chunk(
        b"IDAT",
        &[0x78, 0x9c, 0x63, 0x60, 0x00, 0x02, 0x00, 0x00, 0x05, 0x00, 0x01],
    );
    let iend = build_png_chunk(b"IEND", &[]);

    let mut out = Vec::with_capacity(PNG_SIGNATURE.len() + ihdr.len() + idat.len() + iend.len());
    out.extend_from_slice(&PNG_SIGNATURE);
    out.extend_from_slice(&ihdr);
    out.extend_from_slice(&idat);
    out.extend_from_slice(&iend);
    out
}
