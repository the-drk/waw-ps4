# Call of Duty: World at War — PS4

<p align="center">
  <img src="assets/icon.svg" alt="World at War PS4 project insignia" width="180">
</p>

<p align="center">
  <strong>An experimental native PlayStation 4 port bring-up for Call of Duty: World at War.</strong>
  <br>
  Built on the existing XenonRecomp-based runtime and the MW3 recompilation codebase.
</p>

<p align="center">
  <a href="docs/PS4-WAW.md">Build & bring-up guide</a> ·
  <a href="docs/WAW-BRINGUP.md">Technical research notes</a> ·
  <a href="https://github.com/the-drk/mw3-recomp">MW3 recompilation</a>
</p>

> [!WARNING]
> **Experimental — no successful PS4 cross-build, package installation, console boot, or gameplay has been verified yet.** The milestones below describe completed source integration, build-system work, and host-side validation. They are not evidence of a working PS4 release.

## What this project is

This repository is the dedicated development home for bringing **Call of Duty: World at War (2008)** to PS4 through recompilation and a native runtime.

The work builds on the existing MW3 recompilation foundation while introducing a separate WaW title configuration. The intention is to keep the two games independently selectable, independently packaged, and isolated in their runtime data and logs.

This is an active research and engineering project—not a ready-to-install port. The repository does not distribute the game, its executable, extracted assets, or generated game code.

## Milestones achieved

The following milestones have been completed in the source repository:

### 1. Repository separation and source migration
- [x] Created a dedicated `the-drk/waw-ps4` repository.
- [x] Imported the tracked source tree from the original `waw-ps4-port` development branch.
- [x] Preserved the dedicated project documentation and repository artwork.
- [x] Added an automated GitHub Actions source-import workflow.
- [x] Kept source-branch workflow definitions out of the imported tree.

### 2. World at War build integration
- [x] Added a dedicated CMake selection: `-DPS4_GAME=waw`.
- [x] Added the `waw_ps4_boot` build target.
- [x] Added WaW-specific title definitions and XEX validation selection.
- [x] Separated WaW runtime data under `/data/waw-ps4/`.
- [x] Separated WaW boot logging from MW3 logging.
- [x] Gated MW3-specific guest hooks where they are not appropriate for WaW.
- [x] Added an optional direct-launch marker for Nacht der Untoten.

### 3. Packaging and build-helper fixes
- [x] Corrected the default WaW staging directory to match the PS4 app build output.
- [x] Added an explicit check for the PS4-Kit packaging script.
- [x] Updated the build helper to select `build/waw-boot` when `PS4_GAME=waw` is supplied.
- [x] Updated the helper's expected EBOOT output path for the selected title.

### 4. Host-side validation and repository hygiene
- [x] Added a GitHub Actions host-validation workflow.
- [x] Configured the asset-free CMake test build.
- [x] Added CTest execution and shell-script syntax checks.
- [x] Added a repository audit for game data, build output, and Git LFS payloads.
- [x] Recorded a successful host-validation run: **32 tests passed, 0 failed**.
- [x] Recorded a successful repository audit: **1,418 tracked files**, with no detected game data, build output, or LFS payloads in that validation run.
- [x] Removed private workstation paths from the public bring-up documentation.

**Latest confirmed host-validation run:** [Run #50010662561](https://github.com/the-drk/waw-ps4/actions/runs/50010662561). This confirms the host-side checks at that point in the repository history; it does not certify every later commit or a PS4 build.

## Current project status

| Component | Status |
|---|---|
| Dedicated repository and source migration | Complete |
| WaW-specific CMake target | Integrated |
| Title selection and runtime isolation | Integrated |
| WaW data and log paths | Integrated |
| Optional Nacht der Untoten launch marker | Integrated |
| Packaging helper and stage-path fixes | Implemented; package not produced |
| Host-side tests | Passed in the confirmed CI run |
| Shell syntax and repository hygiene checks | Passed in the confirmed CI run |
| PS4 cross-compilation and linking | **Not yet verified** |
| FPKG generation and installation | **Not yet verified** |
| PS4 application boot | **Not yet verified** |
| Campaign, Zombies, rendering, audio and input on PS4 | **Not yet verified** |
| Performance and stability on PS4 | **Unknown** |

## Architecture and technical direction

- **Separate title selection:** WaW is selected with `PS4_GAME=waw`; MW3 remains the default path.
- **Dedicated runtime identity:** WaW uses its own title definitions, data directory, boot log, and package title ID.
- **Controlled code sharing:** generic runtime functionality can be shared, while MW3-specific guest-address hooks must remain title-gated.
- **Incremental validation:** configure → compile/link → package → install → boot → menu → campaign/Zombies → input/audio/rendering → stability.
- **Reproducible evidence:** hardware results should include the commit SHA, PS4 model, firmware, build configuration, and relevant logs.

## Build and bring-up

Start with the [PS4 World at War bring-up guide](docs/PS4-WAW.md). It documents the current build inputs, configuration, staging directory, packaging command, runtime data layout, and hardware validation checklist.

The [technical research notes](docs/WAW-BRINGUP.md) contain detailed upstream executable/recompilation research and Windows/Android observations. Those observations belong to the inherited research/runtime foundation; **they must not be interpreted as PS4 compatibility results**.

A PS4 cross-build requires private local inputs that are intentionally not stored here, including a legally obtained game executable and extracted/generated build inputs, alongside the configured PS4 toolchain and dependencies.

## Next milestones

- [ ] Configure the WaW target with the local PS4 toolchain and required private inputs.
- [ ] Resolve the first compiler and linker failures.
- [ ] Produce a valid WaW EBOOT.
- [ ] Generate an FPKG and install it on the target PS4.
- [ ] Verify application startup and reach the main menu.
- [ ] Attempt a campaign level and Nacht der Untoten.
- [ ] Validate rendering, controller input, audio, save behavior, and repeated launches.
- [ ] Measure frame pacing, memory use, and stability.
- [ ] Re-run regression checks for the existing MW3 target.

## Repository layout

- `runtime/` — shared runtime and PS4 title-specific integration.
- `tools/` — build, validation, XEX inspection, and packaging helpers.
- `cmake/` — build configuration and PS4 target definitions.
- `docs/` — project bring-up and technical research notes.
- `.github/workflows/` — automated source import and host validation.

## Related projects

- [MW3 recompilation / PS4 project](https://github.com/the-drk/mw3-recomp)
- [XenonRecomp](https://github.com/hedge-dev/XenonRecomp)
- [PS4-Kit](https://github.com/iHaiDeeZ/ps4-kit)

## Legal and attribution

Unofficial fan-made research and compatibility project. Not affiliated with, endorsed by, or sponsored by Activision, Treyarch, Microsoft, or Sony. All trademarks and game rights remain with their respective owners.

No retail game executables, extracted game data, or generated game code are distributed by this repository. Documentation artwork and screenshots may have separate provenance and licensing; review those before redistribution. Use only game copies and assets you are legally entitled to use, and review upstream licenses and third-party notices before redistributing code.
