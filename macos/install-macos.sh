#!/bin/sh
# Run with sh, optionally passing --version 0.2.123. Read the whole script before installing.
{
set -eu
fail() { echo "$*" >&2; exit 1; }

releases=https://github.com/dunkelherzmann/gallery-syncer/releases
base=$releases/latest/download
version=
if [ "$#" -gt 0 ]; then
    [ "$#" = 2 ] && [ "$1" = --version ] || fail "Usage: sh install-macos.sh [--version NUMBER]"
    version=${2#v}
    case "$version" in ''|*[!0-9.]*|.*|*.|*..*) fail "Invalid version: $2" ;; esac
    base=$releases/download/v$version
fi
dir=/Applications
if [ ! -w "$dir" ]; then
    dir=$HOME/Applications
    mkdir -p "$dir"
fi
work=$(mktemp -d "$dir/.gallery.XXXXXXXX")
trap 'rm -rf "$work"' EXIT
trap 'exit 1' HUP INT TERM

# The manifest names the package, even when latest moves during the download.
curl -fsSL --connect-timeout 15 --speed-limit 1 --speed-time 15 --max-time 1800 "$base/SHA256SUMS.txt" -o "$work/sums"
package=$(awk '$2 ~ /^Gallery-Syncer-[0-9]+(\.[0-9]+)+-macOS\.zip$/ {print $2}' "$work/sums")
[ -n "$package" ] || fail "No macOS zip in SHA256SUMS.txt"
case "$package" in *[[:space:]]*) fail "Ambiguous package list" ;; esac
found=${package#Gallery-Syncer-}
found=${found%-macOS.zip}
[ -z "$version" ] || [ "$version" = "$found" ] || fail "Expected $version, found $found"
echo "Downloading $package"
curl -fsSL --connect-timeout 15 --speed-limit 1 --speed-time 15 --max-time 1800 "$releases/download/v$found/$package" -o "$work/$package"
expected=$(awk -v file="$package" '$2 == file {print $1}' "$work/sums")
actual=$(shasum -a 256 "$work/$package")
[ "${actual%% *}" = "$expected" ] || fail "Checksum mismatch for $package"
echo "Verified $package against SHA256SUMS.txt"

bundle="Gallery Syncer.app"
target=$dir/$bundle
ditto -x -k "$work/$package" "$work/new"
app=$work/new/$bundle
[ -x "$app/Contents/MacOS/gallery-syncer" ] || fail "Missing app in $package"
if xattr -lr "$app" | grep -q com.apple.quarantine; then
    xattr -dr com.apple.quarantine "$app"
fi
[ ! -L "$target" ] || fail "Refusing to replace a symbolic link at $target"
if [ -e "$target" ]; then
    [ -x "$target/Contents/MacOS/gallery-syncer" ] || fail "Unexpected contents in $target"
fi

# Ask only the copy at the installation path to quit. Never force it out.
quit_running() {
    osascript -l JavaScript - "$target" <<'JXA'
ObjC.import('AppKit')
function run(argv) {
    const apps = $.NSWorkspace.sharedWorkspace.runningApplications
    for (let i = 0; i < apps.count; i++) {
        const app = apps.objectAtIndex(i)
        if (!app.bundleURL || !app.bundleURL.path) continue
        if (ObjC.unwrap(app.bundleURL.path) !== argv[0]) continue
        if (!app.terminate) throw Error("Quit the app and try again.")
        return String(app.processIdentifier)
    }
    return ""
}
JXA
}
# This user's program at exactly the installation path (another user's copy isn't in the Mac's list).
seen_running() {
    pattern=$(printf '%s\n' "$target/Contents/MacOS/gallery-syncer" | sed 's/[][\.*^$+?(){}|]/\\&/g')
    pgrep -U "$(id -u)" -f "^$pattern( |\$)" >/dev/null
}
running=$(quit_running)
# Seconds after a reinstall the Mac may not list a running copy yet: wait for it rather than replace it.
if [ -z "$running" ] && seen_running; then
    tries=20
    while [ -z "$running" ]; do
        [ "$tries" -gt 0 ] || fail "Quit the app and try again"
        sleep 0.5
        tries=$((tries - 1))
        seen_running || break
        running=$(quit_running)
    done
fi
if [ -n "$running" ]; then
    tries=30
    while kill -0 "$running" 2>/dev/null; do
        [ "$tries" -gt 0 ] || fail "Quit the app and try again"
        sleep 1
        tries=$((tries - 1))
    done
fi

privileged() {
    # The caller opens its own terminal because stdin may be a curl pipe.
    # shellcheck disable=SC2024
    sudo "$@" </dev/tty
}

# Both renames stay on the destination volume. Keep the backup if rollback fails.
if [ -e "$target" ]; then
    trap '' HUP INT TERM
    if ! mv "$target" "$work/previous.app"; then
        echo "Administrator access needed to move the old app."
        privileged mv "$target" "$work/previous.app"
    fi
fi
if ! mv "$app" "$target"; then
    if [ -d "$work/previous.app" ]; then
        mv "$work/previous.app" "$target" || { trap - EXIT; fail "Previous app saved in $work"; }
    fi
    fail "Could not install $target"
fi
if [ -d "$work/previous.app" ]; then
    rm -rf "$work/previous.app" || privileged rm -rf "$work/previous.app"
fi
echo "Installed $found in $target"
if [ -n "$running" ]; then
    echo "Reopening $target"
    open "$target"
fi
}
