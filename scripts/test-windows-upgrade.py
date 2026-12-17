"""Run elevated on Windows with the path to install-windows.ps1."""
import functools
import hashlib
import http.server
import json
from pathlib import Path
import subprocess
import sys
import tempfile
import threading
import uuid
import time
import winreg


def powershell(*args, **kwargs):
    return subprocess.run(["powershell.exe", "-NoProfile", "-ExecutionPolicy", "Bypass",
                           *args], **kwargs)


with tempfile.TemporaryDirectory(dir=Path.cwd()) as tmp:
    root = Path(tmp)
    handler = functools.partial(http.server.SimpleHTTPRequestHandler, directory=tmp)
    server = http.server.ThreadingHTTPServer(("127.0.0.1", 0), handler)
    base = f"http://127.0.0.1:{server.server_port}"
    threading.Thread(target=server.serve_forever, daemon=True).start()
    # Separate registry identity, release service and installation prefix.
    source = Path(sys.argv[1]).read_text(encoding="ascii")
    source = source.replace("ECC8F7A7-2AF5-4CCC-87DE-A63AFA05486A", str(uuid.uuid4()))
    source = source.replace("https://api.github.com/repos/$repo/releases", base)
    source = source.replace("$env:ProgramFiles", "'" + tmp.replace("'", "''") + "'")
    assert "api.github.com" not in source and "$env:ProgramFiles" not in source
    legacy = "Software\\IN1-" + str(uuid.uuid4())
    source = source.replace(r"HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\GallerySyncer",
                            "HKCU:\\" + legacy)
    assert legacy in source
    script = root / "install.ps1"
    script.write_text(source, encoding="ascii")
    app = root / "Gallery Syncer" / "Gallery Syncer.exe"
    app.parent.mkdir()
    window = '''using System.Windows.Forms;
using System.IO;
public class Fixture : Form {
    public static void Main() {
        var form = new Fixture();
        form.Text = "Gallery update fixture";
        var timer = new Timer { Interval = 20000 };
        timer.Tick += delegate { form.Close(); };
        timer.Start();
        form.Shown += delegate {
            if (File.Exists(Application.ExecutablePath + ".new")) {
                File.WriteAllText(Application.ExecutablePath + ".reopened", "ok");
                form.Close();
            } else File.WriteAllText(Application.ExecutablePath + ".ready", "ok");
        };
        Application.Run(form);
    }
}'''
    powershell("-Command", "Add-Type -ReferencedAssemblies System.Windows.Forms "
               "-OutputType WindowsApplication -OutputAssembly '" +
               str(app).replace("'", "''") + "' -TypeDefinition '" + window + "'", check=True)
    # Explorer runs without elevation. Python creates the temp directory for
    # administrators only, so allow this user to run the window and signal back.
    user = subprocess.check_output(["whoami"], text=True).strip()
    subprocess.run(["icacls", tmp, "/grant", user + ":(OI)(CI)RX"], check=True)
    subprocess.run(["icacls", str(app.parent), "/grant", user + ":(OI)(CI)M"], check=True)
    old = app.read_bytes()
    marker = app.with_suffix(".exe.new")
    settings = root / "AppData" / "Gallery Syncer" / "settings"
    settings.parent.mkdir(parents=True)
    settings.write_bytes(b"keep")
    setup = root / "Gallery-Syncer-1.2.3-Windows-Setup.exe"
    code = '''public class Setup {
        public static void Main() {
            System.IO.File.WriteAllText(@"%s", "new");
        }
    }''' % marker
    powershell("-Command", "Add-Type -OutputType ConsoleApplication -OutputAssembly '" +
               str(setup).replace("'", "''") + "' -TypeDefinition '" +
               code.replace("'", "''") + "'", check=True)
    sums = root / "SHA256SUMS.txt"
    release = json.dumps({"tag_name": "v1.2.3", "assets": [
        {"name": f.name, "browser_download_url": f"{base}/{f.name}"} for f in (setup, sums)]})
    (root / "latest").write_text(release)
    (root / "tags").mkdir()
    (root / "tags/v1.2.3").write_text(release)
    sums.write_text(f"bad  {setup.name}\n")
    bad = powershell("-File", str(script), capture_output=True)
    if not bad.returncode or b"doesn't match" not in bad.stderr:
        raise RuntimeError(bad.stdout + bad.stderr)
    assert app.read_bytes() == old and not marker.exists()
    print("Bad checksum rejected, old copy intact")
    sums.write_text(f"{hashlib.sha256(setup.read_bytes()).hexdigest()}  {setup.name}\n")
    with winreg.CreateKey(winreg.HKEY_CURRENT_USER, legacy) as key:
        winreg.SetValueEx(key, "InstallLocation", 0, winreg.REG_SZ, str(app.parent))
    try:
        with subprocess.Popen([str(app)]) as proc:
            for _ in range(150):
                if app.with_suffix(".exe.ready").exists():
                    break
                time.sleep(0.1)
            assert proc.poll() is None and app.with_suffix(".exe.ready").exists()
            powershell("-Command", f"irm {base}/install.ps1 | iex", check=True)
            assert proc.poll() == 0 and marker.read_bytes() == b"new"
            for _ in range(150):
                if app.with_suffix(".exe.reopened").exists():
                    break
                time.sleep(0.1)
            assert app.with_suffix(".exe.reopened").exists()
            print("Legacy scratch window closed and reopened")
    finally:
        winreg.DeleteKey(winreg.HKEY_CURRENT_USER, legacy)
    powershell("-File", str(script), "-Version", "1.2.3", check=True)
    assert settings.read_bytes() == b"keep"
    server.shutdown()
    server.server_close()
    print("Windows upgrade and pinned reinstall kept settings")
