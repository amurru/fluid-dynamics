#!/usr/bin/env bash
# Install the official wgpu-native v29 release used by pkg/ui on Linux.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
version="v29.0.1.1"
prefix="${WGPU_NATIVE_PREFIX:-$HOME/.local/wgpu-native}"
url="https://github.com/gfx-rs/wgpu-native/releases/download/${version}/wgpu-linux-x86_64-release.zip"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

curl -fL "$url" -o "$work/wgpu.zip"
unzip -q "$work/wgpu.zip" -d "$work/unpacked"
test -f "$work/unpacked/include/webgpu/webgpu.h"
test -f "$work/unpacked/include/webgpu/wgpu.h"
test -f "$work/unpacked/lib/libwgpu_native.so"

mkdir -p "$prefix"
cp -a "$work/unpacked/include" "$work/unpacked/lib" "$work/unpacked/wgpu-native-meta" "$prefix/"
printf 'Installed wgpu-native %s in %s\n' "$version" "$prefix"
printf 'Build with: cd %s && BLOOD_CC=%s/wgpu-cc BLOOD_TEST_CC=%s/wgpu-cc blood build fluid_dynamics.main -o ./fluid-dynamics\n' "$root" "$root" "$root"
