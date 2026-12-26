#!/usr/bin/env bash
# Check, test, and build sequentially: Blood commands auto-sync the disk cache.
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$root"
export BLOOD_CC="$root/wgpu-cc"
export BLOOD_TEST_CC="$root/wgpu-cc"
blood check
blood test
blood build fluid_dynamics.main -o ./fluid-dynamics
