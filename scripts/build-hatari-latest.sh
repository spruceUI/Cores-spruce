#!/usr/bin/env bash
# Build the current libretro/hatari CMake tree for the device architectures.
# Run from inside a Cores-spruce build image.
set -euo pipefail

ARCH=${1:?usage: build-hatari-latest.sh arm64|armhf <source dir> <output dir>}
SRC=${2:?usage: build-hatari-latest.sh arm64|armhf <source dir> <output dir>}
OUT=${3:?usage: build-hatari-latest.sh arm64|armhf <source dir> <output dir>}

case "$ARCH" in
  arm64)
    TOOLCHAIN=/opt/toolchain.cmake
    ;;
  armhf)
    TOOLCHAIN=/opt/toolchain.cmake
    ;;
  *)
    echo "usage: build-hatari-latest.sh arm64|armhf <source dir> <output dir>" >&2
    exit 2
    ;;
esac

BUILD="$PWD/hatari-build-$ARCH"
cmake -S "$SRC" -B "$BUILD" \
  -DCMAKE_TOOLCHAIN_FILE="$TOOLCHAIN" \
  -DCMAKE_BUILD_TYPE=Release \
  -DENABLE_LIBRETRO=ON \
  -DENABLE_HATARI=OFF \
  -DENABLE_TOOLS=OFF \
  -DENABLE_STATIC_ZLIB=ON \
  -DENABLE_STATIC_CAPSIMAGE=ON
cmake --build "$BUILD" --target hatari_libretro --parallel "$(nproc)"
install -D -m 0644 "$BUILD/src/hatari_libretro.so" "$OUT/hatari_libretro.so"
