# Terms

His rule (`owner-preferences`, product.md, 2026-12-06): every label, setting, message and help term uses the name
the apps that do the same job use, or the industry standard where they differ. No coined words. This table checks the
words the window shows (`app/src/ui.rs`, the same egui window on the Mac, Linux and Windows) against apps that move
photos and videos between places, and against the platform style guides. The app is English only.

"Keep" means the word already matches, or no source has a better one. "Change" is in the app; the Commander decided
the two open calls in dunkelherzmann's name on 2026-12-06.
His own names stay: Main Menu, Keep on Top, Administrator Password, Start · Pause · Clear · Cancel, the Name, Size,
State and Date columns, the Syncer folder in Google Drive, the exit item (Quit Gallery Syncer, Quit, Exit on Windows),
and the words of his other requests in `enhancements.md`.

## Sources (all read 2026-12-06)

| Key | Source | What was read |
|---|---|---|
| IM | Immich's English strings (`i18n/en.json` on main) | the backup screen's counts, file states, sign-in, theme and certificate strings |
| IC | Immich command line and immich-go | `docs.immich.app` command-line page; immich-go's `upload` options |
| GP | Google Photos and Takeout help | backup states (answer 6193313), Takeout's export steps (3024190), Apple's transfer as seen from Google (10502587) |
| GC | Google's OAuth docs | Workspace "Create access credentials", the API Console help (6158849), the Gemini API OAuth guide |
| RC | rclone | the Google Photos backend page: client ID and secret |
| AP | Apple Support | Photos for Mac import, the System Photo Library (104946), iCloud for Windows (108994), transfer of iCloud Photos (118257), privacy data copy (102208) |
| CY | Cyberduck | its Transfers page: Resume, Stop, Waiting…, skipping files that exist |
| DK | digiKam | its Google Photos export tool |
| MS | Microsoft | style guide (sign in, exit) and Windows app settings guidelines |
| HIG | Apple Human Interface Guidelines | the menu bar, managing accounts, Dark Mode |
| GN | GNOME HIG | writing style, menus |

Only seen in search results, not used for a verdict: FileZilla's queue tabs, Synology Photos backup, Windows Photos
import, Immich mobile's self-signed toggle. Not read: PhotoSync's screens beyond a few labels, Mylio, MultCloud, the
rclone GUI, privacy.apple.com itself (it needs scripts), Google's desktop uploader. The words behind each change were
checked again at their sources in a second, separate run.

## Places

| Our word | Where | What the sources say | Verdict |
|---|---|---|---|
| From, To | the two pickers | no app labels the two ends; IC names sources by kind (`from-folder`, `from-immich`); dunkelherzmann spoke of "target options" | keep |
| Folder, Immich, Google Photos, Google Drive, iCloud Photos, Google Takeout | From and To lists | the products' own names; GP Takeout | keep |
| Apple Export, No export chosen, Choose the parts of Apple's export | From list (Linux, Windows), its slot, file dialog | AP never calls the privacy.apple.com download an export: "a copy of your data", "data files"; 118257 "Transfer a copy of your iCloud Photos collection to another service" | **change** (decided) to iCloud Photos Copy, No copy chosen, Choose the parts of Apple's copy, and Apple's copy in messages and help; the command `import-apple-export` and the saved settings keep their names |
| Photos library on this Mac | iCloud Photos slot on the Mac | AP "Photos library"; "System Photo Library" is the one library chosen for iCloud | keep: the plain name |
| iCloud for Windows folder | iCloud Photos slot on Windows | AP "Open File Explorer, then click iCloud Photos" | keep: names the program the folder belongs to |
| Files on this computer | Takeout slot | GP "Delivery method" names where the archive goes | keep |

## The transfer list

| Our word | Where | What the sources say | Verdict |
|---|---|---|---|
| Waiting, Active, Done, Already there, Failed | row states, filter | IM Waiting, Pending, Uploading, Uploaded, Skipped, Duplicates, Errors; GP Uploading, In Queue, Backup complete; CY Waiting…, "files that already exist" | keep: each matches a source in plain words |
| Hashing | row state while the checksum is read | IM "Hashing", "Hashing…" | keep |
| Uploading, Downloading | row states | IM Uploading; GP Uploading | keep |
| Photos, Videos, Total size, Already there, To transfer | the figures | IM Backup ("Backed up photos and videos"), Remainder ("Remaining photos and videos to back up"); IC "(already exist on server)"; no app has a common word for the rest | keep: Remainder fits a backup, not a transfer |
| Reading the source…, Checking N files…, Ready · N to transfer, Finished · N of M done | status line | IM "Checking for new assets…"; GP "Preparing backup", "Backup complete" | keep |
| About N min left | status line | no source found | keep |
| Retry Failed | button, Transfer menu | IM Retry | keep |
| Resume | Transfer menu | CY Resume | keep |
| Select All, Deselect All, Find | Edit menu | the platforms' standard commands | keep |

## Servers and sign-in

| Our word | Where | What the sources say | Verdict |
|---|---|---|---|
| Sign In, Sign Out, Signed in, Not signed in | header picker, sheets | MS "Use sign in", not log in; HIG Sign In; IM mixes Login, Log out, Sign out | keep |
| Server URL, Email, Password, Name | Sign In sheet | IM "Server Endpoint URL", "Server URL"; IC "Immich server URL" | keep |
| Trust this server's self-signed certificate | Sign In sheet | IM "Enable self-signed certificate support"; immich-go `--skip-verify-ssl` | keep |
| Servers…, Use, In use | ☰, Servers sheet | no source found for a list of saved servers | keep |
| Unlock Saved Servers…, Saved servers locked | ☰, picker | no source; his Administrator Password request | keep |

## Google

| Our word | Where | What the sources say | Verdict |
|---|---|---|---|
| Google Cloud client | Google Account sheet (label and lines), ☰ hover, Setup Guide hover | GC "OAuth 2.0 client ID", the console's Clients and Create Client; RC "OAuth Client Id"; the app's own guide says OAuth client and "OAuth client created" | **change** to OAuth client |
| Import Client File…, Replace Client File…, Client ID, Project | Google Account sheet | GC `client_secret_….json`, "Google Cloud project"; RC client_id | keep |
| Sign In with Google…, Setup Guide | Google Account sheet | GP and GC "Sign in with Google" | keep |

## Settings and app data

| Our word | Where | What the sources say | Verdict |
|---|---|---|---|
| Settings… | ☰ | HIG "Settings…" | keep |
| Appearance: As the System, Light, Dark | Settings | MS "Light, Dark, Use system setting"; IM "System theme", "Automatic (Follow system setting)"; Apple's own setting says Auto, and HIG advises against an in-app one; the design notes mark the words as dunkelherzmann's, and Contacts Optimizer uses the same | keep (decided): his own wording wins over the guides, here and in Contacts Optimizer |
| Back Up App Data…, Restore App Data… | ☰ | no source found for an app's own data | keep |
| Quit Gallery Syncer, Quit, Exit | ☰ | HIG "Quit YourAppName"; MS avoids exit, but Exit on Windows is his request | keep |
