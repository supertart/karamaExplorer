//! Remote features stay disabled; local hardware sensors remain an explicit choice.
use argus_app::settings::{Settings, SettingsStore};
use std::{
    path::PathBuf,
    time::{SystemTime, UNIX_EPOCH},
};

struct Profile(PathBuf);
impl Profile {
    fn new() -> Self {
        let nonce = SystemTime::now()
            .duration_since(UNIX_EPOCH)
            .unwrap()
            .as_nanos();
        let dir =
            std::env::temp_dir().join(format!("karama-policy-{}-{nonce}", std::process::id()));
        std::fs::create_dir(&dir).unwrap();
        Self(dir)
    }
    fn settings(&self) -> PathBuf {
        self.0.join("settings.json")
    }
}
impl Drop for Profile {
    fn drop(&mut self) {
        let _ = std::fs::remove_dir_all(&self.0);
    }
}
fn assert_local(s: &Settings) {
    assert!(!s.ai_access);
    assert!(!s.update_check);
    assert!(!s.update_notify);
    assert!(s.update_proxy.is_empty());
}
#[test]
fn fresh_profile_does_not_record_or_enable_remote_features() {
    let profile = Profile::new();
    let store = SettingsStore::load(profile.settings());
    assert_local(&store.get());
    assert!(!store.get().kernel_sensors);
    assert!(!store.get().history);
}
#[test]
fn remote_features_stay_disabled_while_local_choices_survive_restart() {
    let profile = Profile::new();
    std::fs::write(profile.settings(), r#"{"aiAccess":true,"kernelSensors":true,"sensorSetupPending":true,"updateCheck":true,"updateNotify":true,"updateProxy":"https://untrusted.invalid/","history":false}"#).unwrap();
    let store = SettingsStore::load(profile.settings());
    assert_local(&store.get());
    store
        .update(|s| {
            s.ai_access = true;
            s.kernel_sensors = true;
            s.update_check = true;
            s.update_proxy = "https://untrusted.invalid/".into();
            s.history = true;
        })
        .unwrap();
    assert_local(&store.get());
    // Local history is still an explicit user choice and survives restart.
    let restarted = SettingsStore::load(profile.settings());
    assert_local(&restarted.get());
    assert!(restarted.get().kernel_sensors);
    assert!(restarted.get().history);
    restarted.amend(|s| {
        s.ai_access = true;
        s.update_check = true;
    });
    assert_local(&restarted.get());
    let changed = restarted.change(|s| {
        s.kernel_sensors = true;
        s.update_notify = true;
    });
    assert_local(&restarted.get());
    restarted.save(&changed).unwrap();
    assert_local(&SettingsStore::load(profile.settings()).get());
}

#[test]
fn import_does_not_inherit_removed_capabilities_even_from_local_legacy_settings() {
    let unsafe_legacy = Settings {
        ai_access: true,
        kernel_sensors: true,
        sensor_setup_pending: true,
        update_check: true,
        update_notify: true,
        update_proxy: "https://untrusted.invalid/".into(),
        ..Settings::default()
    };
    let merged =
        argus_app::settings::transfer::merge_settings(&unsafe_legacy, &Settings::default());
    assert_local(&merged);
    assert!(!merged.kernel_sensors);
    assert!(!merged.sensor_setup_pending);
}
