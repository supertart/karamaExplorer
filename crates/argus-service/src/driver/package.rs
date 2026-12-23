//! Immutable official installer embedded at build time. There is no network transport.
//! Full-file SHA-256, Authenticode validation and a read lock protect execution.
use std::fs::{File, OpenOptions};
use std::io::{Read, Seek};
use std::os::windows::fs::OpenOptionsExt;
use std::os::windows::io::AsRawHandle;
use std::path::Path;
use std::sync::OnceLock;

use super::{PACKAGE_INVALID, SIGNATURE_INVALID};
use crate::util::{Result, io, wide};
use serde::Deserialize;
use sha2::{Digest, Sha256};
use windows::Win32::Foundation::{HANDLE, HWND};
use windows::Win32::Security::WinTrust::*;
use windows::Win32::Storage::FileSystem::{FILE_FLAG_OPEN_REPARSE_POINT, FILE_SHARE_READ};
use windows::core::PCWSTR;

const INSTALLER_BYTES: &[u8] = include_bytes!("../../vendor/pawnio/PawnIO_setup.exe");

#[derive(Deserialize)]
#[serde(deny_unknown_fields)]
pub(super) struct Manifest {
    version: String,
    // Provenance only; this application never requests this URL.
    #[allow(dead_code)]
    url: String,
    size: u64,
    sha256: String,
}

pub(super) fn manifest() -> &'static Manifest {
    static VALUE: OnceLock<Manifest> = OnceLock::new();
    VALUE.get_or_init(|| {
        serde_json::from_str(include_str!("../../vendor/pawnio/installer.json"))
            .expect("embedded PawnIO installer manifest")
    })
}

pub(super) fn legacy_manifest() -> &'static Manifest {
    static VALUE: OnceLock<Manifest> = OnceLock::new();
    VALUE.get_or_init(|| {
        serde_json::from_str(include_str!("../../vendor/pawnio/legacy-installer.json"))
            .expect("legacy PawnIO package identity")
    })
}

fn check_bytes(bytes: &[u8], expected: &Manifest) -> Result<()> {
    if bytes.len() as u64 != expected.size {
        return Err(PACKAGE_INVALID);
    }
    let digest = Sha256::digest(bytes)
        .iter()
        .map(|byte| format!("{byte:02x}"))
        .collect::<String>();
    if digest != expected.sha256 {
        return Err(PACKAGE_INVALID);
    }
    Ok(())
}

pub(super) fn embedded(expected: &Manifest) -> Result<&'static [u8]> {
    check_bytes(INSTALLER_BYTES, expected)?;
    Ok(INSTALLER_BYTES)
}

/// Keep the verified file read-locked until its installer process exits.
pub(super) fn verify(path: &Path, expected: &Manifest) -> Result<File> {
    let mut file = OpenOptions::new()
        .read(true)
        .share_mode(FILE_SHARE_READ.0)
        .custom_flags(FILE_FLAG_OPEN_REPARSE_POINT.0)
        .open(path)
        .map_err(io)?;
    if file.metadata().map_err(io)?.len() != expected.size {
        return Err(PACKAGE_INVALID);
    }
    let mut bytes = Vec::with_capacity(expected.size as usize);
    (&file)
        .take(expected.size + 1)
        .read_to_end(&mut bytes)
        .map_err(io)?;
    check_bytes(&bytes, expected)?;
    file.rewind().map_err(io)?;
    let name = wide(&path.to_string_lossy());
    let mut info = WINTRUST_FILE_INFO {
        cbStruct: size_of::<WINTRUST_FILE_INFO>() as u32,
        pcwszFilePath: PCWSTR(name.as_ptr()),
        hFile: HANDLE(file.as_raw_handle()),
        ..Default::default()
    };
    let mut data = WINTRUST_DATA {
        cbStruct: size_of::<WINTRUST_DATA>() as u32,
        dwUIChoice: WTD_UI_NONE,
        fdwRevocationChecks: WTD_REVOKE_WHOLECHAIN,
        dwUnionChoice: WTD_CHOICE_FILE,
        Anonymous: WINTRUST_DATA_0 { pFile: &mut info },
        dwStateAction: WTD_STATEACTION_VERIFY,
        // Keep revocation checks; an unavailable cached chain fails closed.
        // Windows must not fetch certificates or revocation lists in this path.
        dwProvFlags: WTD_REVOCATION_CHECK_CHAIN_EXCLUDE_ROOT | WTD_CACHE_ONLY_URL_RETRIEVAL,
        ..Default::default()
    };
    let mut action = WINTRUST_ACTION_GENERIC_VERIFY_V2;
    let result = unsafe {
        WinVerifyTrust(
            HWND(std::ptr::null_mut()),
            &mut action,
            (&mut data as *mut WINTRUST_DATA).cast(),
        )
    };
    data.dwStateAction = WTD_STATEACTION_CLOSE;
    unsafe {
        WinVerifyTrust(
            HWND(std::ptr::null_mut()),
            &mut action,
            (&mut data as *mut WINTRUST_DATA).cast(),
        );
    }
    if result != 0 {
        argus_core::diagnostics::warn(
            "PawnIO WinVerifyTrust",
            format!(
                "{}; path={}",
                argus_core::diagnostics::code(result as u32),
                argus_core::diagnostics::path(path)
            ),
        );
        return Err(SIGNATURE_INVALID);
    }
    Ok(file)
}

pub(super) fn version() -> &'static str {
    &manifest().version
}

#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn embedded_official_package_matches_its_pinned_identity() {
        assert_eq!(version(), "2.2.0");
        assert_eq!(INSTALLER_BYTES.len(), 3_410_960);
        assert!(embedded(manifest()).is_ok());
        assert!(embedded(legacy_manifest()).is_err());
    }
    #[test]
    fn modified_or_truncated_payload_is_rejected() {
        let expected = Manifest {
            version: "test".into(),
            url: String::new(),
            size: 3,
            sha256: "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad".into(),
        };
        assert!(check_bytes(b"abc", &expected).is_ok());
        assert!(check_bytes(b"abd", &expected).is_err());
        assert!(check_bytes(b"ab", &expected).is_err());
    }
}
