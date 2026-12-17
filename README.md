# Call of Duty: World at War — PS4

<p align="center">
  <img src="assets/icon.svg" alt="World at War PS4 project insignia" width="192">
</p>

<p align="center">
  <strong>An experimental native PS4 port bring-up based on the MW3 recompilation codebase.</strong>
  <br>
  <a href="docs/PS4-WAW.md">PS4 bring-up notes</a> ·
  <a href="https://github.com/the-drk/mw3-recomp/tree/waw-ps4-port">Original development branch</a> ·
  <a href="https://github.com/the-drk/mw3-recomp">MW3 recompilation project</a>
</p>

> [!WARNING]
> **Experimental and not yet validated on PS4 hardware.** The bring-up commit adds a World at War build target and title-specific boot/package plumbing. It has not yet been compiled for PS4 or run on a console. Do not interpret host-side tests or code inspection as evidence of a working PS4 build.

## Project

This repository is the dedicated home for the **Call of Duty: World at War (2008) PS4 port**. It is intended to separate WaW-specific development from the MW3 project while retaining the existing recompilation/runtime foundation.

**Repository migration status:** the import workflow is committed at `.github/workflows/import-waw-source.yml`. Run it once from the repository's **Actions → Import WaW PS4 bring-up source → Run workflow** page to copy the tracked source tree from the original `waw-ps4-port` branch into this repository. The workflow preserves this repository's custom README, WaW bring-up guide and icon, and deliberately does not import the source branch's unrelated workflow definitions. Until that workflow run completes successfully, this repository remains a documentation scaffold rather than a standalone buildable checkout.

The original source branch is [`waw-ps4-port` in `the-drk/mw3-recomp`](https://github.com/the-drk/mw3-recomp/tree/waw-ps4-port). Its latest bring-up commit introduces a WaW-specific PS4 target, per-title data/log paths, a direct Nazi Zombies launch marker, title-gate tests and a packaging script.

## Current status

| Area | Status |
|---|---|
| Dedicated WaW PS4 CMake target | Implemented in original source branch; not yet migrated here |
| WaW title definitions and XEX checker selection | Implemented in original source branch; not yet migrated here |
| Per-title data directory and boot log naming | Implemented in original source branch; not yet migrated here |
| Optional direct Nacht der Untoten launch marker | Implemented in original source branch; not yet migrated here |
| Host-side title-gate tests | Added in original source branch; not yet run from this repository |
| PS4 build | **Not yet compiled** |
| PS4 console boot / gameplay | **Not yet tested** |
| Performance, stability and compatibility | Unknown |
| Multiplayer / DLC maps | Not part of the current package scope |

Status above describes the original bring-up commit, not a release-ready port.

## Technical direction

- Keep WaW isolated under its own build selection (`PS4_GAME=waw`).
- Preserve the MW3 target as the default and avoid regressions to its build path.
- Keep WaW files, logs and save/runtime data under `/data/waw-ps4/`.
- Disable MW3-only guest hooks when they rely on MW3-specific guest addresses.
- Validate the title incrementally: configure, compile, package, boot, reach menus, load a campaign level, then test input/audio/rendering and longer sessions.
- Record every hardware result with the PS4 model, firmware, build commit and relevant logs.

## Build and setup

The WaW-specific build notes and current command-line outline are in **[docs/PS4-WAW.md](docs/PS4-WAW.md)**.

The detailed original bring-up notes remain in the source branch at [`docs/WAW-BRINGUP.md`](https://github.com/the-drk/mw3-recomp/blob/waw-ps4-port/docs/WAW-BRINGUP.md). They document Xbox 360 executable analysis and host-side observations; they are not proof of PS4 compatibility.

A supported build requires the appropriate PS4 toolchain and your own legally obtained game copy. **This repository does not include game executables, assets, extracted game data, generated game code or copyrighted content.** Do not commit or upload those files, including recompilation outputs derived from the game.

## Development workflow

1. Run the manual source-import workflow and review the imported tree before treating this repository as buildable.
2. Keep changes WaW-specific where practical; share generic runtime fixes only when they are genuinely title-agnostic.
3. Add or update tests for title selection, data paths and boot behavior.
4. Run the available host tests and record their exact results.
5. Do not mark a feature as PS4-working until it has been built and exercised on actual hardware.
6. Include logs and reproducible steps in issues and pull requests. Remove personal paths and any proprietary game data before sharing.

## Related projects

- [MW3 recompilation / PS4 port](https://github.com/the-drk/mw3-recomp)
- [XenonRecomp](https://github.com/hedge-dev/XenonRecomp)
- [PS4-Kit](https://github.com/iHaiDeeZ/ps4-kit)

## Legal

Unofficial fan-made research and compatibility project. Not affiliated with, endorsed by, or sponsored by Activision, Treyarch, Microsoft or Sony. All trademarks and game rights remain with their respective owners.

Game data is not distributed here. Use only game copies and assets you are legally entitled to use. Review the upstream repository's license and third-party notices before redistributing or modifying code.
