use rand::rngs::StdRng;
use rand::{Rng, SeedableRng};
use regex::{Regex, RegexBuilder};
use serde::{Deserialize, Serialize};
use serde_json::{json, Map, Value};
use std::collections::HashSet;

use crate::error::{LunaError, LunaResult};
use crate::models::{
    CharacterBookV2, PromptRole, WorldInfoBook, WorldInfoEntry, WorldInfoPosition,
};
use crate::utils::{estimate_tokens, generate_id, now_millis};

#[derive(Debug, Clone, Serialize, Deserialize, Default)]
#[serde(rename_all = "camelCase")]
pub struct SimpleMessage {
    #[serde(default)]
    pub role: String,
    #[serde(default)]
    pub content: String,
}

#[derive(Debug, Clone, Serialize, Deserialize, Default)]
#[serde(rename_all = "camelCase")]
pub struct WorldInfoActivationOptions {
    #[serde(default, alias = "max_budget_tokens")]
    pub max_budget_tokens: Option<usize>,
    #[serde(default, alias = "max_recursion_steps")]
    pub max_recursion_steps: Option<usize>,
    #[serde(default, alias = "default_scan_depth")]
    pub default_scan_depth: Option<usize>,
    #[serde(default, alias = "default_case_sensitive")]
    pub default_case_sensitive: Option<bool>,
    #[serde(default, alias = "default_match_whole_words")]
    pub default_match_whole_words: Option<bool>,
    /// Optional deterministic RNG seed for probability checks in tests.
    #[serde(default)]
    pub seed: Option<u64>,
}

#[derive(Debug, Clone, PartialEq, Serialize, Deserialize, Default)]
pub struct WorldInfoByPosition {
    pub before_char: Vec<WorldInfoEntry>,
    pub after_char: Vec<WorldInfoEntry>,
    pub before_an: Vec<WorldInfoEntry>,
    pub after_an: Vec<WorldInfoEntry>,
    pub at_depth: Vec<WorldInfoEntry>,
}

#[derive(Debug, Clone, PartialEq, Serialize, Deserialize, Default)]
#[serde(rename_all = "camelCase")]
pub struct WorldInfoActivationResult {
    pub activated: Vec<WorldInfoEntry>,
    pub by_position: WorldInfoByPosition,
    pub total_tokens: usize,
    pub budget_trimmed_count: usize,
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

fn normalize_keys(raw: Option<&Value>) -> Vec<String> {
    match raw {
        Some(Value::Array(arr)) => arr
            .iter()
            .filter_map(|v| v.as_str())
            .map(|s| s.trim().to_string())
            .filter(|s| !s.is_empty())
            .collect(),
        Some(Value::String(s)) => s
            .split(',')
            .map(|part| part.trim().to_string())
            .filter(|part| !part.is_empty())
            .collect(),
        _ => Vec::new(),
    }
}

fn normalize_entry(raw: &Map<String, Value>, idx: usize) -> WorldInfoEntry {
    let ext = raw
        .get("extensions")
        .and_then(|v| v.as_object())
        .cloned()
        .unwrap_or_default();

    let position = match raw.get("position").or_else(|| ext.get("position")) {
        Some(Value::Number(n)) => WorldInfoPosition::from_number(n.as_i64().unwrap_or(0)),
        Some(Value::String(s)) => WorldInfoPosition::from_str_lossy(s),
        _ => WorldInfoPosition::BeforeChar,
    };

    let depth = raw
        .get("depth")
        .or_else(|| ext.get("depth"))
        .and_then(|v| v.as_u64())
        .unwrap_or(4) as usize;

    let role = match raw.get("role").or_else(|| ext.get("role")) {
        Some(Value::Number(n)) => PromptRole::from_number(n.as_i64().unwrap_or(0)),
        Some(Value::String(s)) => PromptRole::from_str_lossy(s),
        _ => PromptRole::System,
    };

    let probability = raw
        .get("probability")
        .or_else(|| ext.get("probability"))
        .and_then(|v| v.as_f64())
        .unwrap_or(100.0);

    let enabled = if let Some(b) = raw.get("enabled").and_then(|v| v.as_bool()) {
        b
    } else if let Some(d) = raw.get("disable").and_then(|v| v.as_bool()) {
        !d
    } else {
        true
    };

    let order = first_present(raw, &["order", "insertion_order", "insertionOrder", "priority"])
        .and_then(|v| v.as_i64())
        .unwrap_or(100);

    let uid = raw.get("uid").and_then(|v| v.as_i64()).or(Some(idx as i64));

    let id = raw
        .get("id")
        .and_then(|v| v.as_str())
        .filter(|s| !s.is_empty())
        .map(|s| s.to_string())
        .or_else(|| raw.get("uid").and_then(|v| v.as_i64()).map(|u| format!("wi_{}", u)))
        .unwrap_or_else(generate_id);

    let selective_logic = first_present(raw, &["selectiveLogic", "selective_logic"])
        .or_else(|| first_present(&ext, &["selectiveLogic", "selective_logic"]))
        .and_then(|v| v.as_u64())
        .filter(|&n| n <= 3)
        .unwrap_or(0) as u8;

    WorldInfoEntry {
        id,
        uid,
        keys: normalize_keys(first_present(raw, &["keys", "key"])),
        secondary_keys: normalize_keys(first_present(
            raw,
            &["secondary_keys", "secondaryKeys", "keysecondary"],
        )),
        content: raw
            .get("content")
            .and_then(|v| v.as_str())
            .unwrap_or("")
            .to_string(),
        comment: first_present(raw, &["comment", "name"])
            .and_then(|v| v.as_str())
            .unwrap_or("")
            .to_string(),
        enabled,
        constant: raw
            .get("constant")
            .and_then(|v| v.as_bool())
            .unwrap_or(false),
        selective: raw
            .get("selective")
            .and_then(|v| v.as_bool())
            .unwrap_or(true),
        selective_logic,
        order,
        position,
        depth,
        role,
        probability,
        case_sensitive: first_present(raw, &["case_sensitive", "caseSensitive"])
            .or_else(|| first_present(&ext, &["case_sensitive", "caseSensitive"]))
            .and_then(|v| v.as_bool()),
        match_whole_words: first_present(raw, &["match_whole_words", "matchWholeWords"])
            .or_else(|| first_present(&ext, &["match_whole_words", "matchWholeWords"]))
            .and_then(|v| v.as_bool()),
        prevent_recursion: first_present(raw, &["prevent_recursion", "preventRecursion"])
            .or_else(|| first_present(&ext, &["prevent_recursion", "preventRecursion"]))
            .and_then(|v| v.as_bool()),
        exclude_recursion: first_present(raw, &["exclude_recursion", "excludeRecursion"])
            .or_else(|| first_present(&ext, &["exclude_recursion", "excludeRecursion"]))
            .and_then(|v| v.as_bool()),
        scan_depth: first_present(raw, &["scan_depth", "scanDepth"])
            .or_else(|| first_present(&ext, &["scan_depth", "scanDepth"]))
            .and_then(|v| v.as_u64())
            .map(|n| n as usize),
        sticky: first_present(raw, &["sticky"])
            .or_else(|| first_present(&ext, &["sticky"]))
            .and_then(|v| v.as_u64())
            .filter(|&n| n > 0)
            .map(|n| n as usize),
        cooldown: first_present(raw, &["cooldown"])
            .or_else(|| first_present(&ext, &["cooldown"]))
            .and_then(|v| v.as_u64())
            .filter(|&n| n > 0)
            .map(|n| n as usize),
        delay: first_present(raw, &["delay"])
            .or_else(|| first_present(&ext, &["delay"]))
            .and_then(|v| v.as_u64())
            .filter(|&n| n > 0)
            .map(|n| n as usize),
        extensions: Some(ext),
    }
}

/// Imports SillyTavern World Info JSON (`{ entries: { "0": ... } }`), array format, or an embedded V2 `character_book`.
pub fn import_world_info_json(raw: &Value, name: Option<&str>) -> LunaResult<WorldInfoBook> {
    let now = now_millis();

    let (obj_opt, raw_entries): (Option<&Map<String, Value>>, Vec<&Value>) = match raw {
        Value::Array(arr) => (None, arr.iter().collect()),
        Value::Object(obj) => {
            let entries = match obj.get("entries") {
                Some(Value::Array(arr)) => arr.iter().collect(),
                Some(Value::Object(map)) => {
                    // Sort numeric keys deterministically when importing ST map format
                    let mut pairs: Vec<(&String, &Value)> = map.iter().collect();
                    pairs.sort_by(|(a, _), (b, _)| {
                        match (a.parse::<i64>(), b.parse::<i64>()) {
                            (Ok(na), Ok(nb)) => na.cmp(&nb),
                            _ => a.cmp(b),
                        }
                    });
                    pairs.into_iter().map(|(_, v)| v).collect()
                }
                _ => {
                    return Err(LunaError::InvalidWorldInfo(
                        "missing \"entries\" field in World Info JSON".to_string(),
                    ))
                }
            };
            (Some(obj), entries)
        }
        _ => {
            return Err(LunaError::InvalidWorldInfo(
                "expected a JSON object or array".to_string(),
            ))
        }
    };

    let entries: Vec<WorldInfoEntry> = raw_entries
        .into_iter()
        .enumerate()
        .filter_map(|(idx, val)| val.as_object().map(|m| normalize_entry(m, idx)))
        .collect();

    let id = obj_opt
        .and_then(|o| o.get("id"))
        .and_then(|v| v.as_str())
        .filter(|s| !s.is_empty())
        .map(|s| s.to_string())
        .unwrap_or_else(generate_id);

    let resolved_name = name
        .filter(|s| !s.trim().is_empty())
        .map(|s| s.to_string())
        .or_else(|| {
            obj_opt
                .and_then(|o| o.get("name"))
                .and_then(|v| v.as_str())
                .filter(|s| !s.is_empty())
                .map(|s| s.to_string())
        })
        .unwrap_or_else(|| "Imported Lorebook".to_string());

    Ok(WorldInfoBook {
        id,
        name: resolved_name,
        description: obj_opt
            .and_then(|o| o.get("description"))
            .and_then(|v| v.as_str())
            .map(|s| s.to_string()),
        scan_depth: obj_opt
            .and_then(|o| first_present(o, &["scan_depth", "scanDepth"]))
            .and_then(|v| v.as_u64())
            .map(|n| n as usize),
        token_budget: obj_opt
            .and_then(|o| first_present(o, &["tokenBudget", "token_budget"]))
            .and_then(|v| v.as_u64())
            .map(|n| n as usize),
        recursive_scanning: Some(
            obj_opt
                .and_then(|o| first_present(o, &["recursive_scanning", "recursiveScanning"]))
                .and_then(|v| v.as_bool())
                .unwrap_or(true),
        ),
        entries,
        extensions: obj_opt
            .and_then(|o| o.get("extensions"))
            .and_then(|v| v.as_object())
            .cloned(),
        created_at: Some(
            obj_opt
                .and_then(|o| first_present(o, &["createdAt", "created_at"]))
                .and_then(|v| v.as_i64())
                .unwrap_or(now),
        ),
        updated_at: Some(
            obj_opt
                .and_then(|o| first_present(o, &["updatedAt", "updated_at"]))
                .and_then(|v| v.as_i64())
                .unwrap_or(now),
        ),
    })
}

/// Parses a JSON string into a `WorldInfoBook`.
pub fn import_world_info_json_str(raw_json: &str, name: Option<&str>) -> LunaResult<WorldInfoBook> {
    let val: Value =
        serde_json::from_str(raw_json).map_err(|e| LunaError::InvalidJson(e.to_string()))?;
    import_world_info_json(&val, name)
}

/// Converts an embedded V2 `CharacterBookV2` into a runtime `WorldInfoBook`.
pub fn character_book_to_world_info(book: &CharacterBookV2, fallback_name: &str) -> WorldInfoBook {
    let now = now_millis();
    let entries = book
        .entries
        .iter()
        .enumerate()
        .map(|(idx, e)| {
            let id = match &e.id {
                Some(Value::String(s)) if !s.is_empty() => s.clone(),
                Some(Value::Number(n)) => format!("wi_{}", n),
                _ => format!("wi_{}", idx),
            };
            WorldInfoEntry {
                id,
                uid: Some(idx as i64),
                keys: e.keys.clone(),
                secondary_keys: e.secondary_keys.clone(),
                content: e.content.clone(),
                comment: e.comment.clone(),
                enabled: e.enabled,
                constant: e.constant,
                selective: e.selective,
                selective_logic: e.selective_logic,
                order: e.insertion_order,
                position: e.position,
                depth: e.depth,
                role: e.role,
                probability: e.probability,
                case_sensitive: e.case_sensitive,
                match_whole_words: e.match_whole_words,
                prevent_recursion: e.prevent_recursion,
                exclude_recursion: e.exclude_recursion,
                scan_depth: e.scan_depth,
                sticky: e.sticky,
                cooldown: e.cooldown,
                delay: e.delay,
                extensions: Some(e.extensions.clone()),
            }
        })
        .collect();

    WorldInfoBook {
        id: generate_id(),
        name: book
            .name
            .clone()
            .filter(|s| !s.is_empty())
            .unwrap_or_else(|| fallback_name.to_string()),
        description: book.description.clone(),
        scan_depth: book.scan_depth,
        token_budget: book.token_budget,
        recursive_scanning: Some(book.recursive_scanning.unwrap_or(true)),
        entries,
        extensions: Some(book.extensions.clone()),
        created_at: Some(now),
        updated_at: Some(now),
    }
}

/// Exports a `WorldInfoBook` into standard SillyTavern Lorebook JSON (`{ entries: { "0": ... } }`).
pub fn export_world_info_json(book: &WorldInfoBook) -> Value {
    let mut entries_map = Map::new();
    for (idx, entry) in book.entries.iter().enumerate() {
        let uid = entry.uid.unwrap_or(idx as i64);
        entries_map.insert(
            uid.to_string(),
            json!({
                "uid": uid,
                "key": entry.keys,
                "keysecondary": entry.secondary_keys,
                "comment": entry.comment,
                "content": entry.content,
                "constant": entry.constant,
                "selective": entry.selective,
                "selectiveLogic": entry.selective_logic,
                "order": entry.order,
                "position": entry.position.to_number(),
                "disable": !entry.enabled,
                "depth": entry.depth,
                "role": entry.role.to_number(),
                "probability": entry.probability,
                "useProbability": entry.probability < 100.0,
                "caseSensitive": entry.case_sensitive,
                "matchWholeWords": entry.match_whole_words,
                "preventRecursion": entry.prevent_recursion.unwrap_or(false),
                "excludeRecursion": entry.exclude_recursion.unwrap_or(false),
                "scanDepth": entry.scan_depth,
                "sticky": entry.sticky.unwrap_or(0),
                "cooldown": entry.cooldown.unwrap_or(0),
                "delay": entry.delay.unwrap_or(0),
                "extensions": entry.extensions.clone().unwrap_or_default(),
            }),
        );
    }

    json!({
        "name": book.name,
        "description": book.description.clone().unwrap_or_default(),
        "scan_depth": book.scan_depth,
        "token_budget": book.token_budget,
        "recursive_scanning": book.recursive_scanning.unwrap_or(true),
        "entries": entries_map,
    })
}

fn parse_regex_literal(key: &str) -> Option<Regex> {
    if !key.starts_with('/') {
        return None;
    }
    let last_slash = key.rfind('/')?;
    if last_slash == 0 {
        return None;
    }
    let pattern = &key[1..last_slash];
    let flags = &key[last_slash + 1..];
    if !flags
        .chars()
        .all(|c| matches!(c, 'd' | 'g' | 'i' | 'm' | 's' | 'u' | 'v' | 'y'))
    {
        return None;
    }

    let mut builder = RegexBuilder::new(pattern);
    builder.case_insensitive(flags.contains('i'));
    builder.multi_line(flags.contains('m'));
    builder.dot_matches_new_line(flags.contains('s'));
    builder.build().ok()
}

fn match_key(haystack: &str, key: &str, case_sensitive: bool, match_whole_words: bool) -> bool {
    if key.is_empty() {
        return false;
    }

    if let Some(re) = parse_regex_literal(key) {
        return re.is_match(haystack);
    }

    if match_whole_words {
        let escaped = regex::escape(key);
        let is_ascii_word = key.chars().all(|c| c.is_ascii_alphanumeric() || c == '_');
        let pattern = if is_ascii_word {
            format!(r"\b{}\b", escaped)
        } else {
            format!(r"(?:^|[\s\p{{P}}]){}(?:$|[\s\p{{P}}])", escaped)
        };
        let mut builder = RegexBuilder::new(&pattern);
        builder.case_insensitive(!case_sensitive);
        if let Ok(re) = builder.build() {
            return re.is_match(haystack);
        }
    }

    if case_sensitive {
        haystack.contains(key)
    } else {
        haystack.to_lowercase().contains(&key.to_lowercase())
    }
}

fn match_secondary_keys(
    haystack: &str,
    secondary_keys: &[String],
    logic: u8,
    case_sensitive: bool,
    match_whole_words: bool,
) -> bool {
    if secondary_keys.is_empty() {
        return true;
    }
    let results: Vec<bool> = secondary_keys
        .iter()
        .map(|k| match_key(haystack, k, case_sensitive, match_whole_words))
        .collect();

    match logic {
        0 => results.iter().any(|&b| b),      // AND_ANY
        1 => !results.iter().all(|&b| b),     // NOT_ALL
        2 => !results.iter().any(|&b| b),     // NOT_ANY
        3 => results.iter().all(|&b| b),      // AND_ALL
        _ => results.iter().any(|&b| b),
    }
}

struct Candidate<'a> {
    idx: usize,
    entry: &'a WorldInfoEntry,
    book_scan_depth: Option<usize>,
    book_recursive: bool,
}

fn build_scan_text(messages: &[SimpleMessage], depth: usize) -> String {
    if depth == 0 || messages.is_empty() {
        return String::new();
    }
    let start = messages.len().saturating_sub(depth);
    messages[start..]
        .iter()
        .map(|m| m.content.as_str())
        .collect::<Vec<_>>()
        .join("\n")
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
enum TimedState {
    Normal,
    Delayed,
    ActiveTriggered,
    ActiveSticky,
    CoolingDown,
    NotTriggered,
}

fn entry_matches_text(
    entry: &WorldInfoEntry,
    haystack: &str,
    default_case_sensitive: bool,
    default_match_whole_words: bool,
) -> bool {
    if entry.keys.is_empty() {
        return false;
    }
    let case_sensitive = entry.case_sensitive.unwrap_or(default_case_sensitive);
    let match_whole_words = entry.match_whole_words.unwrap_or(default_match_whole_words);
    let primary_matched = entry
        .keys
        .iter()
        .any(|k| match_key(haystack, k, case_sensitive, match_whole_words));
    if !primary_matched {
        return false;
    }
    if entry.selective {
        match_secondary_keys(
            haystack,
            &entry.secondary_keys,
            entry.selective_logic,
            case_sensitive,
            match_whole_words,
        )
    } else {
        true
    }
}

/// Deterministically replays timed effects (`delay`, `sticky`, `cooldown`) across `messages`
/// so edits, rerolls, branches, and prompt previews stay 100% consistent without mutable state.
fn evaluate_timed_state(
    entry: &WorldInfoEntry,
    messages: &[SimpleMessage],
    scan_depth: usize,
    default_case_sensitive: bool,
    default_match_whole_words: bool,
) -> TimedState {
    let delay = entry.delay.unwrap_or(0);
    if delay > 0 && messages.len() < delay {
        return TimedState::Delayed;
    }
    if entry.constant {
        return TimedState::Normal;
    }
    let sticky = entry.sticky.unwrap_or(0);
    let cooldown = entry.cooldown.unwrap_or(0);
    if sticky == 0 && cooldown == 0 {
        return TimedState::Normal;
    }
    if messages.is_empty() || entry.keys.is_empty() {
        return TimedState::NotTriggered;
    }

    let active_span = sticky.max(1);
    let mut last_trigger: Option<usize> = None;

    for t in 0..messages.len() {
        if delay > 0 && (t + 1) < delay {
            continue;
        }
        if let Some(lt) = last_trigger {
            let elapsed = t - lt;
            if elapsed < active_span {
                // Still sticky from previous trigger; do not reset the timer.
                continue;
            }
            if cooldown > 0 && elapsed < active_span + cooldown {
                // Cooling down; block re-triggering.
                continue;
            }
        }
        let slice = &messages[..=t];
        let haystack = build_scan_text(slice, scan_depth);
        if entry_matches_text(entry, &haystack, default_case_sensitive, default_match_whole_words) {
            last_trigger = Some(t);
        }
    }

    let last_idx = messages.len() - 1;
    match last_trigger {
        Some(lt) if lt == last_idx => TimedState::ActiveTriggered,
        Some(lt) if sticky > 0 && (last_idx - lt) < active_span => TimedState::ActiveSticky,
        Some(lt) if cooldown > 0 && (last_idx - lt) < active_span + cooldown => {
            TimedState::CoolingDown
        }
        _ => TimedState::NotTriggered,
    }
}

/// Evaluates and activates matching World Info entries across one or more lorebooks.
pub fn activate_world_info(
    books: &[WorldInfoBook],
    messages: &[SimpleMessage],
    options: &WorldInfoActivationOptions,
) -> WorldInfoActivationResult {
    let max_recursion_steps = options.max_recursion_steps.unwrap_or(3);
    let default_scan_depth = options.default_scan_depth.unwrap_or(4);
    let default_case_sensitive = options.default_case_sensitive.unwrap_or(false);
    let default_match_whole_words = options.default_match_whole_words.unwrap_or(false);

    let mut rng: StdRng = match options.seed {
        Some(seed) => StdRng::seed_from_u64(seed),
        None => StdRng::from_entropy(),
    };

    let mut candidates: Vec<Candidate<'_>> = Vec::new();
    let mut effective_budget = options.max_budget_tokens;

    for book in books {
        if effective_budget.is_none() {
            if let Some(b) = book.token_budget {
                if b > 0 {
                    effective_budget = Some(b);
                }
            }
        }
        let book_recursive = book.recursive_scanning.unwrap_or(true);
        for entry in &book.entries {
            if !entry.enabled {
                continue;
            }
            let idx = candidates.len();
            candidates.push(Candidate {
                idx,
                entry,
                book_scan_depth: book.scan_depth,
                book_recursive,
            });
        }
    }

    let mut activated_set: HashSet<usize> = HashSet::new();
    let mut blocked_set: HashSet<usize> = HashSet::new();
    let mut activated_indices: Vec<usize> = Vec::new();

    fn try_activate(
        cand_idx: usize,
        entry: &WorldInfoEntry,
        activated_set: &mut HashSet<usize>,
        activated_indices: &mut Vec<usize>,
        rng: &mut StdRng,
    ) -> bool {
        if activated_set.contains(&cand_idx) {
            return false;
        }
        if entry.probability < 100.0 {
            if entry.probability <= 0.0 {
                return false;
            }
            let roll: f64 = rng.gen::<f64>() * 100.0;
            if roll >= entry.probability {
                return false;
            }
        }
        activated_set.insert(cand_idx);
        activated_indices.push(cand_idx);
        true
    }

    // Pass 0: constant entries + direct message scan + deterministic timed effects
    let mut newly_activated_for_recursion: Vec<usize> = Vec::new();

    for cand in &candidates {
        let entry = cand.entry;
        let scan_depth = entry
            .scan_depth
            .or(cand.book_scan_depth)
            .unwrap_or(default_scan_depth);

        let timed = evaluate_timed_state(
            entry,
            messages,
            scan_depth,
            default_case_sensitive,
            default_match_whole_words,
        );

        match timed {
            TimedState::Delayed | TimedState::CoolingDown => {
                blocked_set.insert(cand.idx);
                continue;
            }
            TimedState::ActiveTriggered | TimedState::ActiveSticky => {
                if try_activate(
                    cand.idx,
                    entry,
                    &mut activated_set,
                    &mut activated_indices,
                    &mut rng,
                ) && !entry.prevent_recursion.unwrap_or(false)
                {
                    newly_activated_for_recursion.push(cand.idx);
                }
                continue;
            }
            TimedState::NotTriggered => {
                continue;
            }
            TimedState::Normal => {}
        }

        if entry.constant {
            if try_activate(
                cand.idx,
                entry,
                &mut activated_set,
                &mut activated_indices,
                &mut rng,
            ) && !entry.prevent_recursion.unwrap_or(false)
            {
                newly_activated_for_recursion.push(cand.idx);
            }
            continue;
        }

        if entry.keys.is_empty() {
            continue;
        }

        let haystack = build_scan_text(messages, scan_depth);
        if entry_matches_text(entry, &haystack, default_case_sensitive, default_match_whole_words)
            && try_activate(
                cand.idx,
                entry,
                &mut activated_set,
                &mut activated_indices,
                &mut rng,
            )
            && !entry.prevent_recursion.unwrap_or(false)
        {
            newly_activated_for_recursion.push(cand.idx);
        }
    }

    // Recursion passes: scan newly activated entry contents
    let mut step = 0usize;
    while step < max_recursion_steps && !newly_activated_for_recursion.is_empty() {
        step += 1;
        let recursion_buffer = newly_activated_for_recursion
            .iter()
            .map(|&idx| candidates[idx].entry.content.as_str())
            .collect::<Vec<_>>()
            .join("\n");

        let mut next_wave: Vec<usize> = Vec::new();

        for cand in &candidates {
            if !cand.book_recursive
                || activated_set.contains(&cand.idx)
                || blocked_set.contains(&cand.idx)
            {
                continue;
            }
            let entry = cand.entry;
            if entry.exclude_recursion.unwrap_or(false) || entry.keys.is_empty() {
                continue;
            }

            if entry_matches_text(
                entry,
                &recursion_buffer,
                default_case_sensitive,
                default_match_whole_words,
            ) && try_activate(
                cand.idx,
                entry,
                &mut activated_set,
                &mut activated_indices,
                &mut rng,
            ) && !entry.prevent_recursion.unwrap_or(false)
            {
                next_wave.push(cand.idx);
            }
        }

        newly_activated_for_recursion = next_wave;
    }

    // Sort for budget priority: constant first, then descending order
    let mut budget_sorted: Vec<WorldInfoEntry> = activated_indices
        .into_iter()
        .map(|idx| candidates[idx].entry.clone())
        .collect();
    budget_sorted.sort_by(|a, b| {
        b.constant
            .cmp(&a.constant)
            .then_with(|| b.order.cmp(&a.order))
    });

    let mut kept: Vec<WorldInfoEntry> = Vec::new();
    let mut total_tokens = 0usize;
    let mut budget_trimmed_count = 0usize;

    for entry in budget_sorted {
        let entry_tokens = estimate_tokens(&entry.content);
        if let Some(budget) = effective_budget {
            if budget > 0 && total_tokens + entry_tokens > budget {
                budget_trimmed_count += 1;
                continue;
            }
        }
        total_tokens += entry_tokens;
        kept.push(entry);
    }

    // Final presentation order: ascending by `order`
    kept.sort_by(|a, b| a.order.cmp(&b.order));

    let mut by_position = WorldInfoByPosition::default();
    for entry in &kept {
        match entry.position {
            WorldInfoPosition::BeforeChar => by_position.before_char.push(entry.clone()),
            WorldInfoPosition::AfterChar => by_position.after_char.push(entry.clone()),
            WorldInfoPosition::BeforeAn => by_position.before_an.push(entry.clone()),
            WorldInfoPosition::AfterAn => by_position.after_an.push(entry.clone()),
            WorldInfoPosition::AtDepth => by_position.at_depth.push(entry.clone()),
        }
    }

    WorldInfoActivationResult {
        activated: kept,
        by_position,
        total_tokens,
        budget_trimmed_count,
    }
}
