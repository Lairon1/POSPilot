//! Canonical public project identity, shared by desktop links and update checks.
pub const HOMEPAGE: &str = "https://github.com/Lairon1/POSPilot";
pub const REPOSITORY: &str = "https://github.com/Lairon1/POSPilot";
pub const ORGANIZATION_URL: &str = "https://oxog.net";
pub const MAINTAINER: &str = "OXOGNET OÜ";
pub const LOCATION: &str = "Estonia";
pub const PUBLIC_REPOSITORY: &str = REPOSITORY;
pub const LATEST_RELEASE: &str = "https://github.com/Lairon1/POSPilot/releases/latest";
pub const LATEST_RELEASE_API: &str =
    "https://api.github.com/repos/Lairon1/POSPilot/releases/latest";

/// Stable GitHub ID for this repository, unchanged by a rename.
pub const REPOSITORY_ID: u64 = 1_494_252_777;
/// Identity-based discovery follows the same repository across owner/name changes.
/// Never fall back to another repository simply because its name looks familiar.
pub const UPDATE_API: &str = "https://api.github.com/repositories/1494252777/releases/latest";
pub const UPDATE_PAGE: &str = LATEST_RELEASE;
