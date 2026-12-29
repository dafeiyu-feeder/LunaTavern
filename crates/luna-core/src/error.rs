use thiserror::Error;

#[derive(Debug, Error)]
pub enum LunaError {
    #[error("Invalid PNG file: {0}")]
    InvalidPng(String),

    #[error("Missing PNG metadata chunk: {0}")]
    MissingChunk(String),

    #[error("Invalid Base64 data: {0}")]
    InvalidBase64(String),

    #[error("Invalid UTF-8 text: {0}")]
    InvalidUtf8(String),

    #[error("Invalid JSON: {0}")]
    InvalidJson(String),

    #[error("Invalid Character data: {0}")]
    InvalidCharacter(String),

    #[error("Invalid World Info data: {0}")]
    InvalidWorldInfo(String),

    #[error("Invalid Preset data: {0}")]
    InvalidPreset(String),

    #[error("Regex error: {0}")]
    RegexError(String),
}

pub type LunaResult<T> = Result<T, LunaError>;
