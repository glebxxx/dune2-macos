#!/bin/bash
# Build the Dune Legacy engine with the Super Dune II macOS changes.
#
# Needs Xcode Command Line Tools and Homebrew. Builds for the architecture of this Mac.
# Usage: scripts/build.sh [work dir]          (default: ./work)
# Result: <work dir>/dunelegacy/build/src/dunelegacy; then run scripts/package.sh <work dir>/dunelegacy
set -euo pipefail

REPO="$(cd "$(dirname "$0")/.." && pwd)"
WORK="$(mkdir -p "${1:-$REPO/work}" && cd "${1:-$REPO/work}" && pwd)"

UPSTREAM=https://github.com/henricj/dunelegacy.git
UPSTREAM_COMMIT=4bb06ab68b57bf973dd024044d521203cd50929e
GSL_COMMIT=7cd11f6fb3c4026ad5205a602ea2ed0e95fba808
LODEPNG_COMMIT=7b2893e35891c0c85bee5595caafaf3c2044b409

brew install cmake ninja sdl3 sdl3_mixer sdl3_ttf fluid-synth fmt libsoxr

DEPS="$WORK/deps"
mkdir -p "$DEPS"

# Microsoft GSL and lodepng are not in Homebrew: install them into a local prefix as CMake packages
if [ ! -f "$DEPS/share/cmake/Microsoft.GSL/Microsoft.GSLConfig.cmake" ]; then
    rm -rf "$WORK/GSL"
    git clone --quiet https://github.com/microsoft/GSL.git "$WORK/GSL"
    git -C "$WORK/GSL" checkout --quiet "$GSL_COMMIT"
    cmake -S "$WORK/GSL" -B "$WORK/GSL/build" -G Ninja -DCMAKE_INSTALL_PREFIX="$DEPS" -DGSL_TEST=OFF
    cmake --install "$WORK/GSL/build"
fi

if [ ! -f "$DEPS/lib/cmake/lodepng/lodepngConfig.cmake" ]; then
    mkdir -p "$WORK/lodepng"
    for f in lodepng.cpp lodepng.h; do
        curl -fsSL -o "$WORK/lodepng/$f" "https://raw.githubusercontent.com/lvandeve/lodepng/$LODEPNG_COMMIT/$f"
    done
    cat > "$WORK/lodepng/CMakeLists.txt" <<'EOF'
cmake_minimum_required(VERSION 3.15)
project(lodepng CXX)
add_library(lodepng STATIC lodepng.cpp)
target_include_directories(lodepng PUBLIC $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}> $<INSTALL_INTERFACE:include>)
install(TARGETS lodepng EXPORT lodepngTargets ARCHIVE DESTINATION lib)
install(FILES lodepng.h DESTINATION include)
install(EXPORT lodepngTargets FILE lodepngConfig.cmake DESTINATION lib/cmake/lodepng)
EOF
    cmake -S "$WORK/lodepng" -B "$WORK/lodepng/build" -G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$DEPS"
    cmake --build "$WORK/lodepng/build"
    cmake --install "$WORK/lodepng/build"
fi

# the engine at a fixed upstream commit, plus this project's changes
SRC="$WORK/dunelegacy"
if [ ! -d "$SRC/.git" ]; then
    git clone --quiet "$UPSTREAM" "$SRC"
    git -C "$SRC" checkout --quiet "$UPSTREAM_COMMIT"
    for m in enet digestpp/digestpp rectpack2D libbinio/libbinio adplug/adplug; do
        git -C "$SRC" submodule update --init --quiet "external/$m"
    done
    git -C "$SRC" apply "$REPO/patches/dunelegacy-macos.patch"
fi

cmake -S "$SRC" -B "$SRC/build" -G Ninja -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_PREFIX_PATH="$(brew --prefix);$DEPS" -DDUNE_ENABLE_TESTS=OFF
cmake --build "$SRC/build" -j "$(sysctl -n hw.ncpu)"

echo "Built $SRC/build/src/dunelegacy"
