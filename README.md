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
> **Experimental — no PS4 console installation, boot, or gameplay has been verified yet.** The PS4 cross-build (`waw_ps4_boot` with `MW3_PS4_RENDER=ON` / Mesa RADV), `check-oelf` validation, `eboot.bin` (`39 MB`), and FPKG (`WAWT00001`, `84 MB`) have all succeeded locally against a verified USA/Europe `default.xex`. Hardware execution on a PS4 remains untested.

## What this project is

This repository is the dedicated development home for bringing **Call of Duty: World at War (2008)** to PS4 through recompilation and a native runtime.

The work builds on the existing MW3 recompilation foundation while introducing a separate WaW title configuration. The intention is to keep the two games independently selectable, independently packaged, and isolated in their runtime data and logs.

This is an active research and engineering project—not a ready-to-install port. The repository does not distribute the game, its executable, extracted assets, generated game code, `eboot.bin`, or `.pkg` files.

## Milestones achieved

The following milestones have been completed:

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
- [x] Removed remaining hardcoded `/data/mw3-ps4` log paths and added `PS4_THREAD_PREFIX` (`"waw"` / `"mw3"`).

### 3. Packaging and build-helper fixes
- [x] Corrected the default WaW staging directory to match the PS4 app build output.
- [x] Added an explicit check for the PS4-Kit packaging script.
- [x] Updated the build helper to select `build/waw-boot` when `PS4_GAME=waw` is supplied.
- [x] Updated the helper's expected EBOOT output path for the selected title.

### 4. Host-side validation and repository hygiene
- [x] Added a GitHub Actions host-validation workflow.
- [x] Configured the asset-free CMake test build (including `ps4-guest-memory-waw-test` and WaW `boot-compile` targets).
- [x] Added CTest execution and shell-script syntax checks.
- [x] Added a repository audit for game data, build output, and Git LFS payloads.
- [x] Verified host validation locally: **33 tests passed, 0 failed**.
- [x] Removed private workstation paths from the public bring-up documentation.

### 5. First PS4 cross-build and FPKG packaging (private local build)
- [x] Verified USA/Europe `default.xex` with `tools/check_waw_xex.py`.
- [x] Generated `ppc_waw` using patched `XenonRecomp` (`patches/xenonrecomp-mw2.patch`): **0 switch-case errors, 0 unrecognized instructions, 43,626 functions, 238 kernel imports, 0 undefined non-import symbols**.
- [x] Built `ps4-kit` sysroot with static `libc++ 21` / `libc++abi 21`, `libz.a`, and **Mesa 26.0.8 RADV** (all 16 static libraries, 35 PS4 patches + `u_qsort.h` TLS fallback for OpenOrbis v0.5.4).
- [x] Configured and compiled `waw_ps4_boot` (`MW3_PS4_RENDER=ON`, `-DPS4_KIT_NETFS=OFF`): **456/456 objects compiled cleanly**.
- [x] Linked with `-lkernel_sys` (for OpenOrbis v0.5.4 `sceKernelJit*` symbols), generated `eboot.bin` (`39 MB`), and passed `check-oelf` (`segments OK`).
- [x] Built `PkgTool.Core` (.NET 8) and packaged `IV0000-WAWT00001_00-WAWBOOT000000000.pkg` (`84 MB`, title ID `WAWT00001`, v`00.01`).

**Confirmed host-validation CI run:** [Run #50010662561](https://github.com/the-drk/waw-ps4/actions/runs/50010662561) (plus local 33/33 pass after commit `6fcc015`).

## Current project status

| Component | Status |
|---|---|
| Dedicated repository and source migration | Complete |
| WaW-specific CMake target | Integrated |
| Title selection and runtime isolation | Integrated |
| WaW data, log, and thread-name isolation | Complete |
| Optional Nacht der Untoten launch marker | Integrated |
| Host-side tests (33/33) | Passed |
| Shell syntax and repository hygiene checks | Passed |
| Recompilation (`ppc_waw`, 43,626 functions) | **Verified locally** (0 errors) |
| PS4 cross-compilation, linking, and `check-oelf` | **Verified locally** (`eboot.bin`, `39 MB`) |
| FPKG generation (`WAWT00001` v`00.01`) | **Verified locally** (`84 MB`) |
| PS4 installation and application boot | **Not yet verified on hardware** |
| Campaign, Zombies, rendering, audio and input on PS4 | **Not yet verified on hardware** |
| Performance and stability on PS4 | **Unknown** |

## Architecture and technical direction

- **Separate title selection:** WaW is selected with `PS4_GAME=waw`; MW3 remains the default path.
- **Dedicated runtime identity:** WaW uses its own title definitions, data directory, boot log, thread prefix, and package title ID.
- **Controlled code sharing:** generic runtime functionality can be shared, while MW3-specific guest-address hooks remain title-gated.
- **Incremental validation:** configure → compile/link → package → install → boot → menu → campaign/Zombies → input/audio/rendering → stability.
- **Reproducible evidence:** hardware results should include the commit SHA, PS4 model, firmware, build configuration, and relevant logs.

## How to build and run on PS4

Start with the [PS4 World at War bring-up guide](docs/PS4-WAW.md) for full toolchain setup, OpenOrbis v0.5.4 notes, and the hardware validation checklist.

### Steps to run the game on your PS4
1. **Install the FPKG** (`IV0000-WAWT00001_00-WAWBOOT000000000.pkg`, built locally from your own `default.xex`) on a PS4 that can install homebrew packages.
2. **Provide game files (automatic `.iso` extraction or pre-extracted folder):**
   - **Automatic (recommended):** copy any retail region *Call of Duty: World at War* Xbox 360 `.iso` (title ID `4156081C`) into `/data/waw-ps4/`. On first launch, the app automatically detects the `.iso` and extracts it into `/data/waw-ps4/game/`.
   - **Manual:** copy your extracted World at War disc files directly to `/data/waw-ps4/game/` (including `default.xex`).
3. **Launch `COD WaW`**:
   - By default, the game starts at the menus.
   - To launch **Nacht der Untoten** directly, create an empty marker file at `/data/waw-ps4/zombies` before launching (remove it to return to normal startup).
4. **Collect logs after the first run:**
   - `/data/waw-ps4/waw-boot.log`
   - `/data/waw-ps4/boot-trace.log`
   - Any crash log emitted by `ps4-kit`

The [technical research notes](docs/WAW-BRINGUP.md) contain detailed upstream executable/recompilation research and Windows/Android observations. Those observations belong to the inherited research/runtime foundation; **they must not be interpreted as PS4 compatibility results**.

A PS4 cross-build requires private local inputs that are intentionally not stored here, including a legally obtained game executable and extracted/generated build inputs, alongside the configured PS4 toolchain and dependencies.

## Next milestones

- [x] Configure the WaW target with the local PS4 toolchain and required private inputs.
- [x] Resolve compiler and linker failures.
- [x] Produce a valid WaW EBOOT (`eboot.bin`, `check-oelf` OK).
- [x] Generate an FPKG (`WAWT00001` v`00.01`).
- [ ] Install the FPKG on a target PS4 and verify application startup.
- [ ] Reach the main menu.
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
