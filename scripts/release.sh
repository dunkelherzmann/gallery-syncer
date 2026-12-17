#!/bin/sh
# From the release checkout, with the four builds in dist/. Publish only on explicit request.
set -eu
cd "$(dirname "$0")/.."
version=$(sh scripts/version.sh)
commit=$(git rev-parse HEAD)
git diff --quiet HEAD -- macos/install-macos.sh linux/install-linux.sh windows/install-windows.ps1
cd dist
prefix=Gallery-Syncer-$version
set -- "$prefix-macOS.zip" "$prefix-Linux.flatpak" "$prefix-Windows.zip" "$prefix-Windows-Setup.exe"
for file do
    [ -s "$file" ] || { echo "Missing $file" >&2; exit 1; }
done
for script in ../windows/install-windows.ps1 ../macos/install-macos.sh ../linux/install-linux.sh; do
    cp "$script" .
    set -- "$@" "${script##*/}"
done
shasum -a 256 "$@" > SHA256SUMS.txt
gh release create "v$version" --repo dunkelherzmann/gallery-syncer --target "$commit" --latest --generate-notes "$@" SHA256SUMS.txt
