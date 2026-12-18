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
# version-check: every built program has to say this version, as its About does, or the release says something untrue.
# The Flatpak is packed, so its program is asked where it was built (GS_LINUX_HOST, a Master Control name), and the
# bundle here has to be the one that build wrote.
python3 -I ../scripts/says-version.py "$version" "$prefix-macOS.zip" "$prefix-Windows.zip" "$prefix-Windows-Setup.exe"
pattern=$(printf %s "$version" | sed 's/[.]/[.]/g')
mc-exec "${GS_LINUX_HOST:-linux}" "grep -a -q -E '${pattern}([^0-9.]|\$)' ~/Projects/gallery-syncer/linux/build/files/bin/gallery-syncer && grep -q -x -F '$version' ~/Projects/gallery-syncer/version.txt && sha256sum ~/Projects/gallery-syncer/dist/$prefix-Linux.flatpak" |
    grep -q -F "$(shasum -a 256 "$prefix-Linux.flatpak" | cut -d' ' -f1)" ||
    { echo "The Flatpak's program doesn't say $version, or $prefix-Linux.flatpak isn't the bundle built there" >&2; exit 1; }
echo "says $version: $prefix-Linux.flatpak (its program, on ${GS_LINUX_HOST:-linux})"
for script in ../windows/install-windows.ps1 ../macos/install-macos.sh ../linux/install-linux.sh; do
    cp "$script" .
    set -- "$@" "${script##*/}"
done
shasum -a 256 "$@" > SHA256SUMS.txt
gh release create "v$version" --repo dunkelherzmann/gallery-syncer --target "$commit" --latest --generate-notes "$@" SHA256SUMS.txt
