#!/usr/bin/env bash
set -euo pipefail

export PATH="/opt/flip/bin:/opt/flip/aarch64-flip-linux-gnu/bin:$PATH"
sysroot="$(aarch64-flip-linux-gnu-gcc -print-sysroot)"
export PKG_CONFIG_SYSROOT_DIR="$sysroot"
export PKG_CONFIG_LIBDIR="$sysroot/usr/lib/pkgconfig:$sysroot/usr/share/pkgconfig"

git clone --depth 1 --branch release-3.2.30 https://github.com/libsdl-org/SDL.git /tmp/sdl3
git -C /tmp/sdl3 rev-parse HEAD > /output/sdl3-source-commit.txt
cat > /tmp/sdl3-toolchain.cmake <<EOF
set(CMAKE_SYSTEM_NAME Linux)
set(CMAKE_SYSTEM_PROCESSOR aarch64)
set(CMAKE_C_COMPILER /opt/flip/bin/aarch64-flip-linux-gnu-gcc)
set(CMAKE_SYSROOT "$sysroot")
set(CMAKE_FIND_ROOT_PATH "$sysroot")
set(CMAKE_FIND_ROOT_PATH_MODE_PROGRAM NEVER)
set(CMAKE_FIND_ROOT_PATH_MODE_LIBRARY ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_INCLUDE ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_PACKAGE ONLY)
EOF

cmake -S /tmp/sdl3 -B /tmp/sdl3-build \
  -DCMAKE_TOOLCHAIN_FILE=/tmp/sdl3-toolchain.cmake \
  -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
  -DCMAKE_POSITION_INDEPENDENT_CODE=ON \
  -DSDL_SHARED=OFF -DSDL_STATIC=ON -DSDL_TEST_LIBRARY=OFF \
  -DSDL_X11=OFF -DSDL_WAYLAND=OFF -DSDL_KMSDRM=ON -DSDL_ALSA=ON | tee /output/sdl3-configure.log
cmake --build /tmp/sdl3-build --parallel "$(nproc)"
DESTDIR="$sysroot" cmake --install /tmp/sdl3-build
cp /tmp/sdl3-build/CMakeCache.txt /output/sdl3-cmake-cache.txt
