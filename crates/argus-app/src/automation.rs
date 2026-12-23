//! Inert legacy view model; the AI transport and query implementations are removed.
use serde::{Deserialize, Serialize};
#[derive(Debug, Clone, Default, PartialEq, Eq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase", default)]
pub struct AccessStatus {
    pub listening: bool,
    pub failure: Option<u32>,
    pub program: String,
    pub args: Vec<String>,
    pub last: Option<LastAccess>,
}
impl AccessStatus {
    pub fn command_line(&self) -> String {
        String::new()
    }
    pub fn client_config(&self) -> String {
        String::new()
    }
}
#[derive(Debug, Clone, Default, PartialEq, Eq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase", default)]
pub struct LastAccess {
    pub at: i64,
    pub client: Option<String>,
}
