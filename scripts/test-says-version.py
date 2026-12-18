"""Tests says-version.py, which release.sh runs on the built files: python3 scripts/test-says-version.py."""
import os
import subprocess
import sys
import tempfile
import zipfile

SCRIPT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "says-version.py")


def run(version, *files):
    return subprocess.run([sys.executable, "-I", SCRIPT, version, *files], capture_output=True, text=True).returncode


with tempfile.TemporaryDirectory() as d:
    def put(name, data):
        path = os.path.join(d, name)
        open(path, "wb").write(data)
        return path

    plain = put("app", b"errors/00.2.47certificate")
    longer = put("longer", b"\x00About 0.2.470\x00")
    dotted = put("dotted", b"dep-1.0.2.47;")
    setup = put("setup.exe", "\x00ver 0.2.47\x00".encode("utf-16-le"))
    good = os.path.join(d, "good.zip")
    with zipfile.ZipFile(good, "w") as z:
        z.writestr("Gallery Syncer.app/Contents/MacOS/gallery-syncer", b"x0.2.47;")
        z.writestr("Gallery Syncer.app/Contents/Info.plist", b"0.2.46")
    stale = os.path.join(d, "stale.zip")
    with zipfile.ZipFile(stale, "w") as z:
        z.writestr("gallery-syncer.exe", b"x0.2.47;")
        z.writestr("Gallery Syncer.exe", b"x0.2.46;")
    empty = os.path.join(d, "empty.zip")
    with zipfile.ZipFile(empty, "w") as z:
        z.writestr("README.txt", b"0.2.47")

    cases = [
        (run("0.2.47", plain), 0, "a program that says it"),
        (run("0.2.47", longer), 1, "0.2.47 isn't found in 0.2.470"),
        (run("0.2.47", dotted), 1, "0.2.47 isn't found in 1.0.2.47"),
        (run("0.2.47", setup), 0, "an installer's UTF-16 version"),
        (run("0.2.47", good), 0, "a zip's program, not its Info.plist"),
        (run("0.2.47", stale), 1, "one stale program in a zip"),
        (run("0.2.47", empty), 1, "a zip with no program"),
        (run("0.2.47", plain, longer), 1, "one good file doesn't hide a bad one"),
    ]
    failed = [what for got, want, what in cases if got != want]
    for what in failed:
        print(f"FAIL: {what}")
    print(f"{len(cases) - len(failed)}/{len(cases)} passed")
    sys.exit(1 if failed else 0)
