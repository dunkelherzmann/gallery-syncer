<p align="center">
  <img src="app/assets/icon-256.png" width="128" height="128" alt="Gallery Syncer icon: a white picture of a mountain and sun beside a circular sync arrow, on a blue rounded square">
</p>

<h1 align="center">Gallery Syncer</h1>

<p align="center">
  <b>Moves photos and videos between your galleries, on macOS, Linux and Windows.</b><br>
  A folder, an Immich server, iCloud Photos, Google Photos and Google Drive, any source to any destination,<br>
  with their dates, places, descriptions, favourites and albums, and nothing changed where they come from.
</p>

<p align="center">
  <img alt="Rust" src="https://img.shields.io/badge/core-Rust-b7410e?style=flat-square&logo=rust">
  <img alt="macOS · Linux · Windows" src="https://img.shields.io/badge/macOS%20%C2%B7%20Linux%20%C2%B7%20Windows-1f6feb?style=flat-square">
  <a href="https://github.com/dunkelherzmann/gallery-syncer/releases/latest"><img alt="Latest release" src="https://img.shields.io/github/v/release/dunkelherzmann/gallery-syncer?style=flat-square&label=release&color=3a3a3a"></a>
  <img alt="MIT licence" src="https://img.shields.io/badge/licence-MIT-3a3a3a?style=flat-square">
</p>

<p align="center">
  <a href="https://github.com/dunkelherzmann/gallery-syncer/releases/latest"><img alt="Get the latest release" src="https://img.shields.io/badge/Get%20the%20latest%20release-1f6feb?style=for-the-badge&logo=github&logoColor=white" height="40"></a>
</p>

<p align="center">
  <a href="#downloads"><b>Download Gallery Syncer</b></a> ·
  <a href="https://github.com/dunkelherzmann/gallery-syncer/releases">Releases</a> ·
  <a href="SPECIFICATION.md">Specification</a> ·
  <a href="#herbs-apps">Herb's apps</a>
</p>

<br>

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="app/tests/snapshots/paused-dark.png">
    <img src="app/tests/snapshots/paused-light.png" alt="Gallery Syncer's window on a Mac sending a folder to an Immich server, paused: From Folder to Immich at the top, counts of photos, videos, size, already there and to transfer, state filters, and nine of its ten files: three with progress bars, one hashing, one done, one already there, one failed with the server's answer, and the rest waiting" width="100%">
  </picture>
  <br>
  <sub>A folder going to an Immich server, paused: each file's progress, and the server's answer on a file that failed.</sub>
</p>

<p align="center">
  <a href="#how-it-works">How it works</a> ·
  <a href="#features">Features</a> ·
  <a href="#keyboard-shortcuts">Shortcuts</a> ·
  <a href="#what-goes-where">What goes where</a> ·
  <a href="#downloads">Downloads</a> ·
  <a href="#command-line-and-mcp-server">Command line</a> ·
  <a href="#build-from-source">Build</a> ·
  <a href="#status">Status</a>
</p>

<br>

<table>
  <tr>
    <td width="25%" valign="top">
      <h3>🔀&nbsp;&nbsp;Any to any</h3>
      Pick where the files come from and where they go; the app finds a free route between the two.
    </td>
    <td width="25%" valign="top">
      <h3>🖼️&nbsp;&nbsp;Immich</h3>
      Uploads the way Immich's phone apps do: the server says what it already has, and only the rest is sent.
    </td>
    <td width="25%" valign="top">
      <h3>🔒&nbsp;&nbsp;Hands off</h3>
      Nothing is changed or deleted where the files come from; saved servers stay locked in the app's own vault.
    </td>
    <td width="25%" valign="top">
      <h3>🗺️&nbsp;&nbsp;Albums</h3>
      Automatic albums for trips and events, named by a local AI model or by Claude.
    </td>
  </tr>
</table>

<br>

## How it works

1. **From:** choose a folder, Takeout archives, an Immich server or iCloud Photos, or drop files on the window.
2. **To:** choose where they go. The app reads every file's date and details and fills the list.
3. **Check:** the destination says which files it already has; those are marked Already there and skipped.
4. **Send:** Start transfers the ticked files, a few at a time, with retries, and the list shows each one's state.

## Features

- **Any source to any destination** where a free route exists: a folder, Immich, iCloud Photos, Google Photos (through
  a Google Takeout export) or Apple's copy of iCloud Photos, sent to a folder, Immich, iCloud Photos, Google Photos or Google Drive (a top-level Syncer folder, one
  sub-folder per album).
- **Uploads to Immich the way its phone apps do**: it signs in with the server's address, email and password, asks the
  server which files it already has, and sends only the rest. Live Photos stay paired.
- **Nothing is changed or deleted** where the files come from. Only the app's own temporary copies are removed.
- **Saved servers are kept in the app's own vault**, locked with a password you choose, not in the system keychain.
  Back Up and Restore move that data to another computer, still locked.
- **Automatic albums** for trips and events, named by a local AI model if you have one, or by Claude through the
  app's MCP server.
- **A simple window** that follows your system's light or dark mode: From and To at the top, a list of the files with
  their date and state, sorted as you like, and a picture of each file when the pointer rests on its row. Files and folders can be dropped on it.
- **A command line and an MCP server**, `gallery-syncer`, for scripts and AI assistants.

How it works in full is in [SPECIFICATION.md](SPECIFICATION.md).

## Keyboard shortcuts

⌘ on a Mac, Ctrl on Linux and Windows. Each control's hover text names its shortcut.

| Keys | Does |
|---|---|
| ↩︎, esc | Start, Cancel |
| ⌥⌘P | Pause or Resume |
| ⌘R | Retry Failed |
| ⌘O, ⇧⌘O | Choose the source, the destination folder |
| ⌘F | Find in the list |
| ⌘A, ⇧⌘A | Select All, Deselect All |
| ⌘K | Clear the list |
| ⌃⌥⌘1–4 | Sort by name, size, state, date (Ctrl+Alt+1–4) |
| ⇧⌘L | Automatic Albums |
| ⌥⌘T | Keep on Top (Ctrl+Shift+T on Linux) |
| ⌘, | Settings |
| ⌘? (F1 on Linux and Windows) | Help |

## What goes where

| From or to | macOS | Linux | Windows |
|---|---|---|---|
| A folder | both ways | both ways | both ways |
| Immich | both ways | both ways | both ways |
| iCloud Photos | both ways, through the Photos library | from Apple's copy only | from Apple's copy, or both ways through the iCloud for Windows folder |
| Google Photos | from a Takeout export; to Google Photos with your own Google client | same | same |
| Google Drive | to Drive, with your own Google client | same | same |

Sending to Google Photos or Google Drive needs a free Google Cloud project of your own, because Google lets an app sign in only with
a client its user has set up. [docs/google-cloud-setup.md](docs/google-cloud-setup.md) has every step.

## Downloads

Prebuilt files for all three systems are on the [Releases](https://github.com/dunkelherzmann/gallery-syncer/releases/latest)
page, with `SHA256SUMS.txt` to check them. They aren't signed by Apple or Microsoft, so each system asks once before opening them, as described below. Or
[build it yourself](#build-from-source).

### macOS

For macOS 15 or later on Apple silicon. Download `Gallery-Syncer-<version>-macOS.zip`, open it, and move
**Gallery Syncer** to Applications. The first time, right-click it and choose **Open**, then **Open** again. If macOS
still refuses, go to System Settings ▸ Privacy & Security and click **Open Anyway**, or run:

```sh
sudo xattr -cr "/Applications/Gallery Syncer.app"
```

### Linux

A Flatpak for x86_64. Download `Gallery-Syncer-<version>-Linux.flatpak`, then run:

```sh
flatpak install --user Gallery-Syncer-<version>-Linux.flatpak
flatpak run org.gallerysyncer.app
```

This also installs the freedesktop runtime from Flathub if you don't have it yet. On GNOME, Keep on Top needs you to
log out and back in once after the first start.

### Windows

For Windows 10 and 11, 64-bit. The simplest way is the install script. Open PowerShell as administrator
(right-click Start ▸ **Terminal (Admin)**) and paste:

```powershell
$r = 'https://github.com/dunkelherzmann/gallery-syncer'
irm "$r/releases/latest/download/install-windows.ps1" | iex
```

It downloads the latest installer, checks it against the release's `SHA256SUMS.txt`, installs the app for all users
in Program Files and opens it. SmartScreen doesn't step in, because it only checks files a browser marked as
downloaded, and the script removes that mark. It changes no security setting. Run it again to update. Notes:

- **Administrator rights are needed.** If you start it without them, Windows asks.
- **Smart App Control** (Windows 11) blocks every unsigned program. If it's On, the script stops and says so. It
  doesn't turn it off for you.

Or download `Gallery-Syncer-<version>-Windows-Setup.exe` and open it. It installs the app for your account only,
with no administrator password. SmartScreen stops it the first time with "Windows protected your PC": click
**More info**, then **Run anyway**. Either way, Settings ▸ Apps removes it.

To use it without installing, download `Gallery-Syncer-<version>-Windows.zip` and extract it. It holds
`Gallery Syncer.exe` (the window) and `gallery-syncer.exe` (the command line).

## Command line and MCP server

```sh
gallery-syncer login https://photos.example.com --email you@example.com
gallery-syncer transfer --from ~/Pictures/Trip --to immich
gallery-syncer transfer --from takeout:takeout-001.zip,takeout-002.zip --to ~/Photos
gallery-syncer status
```

`gallery-syncer help` lists every command. Passwords never go on the command line: they come from a prompt or from
`GALLERY_SYNCER_PASSWORD` (the vault) and `IMMICH_PASSWORD` (the server). Where it is:
`/Applications/Gallery Syncer.app/Contents/MacOS/gallery-syncer` on a Mac, `gallery-syncer.exe` beside the app on
Windows, and `flatpak run --command=gallery-syncer org.gallerysyncer.app` on Linux.

`gallery-syncer mcp` is an MCP server on standard input and output for automatic albums: an AI assistant can ask
it for suggested albums, then create or skip them. It needs the vault's password in `GALLERY_SYNCER_PASSWORD`. In
Claude Code, for example:

```sh
claude mcp add gallery-syncer -e GALLERY_SYNCER_PASSWORD=… -- \
  "/Applications/Gallery Syncer.app/Contents/MacOS/gallery-syncer" mcp
```

This keeps the password in plain text in the assistant's settings file; a safer way is on the list in
[bugs.md](bugs.md).

## Build from source

Every version builds from this repository with Rust (rustup).

**macOS** (Apple silicon, the Xcode Command Line Tools):

```sh
# build dist/Gallery Syncer.app and copy it to /Applications
macos/scripts/build.sh --install
# gitleaks, cargo audit, then tests and clippy on the Mac, Linux and Windows
scripts/check.sh
```

**Linux** (a Flatpak; the script installs `org.flatpak.Builder` and the freedesktop 25.08 SDK for your account if
they are missing):

```sh
sh linux/scripts/build.sh --install
flatpak run org.gallerysyncer.app
```

**Windows** (the Visual Studio Build Tools): `build.ps1` puts both programs in `dist\` and on the Desktop, and
`package.ps1` makes the installer and the zip from them (it needs Inno Setup 6: `winget install JRSoftware.InnoSetup`).

```powershell
powershell -ExecutionPolicy Bypass -File windows\scripts\build.ps1
powershell -ExecutionPolicy Bypass -File windows\scripts\package.ps1
```

## Status

> [!IMPORTANT]
> - **Works today:** folders and Immich both ways on all three systems; iCloud Photos both ways on the Mac;
>   Google Photos from a Takeout export; sending to Google Photos and Google Drive; automatic albums.
> - **Partly there:** iCloud Photos on Linux and Windows reads Apple's copy (and the iCloud for Windows folder);
>   Google Photos and Drive need a Google client of your own; Keep on Top on GNOME needs one log-out after the
>   first start.
> - **Not yet:** a portable Linux file beside the Flatpak, and language files for other languages.

Gallery Syncer is a testing app, shared publicly so others can benefit from it. It is provided as is: no support is
promised or given. What has been reported and what's done is tracked in the open: [bugs.md](bugs.md) and
[enhancements.md](enhancements.md).

## Privacy

The app connects only to the places you give it: your Immich servers, Google (when you sign in to it), and a local AI
model's address if you set one for album names. It has no update check, no analytics and no account of its own. Its
data (saved servers, what was sent, settings) stays in its data folder on your computer, and the server tokens and
Google sign-in in it are encrypted with your password.

---

## Herb's apps

Apps by dunkelherzmann, each for macOS, Linux and Windows unless it says otherwise.

| &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp; | App | What it's for | Status |
|:-:|---|---|---|
| <img src="app/assets/icon-256.png" alt="" width="40" height="40"> | **Gallery Syncer** | Moves photos and videos, with their metadata, between a folder, Immich, iCloud Photos, Google Photos and Google Drive | [Available](https://github.com/dunkelherzmann/gallery-syncer/releases/latest) |
| <img src="https://raw.githubusercontent.com/dunkelherzmann/herbs-download-manager/main/app/assets/icon-128.png" alt="" width="40" height="40"> | **[Herb's Download Manager](https://github.com/dunkelherzmann/herbs-download-manager)** | Downloads over many connections and mirrors, with an Android app | [Available](https://github.com/dunkelherzmann/herbs-download-manager/releases/latest) |
| <img src="https://raw.githubusercontent.com/dunkelherzmann/herbs-terminal/main/app/assets/icon-256.png" alt="" width="40" height="40"> | **[Herb's Terminal](https://github.com/dunkelherzmann/herbs-terminal)** | A terminal for administrators: every tab pairs a shell with a file explorer that follows it over SSH | [Available](https://github.com/dunkelherzmann/herbs-terminal/releases/latest) |
| <img src="https://raw.githubusercontent.com/dunkelherzmann/ptz-control/main/linux/res/icons/128.png" alt="" width="40" height="40"> | **[PTZ Control](https://github.com/dunkelherzmann/ptz-control)** | Reads and sets pan, tilt and zoom on ONVIF and Axis cameras | [Available](https://github.com/dunkelherzmann/ptz-control/releases/latest) |
| <img src="https://raw.githubusercontent.com/dunkelherzmann/herbs-contacts-optimizer/main/app/assets/icon-256.png" alt="" width="40" height="40"> | **[Herb's Contacts Optimizer](https://github.com/dunkelherzmann/herbs-contacts-optimizer)** | Cleans up address books: duplicates, merges, repairs and country codes | [Available](https://github.com/dunkelherzmann/herbs-contacts-optimizer/releases/latest) |
| <img src="https://raw.githubusercontent.com/dunkelherzmann/master-control/main/app/assets/icon.png" alt="" width="40" height="40"> | **[Master Control](https://github.com/dunkelherzmann/master-control)** | Lets AI coding agents see and drive a computer, and watch what an app does | [Available](https://github.com/dunkelherzmann/master-control/releases/latest) |
| <img src="https://raw.githubusercontent.com/dunkelherzmann/remixer/main/icon/preview/icon-192.png" alt="" width="40" height="40"> | **[Herb's Remixer](https://github.com/dunkelherzmann/remixer)** | Splits, identifies and tags music (Android) | Early&nbsp;work |

## Credits

The window is drawn with [egui](https://github.com/emilk/egui); the core talks to servers with
[ureq](https://github.com/algesten/ureq) and [rustls](https://github.com/rustls/rustls), and reads Takeout archives
with [zip](https://github.com/zip-rs/zip2). The Linux and Windows apps carry the Inter font (SIL OFL 1.1). Each
library keeps its own licence (`Cargo.lock` lists them).

MIT licence: use it, change it, share it. See [LICENSE](LICENSE). By dunkelherzmann (github.com/dunkelherzmann).

<p align="center">
  <img src="app/assets/icon-256.png" alt="" width="28"><br>
  <sub>Gallery Syncer, one of Herb's apps.</sub>
</p>
