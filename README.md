<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/logo/nitrate-wordmark-light.svg">
    <img src="assets/logo/nitrate-wordmark.svg" alt="Nitrate" width="420">
  </picture>
</p>

<p align="center"><b>A fast, modern media player.</b><br>
Built in Rust on libmpv. Fast locally, and fast over remote desktop.</p>

<p align="center">
  <a href="https://nitrate.renner.dev">Website</a> ·
  <a href="https://github.com/rennerdo30/nitrate/releases">Download</a> ·
  <a href="CHANGELOG.md">Changelog</a>
</p>

![Nitrate playing a film, with the timeline, the hover time, play, time, volume and fullscreen controls](docs/images/playing.webp)

> **Status: 1.0.** Nitrate plays files on Windows 10 and 11 and, newer and less tested, on macOS and Linux, with hardware decoding, its own controls, file types and updates. Playlists, track menus and settings are still to come.

## Install

Download the newest release from the [releases page](https://github.com/rennerdo30/nitrate/releases) or the [website](https://nitrate.renner.dev/#download):

- **Windows Setup** (`nitrate-<version>-setup.exe`): installs for your user only, without admin rights. Adds a Start menu entry, puts Nitrate under "Open with" for 21 video and audio types and lists it in Settings > Default apps, where you can make it the default player (the setup's finish page has a shortcut). Installed copies check for updates once a day; when one appears, **Ctrl+Shift+U** installs it.
- **Windows Portable** (`nitrate-<version>-windows-x64.zip`): unpack anywhere and run `nitrate.exe`. Changes nothing on the PC and doesn't update itself.
- **macOS** (`nitrate-<version>-macos-arm64.dmg`, `.pkg`, or `.zip`): open the `.dmg` and drag `Nitrate.app` to `Applications` (or run the `.pkg`). Copies in `/Applications` or `~/Applications` support in-app bundle self-updates against `SHA256SUMS.txt`. Playback needs libmpv, which the app does not bundle yet: `brew install mpv`. `nitrate --mpv-info` shows which one it finds.

- **Cargo:** `cargo install nitrate-player --version 0.1.0-beta.1` installs the program `nitrate` ([crates.io](https://crates.io/crates/nitrate-player)). It needs `libmpv-2.dll` next to it or on `PATH`, and doesn't update itself.

The setup isn't code-signed yet, so Windows may warn on first run: *More info*, then *Run anyway*. Check downloads against `SHA256SUMS.txt` in the release. Needs a 64-bit CPU with AVX2.

## Use

Open a file from Explorer, drop it on the window, press **Ctrl+O**, or start `nitrate path\to\video.mkv`. The controls appear when you move the mouse and fade while the film plays.

| Paused | Nothing open |
|---|---|
| ![Nitrate paused, with the controls showing](docs/images/paused.webp) | ![Nitrate with no file: drop a video here, or press Ctrl+O](docs/images/idle.webp) |

| Keys | |
|---|---|
| Space, K | Play or pause |
| Left, Right | Seek 5 s (Shift: 1 s) |
| J, L | Seek 10 s |
| Up, Down, mouse wheel | Volume |
| M | Mute |
| F, double click | Fullscreen (Esc leaves) |
| `.` and `,` | Step one frame |
| Ctrl+O | Open a file |
| Ctrl+`,` | Settings (toggle resume playback) |
| Ctrl+Shift+U | Install an available update |

**Command line:** `nitrate [--mute] [--pause] [--start SECS] [--no-resume] [FILE]`; `nitrate --help` lists every option. `NITRATE_NO_UPDATE=1` turns update checks off, `NITRATE_UPDATE_CHANNEL=stable|beta` picks the channel.

Nitrate remembers the playback position per file and resumes automatically when reopened (clearing the saved position when the video finishes). Toggle it from the settings button or `Ctrl+,` (saved in `settings.json`; positions are stored in `positions.json`).

While a video is playing, the screen stays on. Nitrate suspends display sleep and the screensaver until you pause, the file ends, or the current item is audio only.

## Goals

- **Speed first.** The window appears instantly, seeking answers in the next frame, and a paused player uses no CPU at all.
- **libmpv inside.** Decoding, hardware acceleration, HDR, subtitles and audio come from libmpv, so Nitrate plays what it plays.
- **Native graphics on every platform.** D3D11 on Windows, and the fastest measured path on macOS and Linux, with hardware-decoded frames going straight to the screen.
- **Remote desktop as a first-class target.** In a remote session Nitrate switches to a static, animation-free interface, so the remote connection only carries the video.
- **A modern, quiet interface.** Video first; controls appear when you need them.

The full plan, speed budgets and the rendering decision are in [`docs/SPEC.md`](docs/SPEC.md) and [`docs/decisions/0001-video-and-ui-rendering.md`](docs/decisions/0001-video-and-ui-rendering.md).

## Building

```bat
scripts\run.bat path\to\video.mkv          :: Windows: build, fetch libmpv once, play
scripts\run.bat -Release path\to\video.mkv :: optimized build
scripts\package.bat                        :: Windows setup, zip and checksums in artifacts\installer
```

```sh
python3 scripts/package-macos.py           # macOS .app, .zip, .dmg, .pkg and checksums in artifacts/macos
```

Nitrate loads libmpv at runtime, so building needs no mpv headers. Details: [`docs/BUILD.md`](docs/BUILD.md). Releases: [`docs/RELEASING.md`](docs/RELEASING.md). The screenshots come from the real player (`scripts/screenshots.ps1`, with Nitrate's own demo footage); the website lives in [`website/`](website/).

## Licence

Nitrate is released under the [MIT licence](LICENSE). Its Rust dependencies are permissively licensed. libmpv and FFmpeg are separate libraries under the LGPL, loaded at runtime and replaceable; the Windows packages ship libmpv with its notice and licence.

---

## About this repository — Nitrate Custom

This is an independently maintained repository containing a customized
version of Nitrate with additional features and personal modifications. It
is not a GitHub fork; the full original history is kept so upstream changes
can still be merged. Everything described above still applies — the custom
work is purely additive.

### Custom Modifications

These modifications were made on top of the original project to suit a
personal workflow. Implementation details, touched files and merge notes
are in [CUSTOM_FEATURES.md](CUSTOM_FEATURES.md).

- **Persistent volume** — the volume level is saved to the settings file
  whenever it changes (mouse, keyboard or any other control) and restored
  on the next start and for every newly opened video. The existing 0–130
  volume range is unchanged.
- **Replay button** — when a video reaches its end, the play/pause button
  in the bottom bar turns into a replay icon. Clicking it seeks back to
  00:00 and leaves the video paused; pressing play then works normally.
- **Spacebar replay** — pressing Space after a video finished restarts it
  from 00:00 and plays immediately. Normal Space play/pause behavior is
  untouched.
- **Custom packaging (fork-only)** — builds are published under the name
  "Nitrate Custom" with their own settings folder (`%APPDATA%\nitrate-custom`
  via a compile-time `NITRATE_APP_DIR`), so a custom install coexists with
  an official Nitrate install without sharing anything.
- **Windows default-player integration** — the fork's Inno Setup installer
  registers the app per-user for the 15 supported video extensions (ProgIDs,
  "Open with", Capabilities), so you can pick it yourself in Windows Default
  Apps. It never changes existing defaults and never touches the protected
  UserChoice entries.

### Original Project & Credits

This project is based on the original Nitrate media player by
**rennerdo30**:

- Original repository: <https://github.com/rennerdo30/nitrate>
- Website: <https://nitrate.renner.dev>

The original Nitrate source code is copyright (c) 2026 rennerdo30 and is
released under the [MIT licence](LICENSE), which this repository retains
unchanged. All original authorship, credits and third-party licences
(libmpv and FFmpeg under the LGPL, permissively licensed Rust
dependencies) remain acknowledged as in the original project. The custom
modifications listed above are described in detail in
[CUSTOM_FEATURES.md](CUSTOM_FEATURES.md).
