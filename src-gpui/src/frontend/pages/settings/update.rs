//! Build identity and a refusal for legacy update actions. No update settings UI.
use super::*;
impl Desktop {
    pub(in crate::frontend) fn install_update(
        &mut self,
        _window: &mut Window,
        _cx: &mut Context<Self>,
    ) {
        self.notify_toast(widgets::ToastKind::Error, label("fork.unavailable"));
    }
    pub(in crate::frontend) fn shown_version(&self) -> &str {
        &self.held.info.build
    }
    pub(in crate::frontend) fn build_label(&self) -> String {
        label(self.held.info.build_kind.label_key())
    }
}
