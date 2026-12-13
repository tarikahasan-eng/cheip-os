#!/bin/sh
# Build the bootloader for the Motorola Moto G 2014 (titan, MSM8226).
# Called by the release device matrix (and by hand before flashing).
#
# Inputs:
#   CHEIP_OUT          directory to write artifacts into. Defaults to
#                      <repo root>/boot-msm8226/ when unset.
#   TOOLCHAIN_PREFIX   ARM toolchain prefix. Defaults to arm-none-eabi-.
#
# Expects gcc-arm-none-eabi, device-tree-compiler and git on PATH.
#
# Output:
#   $CHEIP_OUT/lk2nd-msm8226.img — second-stage bootloader for titan.
#
# Notes:
#   - Upstream lk2nd lists titan under lk2nd-msm8226, but a titan build
#     must pass its own compatible and DTB hint: the board id collides
#     with another device (msm8226-mainline/linux PR #18).
#   - lk/cheip-sd.patch applies as on the other msm8226-family ports.
set -eu

DEVICE_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$DEVICE_DIR/../.." && pwd)"
CHEIP_OUT="${CHEIP_OUT:-$REPO_ROOT/boot-msm8226}"
TOOLCHAIN_PREFIX="${TOOLCHAIN_PREFIX:-arm-none-eabi-}"

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

git clone --depth 1 https://github.com/msm8916-mainline/lk2nd "$WORK/lk2nd"
cd "$WORK/lk2nd"
git apply "$REPO_ROOT/lk/cheip-sd.patch"

make TOOLCHAIN_PREFIX="$TOOLCHAIN_PREFIX" lk2nd-msm8226 \
    LK2ND_COMPATIBLE="motorola,titan" \
    LK2ND_DTB_HINT="msm8226-motorola-titan" \
    LK2ND_DISPLAY=cont-splash \
    LK2ND_RAMOOPS_DEFAULT="1" \
    CHEIP_FASTBOOT_WINDOW=6000 \
    -j"$(nproc)"

mkdir -p "$CHEIP_OUT"
cp build-lk2nd-msm8226/lk2nd.img "$CHEIP_OUT/lk2nd-msm8226.img"
echo "built: $CHEIP_OUT/lk2nd-msm8226.img"
