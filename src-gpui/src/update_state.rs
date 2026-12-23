//! Inert view models retained for upstream UI compatibility. No downloaded files or update state machine.
use serde::{Deserialize, Serialize};
use std::{collections::BTreeMap, sync::Mutex};

#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
pub struct ReleaseEntry {
    pub version: String,
    pub date: String,
    pub notes: String,
    #[serde(default, skip_serializing_if = "BTreeMap::is_empty")]
    pub translations: BTreeMap<String, String>,
}
#[derive(Debug, Clone, Copy, PartialEq, Eq, Default, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub enum UpdatePhase {
    #[default]
    Disabled,
    Idle,
    Checking,
    UpToDate,
    Available,
    Downloading,
    Ready,
    Installing,
    Error,
}
impl UpdatePhase {
    pub const fn as_str(self) -> &'static str {
        match self {
            Self::Disabled => "disabled",
            Self::Idle => "idle",
            Self::Checking => "checking",
            Self::UpToDate => "upToDate",
            Self::Available => "available",
            Self::Downloading => "downloading",
            Self::Ready => "ready",
            Self::Installing => "installing",
            Self::Error => "error",
        }
    }
}
#[derive(Debug, Clone, Default, PartialEq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase", default)]
pub struct UpdateStatus {
    pub state: UpdatePhase,
    pub version: Option<String>,
    pub releases: Option<Vec<ReleaseEntry>>,
    pub date: Option<i64>,
    pub received: u64,
    pub total: Option<u64>,
    pub error: Option<String>,
    pub checked_at: Option<i64>,
    pub source: Option<String>,
    pub portable: bool,
    pub checks_ended: u64,
}
pub struct Updates(pub(crate) Mutex<UpdateStatus>);
#[derive(Debug, Clone, Default, Serialize, Deserialize)]
#[serde(rename_all = "camelCase", default)]
pub struct InstallError {
    pub cancelled: bool,
    pub message: String,
}
impl InstallError {
    pub(crate) fn failed(message: String) -> Self {
        Self {
            cancelled: false,
            message,
        }
    }
}
