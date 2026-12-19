#!/bin/sh
# Run on a Mac with the installer path: sh scripts/test-macos-reopen.sh macos/install-macos.sh
# Installs over a running stand-in app (its own bundle ID, in a temporary folder) several times and checks
# the installer sees it each time (prints Reopening) and that it is running again within 10 s.
set -eu
installer=$(cd "$(dirname "$1")" && pwd)/${1##*/}
# The real path: the Mac names a running app by it (/private/var, not /var).
root=$(cd "$(mktemp -d)" && pwd -P)
cleanup() {
    pkill -f "$root/Applications/Gallery Syncer.app/Contents/MacOS/gallery-syncer" 2>/dev/null || true
    rm -rf "$root"
}
trap cleanup EXIT
cd "$root"
mkdir -p Applications download/v1.2.3 latest/download "Gallery Syncer.app/Contents/MacOS"
cat > app.swift <<'EOF'
import AppKit
// Quits like the real app: after a moment's saving, on the Mac's own Quit request.
class Delegate: NSObject, NSApplicationDelegate {
    func applicationShouldTerminate(_ app: NSApplication) -> NSApplication.TerminateReply {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { app.reply(toApplicationShouldTerminate: true) }
        return .terminateLater
    }
}
let delegate = Delegate()
NSApplication.shared.delegate = delegate
NSApplication.shared.setActivationPolicy(.accessory)
NSApplication.shared.run()
EOF
swiftc -O app.swift -o "Gallery Syncer.app/Contents/MacOS/gallery-syncer"
cat > "Gallery Syncer.app/Contents/Info.plist" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>org.gallerysyncer.reopen-test</string>
<key>CFBundleExecutable</key><string>gallery-syncer</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleName</key><string>Gallery Syncer reopen test</string>
<key>LSUIElement</key><true/>
</dict></plist>
EOF
name=Gallery-Syncer-1.2.3-macOS.zip
ditto -ck --keepParent "Gallery Syncer.app" "download/v1.2.3/$name"
(cd download/v1.2.3 && shasum -a 256 "$name" > SHA256SUMS.txt)
cp download/v1.2.3/SHA256SUMS.txt latest/download/
sed -e "s|^dir=/Applications|dir=$root/Applications|" -e "s|^releases=.*|releases=file://$root|" "$installer" > install
# A stand-in osascript that lists no running apps for the next $(cat misses) calls, as the Mac does for a
# moment after a reinstall; then the real one.
mkdir bin
cat > bin/osascript <<EOF
#!/bin/sh
n=\$(cat "$root/misses" 2>/dev/null || echo 0)
if [ "\$n" -gt 0 ]; then
    echo \$((n - 1)) > "$root/misses"
    cat >/dev/null
    exit 0
fi
exec /usr/bin/osascript "\$@"
EOF
chmod +x bin/osascript
PATH=$root/bin:$PATH

target="$root/Applications/Gallery Syncer.app"
running() { pgrep -f "$target/Contents/MacOS/gallery-syncer" >/dev/null; }
sh install >/dev/null
running && { echo "the installer opened an app that was not running"; exit 1; }
open "$target"
for _ in 1 2 3 4 5 6 7 8 9 10; do running && break; sleep 0.5; done
running
for round in 1 2 3 4 5; do
    sh install > log 2>&1 || { cat log; exit 1; }
    grep -q "Reopening $target" log || { echo "round $round: the running app was not seen"; cat log; exit 1; }
    # open returns before the app has started: allow it 10 s.
    for _ in $(seq 20); do running && break; sleep 0.5; done
    running || { echo "round $round: not running 10 s after Reopening"; cat log; exit 1; }
done
echo 3 > misses
sh install > log 2>&1 || { cat log; exit 1; }
grep -q "Reopening $target" log || { echo "missed scans: the running app was replaced unseen"; cat log; exit 1; }
for _ in $(seq 20); do running && break; sleep 0.5; done
running || { echo "missed scans: not running 10 s after Reopening"; cat log; exit 1; }

# A copy at a longer path that ends with the target's is not the target's: install at once.
kill "$(pgrep -f "^$target/Contents/MacOS/gallery-syncer")"
for _ in $(seq 20); do running || break; sleep 0.5; done
mkdir -p "$root/decoy$root/Applications"
cp -R "Gallery Syncer.app" "$root/decoy$target"
"$root/decoy$target/Contents/MacOS/gallery-syncer" &
decoy=$!
sleep 1
start=$(date +%s)
sh install > log 2>&1 || { kill "$decoy"; echo "a copy elsewhere stopped the install"; cat log; exit 1; }
kill "$decoy"
[ $(($(date +%s) - start)) -lt 5 ] || { echo "a copy elsewhere made the installer wait"; cat log; exit 1; }
if grep -q Reopening log; then echo "a copy elsewhere was reopened"; exit 1; fi
echo "macOS installer reopened the running app 6 times out of 6 and ignored a copy elsewhere"
