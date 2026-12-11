checkout_source() {
  local repo="$1" pinned_commit="$2" pinned_tree="$3"
  if [[ "${USE_LATEST:-false}" == "true" ]]; then
    git -C "$repo" remote set-head origin --auto >/dev/null
    local latest_ref
    latest_ref=$(git -C "$repo" symbolic-ref --short refs/remotes/origin/HEAD)
    git -C "$repo" checkout -q --detach "$latest_ref"
  else
    git -C "$repo" checkout -q "$pinned_commit"
    if [[ "$pinned_tree" != "-" ]]; then
      test "$(git -C "$repo" rev-parse 'HEAD^{tree}')" = "$pinned_tree"
    fi
  fi
}

update_submodules() {
  local repo="$1"
  shift
  if [[ "${USE_LATEST:-false}" == "true" ]]; then
    git -C "$repo" submodule update --remote --init --recursive "$@"
  else
    git -C "$repo" submodule update --init --recursive "$@"
  fi
}

# Static SDL3 for PPSSPP 2.0, built with the recipe's own toolchain file and installed under $2$3.
# Extra arguments go to SDL's cmake.
build_sdl3() {
  local toolchain="$1" destdir="$2" prefix="$3"
  shift 3
  git clone -q --depth 1 --branch release-3.4.22 https://github.com/libsdl-org/SDL.git /tmp/sdl3
  git -C /tmp/sdl3 rev-parse HEAD > /output/sdl3-source-commit.txt
  git -C /tmp/sdl3 apply /work/patches/sdl3/mali-fbdev-video-driver.patch
  grep -v CMAKE_INTERPROCEDURAL_OPTIMIZATION "$toolchain" > /tmp/sdl3-toolchain.cmake
  cmake -S /tmp/sdl3 -B /tmp/sdl3-build -DCMAKE_TOOLCHAIN_FILE=/tmp/sdl3-toolchain.cmake \
    -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$prefix" -DCMAKE_INSTALL_LIBDIR=lib \
    -DCMAKE_POSITION_INDEPENDENT_CODE=ON -DSDL_SHARED=OFF -DSDL_STATIC=ON -DSDL_TEST_LIBRARY=OFF -DSDL_TESTS=OFF \
    -DSDL_X11=OFF -DSDL_WAYLAND=OFF -DSDL_UNIX_CONSOLE_BUILD=ON -DSDL_ALSA=ON -DSDL_PULSEAUDIO=OFF -DSDL_PIPEWIRE=OFF -DSDL_JACK=OFF \
    -DSDL_SNDIO=OFF -DSDL_HIDAPI_LIBUSB=OFF "$@" > /output/sdl3-configure.log
  cmake --build /tmp/sdl3-build --parallel "$(nproc)"
  DESTDIR="$destdir" cmake --install /tmp/sdl3-build > /dev/null
}

# Fail unless SDL3 was configured with each named driver (SDL_AUDIO_DRIVER_ALSA, SDL_VIDEO_DRIVER_KMSDRM, ...).
require_sdl3_drivers() {
  local config driver
  config="$(find /tmp/sdl3-build -name SDL_build_config.h | head -1)"
  for driver in "$@"; do
    grep -Eq "^#define ${driver} 1" "$config" || { echo "SDL3 was built without ${driver}" >&2; return 1; }
  done
}
