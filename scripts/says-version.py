"""says-version.py VERSION FILE...: checks that every built program in FILEs says VERSION, as its About does (core/build.rs).

A .zip is opened and each program inside (an .exe, or a file under Contents/MacOS/) is checked; any other file is checked
whole. The version is matched as UTF-8 or UTF-16 (an installer's version information), not as part of a longer number,
so 0.2.4 isn't found in 0.2.45, nor 0.2.45 in 1.0.2.45. Prints one line per program; exits 1 when one doesn't say it, or a .zip holds no program."""
import re
import sys
import zipfile


def says(data: bytes, version: str) -> bool:
    for text in (version.encode(), version.encode("utf-16-le")):
        step = 2 if len(text) > len(version) else 1
        digit = rb"[0-9.]" if step == 1 else rb"(?:[0-9.]\x00)"
        # A digit may come before it, as strings sit back to back in a program ("…/0" then "0.2.45"); a dot may not
        # (1.0.2.45 is another number).
        dot = rb"\." if step == 1 else rb"\.\x00"
        if re.search(rb"(?<!" + dot + rb")" + re.escape(text) + rb"(?!" + digit + rb")", data):
            return True
    return False


def programs(path: str):
    if not path.endswith(".zip"):
        yield path, open(path, "rb").read()
        return
    with zipfile.ZipFile(path) as z:
        names = [n for n in z.namelist() if n.lower().endswith(".exe") or "/Contents/MacOS/" in n and not n.endswith("/")]
        if not names:
            yield f"{path}: no program inside", None
        for n in names:
            yield f"{path}:{n}", z.read(n)


def main(version: str, paths) -> int:
    bad = 0
    for path in paths:
        for name, data in programs(path):
            ok = data is not None and says(data, version)
            print(f"{'says' if ok else 'DOES NOT SAY'} {version}: {name}")
            bad += not ok
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1], sys.argv[2:]))
