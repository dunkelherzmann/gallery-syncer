#!/bin/sh
# Builds the program and puts it, its menu entry and its icons under the given prefix (/app in the Flatpak).
#   sh linux/install.sh PREFIX
set -eu
PREFIX="${1:?install.sh needs the prefix to install under}"
ID=org.gallerysyncer.app
cargo build --release -p gallery-syncer
install -Dm755 target/release/gallery-syncer "$PREFIX/bin/gallery-syncer"
install -Dm644 "linux/data/$ID.desktop" "$PREFIX/share/applications/$ID.desktop"
install -Dm644 "linux/data/$ID.metainfo.xml" "$PREFIX/share/metainfo/$ID.metainfo.xml"
for dir in linux/icons/hicolor/*/apps; do
    size="$(basename "$(dirname "$dir")")"
    install -Dm644 "$dir/$ID.png" "$PREFIX/share/icons/hicolor/$size/apps/$ID.png"
done
