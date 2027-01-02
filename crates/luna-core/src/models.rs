use serde::{Deserialize, Deserializer, Serialize};
use serde_json::{Map, Value};
use std::collections::HashMap;

/// Three-mode deployment architecture supported by Otherlane clients and servers.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Serialize, Deserialize, Default)]
pub enum AppMode {
    #[default]
    #[serde(rename = "local")]
    Local,
    #[serde(rename = "self-hosted", alias = "selfHosted", alias = "self_hosted")]
    SelfHosted,
    #[serde(rename = "cloud")]
    Cloud,
}

/// World Info insertion position compatible with SillyTavern numeric and string formats.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Serialize, Default)]
pub enum WorldInfoPosition {
    #[default]
    #[serde(rename = "before_char")]
    BeforeChar,
    #[serde(rename = "after_char")]
    AfterChar,
    #[serde(rename = "before_an")]
    BeforeAn,
    #[serde(rename = "after_an")]
    AfterAn,
    #[serde(rename = "at_depth")]
    AtDepth,
}

impl WorldInfoPosition {
    pub fn from_number(n: i64) -> Self {
        match n {
            0 => Self::BeforeChar,
            1 => Self::AfterChar,
            2 => Self::BeforeAn,
            3 => Self::AfterAn,
            4 => Self::AtDepth,
            _ => Self::BeforeChar,
        }
    }

    pub fn to_number(self) -> u8 {
        match self {
            Self::BeforeChar => 0,
            Self::AfterChar => 1,
            Self::BeforeAn => 2,
            Self::AfterAn => 3,
            Self::AtDepth => 4,
        }
    }

    pub fn from_str_lossy(s: &str) -> Self {
        match s {
            "before_char" | "beforeChar" | "0" => Self::BeforeChar,
            "after_char" | "afterChar" | "1" => Self::AfterChar,
            "before_an" | "beforeAn" | "2" => Self::BeforeAn,
            "after_an" | "afterAn" | "3" => Self::AfterAn,
            "at_depth" | "atDepth" | "4" => Self::AtDepth,
            _ => Self::BeforeChar,
        }
    }
}

impl<'de> Deserialize<'de> for WorldInfoPosition {
    fn deserialize<D>(deserializer: D) -> Result<Self, D::Error>
    where
        D: Deserializer<'de>,
    {
        let val = Value::deserialize(deserializer)?;
        match val {
            Value::Number(num) => Ok(Self::from_number(num.as_i64().unwrap_or(0))),
            Value::String(s) => Ok(Self::from_str_lossy(&s)),
            _ => Ok(Self::BeforeChar),
        }
    }
}

/// Chat/Prompt message role compatible with both string and SillyTavern numeric role codes.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Serialize, Default)]
pub enum PromptRole {
    #[default]
    #[serde(rename = "system")]
    System,
    #[serde(rename = "user")]
    User,
    #[serde(rename = "assistant")]
    Assistant,
}

pub type WorldInfoRole = PromptRole;
pub type ChatRole = PromptRole;

impl PromptRole {
    pub fn from_number(n: i64) -> Self {
        match n {
            1 => Self::User,
            2 => Self::Assistant,
            _ => Self::System,
        }
    }

    pub fn to_number(self) -> u8 {
        match self {
            Self::System => 0,
            Self::User => 1,
            Self::Assistant => 2,
        }
    }

    pub fn from_str_lossy(s: &str) -> Self {
        match s.to_ascii_lowercase().as_str() {
            "user" | "1" => Self::User,
            "assistant" | "model" | "2" => Self::Assistant,
            _ => Self::System,
        }
    }

    pub fn as_str(self) -> &'static str {
        match self {
            Self::System => "system",
            Self::User => "user",
            Self::Assistant => "assistant",
        }
    }
}

impl<'de> Deserialize<'de> for PromptRole {
    fn deserialize<D>(deserializer: D) -> Result<Self, D::Error>
    where
        D: Deserializer<'de>,
    {
        let val = Value::deserialize(deserializer)?;
        match val {
            Value::Number(num) => Ok(Self::from_number(num.as_i64().unwrap_or(0))),
            Value::String(s) => Ok(Self::from_str_lossy(&s)),
            _ => Ok(Self::System),
        }
    }
}

fn default_true() -> bool {
    true
}

fn default_order() -> i64 {
    100
}

fn default_depth() -> usize {
    4
}

fn default_probability() -> f64 {
    100.0
}

fn default_char_version() -> String {
    "1.0".to_string()
}

fn default_temperature() -> f64 {
    0.85
}

fn default_top_p() -> f64 {
    0.92
}

fn default_max_tokens() -> usize {
    1024
}

fn default_max_context() -> usize {
    16384
}

fn default_placement() -> Vec<u8> {
    vec![2]
}

fn default_dark() -> String {
    "dark".to_string()
}

#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct WorldInfoEntry {
    #[serde(default)]
    pub id: String,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub uid: Option<i64>,
    #[serde(default, alias = "key")]
    pub keys: Vec<String>,
    #[serde(default, alias = "secondary_keys", alias = "keysecondary")]
    pub secondary_keys: Vec<String>,
    #[serde(default)]
    pub content: String,
    #[serde(default, alias = "name")]
    pub comment: String,
    #[serde(default = "default_true")]
    pub enabled: bool,
    #[serde(default)]
    pub constant: bool,
    #[serde(default = "default_true")]
    pub selective: bool,
    /// 0 = AND_ANY, 1 = NOT_ALL, 2 = NOT_ANY, 3 = AND_ALL
    #[serde(default, alias = "selective_logic")]
    pub selective_logic: u8,
    #[serde(
        default = "default_order",
        alias = "insertion_order",
        alias = "priority"
    )]
    pub order: i64,
    #[serde(default)]
    pub position: WorldInfoPosition,
    #[serde(default = "default_depth")]
    pub depth: usize,
    #[serde(default)]
    pub role: WorldInfoRole,
    #[serde(default = "default_probability")]
    pub probability: f64,
    #[serde(
        default,
        alias = "case_sensitive",
        skip_serializing_if = "Option::is_none"
    )]
    pub case_sensitive: Option<bool>,
    #[serde(
        default,
        alias = "match_whole_words",
        skip_serializing_if = "Option::is_none"
    )]
    pub match_whole_words: Option<bool>,
    #[serde(
        default,
        alias = "prevent_recursion",
        skip_serializing_if = "Option::is_none"
    )]
    pub prevent_recursion: Option<bool>,
    #[serde(
        default,
        alias = "exclude_recursion",
        skip_serializing_if = "Option::is_none"
    )]
    pub exclude_recursion: Option<bool>,
    #[serde(default, alias = "scan_depth", skip_serializing_if = "Option::is_none")]
    pub scan_depth: Option<usize>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub sticky: Option<usize>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub cooldown: Option<usize>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub delay: Option<usize>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub extensions: Option<Map<String, Value>>,
}

impl Default for WorldInfoEntry {
    fn default() -> Self {
        Self {
            id: String::new(),
            uid: None,
            keys: Vec::new(),
            secondary_keys: Vec::new(),
            content: String::new(),
            comment: String::new(),
            enabled: true,
            constant: false,
            selective: true,
            selective_logic: 0,
            order: 100,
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
            extensions: None,
        }
    }
}

#[derive(Debug, Clone, PartialEq, Serialize, Deserialize, Default)]
#[serde(rename_all = "camelCase")]
pub struct WorldInfoBook {
    #[serde(default)]
    pub id: String,
    #[serde(default)]
    pub name: String,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub description: Option<String>,
    #[serde(default, alias = "scan_depth", skip_serializing_if = "Option::is_none")]
    pub scan_depth: Option<usize>,
    #[serde(
        default,
        alias = "token_budget",
        skip_serializing_if = "Option::is_none"
    )]
    pub token_budget: Option<usize>,
    #[serde(
        default,
        alias = "recursive_scanning",
        skip_serializing_if = "Option::is_none"
    )]
    pub recursive_scanning: Option<bool>,
    #[serde(default)]
    pub entries: Vec<WorldInfoEntry>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub extensions: Option<Map<String, Value>>,
    #[serde(default, alias = "created_at", skip_serializing_if = "Option::is_none")]
    pub created_at: Option<i64>,
    #[serde(default, alias = "updated_at", skip_serializing_if = "Option::is_none")]
    pub updated_at: Option<i64>,
}

/// Embedded SillyTavern Character Book V2 entry (preserves V2 snake_case on export).
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
pub struct CharacterBookV2Entry {
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub id: Option<Value>,
    #[serde(default, alias = "key")]
    pub keys: Vec<String>,
    #[serde(
        default,
        alias = "secondaryKeys",
        alias = "keysecondary",
        skip_serializing_if = "Vec::is_empty"
    )]
    pub secondary_keys: Vec<String>,
    #[serde(default, alias = "name")]
    pub comment: String,
    #[serde(default)]
    pub content: String,
    #[serde(default)]
    pub constant: bool,
    #[serde(default = "default_true")]
    pub selective: bool,
    #[serde(default, rename = "selectiveLogic", alias = "selective_logic")]
    pub selective_logic: u8,
    #[serde(default = "default_order", alias = "insertionOrder", alias = "order")]
    pub insertion_order: i64,
    #[serde(default = "default_true")]
    pub enabled: bool,
    #[serde(default)]
    pub position: WorldInfoPosition,
    #[serde(default = "default_depth")]
    pub depth: usize,
    #[serde(default)]
    pub role: WorldInfoRole,
    #[serde(default = "default_probability")]
    pub probability: f64,
    #[serde(
        default,
        alias = "caseSensitive",
        skip_serializing_if = "Option::is_none"
    )]
    pub case_sensitive: Option<bool>,
    #[serde(
        default,
        alias = "matchWholeWords",
        skip_serializing_if = "Option::is_none"
    )]
    pub match_whole_words: Option<bool>,
    #[serde(
        default,
        alias = "preventRecursion",
        skip_serializing_if = "Option::is_none"
    )]
    pub prevent_recursion: Option<bool>,
    #[serde(
        default,
        alias = "excludeRecursion",
        skip_serializing_if = "Option::is_none"
    )]
    pub exclude_recursion: Option<bool>,
    #[serde(default, alias = "scanDepth", skip_serializing_if = "Option::is_none")]
    pub scan_depth: Option<usize>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub sticky: Option<usize>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub cooldown: Option<usize>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub delay: Option<usize>,
    #[serde(default)]
    pub extensions: Map<String, Value>,
}

/// Embedded SillyTavern Character Book V2.
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize, Default)]
pub struct CharacterBookV2 {
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub name: Option<String>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub description: Option<String>,
    #[serde(default, alias = "scanDepth", skip_serializing_if = "Option::is_none")]
    pub scan_depth: Option<usize>,
    #[serde(
        default,
        alias = "tokenBudget",
        skip_serializing_if = "Option::is_none"
    )]
    pub token_budget: Option<usize>,
    #[serde(
        default,
        alias = "recursiveScanning",
        skip_serializing_if = "Option::is_none"
    )]
    pub recursive_scanning: Option<bool>,
    #[serde(default)]
    pub extensions: Map<String, Value>,
    #[serde(default)]
    pub entries: Vec<CharacterBookV2Entry>,
}

/// Strictly compliant SillyTavern Character Card V2 `data` payload (serializes as V2 snake_case).
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize, Default)]
pub struct CharacterCardV2Data {
    #[serde(default)]
    pub name: String,
    #[serde(default)]
    pub description: String,
    #[serde(default)]
    pub personality: String,
    #[serde(default)]
    pub scenario: String,
    #[serde(default, alias = "firstMes")]
    pub first_mes: String,
    #[serde(default, alias = "mesExample")]
    pub mes_example: String,
    #[serde(default, alias = "creatorNotes", alias = "creatorcomment")]
    pub creator_notes: String,
    #[serde(default, alias = "systemPrompt")]
    pub system_prompt: String,
    #[serde(default, alias = "postHistoryInstructions")]
    pub post_history_instructions: String,
    #[serde(default, alias = "alternateGreetings")]
    pub alternate_greetings: Vec<String>,
    #[serde(
        default,
        alias = "characterBook",
        skip_serializing_if = "Option::is_none"
    )]
    pub character_book: Option<CharacterBookV2>,
    #[serde(default)]
    pub tags: Vec<String>,
    #[serde(default)]
    pub creator: String,
    #[serde(default = "default_char_version", alias = "characterVersion")]
    pub character_version: String,
    #[serde(default)]
    pub extensions: Map<String, Value>,
}

/// Standard SillyTavern Character Card V2 envelope (`spec: "chara_card_v2"`, `spec_version: "2.0"`).
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
pub struct CharacterCardV2 {
    pub spec: String,
    pub spec_version: String,
    pub data: CharacterCardV2Data,
}

/// Otherlane Character entity combining full SillyTavern V2 fields with Otherlane UI metadata.
/// Serializes in camelCase for Dart/TS clients and deserializes both camelCase and ST snake_case.
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize, Default)]
#[serde(rename_all = "camelCase")]
pub struct LunaCharacter {
    #[serde(default)]
    pub id: String,
    #[serde(default)]
    pub name: String,
    #[serde(default)]
    pub description: String,
    #[serde(default)]
    pub personality: String,
    #[serde(default)]
    pub scenario: String,
    #[serde(default, alias = "first_mes")]
    pub first_mes: String,
    #[serde(default, alias = "mes_example")]
    pub mes_example: String,
    #[serde(default, alias = "creator_notes", alias = "creatorcomment")]
    pub creator_notes: String,
    #[serde(default, alias = "system_prompt")]
    pub system_prompt: String,
    #[serde(default, alias = "post_history_instructions")]
    pub post_history_instructions: String,
    #[serde(default, alias = "alternate_greetings")]
    pub alternate_greetings: Vec<String>,
    #[serde(
        default,
        alias = "character_book",
        skip_serializing_if = "Option::is_none"
    )]
    pub character_book: Option<CharacterBookV2>,
    #[serde(default)]
    pub tags: Vec<String>,
    #[serde(default)]
    pub creator: String,
    #[serde(default = "default_char_version", alias = "character_version")]
    pub character_version: String,
    #[serde(default)]
    pub extensions: Map<String, Value>,
    #[serde(default)]
    pub avatar: String,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub cover: Option<String>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub category: Option<String>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub tagline: Option<String>,
    #[serde(default, alias = "created_at")]
    pub created_at: i64,
    #[serde(default, alias = "updated_at")]
    pub updated_at: i64,
    #[serde(default, alias = "is_builtin", skip_serializing_if = "Option::is_none")]
    pub is_builtin: Option<bool>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub pinned: Option<bool>,
    #[serde(default, alias = "world_book_ids")]
    pub world_book_ids: Vec<String>,
}

#[derive(Debug, Clone, PartialEq, Serialize, Deserialize, Default)]
#[serde(rename_all = "camelCase")]
pub struct PromptItem {
    #[serde(default)]
    pub identifier: String,
    #[serde(default)]
    pub name: String,
    #[serde(default)]
    pub role: PromptRole,
    #[serde(default)]
    pub content: String,
    #[serde(
        default,
        alias = "system_prompt",
        skip_serializing_if = "Option::is_none"
    )]
    pub system_prompt: Option<bool>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub marker: Option<bool>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub enabled: Option<bool>,
    #[serde(
        default,
        alias = "injection_position",
        skip_serializing_if = "Option::is_none"
    )]
    pub injection_position: Option<i64>,
    #[serde(
        default,
        alias = "injection_depth",
        skip_serializing_if = "Option::is_none"
    )]
    pub injection_depth: Option<usize>,
    #[serde(
        default,
        alias = "forbid_overrides",
        skip_serializing_if = "Option::is_none"
    )]
    pub forbid_overrides: Option<bool>,
    #[serde(
        default,
        alias = "injection_order",
        skip_serializing_if = "Option::is_none"
    )]
    pub injection_order: Option<i64>,
    #[serde(
        default,
        alias = "injection_trigger",
        skip_serializing_if = "Option::is_none"
    )]
    pub injection_trigger: Option<Vec<String>>,
}

pub type PresetPromptItem = PromptItem;

#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize, Default)]
#[serde(rename_all = "camelCase")]
pub struct PromptOrderEntry {
    #[serde(default)]
    pub identifier: String,
    #[serde(default = "default_true")]
    pub enabled: bool,
}

pub type PresetPromptOrderEntry = PromptOrderEntry;

#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
pub struct OrderGroup {
    pub character_id: i64,
    pub order: Vec<PromptOrderEntry>,
}

#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct ChatCompletionPreset {
    #[serde(default, skip_serializing_if = "Map::is_empty")]
    pub retained_sampling: Map<String, Value>,
    #[serde(default, skip_serializing_if = "Map::is_empty")]
    pub extensions: Map<String, Value>,
    #[serde(default)]
    pub id: String,
    #[serde(default)]
    pub name: String,
    #[serde(default = "default_temperature", alias = "temp")]
    pub temperature: f64,
    #[serde(default = "default_top_p", alias = "top_p")]
    pub top_p: f64,
    #[serde(default, alias = "top_k", skip_serializing_if = "Option::is_none")]
    pub top_k: Option<i64>,
    #[serde(
        default = "default_max_tokens",
        alias = "max_tokens",
        alias = "openai_max_tokens"
    )]
    pub max_tokens: usize,
    #[serde(
        default = "default_max_context",
        alias = "max_context",
        alias = "openai_max_context"
    )]
    pub max_context: usize,
    #[serde(default, alias = "frequency_penalty", alias = "freq_pen")]
    pub frequency_penalty: f64,
    #[serde(default, alias = "presence_penalty", alias = "pres_pen")]
    pub presence_penalty: f64,
    #[serde(
        default,
        alias = "repetition_penalty",
        alias = "rep_pen",
        skip_serializing_if = "Option::is_none"
    )]
    pub repetition_penalty: Option<f64>,
    #[serde(default = "default_true", alias = "stream_openai")]
    pub stream: bool,
    #[serde(default)]
    pub prompts: Vec<PromptItem>,
    #[serde(default, alias = "prompt_order")]
    pub prompt_order: Vec<PromptOrderEntry>,
    #[serde(default, skip_serializing_if = "Vec::is_empty")]
    pub other_orders: Vec<OrderGroup>,
    #[serde(default, alias = "created_at", skip_serializing_if = "Option::is_none")]
    pub created_at: Option<i64>,
    #[serde(default, alias = "updated_at", skip_serializing_if = "Option::is_none")]
    pub updated_at: Option<i64>,
}

#[derive(Debug, Clone, PartialEq, Serialize, Deserialize, Default)]
#[serde(rename_all = "camelCase")]
pub struct Persona {
    #[serde(default)]
    pub id: String,
    #[serde(default)]
    pub name: String,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub avatar: Option<String>,
    #[serde(default)]
    pub description: String,
    #[serde(default, alias = "is_default", skip_serializing_if = "Option::is_none")]
    pub is_default: Option<bool>,
    #[serde(default, alias = "created_at")]
    pub created_at: i64,
    #[serde(default, alias = "updated_at")]
    pub updated_at: i64,
}

#[derive(Debug, Clone, PartialEq, Serialize, Deserialize, Default)]
#[serde(rename_all = "camelCase")]
pub struct ChatMessage {
    #[serde(default)]
    pub id: String,
    #[serde(default, alias = "session_id")]
    pub session_id: String,
    #[serde(default)]
    pub role: ChatRole,
    #[serde(default)]
    pub content: String,
    #[serde(default)]
    pub swipes: Vec<String>,
    #[serde(default, alias = "swipe_id")]
    pub swipe_id: usize,
    #[serde(
        default,
        alias = "reasoning_swipes",
        skip_serializing_if = "Option::is_none"
    )]
    pub reasoning_swipes: Option<Vec<Option<String>>>,
    #[serde(
        default,
        alias = "parent_message_id",
        skip_serializing_if = "Option::is_none"
    )]
    pub parent_message_id: Option<String>,
    #[serde(default, alias = "branch_id", skip_serializing_if = "Option::is_none")]
    pub branch_id: Option<String>,
    #[serde(default)]
    pub timestamp: i64,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub extra: Option<Map<String, Value>>,
}

impl ChatMessage {
    /// Returns the active swipe content if `swipes` is non-empty, otherwise `content`.
    pub fn active_content(&self) -> &str {
        if !self.swipes.is_empty() {
            let idx = self.swipe_id.min(self.swipes.len() - 1);
            return &self.swipes[idx];
        }
        &self.content
    }
}

#[derive(Debug, Clone, PartialEq, Serialize, Deserialize, Default)]
#[serde(rename_all = "camelCase")]
pub struct StoryMemoryEntry {
    #[serde(default)]
    pub id: String,
    #[serde(default, alias = "character_id")]
    pub character_id: String,
    #[serde(default, alias = "session_id", skip_serializing_if = "Option::is_none")]
    pub session_id: Option<String>,
    #[serde(default)]
    pub title: String,
    #[serde(default)]
    pub content: String,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub tags: Option<Vec<String>>,
    #[serde(default = "default_true")]
    pub enabled: bool,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub importance: Option<i64>,
    #[serde(default, alias = "created_at")]
    pub created_at: i64,
    #[serde(default, alias = "updated_at")]
    pub updated_at: i64,
}

#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct RegexScript {
    #[serde(default)]
    pub id: String,
    #[serde(default, alias = "script_name")]
    pub script_name: String,
    #[serde(default, alias = "find_regex")]
    pub find_regex: String,
    #[serde(default, alias = "replace_string")]
    pub replace_string: String,
    #[serde(default, alias = "trim_strings")]
    pub trim_strings: Vec<String>,
    #[serde(default = "default_placement")]
    pub placement: Vec<u8>,
    #[serde(default)]
    pub disabled: bool,
    #[serde(default, alias = "markdown_only")]
    pub markdown_only: bool,
    #[serde(default, alias = "prompt_only")]
    pub prompt_only: bool,
    #[serde(default, alias = "run_on_edit")]
    pub run_on_edit: bool,
    /// 0 = NONE, 1 = RAW, 2 = ESCAPED
    #[serde(default, alias = "substitute_regex")]
    pub substitute_regex: u8,
    #[serde(default, alias = "min_depth", skip_serializing_if = "Option::is_none")]
    pub min_depth: Option<i64>,
    #[serde(default, alias = "max_depth", skip_serializing_if = "Option::is_none")]
    pub max_depth: Option<i64>,
    #[serde(
        default,
        alias = "scoped_character_id",
        skip_serializing_if = "Option::is_none"
    )]
    pub scoped_character_id: Option<String>,
}

impl Default for RegexScript {
    fn default() -> Self {
        Self {
            id: String::new(),
            script_name: String::new(),
            find_regex: String::new(),
            replace_string: String::new(),
            trim_strings: Vec::new(),
            placement: vec![2],
            disabled: false,
            markdown_only: false,
            prompt_only: false,
            run_on_edit: false,
            substitute_regex: 0,
            min_depth: None,
            max_depth: None,
            scoped_character_id: None,
        }
    }
}

#[derive(Debug, Clone, PartialEq, Serialize, Deserialize, Default)]
#[serde(rename_all = "camelCase")]
pub struct ImageGenConfig {
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub enabled: Option<bool>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub provider: Option<String>,
    #[serde(default, alias = "base_url", skip_serializing_if = "Option::is_none")]
    pub base_url: Option<String>,
    #[serde(default, alias = "api_key", skip_serializing_if = "Option::is_none")]
    pub api_key: Option<String>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub model: Option<String>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub size: Option<String>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub quality: Option<String>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub style: Option<String>,
    #[serde(
        default,
        alias = "negative_prompt",
        skip_serializing_if = "Option::is_none"
    )]
    pub negative_prompt: Option<String>,
    #[serde(default, alias = "extra_body", skip_serializing_if = "Option::is_none")]
    pub extra_body: Option<Map<String, Value>>,
}

#[derive(Debug, Clone, PartialEq, Serialize, Deserialize, Default)]
#[serde(rename_all = "camelCase")]
pub struct ConnectionProfile {
    #[serde(default)]
    pub id: String,
    #[serde(default)]
    pub name: String,
    #[serde(default)]
    pub provider: String,
    #[serde(default, alias = "preset_key", skip_serializing_if = "Option::is_none")]
    pub preset_key: Option<String>,
    #[serde(default, alias = "base_url")]
    pub base_url: String,
    #[serde(default, alias = "api_key")]
    pub api_key: String,
    #[serde(default)]
    pub model: String,
    #[serde(
        default,
        alias = "custom_headers",
        skip_serializing_if = "Option::is_none"
    )]
    pub custom_headers: Option<HashMap<String, String>>,
    #[serde(default, alias = "extra_body", skip_serializing_if = "Option::is_none")]
    pub extra_body: Option<Map<String, Value>>,
    #[serde(default, alias = "image_gen", skip_serializing_if = "Option::is_none")]
    pub image_gen: Option<ImageGenConfig>,
    #[serde(default, alias = "is_default", skip_serializing_if = "Option::is_none")]
    pub is_default: Option<bool>,
    #[serde(default, alias = "created_at")]
    pub created_at: i64,
    #[serde(default, alias = "updated_at")]
    pub updated_at: i64,
}

#[derive(Debug, Clone, PartialEq, Serialize, Deserialize, Default)]
#[serde(rename_all = "camelCase")]
pub struct ThemePack {
    #[serde(default)]
    pub id: String,
    #[serde(default)]
    pub name: String,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub description: Option<String>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub author: Option<String>,
    #[serde(default = "default_dark")]
    pub base: String,
    #[serde(default, alias = "css_variables", alias = "tokens")]
    pub css_variables: HashMap<String, String>,
    #[serde(default, alias = "custom_css", skip_serializing_if = "Option::is_none")]
    pub custom_css: Option<String>,
    #[serde(default, alias = "is_builtin", skip_serializing_if = "Option::is_none")]
    pub is_builtin: Option<bool>,
}

#[derive(Debug, Clone, PartialEq, Serialize, Deserialize, Default)]
#[serde(rename_all = "camelCase")]
pub struct PluginPromptInjection {
    #[serde(default)]
    pub role: PromptRole,
    #[serde(default)]
    pub content: String,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub position: Option<String>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub identifier: Option<String>,
}

#[derive(Debug, Clone, PartialEq, Serialize, Deserialize, Default)]
#[serde(rename_all = "camelCase")]
pub struct PluginManifest {
    #[serde(default)]
    pub id: String,
    #[serde(default)]
    pub name: String,
    #[serde(default)]
    pub version: String,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub description: Option<String>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub author: Option<String>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub macros: Option<HashMap<String, String>>,
    #[serde(
        default,
        alias = "prompt_injections",
        skip_serializing_if = "Option::is_none"
    )]
    pub prompt_injections: Option<Vec<PluginPromptInjection>>,
    #[serde(
        default,
        alias = "regex_scripts",
        skip_serializing_if = "Option::is_none"
    )]
    pub regex_scripts: Option<Vec<RegexScript>>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub themes: Option<Vec<ThemePack>>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub code: Option<String>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub enabled: Option<bool>,
    #[serde(
        default,
        alias = "installed_at",
        skip_serializing_if = "Option::is_none"
    )]
    pub installed_at: Option<i64>,
}

pub type ExternalPluginManifest = PluginManifest;

#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct PromptMessage {
    pub role: PromptRole,
    pub content: String,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub identifier: Option<String>,
}
