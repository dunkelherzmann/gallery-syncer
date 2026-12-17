#!/bin/sh
# Run with sh, optionally passing --version 0.2.123. Read the whole script before installing.
{
set -eu
fail() { echo "$*" >&2; exit 1; }

releases=https://github.com/dunkelherzmann/gallery-syncer/releases
base=$releases/latest/download
version=
if [ "$#" -gt 0 ]; then
    [ "$#" = 2 ] && [ "$1" = --version ] || fail "Usage: sh install-linux.sh [--version NUMBER]"
    version=${2#v}
    case "$version" in ''|*[!0-9.]*|.*|*.|*..*) fail "Invalid version: $2" ;; esac
    base=$releases/download/v$version
fi
command -v flatpak >/dev/null || fail "Install Flatpak first"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
trap 'exit 1' HUP INT TERM

# The manifest names the package, even when latest moves during the download.
curl -fsSL --connect-timeout 15 --speed-limit 1 --speed-time 15 --max-time 1800 "$base/SHA256SUMS.txt" -o "$work/sums"
package=$(awk '$2 ~ /^Gallery-Syncer-[0-9]+(\.[0-9]+)+-Linux\.flatpak$/ {print $2}' "$work/sums")
[ -n "$package" ] || fail "No Linux Flatpak in SHA256SUMS.txt"
case "$package" in *[[:space:]]*) fail "Ambiguous package list" ;; esac
found=${package#Gallery-Syncer-}
found=${found%-Linux.flatpak}
[ -z "$version" ] || [ "$version" = "$found" ] || fail "Expected $version, found $found"
echo "Downloading $package"
curl -fsSL --connect-timeout 15 --speed-limit 1 --speed-time 15 --max-time 1800 "$releases/download/v$found/$package" -o "$work/$package"
expected=$(awk -v file="$package" '$2 == file {print $1}' "$work/sums")
actual=$(sha256sum "$work/$package")
[ "${actual%% *}" = "$expected" ] || fail "Checksum mismatch for $package"
echo "Verified $package against SHA256SUMS.txt"

id=org.gallerysyncer.app
instances() {
    list=$(flatpak ps --columns=application,child-pid)
    # Flatpak's child PID is normally bubblewrap, also used by helper commands.
    printf '%s\n' "$list" | while read -r name sandbox; do
        [ "$name" = "$id" ] || continue
        case "$sandbox" in ''|*[!0-9]*|0|1) exit 1 ;; esac
        for child in "$sandbox" $(ps --ppid "$sandbox" -o pid=); do
            case $(readlink "/proc/$child/exe") in
                */gallery-syncer)
                    # main.rs opens a window only when argv contains the executable alone.
                    [ -r "/proc/$child/cmdline" ] || continue
                    argc=$(tr -cd '\000' < "/proc/$child/cmdline" | wc -c)
                    if [ "$argc" -eq 1 ]; then echo "$child"; fi
                    ;;
            esac
        done
    done
}
running=$(instances)
if [ -n "$running" ]; then
    echo "Closing Gallery Syncer. If the window stays open, quit it to finish updating."
    # Send the window manager's close request only to matching host PIDs.
    # Wayland or PID namespaces can hide the window. Wait for a normal quit.
    if command -v wmctrl >/dev/null; then
        for pid in $running; do
            wmctrl -lp | awk -v pid="$pid" '$3 == pid {print $1}' |
                while read -r window; do wmctrl -ic "$window" || :; done
        done
    fi
    tries=120
    remaining=$(instances)
    while [ -n "$remaining" ]; do
        [ "$tries" -gt 0 ] || fail "Quit $id and try again"
        sleep 1
        remaining=$(instances)
        tries=$((tries - 1))
    done
fi
flatpak install --user --noninteractive --bundle --reinstall "$work/$package"
echo "Installed $id $found for this account"
if [ -n "$running" ]; then
    echo "Reopening $id"
    flatpak run --user "$id" </dev/null >/dev/null 2>&1 &
fi
}
