# Walks through docs/google-cloud-setup.md on Windows: opens each Google Cloud page in the browser, waits while you
# do that step, then imports the downloaded Desktop client into Gallery Syncer.
# Google has no API for an External consent screen or a Desktop OAuth client, so those steps stay in the browser.
# With the gcloud CLI installed and signed in, steps 1 and 2 (project and APIs) are done for you.
#
# Usage: powershell -File scripts\google-cloud-setup.ps1 [-Project <id>] [-GallerySyncer <path to gallery-syncer.exe>]
param(
    [string]$Project = "gallery-syncer-$((Get-Date).ToString('HHmmss'))",
    [string]$GallerySyncer = ""
)
$ErrorActionPreference = 'Stop'

if (-not $GallerySyncer) {
    $cmd = Get-Command gallery-syncer -ErrorAction SilentlyContinue
    if ($cmd) { $GallerySyncer = $cmd.Source }
    elseif (Test-Path "$env:ProgramFiles\Gallery Syncer\gallery-syncer.exe") { $GallerySyncer = "$env:ProgramFiles\Gallery Syncer\gallery-syncer.exe" }
}

function Step($title, $url, $todo) {
    Write-Host "`n== $title =="
    Write-Host "  $url"
    Start-Process $url
    Write-Host $todo
    Read-Host 'Press Enter when done' | Out-Null
}

Write-Host 'This sets up your own Google sign-in for Gallery Syncer (docs\google-cloud-setup.md).'
Write-Host 'Your Google account needs 2-Step Verification on (myaccount.google.com > Security).'

$gcloud = Get-Command gcloud -ErrorAction SilentlyContinue
if ($gcloud -and (& gcloud auth list --filter=status:ACTIVE --format='value(account)' 2>$null)) {
    Write-Host "`n== 1-2. Project $Project and its APIs (gcloud) =="
    & gcloud projects describe $Project *> $null
    if ($LASTEXITCODE -ne 0) { & gcloud projects create $Project --name='Gallery Syncer' }
    & gcloud services enable photoslibrary.googleapis.com drive.googleapis.com --project $Project
} else {
    Step '1. Create a project' 'https://console.cloud.google.com/projectcreate' 'Name it Gallery Syncer, keep "No organization", click Create. Note the project ID under the name.'
    $Project = Read-Host 'Project ID shown on the page'
    Step '2a. Turn on the Photos Library API' "https://console.cloud.google.com/apis/library/photoslibrary.googleapis.com?project=$Project" 'Click Enable.'
    Step '2b. Turn on the Google Drive API' "https://console.cloud.google.com/apis/library/drive.googleapis.com?project=$Project" 'Click Enable.'
}
$q = "?project=$Project"

Step '3. Consent screen' "https://console.cloud.google.com/auth/overview/create$q" 'App name Gallery Syncer, your address for support and contact, Audience External; tick the User Data Policy, Continue, Create.'
Write-Host 'The four scopes to paste in the next step:'
Write-Host '  https://www.googleapis.com/auth/photoslibrary.appendonly,https://www.googleapis.com/auth/photoslibrary.readonly.appcreateddata,https://www.googleapis.com/auth/drive.readonly,https://www.googleapis.com/auth/drive.file'
Step '4. Scopes' "https://console.cloud.google.com/auth/scopes$q" 'Add or remove scopes > Manually add scopes: paste them, Add to table, Update, then Save.'
Step '5. Test user' "https://console.cloud.google.com/auth/audience$q" 'Test users > Add users: your own Google address, Enter, Save.'
Step '6. Desktop client' "https://console.cloud.google.com/auth/clients/create$q" 'Application type Desktop app, name Gallery Syncer, Create, then Download JSON.'

Write-Host "`n== 7. Import =="
$file = Get-ChildItem "$env:USERPROFILE\Downloads\*.json" -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending |
    Where-Object { $t = Get-Content $_.FullName -Raw; $t -match '"installed"' -and $t -match 'googleusercontent' } | Select-Object -First 1
if ($file) { $file = $file.FullName; Write-Host "Found $file" } else { $file = Read-Host 'Path of the downloaded client JSON' }
if (-not $GallerySyncer) {
    Write-Host "Gallery Syncer's command line wasn't found. Import later with: gallery-syncer google-client `"$file`""
    exit 0
}
& $GallerySyncer google-client $file
Write-Host 'Done.'
