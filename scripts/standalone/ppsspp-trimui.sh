#!/usr/bin/env bash
# ppsspp-trimui: standalone recipe ppsspp-trimui,
# with patches at /work/patches/. Runs in cores-standalone-trimui:v1 (archive cores-standalone-trimui-v1.tar.gz).
set -euo pipefail
source /work/scripts/standalone/source.sh
trap 'chown -R "$OUTPUT_UID:$OUTPUT_GID" /output' EXIT
unset CFLAGS CXXFLAGS CPPFLAGS LDFLAGS ASMFLAGS ASFLAGS MAKE MAKEFLAGS GNUMAKEFLAGS MAKEFILES MAKEOVERRIDES MFLAGS GIT_VERSION EMULATOR_BUILD HAS_GPU IS_X86 USE_BLARGG_APU ARCH ARCH_AARCH64 ARCH_ARM ARCH_X86 ARCH_X86_64 HAVE_SSA LIBRETRO_EMBED_FFMPEG OPENGL CMAKE_TOOLCHAIN_FILE SOURCE_DATE_EPOCH CMAKE_GENERATOR CMAKE_GENERATOR_PLATFORM CMAKE_GENERATOR_TOOLSET CMAKE_BUILD_PARALLEL_LEVEL GIT_CONFIG_COUNT GIT_CONFIG_PARAMETERS GIT_CONFIG_SYSTEM GIT_CONFIG_GLOBAL GIT_CONFIG_NOSYSTEM GIT_CONFIG
export SOURCE_DATE_EPOCH=1776397236
export LC_ALL=C.UTF-8
umask 022
export CROSS=aarch64-linux-gnu SOURCE=/build/ppsspp BUILD_DIR=/tmp/standalone-build DIST=/output/dist
git clone --filter=blob:none --no-checkout https://github.com/hrydgard/ppsspp.git /build/ppsspp
checkout_source /build/ppsspp 267700baf996270cbc17dc8df31d6f817f6a25b2 -
update_submodules /build/ppsspp --depth 1 -q
git -C /build/ppsspp rev-parse HEAD > /output/source-commit.txt
git -C /build/ppsspp apply --check /work/patches/ppsspp/common-2-hide-cursor.patch
git -C /build/ppsspp apply /work/patches/ppsspp/common-2-hide-cursor.patch
git -C /build/ppsspp apply --check /work/patches/ppsspp/common-3-no-mute-secondary.patch
git -C /build/ppsspp apply /work/patches/ppsspp/common-3-no-mute-secondary.patch
git -C /build/ppsspp apply --check /work/patches/ppsspp/common-4-remap-pause-menu.patch
git -C /build/ppsspp apply /work/patches/ppsspp/common-4-remap-pause-menu.patch
git -C /build/ppsspp apply --check /work/patches/ppsspp/common-5-sigusr1-save-and-quit.patch
git -C /build/ppsspp apply /work/patches/ppsspp/common-5-sigusr1-save-and-quit.patch
git -C /build/ppsspp apply --check /work/patches/ppsspp/common-6-sigusr2-toggle-pause-menu.patch
git -C /build/ppsspp apply /work/patches/ppsspp/common-6-sigusr2-toggle-pause-menu.patch
git -C /build/ppsspp apply --check /work/patches/ppsspp/common-8-sdl3-ttf-optional.patch
git -C /build/ppsspp apply /work/patches/ppsspp/common-8-sdl3-ttf-optional.patch
git -C /build/ppsspp apply --check /work/patches/ppsspp/common-9-old-gles-headers.patch
git -C /build/ppsspp apply /work/patches/ppsspp/common-9-old-gles-headers.patch
git -C /build/ppsspp apply --check /work/patches/ppsspp/fbdev-1-offscreen-display.patch
git -C /build/ppsspp apply /work/patches/ppsspp/fbdev-1-offscreen-display.patch
git -C /build/ppsspp apply --check /work/patches/ppsspp/pvr-1-fix-copy-image-crash.patch
git -C /build/ppsspp apply /work/patches/ppsspp/pvr-1-fix-copy-image-crash.patch
git -C /build/ppsspp apply --check /work/patches/ppsspp/pvr-2-fix-glgetstringi-crash.patch
git -C /build/ppsspp apply /work/patches/ppsspp/pvr-2-fix-glgetstringi-crash.patch
git -C /build/ppsspp apply --check /work/patches/ppsspp/pvr-3-gl3stub-core-procs.patch
git -C /build/ppsspp apply /work/patches/ppsspp/pvr-3-gl3stub-core-procs.patch
git -C /build/ppsspp apply --check /work/patches/ppsspp/pvr-4-vulkan-1.0-loader.patch
git -C /build/ppsspp apply /work/patches/ppsspp/pvr-4-vulkan-1.0-loader.patch
git -C /build/ppsspp apply --check /work/patches/ppsspp/pvr-5-vulkan-present-wait.patch
git -C /build/ppsspp apply /work/patches/ppsspp/pvr-5-vulkan-present-wait.patch
cd /build/ppsspp
set +u +o pipefail
printf '%s\n' 'set(CMAKE_SYSTEM_NAME Linux)' 'set(CMAKE_SYSTEM_PROCESSOR aarch64)' 'set(CMAKE_C_COMPILER /usr/bin/aarch64-linux-gnu-gcc)' 'set(CMAKE_CXX_COMPILER /usr/bin/aarch64-linux-gnu-g++)' 'set(CMAKE_SYSROOT /opt/sysroot)' 'set(CMAKE_FIND_ROOT_PATH /opt/sysroot)' 'set(CMAKE_FIND_ROOT_PATH_MODE_PROGRAM NEVER)' 'set(CMAKE_FIND_ROOT_PATH_MODE_LIBRARY ONLY)' 'set(CMAKE_FIND_ROOT_PATH_MODE_INCLUDE ONLY)' 'set(CMAKE_FIND_ROOT_PATH_MODE_PACKAGE ONLY)' 'set(PKG_CONFIG_EXECUTABLE /usr/bin/pkg-config)' 'set(ENV{PKG_CONFIG_SYSROOT_DIR} "/opt/sysroot")' 'set(ENV{PKG_CONFIG_LIBDIR} "/opt/sysroot/usr/lib/pkgconfig")' 'set(CMAKE_INTERPROCEDURAL_OPTIMIZATION TRUE)' > /tmp/pvr-toolchain.cmake
export PATH="/usr/bin:${PATH}"
build_sdl3 /tmp/pvr-toolchain.cmake "/opt/sysroot" /usr -DSDL_KMSDRM=OFF -DSDL_OPENGL=OFF -DSDL_OPENGLES=OFF -DSDL_VULKAN=OFF "-DCMAKE_C_FLAGS=-mcpu=cortex-a53"
require_sdl3_drivers SDL_AUDIO_DRIVER_ALSA SDL_VIDEO_DRIVER_OFFSCREEN
mkdir -p /build/ppsspp/build && cd /build/ppsspp/build
cmake .. -DCMAKE_BUILD_TYPE=Release -DCMAKE_TOOLCHAIN_FILE=/tmp/pvr-toolchain.cmake -DCMAKE_C_COMPILER_LAUNCHER=ccache -DCMAKE_CXX_COMPILER_LAUNCHER=ccache "-DCMAKE_C_FLAGS=-O2 -mcpu=cortex-a53 -ffunction-sections -fdata-sections -fomit-frame-pointer -flto=auto -Wno-error" "-DCMAKE_CXX_FLAGS=-O2 -mcpu=cortex-a53 -ffunction-sections -fdata-sections -fomit-frame-pointer -flto=auto -Wno-error" "-DCMAKE_EXE_LINKER_FLAGS=-Wl,--gc-sections -static-libstdc++ -flto=auto" -DUSING_GLES2=ON -DUSING_EGL=ON -DUSING_FBDEV=ON -DVULKAN=ON -DUSE_VULKAN_DISPLAY_KHR=ON -DUSING_X11_VULKAN=OFF -DUSE_WAYLAND_WSI=OFF -DBUILD_SHARED_LIBS=OFF -DUSE_SYSTEM_LIBPNG=OFF -DUSE_SYSTEM_FFMPEG=OFF -DUSE_DISCORD=OFF -DUSE_MINIUPNPC=OFF -DHEADLESS=OFF -DUNITTEST=OFF -DDISABLE_SDL3_TTF=ON "-DSDL3_DIR=/opt/sysroot/usr/lib/cmake/SDL3" -DCMAKE_DISABLE_FIND_PACKAGE_Fontconfig=ON -DCMAKE_DISABLE_FIND_PACKAGE_X11=ON -DARM=ON -DARM64=ON -DMOBILE_DEVICE=OFF
find . \( -name 'flags.make' -o -name 'build.ninja' \) -exec sed -i 's|-isystem |-I|g' {} +
make -j"$(nproc)" PPSSPPSDL
mkdir -p /output/dist
install -D -m 0755 /build/ppsspp/build/PPSSPPSDL /output/dist/PPSSPPSDL_TrimUI
aarch64-linux-gnu-strip -s /output/dist/PPSSPPSDL_TrimUI
mkdir -p "$(dirname /output/dist/assets)"
cp -a /build/ppsspp/assets /output/dist/assets
rm -f /output/dist/assets/debugger/.git
(cd /output/dist && find . -type f | LC_ALL=C sort | while read -r file; do
  if aarch64-linux-gnu-readelf -h "$file" >/dev/null 2>&1; then
    aarch64-linux-gnu-readelf -d "$file" | awk -v file="${file#./}" '/\((NEEDED|SONAME)\)/ { match($0, /\[.*\]/); kind = ($2 ~ /NEEDED/) ? "needed" : "soname"; print file "\t" kind "\t" substr($0, RSTART + 1, RLENGTH - 2) }'
  fi
done) > /output/elf.tsv
