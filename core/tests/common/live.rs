//! The throwaway test server the live tests use, named in the untracked `scripts/hosts.env` (never a real server).
//! Without that file each live test returns at once after `skipped()`, so the tests still pass on a machine without
//! the test server, and `scripts/check.sh` says on that machine's line how many skipped.
use std::path::Path;

pub struct TestServer {
    pub url: String,
    pub email: String,
    pub password: String,
}

pub fn test_server() -> Option<TestServer> {
    let env = Path::new(env!("CARGO_MANIFEST_DIR")).join("../scripts/hosts.env");
    let text = std::fs::read_to_string(env).ok()?;
    let get = |k: &str| text.lines().find_map(|l| l.strip_prefix(&format!("{k}="))).map(|v| v.trim().to_string());
    Some(TestServer { url: get("IMMICH_TEST_URL")?, email: get("IMMICH_TEST_EMAIL")?, password: get("IMMICH_TEST_PASSWORD")? })
}

/// Says a live test skipped. Written straight to stderr, past the test harness's capture (which keeps a passing
/// test's `eprintln!` out of the log), so `scripts/check.sh` finds it.
pub fn skipped() {
    use std::io::Write;
    let _ = writeln!(std::io::stderr(), "no scripts/hosts.env: live test skipped");
}
