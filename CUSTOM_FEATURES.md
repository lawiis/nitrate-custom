# Custom features in this fork

Two playback features are added on top of upstream Nitrate. They are kept small
and localized so a rebase onto upstream stays painless.

## 1. Persistent volume

- `crates/nitrate-app/src/storage.rs` — `Settings` gains a `volume: u8` field
  (0–130, mpv's scale; `MPV_VOLUME_MAX`). It is read in `Settings::parse` and
  written in `Settings::save` as the `"volume"` key in `settings.json`,
  alongside the existing `resume_playback` key. Unknown keys are still preserved.
- `crates/nitrate-app/src/player.rs`:
  - `App::set_volume` (every UI path — slider drag, mouse wheel, arrow keys —
    funnels through it) now writes the rounded value to `saved_settings.volume`
    and sends `StoreCmd::SaveSettings` only when the rounded value actually
    changed, so dragging the slider does not hammer the disk.
  - `UserEvent::StoreLoaded` applies the stored volume to mpv (`set volume`)
    after startup, unless the user already changed the volume before the
    settings arrived (`App::volume_touched` guard).
  - Because mpv's `volume` property is global to the player instance and
    Nitrate keeps one instance across `loadfile`, the volume carries over to
    every newly opened video with no extra code.

## 2. Replay button

- `crates/nitrate-ui/src/lib.rs` — `State` and `View` gain an `ended: bool`
  field (the app mirrors mpv's `eof-reached`; it is not a new playback state).
- `crates/nitrate-ui/src/draw.rs` — `replay()` draws a clockwise circular
  arrow in the same stroked white style as the other control icons.
  `bottom_bar()` shows it in the existing play/pause position when
  `view.ended`, otherwise the normal play/pause icon.
- `crates/nitrate-app/src/player.rs` — `state.ended` is set in the
  `EndFile { Eof }` handler and the `P_EOF_REACHED` property handler, cleared
  when the property flips back (e.g. seeking away from the end) and in
  `file_sent` (a new file opens) and on `EndFile { Error }`.
- `App::restart(play)` seeks to 0 and sets `pause` explicitly. Clicking the
  replay button calls `restart(false)`: the video sits paused at 00:00 and the
  button shows the normal play icon.

## 3. Spacebar replay

- `App::toggle_play` centralizes the play/pause action: while `state.ended` it
  restarts from 00:00 and starts playing (`restart(true)`); otherwise it sends
  the original `cycle pause` command.
- Wired into: Space, the `k` key, the play/pause button (button click on an
  ended file pauses at the start instead of playing), the double-click on the
  video area, so every entry point behaves the same and no handler is
  duplicated.

## 4. Custom packaging (fork-only)

- `crates/nitrate-app/src/storage.rs` — the data/config folder name is now the
  `APP_DIR` constant: `"nitrate"` by default (upstream behavior unchanged), or
  the value of the `NITRATE_APP_DIR` compile-time env var. The fork's custom
  packages build with `NITRATE_APP_DIR=nitrate-custom` so a custom install
  never shares settings with an official one (persistent volume survives
  uninstall because `%APPDATA%\nitrate-custom` is kept).
- `installer/nitrate-custom.iss` — Inno Setup per-user installer for these
  builds ("Nitrate Custom", `%LOCALAPPDATA%\Programs\Nitrate Custom`, separate
  uninstall key, default-app registration — see section 5). Built with:
  `ISCC /DStage=<dir with nitrate.exe + libmpv-2.dll + notices> /DVersion=<v> installer\nitrate-custom.iss`
  Output goes to `dist/` (gitignored). The official NSIS packaging
  (`installer/nitrate.nsi`, `scripts/package.ps1`) is untouched.

## 5. Windows default-player integration (installer-only, fork-only)

Implemented entirely in `installer/nitrate-custom.iss`; no Rust changes.
The installed exe is `NitrateCustom.exe` so registrations never collide with
an official Nitrate install.

- Extensions registered: the video extensions in `MEDIA_EXTENSIONS`
  (`crates/nitrate-app/src/player.rs`) — `mp4 mkv avi mov wmv webm flv m4v
  mpeg mpg ts m2ts mts ogv 3gp`. If upstream adds or removes a playable
  extension, update `ExtCSV` in the `[Code]` section to match.
- Per-user (HKCU) registration done from `[Code]`, not the `[Registry]`
  section: the Inno Setup 7.1.1 build used on the packaging machine silently
  drops every `[Registry]` value write (keys created, values missing —
  minimal repro is a 2-line stock script). `RegWriteStringValue` in `[Code]`
  writes correctly to the native 64-bit view.
  Note also: `[Code]` in that build aborts on `;` comment lines inside the
  section (use `{ }` block comments), and its `RegDeleteValue` takes exactly
  3 parameters.
- Written on install (`ssPostInstall`): `Software\Classes\Applications\
  NitrateCustom.exe` (FriendlyAppName + open command), `Software\Nitrate
  Custom\Capabilities` (+ `FileAssociations`), the `Nitrate Custom` value in
  `Software\RegisteredApplications`, and per extension a
  `Software\Classes\NitrateCustom.<ext>` ProgID (friendly name, DefaultIcon,
  shell open command `"<exe>" "%1"`), an `OpenWithProgids` value under the
  shared `Software\Classes\.<ext>` key, and a `FileAssociations` entry.
  Ends with `SHChangeNotify(SHCNE_ASSOCCHANGED)`.
- Never writes `UserChoice` / App Paths / HKLM — Windows Settings owns
  default-app selection. The optional installer tickbox only opens
  `ms-settings:defaultapps`.
- Uninstall (`usPostUninstall`) deletes exactly what install created: the
  ProgID keys, our own `OpenWithProgids` values (never the shared key), the
  Capabilities subtree, the RegisteredApplications value, and the
  Applications key. Verified: a sentinel value from another app survives.
- The app's own CLI parser (`main.rs`) already accepts one quoted file path
  plus the existing flags, so `"…NitrateCustom.exe" "%1"` needs no Rust
  change; paths with spaces and Unicode names were verified through the
  registered command.

## Files modified

- `crates/nitrate-app/src/storage.rs` — volume in `Settings` (+ tests).
- `crates/nitrate-app/src/player.rs` — persist/restore volume, `ended`
  tracking, `toggle_play` / `restart`, input wiring.
- `crates/nitrate-ui/src/lib.rs` — `ended` on `State`/`View` (+ test).
- `crates/nitrate-ui/src/draw.rs` — replay icon.
- `installer/nitrate-custom.iss` — default-app registration (section 5).
- `CUSTOM_FEATURES.md` — this file.

## Merge notes for upstream syncs

- `Settings` in `storage.rs`: if upstream adds keys, keep the `"volume"`
  insert/read lines; the struct is `Copy` and small.
- `App::set_volume`: persistence lives at its end; keep it if upstream changes
  how the command is sent (it also covers any new volume entry points).
- `UserEvent::StoreLoaded`: volume restore sits at the end of the arm.
- `Event::EndFile { Eof }`, `P_EOF_REACHED`, `file_sent`: three one-liners
  maintain `state.ended`.
- Input wiring: `Space`, `"k"`, the pending double-click and
  `Target::PlayPause` all route through `toggle_play`/`restart`; if upstream
  adds more play/pause entry points, route them the same way.
- `nitrate-ui`: `State.ended` / `View.ended` are additive fields; the replay
  icon branch in `bottom_bar` precedes the play/pause branch.
