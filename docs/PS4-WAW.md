# World at War on PS4 — bring-up notes

**State: experimental; not yet compiled for PS4 or tested on console hardware.**

This document summarizes the WaW-specific PS4 work introduced on the original `waw-ps4-port` branch. It is a porting note, not a claim of functional compatibility.

## Build-target separation

| Component | MW3 | World at War |
|---|---|---|
| CMake selection | `PS4_GAME=mw3` (default) | `-DPS4_GAME=waw` |
| Boot target | `mw3_ps4_boot` | `waw_ps4_boot` |
| Title definitions | `MW3_TITLE` | `MW3_TITLE` + `WAW_TITLE` |
| XEX validation | `tools/check_mw3_xex.py` | `tools/check_waw_xex.py` |
| Data root | `/data/mw3-ps4/` | `/data/waw-ps4/` |
| Boot log | `mw3-boot.log` | `waw-boot.log` |
| Package title ID | `MWBT00001` | `WAWT00001` |

The intent is side-by-side installation with separate data and log paths. MW3-specific guest hooks that refer to MW3 guest addresses are gated off for WaW in `runtime/ps4/title_gate.h`.

## Build outline

The original branch documents the following configuration shape. Treat paths and toolchain requirements as checkout-specific and verify them before use.

```sh
ps4_cmake -S . -B ~/ps4kit-build/build/waw-boot -G Ninja \
  -DPS4_KIT="$PS4_KIT" -DPS4_KIT_NETFS=OFF \
  -DMW3_PS4_BOOT=ON -DMW3_PS4_RENDER=ON \
  -DPS4_GAME=waw \
  -DMW3_PS4_PPC_DIR=/path/to/ppc_waw \
  -DMW3_PS4_XEX=/path/to/waw/tu0/default.xex \
  -DMW3_PS4_SIMDE=/path/to/XenonRecomp/thirdparty/simde

cmake --build ~/ps4kit-build/build/waw-boot --parallel 2
# ps4_kit_app writes eboot.bin to waw_ps4_boot_eboot/ by default.
bash tools/ps4/package-waw.sh
# If your ps4-kit version uses a different output directory:
# WAW_STAGE=/absolute/path/to/stage bash tools/ps4/package-waw.sh
```

The `MW3_PS4_*` variable names are retained by the existing build integration for compatibility with the MW3 build scripts.

## Console data layout

The bring-up implementation expects the user's own extracted game data under:

```
/data/waw-ps4/game/
```

An optional empty marker file at `/data/waw-ps4/zombies` is intended to request direct launch of Nacht der Untoten instead of the normal menu path. Remove the marker to return to normal startup.

Expected logs include:

- `/data/waw-ps4/waw-boot.log`
- `/data/waw-ps4/boot-trace.log`

These paths are implementation details from the bring-up branch and remain subject to hardware validation.

## Validation checklist

- [ ] Configure the WaW PS4 target with the intended PS4 SDK/toolchain.
- [ ] Compile and link the boot target.
- [ ] Produce and install a package.
- [ ] Confirm the application starts on the target PS4.
- [ ] Confirm the title reaches its menus.
- [ ] Load a campaign level and verify rendering, input and audio.
- [ ] Test checkpoint/save behavior and repeated level transitions.
- [ ] Test direct Zombies launch independently.
- [ ] Capture memory usage, frame pacing and long-session stability.
- [ ] Confirm MW3 still builds and behaves unchanged.

Record each result with the tested commit SHA, PS4 model, firmware, build configuration and relevant logs.

## Scope and data hygiene

The project does not host game data. Never commit original executables, extracted assets, fastfiles, generated recompilation source, switch tables or other copyrighted game-derived payloads. Keep private build inputs and captures outside the public repository.
