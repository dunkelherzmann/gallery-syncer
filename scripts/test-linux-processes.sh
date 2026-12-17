#!/bin/sh
# Exercise the installer with real /proc argument lists and a private Flatpak stand-in.
set -eu
root=$(mktemp -d)
trap 'rm -rf "$root"' EXIT
sed "s|^releases=.*|releases=file://$root|" "$1" > "$root/install"
cd "$root"
export PATH="$root:$PATH"
mkdir -p download/v1.2 latest/download
name=Gallery-Syncer-1.2-Linux.flatpak
echo package > "download/v1.2/$name"
(cd download/v1.2 && sha256sum "$name") > latest/download/SHA256SUMS.txt
cat > flatpak <<'SH'
#!/bin/sh
case "$1" in
ps) [ -e closed ] || echo "org.gallerysyncer.app $(cat process)" ;;
run) touch reopened ;;
esac
SH
cat > wmctrl <<'SH'
#!/bin/sh
case "$1" in
-lp) echo "1 0 $(cat process)" ;;
-ic) touch closed ;;
esac
SH
chmod +x flatpak wmctrl
cc -x c -o gallery-syncer - <<'C'
#include <unistd.h>
int main(int argc, char **argv) {
    char c;
    if (argc > 1) sleep(5);
    else read(0, &c, 1);
    return 0;
}
C
./gallery-syncer 5 &
cli=$!
echo "$cli" > process
sh install
sleep 1
test ! -e closed && test ! -e reopened || exit 1
wait "$cli"
mkfifo pipe
./gallery-syncer <pipe &
gui=$!
exec 3>pipe
echo "$gui" > process
sleep 1
sh install
exec 3>&-
wait "$gui"
sleep 1
test -e closed && test -e reopened
