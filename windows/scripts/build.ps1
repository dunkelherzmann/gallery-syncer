# Builds Gallery Syncer for Windows into dist\: "Gallery Syncer.exe" (the window, no console) and
# gallery-syncer.exe (the command line and MCP server), both with the app's icon. Copies them to the Desktop, as
# every new Windows build is. Uses only cargo (rustup, MSVC) and what ships with Windows.
#
#   powershell -NoProfile -File windows\scripts\build.ps1 [-Install] [-NoDesktop]
#
# -Install also puts them in Program Files\Gallery Syncer with a Start menu entry and an entry in Installed apps
# to uninstall from (needs administrator rights), unless the installed copy is running.
param([switch]$Install, [switch]$NoDesktop)
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
$env:Path = "$env:USERPROFILE\.cargo\bin;$env:Path"
$name = 'Gallery Syncer'

# Panic messages keep the source paths: name the toolchain and this checkout without the home folder.
$cargoHome = if ($env:CARGO_HOME) { $env:CARGO_HOME } else { "$env:USERPROFILE\.cargo" }
$rustupHome = if ($env:RUSTUP_HOME) { $env:RUSTUP_HOME } else { "$env:USERPROFILE\.rustup" }
$rustflags = $env:RUSTFLAGS
$env:RUSTFLAGS = "$rustflags --remap-path-prefix=$cargoHome=/cargo --remap-path-prefix=$rustupHome=/rustup --remap-path-prefix=$root=/build".Trim()
Push-Location $root
try {
    cargo build --release -p gallery-syncer
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
} finally { Pop-Location; $env:RUSTFLAGS = $rustflags }

$release = Join-Path $root 'target\release'
$dist = Join-Path $root 'dist'
New-Item -ItemType Directory -Force $dist | Out-Null
Copy-Item (Join-Path $release 'gallery-syncer-window.exe') (Join-Path $dist "$name.exe") -Force
Copy-Item (Join-Path $release 'gallery-syncer.exe') (Join-Path $dist 'gallery-syncer.exe') -Force
# A public build must not carry this PC's home folder, which holds a user name.
# Look for it without the drive letter, in either slash and any case, as Latin-1 so each byte is one character.
$homeTail = $env:USERPROFILE.Substring(2).TrimEnd('\')
foreach ($program in "$name.exe", 'gallery-syncer.exe') {
    $out = Join-Path $dist $program
    $text = [Text.Encoding]::GetEncoding(28591).GetString([IO.File]::ReadAllBytes($out))
    foreach ($needle in @("$homeTail\", (($homeTail -replace '\\', '/') + '/'))) {
        if ($text.IndexOf($needle, [StringComparison]::OrdinalIgnoreCase) -ge 0) {
            Remove-Item $out
            Write-Error "build.ps1: dist\$program still names $env:USERPROFILE; the paths are not remapped"; exit 1
        }
    }
}
$version = (Get-Item (Join-Path $dist "$name.exe")).VersionInfo.ProductVersion
Write-Host "Built dist\$name.exe and dist\gallery-syncer.exe ($version)"

if (-not $NoDesktop) {
    $desktop = [Environment]::GetFolderPath('Desktop')
    Copy-Item (Join-Path $dist "$name.exe") (Join-Path $desktop "$name.exe") -Force
    Copy-Item (Join-Path $dist 'gallery-syncer.exe') (Join-Path $desktop 'gallery-syncer.exe') -Force
    Write-Host 'Copied to the Desktop'
}

if (-not $Install) { exit 0 }

$admin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $admin) { Write-Error 'Installing in Program Files needs administrator rights: run this from an administrator PowerShell.'; exit 1 }
$target = Join-Path $env:ProgramFiles $name
# The gate: never replace a copy that is running (matched by its path, not its name).
$running = Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.Path -and $_.Path -like "$target\*" }
if ($running) { Write-Error "$name is running from $target; close it and run this again to install."; exit 1 }

New-Item -ItemType Directory -Force $target | Out-Null
Copy-Item (Join-Path $dist "$name.exe") $target -Force
Copy-Item (Join-Path $dist 'gallery-syncer.exe') $target -Force
Copy-Item (Join-Path $root 'windows\app.ico') (Join-Path $target 'app.ico') -Force
Copy-Item (Join-Path $PSScriptRoot 'uninstall.ps1') (Join-Path $target 'uninstall.ps1') -Force

# The Start menu entry, for everyone on this PC.
$programs = [Environment]::GetFolderPath('CommonPrograms')
$shell = New-Object -ComObject WScript.Shell
$link = $shell.CreateShortcut((Join-Path $programs "$name.lnk"))
$link.TargetPath = Join-Path $target "$name.exe"
$link.WorkingDirectory = $target
$link.IconLocation = (Join-Path $target "$name.exe") + ',0'
$link.Description = 'Moves photos and videos, with their metadata, between a folder, Immich, iCloud Photos and Google Photos.'
$link.Save()

# The entry in Settings > Apps > Installed apps.
$key = 'HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\GallerySyncer'
New-Item -Force $key | Out-Null
$size = [int]((Get-ChildItem $target | Measure-Object Length -Sum).Sum / 1KB)
$uninstall = "powershell.exe -NoProfile -ExecutionPolicy Bypass -File `"$target\uninstall.ps1`""
@{ DisplayName = $name; DisplayVersion = $version; Publisher = 'dunkelherzmann'; DisplayIcon = "$target\$name.exe"
   InstallLocation = $target; UninstallString = $uninstall; QuietUninstallString = "$uninstall -Quiet" }.GetEnumerator() |
    ForEach-Object { Set-ItemProperty $key $_.Key $_.Value }
Set-ItemProperty $key NoModify 1 -Type DWord
Set-ItemProperty $key NoRepair 1 -Type DWord
Set-ItemProperty $key EstimatedSize $size -Type DWord
Write-Host "Installed $version in $target, with a Start menu entry"
