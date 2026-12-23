//! Retired AI-access entry points. No server, pipe or stdio bridge is built.
use crate::native_runtime::Host;
pub fn run_mode(_identifier: &str) -> Option<i32> {
    std::env::args()
        .skip(1)
        .any(|arg| arg == "--mcp")
        .then_some(50)
}
pub fn apply(_host: &Host, _on: bool) {}
pub fn shutdown() {}
pub fn status(_host: &Host) -> argus_app::automation::AccessStatus {
    Default::default()
}
