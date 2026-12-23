//! Kernel drivers and their installer were removed from karamaExplorer.
//! The error model remains so imported settings and old UI messages fail closed.
use crate::util;
use serde::{Deserialize, Serialize};
use std::{borrow::Cow, fmt, path::Path};
pub const SUPPORTED: bool = false;
pub(crate) const MANAGE_ARG: &str = "--argus-sensor-driver-manage";
pub(crate) const REPLACE_ARG: &str = "--argus-sensor-driver-replace";
pub(crate) const CLEANUP_ARG: &str = "--argus-sensor-setup-remove";
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub enum ForeignDriverReason {
    ServiceType,
    DriverPath,
    ThirdPartyLocation,
    VersionIdentity,
}
#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize)]
#[serde(tag = "kind", rename_all = "camelCase")]
pub enum DriverError {
    Unsupported,
    ServiceRequired,
    Download,
    PackageInvalid,
    SignatureInvalid,
    ForeignDriver {
        reason: Option<ForeignDriverReason>,
    },
    NotReady,
    UnsafeDriverPath {
        reason: Option<util::UnsafeReason>,
        item: Option<bool>,
        path: Option<String>,
        code: Option<u32>,
    },
    WritableDriverStore,
    UnsafeSetupPath,
    LegacyLayout,
    DeviceDisabled,
    StoreImageMissing,
    DriverLoadFailed,
    InstallConflict,
    NewerInstalled,
    MissingDriverImage {
        path: Option<String>,
    },
    Cancelled,
    StartTimeout,
    DriverInUse {
        code: u32,
    },
    Reboot {
        code: Option<u32>,
    },
    Service {
        issue: util::ServiceIssue,
    },
    Text {
        message: String,
    },
}
impl DriverError {
    pub fn diagnostic(&self) -> Cow<'static, str> {
        "kernel drivers are not included in karamaExplorer".into()
    }
    pub fn replaceable(&self) -> bool {
        false
    }
}
impl fmt::Display for DriverError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str(&self.diagnostic())
    }
}
pub fn diagnostic_status() -> String {
    "kernel drivers removed".into()
}
pub(crate) fn cached_running_device_version() -> Option<u32> {
    None
}
pub(crate) fn device_version() -> Option<u32> {
    None
}
pub(crate) fn run_helper(_replace: bool) -> util::Result<()> {
    Err(50)
}
pub(crate) fn remove_setup_folder() -> util::Result<()> {
    Ok(())
}
pub(crate) fn retire_legacy_setup() -> util::Result<()> {
    Ok(())
}
pub fn ensure_ready(_replace: bool) -> Result<(), DriverError> {
    Err(DriverError::Unsupported)
}
pub fn verify_installer(_path: &Path) -> Result<&'static str, DriverError> {
    Err(DriverError::Unsupported)
}
pub fn verify_installer_download() -> Result<&'static str, DriverError> {
    Err(DriverError::Unsupported)
}

#[cfg(test)]
mod tests {
    #[test]
    fn retired_driver_modes_cannot_download_or_install() {
        assert!(!super::SUPPORTED);
        assert_eq!(super::run_helper(false), Err(50));
        assert_eq!(super::run_helper(true), Err(50));
        assert_eq!(
            super::ensure_ready(false),
            Err(super::DriverError::Unsupported)
        );
    }
}
