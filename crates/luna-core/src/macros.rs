use chrono::{DateTime, Datelike, Local, TimeZone, Utc};
use rand::rngs::StdRng;
use rand::{Rng, SeedableRng};
use regex::{Captures, Regex};
use serde::{Deserialize, Serialize};
use std::collections::HashMap;
use std::sync::OnceLock;

#[derive(Debug, Clone, Serialize, Deserialize, Default)]
#[serde(rename_all = "camelCase")]
pub struct MacroContext {
    #[serde(default)]
    pub char: Option<String>,
    #[serde(default)]
    pub user: Option<String>,
    #[serde(default)]
    pub persona: Option<String>,
    #[serde(default)]
    pub description: Option<String>,
    #[serde(default)]
    pub personality: Option<String>,
    #[serde(default)]
    pub scenario: Option<String>,
    #[serde(default, alias = "last_message")]
    pub last_message: Option<String>,
    #[serde(default, alias = "last_user_message")]
    pub last_user_message: Option<String>,
    #[serde(default, alias = "last_char_message")]
    pub last_char_message: Option<String>,
    /// Optional fixed timestamp (Unix ms, UTC) for deterministic date/time/weekday tests.
    #[serde(default, alias = "now_ms")]
    pub now_ms: Option<i64>,
    /// Optional RFC 3339 timestamp string for deterministic date/time/weekday tests.
    #[serde(default, alias = "now")]
    pub now_rfc3339: Option<String>,
    /// Optional deterministic RNG seed for random/roll macros.
    #[serde(default)]
    pub seed: Option<u64>,
    /// Custom macro map overrides from plugins or callers.
    #[serde(default, alias = "custom", alias = "overrides")]
    pub variables: HashMap<String, String>,
}

fn comment_regex() -> &'static Regex {
    static RE: OnceLock<Regex> = OnceLock::new();
    RE.get_or_init(|| Regex::new(r"(?s)\{\{\s*//.*?\}\}").expect("valid comment regex"))
}

fn macro_regex() -> &'static Regex {
    static RE: OnceLock<Regex> = OnceLock::new();
    RE.get_or_init(|| Regex::new(r"\{\{([^{}]+?)\}\}").expect("valid macro regex"))
}

fn dice_regex() -> &'static Regex {
    static RE: OnceLock<Regex> = OnceLock::new();
    RE.get_or_init(|| Regex::new(r"(?i)^(\d*)d(\d+)([+-]\d+)?$").expect("valid dice regex"))
}

fn resolve_datetime(ctx: &MacroContext) -> (String, String, String) {
    if let Some(rfc) = &ctx.now_rfc3339 {
        if let Ok(dt) = DateTime::parse_from_rfc3339(rfc) {
            return format_dt_parts(dt);
        }
    }
    if let Some(ms) = ctx.now_ms {
        if let Some(dt) = Utc.timestamp_millis_opt(ms).single() {
            return format_dt_parts(dt.fixed_offset());
        }
    }
    let now = Local::now();
    format_dt_parts(now.fixed_offset())
}

fn format_dt_parts<Tz: TimeZone>(dt: DateTime<Tz>) -> (String, String, String)
where
    Tz::Offset: std::fmt::Display,
{
    let time = dt.format("%H:%M").to_string();
    let date = dt.format("%Y-%m-%d").to_string();
    let weekday = match dt.weekday() {
        chrono::Weekday::Sun => "Sunday",
        chrono::Weekday::Mon => "Monday",
        chrono::Weekday::Tue => "Tuesday",
        chrono::Weekday::Wed => "Wednesday",
        chrono::Weekday::Thu => "Thursday",
        chrono::Weekday::Fri => "Friday",
        chrono::Weekday::Sat => "Saturday",
    }
    .to_string();
    (time, date, weekday)
}

fn evaluate_dice_roll(expr: &str, rng: &mut StdRng) -> String {
    let trimmed = expr.trim();
    if let Some(caps) = dice_regex().captures(trimmed) {
        let count: usize = caps
            .get(1)
            .and_then(|m| {
                let s = m.as_str();
                if s.is_empty() {
                    Some(1)
                } else {
                    s.parse::<usize>().ok()
                }
            })
            .unwrap_or(1)
            .clamp(1, 100);
        let sides: i64 = caps
            .get(2)
            .and_then(|m| m.as_str().parse::<i64>().ok())
            .unwrap_or(20)
            .max(1);
        let modifier: i64 = caps
            .get(3)
            .and_then(|m| m.as_str().parse::<i64>().ok())
            .unwrap_or(0);

        let mut total: i64 = 0;
        for _ in 0..count {
            total += rng.gen_range(1..=sides);
        }
        return (total + modifier).to_string();
    }

    if let Ok(max) = trimmed.parse::<i64>() {
        if max > 0 {
            return rng.gen_range(1..=max).to_string();
        }
    }

    String::new()
}

fn evaluate_random_choice(arg: &str, rng: &mut StdRng) -> String {
    if arg.is_empty() {
        return String::new();
    }
    let delimiter = if arg.contains("::") { "::" } else { "," };
    let items: Vec<&str> = arg.split(delimiter).map(|s| s.trim()).collect();
    if items.is_empty() {
        return String::new();
    }
    let idx = rng.gen_range(0..items.len());
    items[idx].to_string()
}

fn lookup_custom_variable<'a>(
    vars: &'a HashMap<String, String>,
    name: &str,
    lower_name: &str,
) -> Option<&'a str> {
    if let Some(v) = vars.get(name) {
        return Some(v.as_str());
    }
    if let Some(v) = vars.get(lower_name) {
        return Some(v.as_str());
    }
    vars.iter()
        .find(|(k, _)| k.eq_ignore_ascii_case(name))
        .map(|(_, v)| v.as_str())
}

/// Substitutes all recognized SillyTavern `{{...}}` macros, strips `{{// comments}}`,
/// and applies custom plugin variable overrides.
pub fn apply_macros(text: &str, ctx: &MacroContext) -> String {
    if text.is_empty() || !text.contains("{{") {
        return text.to_string();
    }

    // 1. Strip comment macros {{// ...}}
    let stripped = comment_regex().replace_all(text, "");

    let mut rng: StdRng = match ctx.seed {
        Some(seed) => StdRng::seed_from_u64(seed),
        None => StdRng::from_entropy(),
    };
    let (time_str, date_str, weekday_str) = resolve_datetime(ctx);

    // 2. Replace {{name}} / {{name:arg}} / {{name::arg}}
    macro_regex()
        .replace_all(&stripped, |caps: &Captures<'_>| {
            let full_match = &caps[0];
            let inner = caps[1].trim();
            if inner.is_empty() {
                return full_match.to_string();
            }

            let (name, arg): (&str, Option<&str>) = {
                let double_colon = inner.find("::");
                let single_colon = inner.find(':');
                match (double_colon, single_colon) {
                    (Some(dc), Some(sc)) if dc <= sc => {
                        (inner[..dc].trim(), Some(&inner[dc + 2..]))
                    }
                    (Some(dc), None) => (inner[..dc].trim(), Some(&inner[dc + 2..])),
                    (_, Some(sc)) => (inner[..sc].trim(), Some(&inner[sc + 1..])),
                    (None, None) => (inner, None),
                }
            };

            let lower = name.to_ascii_lowercase();

            // Custom plugin overrides take precedence if explicitly provided
            if arg.is_none() {
                if let Some(val) = lookup_custom_variable(&ctx.variables, name, &lower) {
                    return val.to_string();
                }
            }

            match lower.as_str() {
                "char" => ctx.char.clone().unwrap_or_default(),
                "user" => ctx
                    .user
                    .clone()
                    .filter(|s| !s.is_empty())
                    .unwrap_or_else(|| "User".to_string()),
                "persona" => ctx.persona.clone().unwrap_or_default(),
                "description" => ctx.description.clone().unwrap_or_default(),
                "personality" => ctx.personality.clone().unwrap_or_default(),
                "scenario" => ctx.scenario.clone().unwrap_or_default(),
                "time" => time_str.clone(),
                "date" => date_str.clone(),
                "weekday" => weekday_str.clone(),
                "lastmessage" => ctx.last_message.clone().unwrap_or_default(),
                "lastusermessage" => ctx.last_user_message.clone().unwrap_or_default(),
                "lastcharmessage" => ctx.last_char_message.clone().unwrap_or_default(),
                "random" => evaluate_random_choice(arg.unwrap_or(""), &mut rng),
                "roll" => evaluate_dice_roll(arg.unwrap_or("d20"), &mut rng),
                _ => {
                    if let Some(val) = lookup_custom_variable(&ctx.variables, name, &lower) {
                        val.to_string()
                    } else {
                        full_match.to_string()
                    }
                }
            }
        })
        .into_owned()
}

/// Alias for `apply_macros` matching TypeScript naming.
pub fn substitute_macros(text: &str, ctx: &MacroContext) -> String {
    apply_macros(text, ctx)
}
