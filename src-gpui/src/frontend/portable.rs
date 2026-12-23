//! This fork is distributed as a standalone executable; no upstream installer offers.
use super::*;
impl Desktop {
    pub(in crate::frontend) fn portable(&self) -> bool {
        self.held.info.portable
    }
    pub(in crate::frontend) fn mark_portable_noticed(&mut self) {}
    pub(in crate::frontend) fn announce_portable(&mut self) -> bool {
        false
    }
    pub(in crate::frontend) fn show_portable_notice(&mut self) {}
}
