//! `scripts/check.sh`'s summary line says when the live tests skipped (no `scripts/hosts.env`), so a pass that never
//! reached the test server doesn't read like one that did. Runs a copy of the script in a scratch repository, with
//! stand-ins for cargo and gitleaks that print a test run's output. Unix only: the script is `sh`.
#![cfg(unix)]

use std::os::unix::fs::PermissionsExt;
use std::path::Path;
use std::process::Command;

/// The Mac's line from `check.sh mac` when `cargo test` prints `output`.
fn mac_line(output: &str) -> String {
    let d = tempfile::tempdir().unwrap();
    let root = d.path().join("repo");
    let scripts = root.join("scripts");
    std::fs::create_dir_all(&scripts).unwrap();
    let script = Path::new(env!("CARGO_MANIFEST_DIR")).join("../scripts/check.sh");
    std::fs::copy(script, scripts.join("check.sh")).unwrap();
    let git = |args: &[&str]| {
        let ok = Command::new("git")
            .args(["-c", "user.name=t", "-c", "user.email=t@t", "-c", "commit.gpgsign=false"])
            .args(args)
            .current_dir(&root)
            .output()
            .unwrap()
            .status
            .success();
        assert!(ok, "git {args:?}");
    };
    git(&["init", "-q"]);
    git(&["add", "."]);
    git(&["commit", "-q", "-m", "t"]);

    let bin = d.path().join("bin");
    std::fs::create_dir_all(&bin).unwrap();
    std::fs::write(d.path().join("test-output.txt"), output).unwrap();
    let stub = |name: &str, body: &str| {
        let p = bin.join(name);
        std::fs::write(&p, format!("#!/bin/sh\n{body}\n")).unwrap();
        std::fs::set_permissions(&p, std::fs::Permissions::from_mode(0o755)).unwrap();
    };
    stub("cargo", &format!("[ \"$1\" = test ] && cat '{}'; exit 0", d.path().join("test-output.txt").display()));
    stub("gitleaks", "exit 0");
    // The Mac step first runs check.sh's own test with node; this copy has no test file to run.
    stub("node", "exit 0");

    let out = Command::new("sh")
        .arg(scripts.join("check.sh"))
        .arg("mac")
        .env("HOME", d.path())
        .env("PATH", format!("{}:/usr/bin:/bin", bin.display()))
        .output()
        .unwrap();
    let stdout = String::from_utf8_lossy(&out.stdout).to_string();
    assert!(out.status.success(), "check.sh failed: {stdout}{}", String::from_utf8_lossy(&out.stderr));
    stdout.lines().find(|l| l.starts_with("mac: ")).unwrap_or_else(|| panic!("no mac line in {stdout}")).to_string()
}

#[test]
fn a_run_whose_live_tests_skipped_says_so_on_its_line() {
    let line = mac_line(
        "no scripts/hosts.env: live test skipped\nno scripts/hosts.env: live test skipped\n\
         test result: ok. 5 passed; 0 failed; 0 ignored\ntest result: ok. 2 passed; 0 failed; 0 ignored\n",
    );
    assert!(line.starts_with("mac: passed (7 tests; 2 live tests skipped: no hosts.env) at "), "{line}");
}

#[test]
fn a_run_that_reached_the_test_server_says_nothing_about_skipping() {
    let line = mac_line("test result: ok. 7 passed; 0 failed; 0 ignored\n");
    assert!(line.starts_with("mac: passed (7 tests) at "), "{line}");
}
