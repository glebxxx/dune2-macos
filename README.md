# Super Dune II · macOS

![Super Dune II on macOS](docs/banner.jpg)

**Super Dune II Classic — нативно на macOS, в разрешении Retina, с интерфейсом, который масштабируется под экран.**
**Super Dune II Classic, native on macOS at Retina resolution, with a UI that scales with your screen.**

Based on [Dune Legacy](https://github.com/henricj/dunelegacy). Not affiliated with Electronic Arts or Westwood Studios.
**No game data included** — on the first start the app downloads [Super Dune II](https://archive.org/details/SuperDune2) from the Internet Archive (about 7 MB).

## Скачать и играть / Download and play

1. Скачайте `Super-Dune-II-macOS-1.0.dmg` из [Releases](https://github.com/glebxxx/super-dune-ii-macos/releases/latest) и перетащите **Super Dune II** в «Программы».
   Download `Super-Dune-II-macOS-1.0.dmg` from [Releases](https://github.com/glebxxx/super-dune-ii-macos/releases/latest) and drag **Super Dune II** to Applications.
2. Приложение не подписано у Apple: при первом запуске откройте «Системные настройки → Конфиденциальность и безопасность → Всё равно открыть».
   The app is not notarized: on the first start open System Settings → Privacy & Security → Open Anyway.
3. Нажмите «Download» — игра один раз скачает данные и запустится.
   Click Download — the game fetches its data once and starts.

Requirements: macOS 11 or later. The release is built for Intel Macs (x86_64); on Apple Silicon it runs through Rosetta 2.

## Что внутри / What's inside

- Кампания Super Dune II Classic за **Fremen, Mercenary и Sardaukar** (на экране выбора дома листайте стрелкой) — the Super Dune II Classic campaign for **Fremen, Mercenary and Sardaukar** (scroll the house selection with the arrow).
- Skirmish, Custom Game, LAN / Internet multiplayer (дома и ИИ-соперники расставляются автоматически — houses and AI opponents are assigned automatically), map editor, savegames and replays.
- Интерфейс пропорционален экрану, пиксель-арт чёткий на Retina — the UI scales with the window and pixel art stays crisp on Retina.
  `~/Library/Application Support/Dune Legacy/Dune Legacy.ini` → `[Video] UI Height` (default `720`; smaller = bigger UI, `0` = old DPI-based scaling). Map zoom in game: F1 / F2 / F3.

## Изменения относительно Dune Legacy / Changes over Dune Legacy

All engine changes are in [`patches/dunelegacy-macos.patch`](patches/dunelegacy-macos.patch) (against henricj/dunelegacy `4bb06ab`):

- every game crashed on its first frame (`GameInterface::draw` read an empty frame snapshot);
- a scenario without the chosen house crashed instead of showing an error; Skirmish only offers houses that have missions;
- the very first start (no config yet) crashed; quitting through an error crashed in the audio cleanup;
- map editor clicks missed at any UI scale (mouse coordinates were not converted to the logical size);
- in-game mouse was clamped to the configured window size instead of the UI size;
- Dune II 1.0 texts (`DUNE.ENG`, 335 strings) were shown at wrong indices;
- proportional UI (`UI Height`), crisp pixel-art scaling, automatic house/AI assignment for new custom and multiplayer games;
- a missing `CheckIncludeFileCXX` include in CMake.

The launcher also moves ten units that the Classic missions place outside the playable area onto the map (the engine would drop them) and removes three duplicated buildings.

## Сборка из исходников / Building from source

```bash
scripts/build.sh            # Homebrew deps, upstream engine at 4bb06ab + patch -> work/dunelegacy
scripts/package.sh work/dunelegacy   # -> dist/Super Dune II.app and dist/Super-Dune-II-macOS-1.0.dmg
```

Needs Xcode Command Line Tools and Homebrew. `package.sh` copies the Homebrew libraries into the app, so the result runs on Macs without Homebrew.

## Лицензии и благодарности / Licenses and credits

- Engine: [Dune Legacy](https://github.com/henricj/dunelegacy) by Anthony Cole, Richard Schaller, Stefan van der Wel and contributors — GPL-2.0-or-later. This project's changes and scripts are under the same license ([LICENSE](LICENSE)); the complete modified engine source is attached to every release.
- Super Dune II by Power C and Shadow Knight (1994); Super Dune II Classic v1.5g compiled by MrFlibble (2011). Dune II © Westwood Studios / Electronic Arts. The game data is not part of this project: the app downloads it from the Internet Archive on your Mac.
- Bundled libraries: SDL3, SDL3_mixer, SDL3_ttf (zlib), fmt (MIT), libsoxr, FluidSynth, libsndfile, mpg123, GLib and others (LGPL), readline (GPL-3.0) — from Homebrew, each under its own license.
