//! Compatibility state for the removed online updater. No transport or worker.
use crate::native_runtime::Host;
pub use crate::update_state::{InstallError, ReleaseEntry, UpdatePhase, UpdateStatus, Updates};
pub use argus_app::config::PROXY_PRESETS;
use std::sync::Mutex;
pub(crate) const REPO: &str = "https://github.com/Ray-lea/Argus";
pub const UPDATED_ARG: &str = "--argus-updated";

pub fn run_mode() -> Option<i32> {
    std::env::args()
        .skip(1)
        .any(|arg| arg == "--argus-updater-check")
        .then_some(50)
}
pub fn init_updates(_identifier: &str, _settings_unread: bool) -> (Updates, bool) {
    let status = UpdateStatus {
        state: UpdatePhase::Disabled,
        portable: true,
        ..Default::default()
    };
    (Updates(Mutex::new(status)), false)
}
pub fn status(app: &Host) -> UpdateStatus {
    app.updates().0.lock().unwrap().clone()
}
pub fn start(_app: &Host) {}
pub fn reset(_app: &Host) {}
pub fn language_changed(_app: &Host) {}
pub async fn check(_app: &Host) {}
pub fn unasked_checks_allowed(_check: bool, _onboarding: u32) -> bool {
    false
}
pub fn take_relaunch_hidden(_app: &Host) -> bool {
    false
}
pub fn normalize_proxy(_proxy: &str) -> Result<String, String> {
    Ok(String::new())
}
pub fn install(_app: &Host) -> Result<(), InstallError> {
    Err(InstallError::failed(argus_core::tr!("fork.unavailable")))
}
pub fn open_release_page(_version: &str) -> Result<(), String> {
    Err(argus_core::tr!("fork.unavailable"))
}

#[cfg(test)]
mod tests {
    #[test]
    fn no_setting_can_enable_background_updates() {
        for enabled in [false, true] {
            for onboarding in [0, 1, u32::MAX] {
                assert!(!super::unasked_checks_allowed(enabled, onboarding));
            }
        }
        let (updates, worker) = super::init_updates("dev.karama.explorer.test", false);
        assert!(!worker);
        assert_eq!(
            updates.0.lock().unwrap().state,
            super::UpdatePhase::Disabled
        );
    }
}
