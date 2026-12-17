#!/bin/sh
# Check the public commands, asset names and checksum-before-close ordering.
set -eu
cd "$(dirname "$0")/.."
for file in macos/install-macos.sh linux/install-linux.sh windows/install-windows.ps1; do
    test -s "$file"
    grep -F "gallery-syncer/releases/latest/download/${file##*/}" README.md
    grep -F "$file" scripts/release.sh
    grep -F 'SHA256SUMS.txt' "$file" >/dev/null
done
shellcheck -s sh macos/install-macos.sh linux/install-linux.sh scripts/release.sh
LC_ALL=C awk '/[^ -~]/ {exit 1}
    /Get-FileHash/ {verified=NR}
    /CloseMainWindow/ {closed=NR}
    /Stop-Process/ {exit 1}
    END {if (!verified || closed <= verified) exit 1}' windows/install-windows.ps1
grep -F 'Uninstall\GallerySyncer' windows/install-windows.ps1
grep -F '/cmdline' linux/install-linux.sh
