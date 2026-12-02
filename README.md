# Dune 2 · macOS

![Super Dune II on macOS](source/banner.jpg)

**Dune 2 — Super Dune II Classic — native on macOS at Retina resolution, with a UI that scales with your screen.**

Based on [Dune Legacy](https://github.com/henricj/dunelegacy). Not affiliated with Electronic Arts or Westwood Studios.
**No game data included** — on the first start the app downloads [Super Dune II](https://archive.org/details/SuperDune2) from the Internet Archive (about 7 MB).

## Download and play

1. Download **[Dune-2-macOS-1.0.dmg](https://github.com/glebxxx/dune2-macos/raw/main/release/Dune-2-macOS-1.0.dmg)** (also on the [Releases](https://github.com/glebxxx/dune2-macos/releases/latest) page), open it and drag **Super Dune II** to Applications.
2. The app is not notarized by Apple: on the first start open **System Settings → Privacy & Security → Open Anyway**.
3. Click **Download** — the game fetches its data once and starts.

Requirements: macOS 11 or later. Built for Intel Macs (x86_64); on Apple Silicon it runs through Rosetta 2.

## What's inside

- The Super Dune II Classic campaign for **Fremen, Mercenary and Sardaukar** (scroll the house selection screen with the arrow).
- Skirmish, Custom Game, LAN / Internet multiplayer (houses and AI opponents are assigned automatically for a new game), map editor, savegames and replays.
- A UI that scales with the window and pixel art that stays crisp on Retina. Adjust it in `~/Library/Application Support/Dune Legacy/Dune Legacy.ini` → `[Video] UI Height` (default `720`; a smaller value makes the UI bigger, `0` restores the old DPI-based scaling). Map zoom in game: F1 / F2 / F3.

## Repository

- `release/` — the DMG.
- `source/` — everything else: the app launcher (`SuperDuneII`), `Info.plist`, icon, banner, the engine patch and the build scripts.

## Changes over Dune Legacy

All engine changes are in [`source/dunelegacy-macos.patch`](source/dunelegacy-macos.patch), against henricj/dunelegacy `4bb06ab`:

- every game crashed on its first frame (`GameInterface::draw` read an empty frame snapshot);
- a scenario without the chosen house crashed instead of showing an error; Skirmish only offers houses that have missions;
- the very first start (no config yet) crashed; quitting through an error crashed in the audio cleanup;
- map editor clicks missed at any UI scale (mouse coordinates were not converted to the logical size);
- the in-game mouse was clamped to the configured window size instead of the UI size;
- Dune II 1.0 texts (`DUNE.ENG`, 335 strings) were shown at the wrong indices;
- new: proportional UI (`UI Height`), crisp pixel-art scaling, automatic house and AI assignment for new custom and multiplayer games;
- a missing `CheckIncludeFileCXX` include in CMake.

When it installs the data, the launcher also moves ten units that the Classic missions place outside the playable area onto the map (the engine would drop them) and removes three duplicated buildings.

## Building from source

```bash
source/build.sh                     # Homebrew deps, upstream engine at 4bb06ab + patch -> work/dunelegacy
source/package.sh work/dunelegacy   # -> dist/Super Dune II.app and dist/Dune-2-macOS-1.0.dmg
```

Requires the Xcode Command Line Tools and Homebrew. `package.sh` copies the Homebrew libraries into the app, so the result runs on Macs without Homebrew.

## Licenses and credits

- Engine: [Dune Legacy](https://github.com/henricj/dunelegacy) by Anthony Cole, Richard Schaller, Stefan van der Wel and contributors — GPL-2.0-or-later. This project's changes and scripts use the same license ([LICENSE](LICENSE)); the complete modified engine source is attached to every [release](https://github.com/glebxxx/dune2-macos/releases).
- Super Dune II by Power C and Shadow Knight (1994); Super Dune II Classic v1.5g compiled by MrFlibble (2011). Dune II © Westwood Studios / Electronic Arts. The game data is not part of this project: the app downloads it from the Internet Archive on your Mac.
- Bundled libraries: SDL3, SDL3_mixer, SDL3_ttf (zlib), fmt (MIT), libsoxr, FluidSynth, libsndfile, mpg123, GLib and others (LGPL), readline (GPL-3.0) — from Homebrew, each under its own license.
