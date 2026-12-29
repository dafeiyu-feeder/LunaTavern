pub mod card;
pub mod error;
pub mod macros;
pub mod models;
pub mod plugins_helper;
pub mod prompt;
pub mod regex_engine;
pub mod utils;
pub mod world_info;

pub const LUNA_CORE_VERSION: &str = env!("CARGO_PKG_VERSION");

/// Returns the `luna-core` crate semantic version string.
pub fn version() -> &'static str {
    LUNA_CORE_VERSION
}
