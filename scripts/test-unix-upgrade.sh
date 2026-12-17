#!/bin/sh
# Run with the corresponding installer path on its native platform.
set -eu
root=$(mktemp -d)
trap 'rm -rf "$root"' EXIT
cd "$root"
mkdir -p latest/download download/v1.2.3
export HOME="$root"
case $(uname) in
Darwin)
    name=Gallery-Syncer-1.2.3-macOS.zip
    mkdir -p Applications "Gallery Syncer.app/Contents/MacOS" "Library/Application Support/Gallery Syncer"
    settings="Library/Application Support/Gallery Syncer/settings"
    cp /usr/bin/true "Gallery Syncer.app/Contents/MacOS/gallery-syncer"
    cp -R "Gallery Syncer.app" Applications/
    echo new > "Gallery Syncer.app/Contents/version"
    ditto -ck --keepParent "Gallery Syncer.app" "download/v1.2.3/$name"
    sed -e "s|^dir=/Applications|dir=$root/Applications|" "$1" > local
    version() { cat "Applications/Gallery Syncer.app/Contents/version" 2>/dev/null || echo old; }
    ;;
Linux)
    name=Gallery-Syncer-1.2.3-Linux.flatpak
    id=org.example.GalleryFixture
    export FLATPAK_USER_DIR="$root/flatpak"
    mkdir -p runtime/usr/bin runtime/files/bin runtime/export
    printf '[Runtime]\nname=org.example.Runtime\n' > runtime/metadata
    echo test > runtime/files/bin/fixture
    flatpak build-export --runtime repo runtime 25.08
    flatpak build-bundle --runtime repo runtime.flatpak org.example.Runtime 25.08
    flatpak install --user --bundle --noninteractive runtime.flatpak
    mkdir -p ".var/app/$id/data/gallery-syncer" build/files/bin build/export
    settings=".var/app/$id/data/gallery-syncer/settings"
    printf '[Application]\nname=%s\nruntime=org.example.Runtime/x86_64/25.08\ncommand=gallery-syncer\n' "$id" > build/metadata
    for v in old new; do
        echo "$v" > build/files/bin/gallery-syncer
        flatpak build-export repo build
        flatpak build-bundle repo "$v.flatpak" "$id"
    done
    flatpak install --user --bundle --noninteractive old.flatpak
    mv new.flatpak "download/v1.2.3/$name"
    sed "s/org.gallerysyncer.app/$id/g" "$1" > local
    version() { cat "$(flatpak info --user --show-location "$id")/files/bin/gallery-syncer"; }
    ;;
esac
sed "s|^releases=.*|releases=file://$root|" local > install
echo saved > "$settings"
echo "bad  $name" > latest/download/SHA256SUMS.txt
if sh install >error 2>&1; then exit 1; fi
grep 'Checksum mismatch' error
test "$(version)" = old
(cd download/v1.2.3 && shasum -a 256 "$name" > SHA256SUMS.txt)
cp download/v1.2.3/SHA256SUMS.txt latest/download/
sh < install
test "$(version)" = new
sh install --version v1.2.3
test "$(cat "$settings")" = saved
echo "$(uname) upgrade and pinned reinstall kept settings"
