use std::io;
use std::path::{Path, PathBuf};

pub fn migrate_legacy_user_data() -> io::Result<()> {
    for variable in ["APPDATA", "LOCALAPPDATA"] {
        if let Some(base) = std::env::var_os(variable) {
            let base = PathBuf::from(base);
            migrate_legacy_dir(&base.join("POSPilot"), &base.join("RustWTM"))?;
        }
    }
    Ok(())
}

pub fn migrate_legacy_dir(current: &Path, legacy: &Path) -> io::Result<bool> {
    if current.exists() || !legacy.exists() {
        return Ok(false);
    }
    if let Some(parent) = current.parent() {
        std::fs::create_dir_all(parent)?;
    }
    std::fs::rename(legacy, current)?;
    Ok(true)
}
