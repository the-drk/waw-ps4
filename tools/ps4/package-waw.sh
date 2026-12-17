#!/usr/bin/env bash
# Local packaging of the World at War PS4 build (PS4_GAME=waw). Never publish
# the result: eboot.bin contains game-derived code (docs/PS4-WAW.md).
set -euo pipefail
src="$(cd "$(dirname "$0")/../.." && pwd)"
build_root="${PS4_BUILD_ROOT:-$HOME/ps4kit-build}"
kit="${PS4_KIT:-$HOME/ps4-kit}"
stage="${WAW_STAGE:-$build_root/build/waw-boot/stage}"
version="${WAW_VERSION:-00.01}"
out="$build_root/out/waw-$version"
mkdir -p "$out"
test -f "$stage/eboot.bin" || { echo "missing $stage/eboot.bin: build with -DPS4_GAME=waw first" >&2; exit 1; }
mkdir -p "$stage/sce_sys"
cp "$src/docs/media/ps4/icon0-waw.png" "$stage/sce_sys/icon0.png"
export NO_RIGHT_SPRX=1
bash "$kit/scripts/make-pkg.sh" "$stage" WAWT00001 "COD WaW" "$version" WAWBOOT "$out"
