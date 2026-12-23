# World at War on PS4 — bring-up notes

**State: cross-built, linked, `check-oelf` verified, and packaged as an FPKG (`WAWT00001` v`00.01`); not yet tested on PS4 console hardware.**

This document summarizes the WaW-specific PS4 work introduced on the original `waw-ps4-port` branch. It is a porting note, not a claim of hardware compatibility.

## Build-target separation

| Component | MW3 | World at War |
|---|---|---|
| CMake selection | `PS4_GAME=mw3` (default) | `-DPS4_GAME=waw` |
| Boot target | `mw3_ps4_boot` | `waw_ps4_boot` |
| Title definitions | `MW3_TITLE` | `MW3_TITLE` + `WAW_TITLE` |
| XEX validation | `tools/check_mw3_xex.py` | `tools/check_waw_xex.py` |
| Data root | `/data/mw3-ps4/` | `/data/waw-ps4/` |
| Boot log | `mw3-boot.log` | `waw-boot.log` |
| Thread prefix | `mw3` | `waw` |
| Package title ID | `MWBT00001` | `WAWT00001` |

The intent is side-by-side installation with separate data and log paths. MW3-specific guest hooks that refer to MW3 guest addresses are gated off for WaW in `runtime/ps4/title_gate.h`.

## Build outline

The build uses `XenonRecomp` (with `patches/xenonrecomp-mw2.patch`), `ps4-kit`, `clang-21` / `libc++ 21`, OpenOrbis v0.5.4, and Mesa 26.0.8 RADV static libraries.

```sh
# 1. Verify and recompile your own USA/Europe default.xex (keep outside git)
python3 tools/check_waw_xex.py /path/to/waw/tu0/default.xex
# Run XenonAnalyse + XenonRecomp (with patches/xenonrecomp-mw2.patch) and
# tools/genshared.py to produce /path/to/ppc_waw (ppc_recomp_shared.h,
# kernel_imports.txt, ppc_recomp.*.cpp, ppc_func_mapping.cpp).

# 2. Configure and build waw_ps4_boot (with Mesa RADV rendering enabled)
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

### OpenOrbis v0.5.4 / Ubuntu 24.04 notes

When building against upstream **OpenOrbis v0.5.4** (instead of PacBrew's packaged OpenOrbis), the following adjustments were required locally in `ps4-kit` / Mesa / OpenOrbis:
- Place PacBrew's `ps4.cmake` at `$OPENORBIS/cmake/ps4.cmake` and link `ld.lld-21`, `llvm-ar-21`, `llvm-ranlib-21`, plus `bin/linux/{create-fself,create-gp4,PkgTool.Core,readoelf}` into `$OPENORBIS/bin/`.
- Build static `libz.a` into `$PS4_SYSROOT/lib/` and link Mesa's `include/vulkan` into `$PS4_SYSROOT/include/vulkan`.
- In Mesa 26.0.8 `src/util/u_qsort.h`, guard `HAVE_QSORT_S` with `!defined(__PS4__)` so it uses `util_tls_qsort_r` (OpenOrbis v0.5.4 musl headers lack `qsort_s`).
- Build only the static RADV library targets listed in `ps4-kit/gpu/build-mesa.sh` (Mesa's debug tool `ac_ib_parser` does not link for PS4).
- Link `-lkernel_sys` alongside `-lkernel` in `ps4.cmake` so `ps4_runtime.cpp`'s `sceKernelJitCreateSharedMemory` and `sceKernelJitCreateAliasOfSharedMemory` resolve.
- In `ps4-kit/scripts/make-pkg.sh`, pass `--files` (instead of PacBrew's `--path .`) to upstream OpenOrbis v0.5.4 `create-gp4`.
- On Ubuntu 24.04 (OpenSSL 3), rebuild `LibOrbisPkg` (`PkgTool.Core`) via `ps4-kit/scripts/build-pkgtool.sh` against `dotnet-sdk-8.0` (`net8.0`).

## Console data layout & running the game

1. Install the locally built FPKG (`IV0000-WAWT00001_00-WAWBOOT000000000.pkg`) on your PS4.
2. Provide your World at War disc data in one of two ways:
   - **Automatic all-region `.iso` extraction:** drop any retail region *Call of Duty: World at War* Xbox 360 `.iso` (verified by XEX2 header and title ID `0x4156081C`) into `/data/waw-ps4/`. On first launch, `waw_ps4_boot` detects it, tracks progress with `/data/waw-ps4/game/.iso-extracting`, and extracts it into `/data/waw-ps4/game/`.
   - **Pre-extracted folder:** copy your own extracted World at War disc files directly to:

```
/data/waw-ps4/game/
```

3. Launch **COD WaW**:
   - Normal launch starts at the menus.
   - An optional empty marker file at `/data/waw-ps4/zombies` requests direct launch of **Nacht der Untoten** instead of the normal menu path. Remove the marker to return to normal startup.
4. Expected logs after launch:
   - `/data/waw-ps4/waw-boot.log`
   - `/data/waw-ps4/boot-trace.log`

These paths remain subject to hardware validation.

## Validation checklist

- [x] Configure the WaW PS4 target with the PS4 SDK/toolchain.
- [x] Compile and link the boot target (`eboot.bin`, `check-oelf: segments OK`).
- [x] Produce a package (`WAWT00001` v`00.01`, `84 MB`).
- [ ] Install the package and confirm the application starts on the target PS4.
- [ ] Confirm the title reaches its menus.
- [ ] Load a campaign level and verify rendering, input and audio.
- [ ] Test checkpoint/save behavior and repeated level transitions.
- [ ] Test direct Zombies launch independently.
- [ ] Capture memory usage, frame pacing and long-session stability.
- [ ] Confirm MW3 still builds and behaves unchanged.

Record each result with the tested commit SHA, PS4 model, firmware, build configuration and relevant logs.

## Scope and data hygiene

The project does not host game data. Never commit original executables, extracted assets, fastfiles, generated recompilation source, switch tables or other copyrighted game-derived payloads. Keep private build inputs and captures outside the public repository.
