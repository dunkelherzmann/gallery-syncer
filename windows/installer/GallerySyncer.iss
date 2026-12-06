; The Windows installer: puts Gallery Syncer.exe (the window) and gallery-syncer.exe (the command line and MCP
; server) in the user's own Programs folder, with a Start menu entry, an optional desktop shortcut and an uninstaller
; in Settings > Apps. No administrator rights; nothing outside the user's account. With /ALLUSERS on its command line
; (windows/install-windows.ps1, run as administrator) it installs for every account in Program Files instead.
; Built by windows\scripts\package.ps1 with Inno Setup from the files build.ps1 put in dist\.
;
; The installer isn't code-signed: opened from a browser download, SmartScreen stops it the first time with "Windows
; protected your PC" (More info > Run anyway lets it run); install-windows.ps1 installs without that warning.
; Uninstalling leaves the app's data (%APPDATA%\Gallery Syncer) alone, so a reinstall finds the saved servers.

#ifndef AppVersion
  #define AppVersion "0.0.0"
#endif
#define AppName "Gallery Syncer"
#define AppExe "Gallery Syncer.exe"
#define Repo "https://github.com/dunkelherzmann/gallery-syncer"

[Setup]
AppId={{ECC8F7A7-2AF5-4CCC-87DE-A63AFA05486A}
AppName={#AppName}
AppVersion={#AppVersion}
AppVerName={#AppName} {#AppVersion}
AppPublisher=dunkelherzmann
AppPublisherURL={#Repo}
AppSupportURL={#Repo}
AppUpdatesURL={#Repo}/releases
AppCopyright=Copyright (c) 2026 Herbert Cisneros
VersionInfoVersion={#AppVersion}
VersionInfoTextVersion={#AppVersion}
VersionInfoProductName={#AppName}
VersionInfoProductTextVersion={#AppVersion}
VersionInfoDescription={#AppName} Setup
; {autopf} is %LOCALAPPDATA%\Programs for one account, Program Files with /ALLUSERS.
DefaultDirName={autopf}\{#AppName}
DisableProgramGroupPage=yes
DisableDirPage=auto
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=commandline
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0.17763
SetupIconFile=..\app.ico
UninstallDisplayIcon={app}\{#AppExe}
UninstallDisplayName={#AppName}
WizardStyle=modern dynamic
Compression=lzma2/max
SolidCompression=yes
OutputDir=..\..\dist
OutputBaseFilename=Gallery-Syncer-{#AppVersion}-Windows-Setup
CloseApplications=yes
RestartApplications=yes

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "Create a desktop shortcut"; GroupDescription: "Shortcuts:"; Flags: unchecked

[Files]
Source: "..\..\dist\{#AppExe}"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\..\dist\gallery-syncer.exe"; DestDir: "{app}"; Flags: ignoreversion

[InstallDelete]
; A copy put in Program Files by build.ps1 -Install had its own uninstall script; this installer's uninstaller
; replaces it.
Type: files; Name: "{app}\uninstall.ps1"
Type: files; Name: "{app}\app.ico"
Type: files; Name: "{commonprograms}\{#AppName}.lnk"; Check: IsAdminInstallMode

[Registry]
; ...and its own entry in Installed apps, so the app isn't listed twice.
Root: HKLM; Subkey: "Software\Microsoft\Windows\CurrentVersion\Uninstall\GallerySyncer"; Flags: deletekey; Check: IsAdminInstallMode

[Icons]
Name: "{autoprograms}\{#AppName}"; Filename: "{app}\{#AppExe}"; Comment: "Move photos and videos, with their metadata, between a folder, Immich, iCloud Photos and Google Photos"
Name: "{autodesktop}\{#AppName}"; Filename: "{app}\{#AppExe}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#AppExe}"; Description: "Open {#AppName}"; Flags: nowait postinstall skipifsilent
