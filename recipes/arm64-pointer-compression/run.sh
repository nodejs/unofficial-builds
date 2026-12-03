#!/usr/bin/env bash
set -e
set -x

release_urlbase="$1"
disttype="$2"
customtag="$3"
datestring="$4"
commit="$5"
fullversion="$6"
config_flags="--cross-compiling --experimental-enable-pointer-compression"

cd /home/node

tar -xf node.tar.xz
cd "node-${fullversion}"

major=${fullversion%%.*}
major=${major#v}

export CCACHE_BASEDIR="$PWD"
export CC_host="ccache gcc-14"
export CXX_host="ccache g++-14"
export CC="ccache aarch64-linux-gnu-gcc-14"
export CXX="ccache aarch64-linux-gnu-g++-14"

# Require Temporal on Node 26+ so configure fails if the Rust toolchain is missing.
if [ "$major" -ge 26 ]; then
  config_flags="$config_flags --v8-enable-temporal-support"
fi

# Node 26.14+ builds the host and target Rust archives separately with Cargo.
if grep -qs 'cargo_cross_compiling' deps/crates/crates.gyp; then
  export CARGO_BUILD_TARGET=aarch64-unknown-linux-gnu
  export PATH="/opt/rust/bin:$PATH"
elif [ -f deps/crates/crates.gyp ]; then
  # Older releases need the Cargo shim and matching link paths for each toolset.
  python3 - <<'GYPPATCH'
import re
from pathlib import Path

path = Path('deps/crates/crates.gyp')
pattern = r"'link_settings':\s*\{\s*'libraries':\s*\[\s*'<\(node_crates_libpath\)',\s*\]"
replacement = """'link_settings': {
        'target_conditions': [
          ['_toolset=="host"', {
            'libraries': ['<(SHARED_INTERMEDIATE_DIR)/x86_64-unknown-linux-gnu/release/libnode_crates.a'],
          }],
          ['_toolset=="target"', {
            'libraries': ['<(SHARED_INTERMEDIATE_DIR)/aarch64-unknown-linux-gnu/release/libnode_crates.a'],
          }],
        ]"""
patched, count = re.subn(pattern, replacement, path.read_text(), count=1)
assert count == 1, 'crates.gyp link_settings pattern not found'
path.write_text(patched)
GYPPATCH
fi

make -j"$(getconf _NPROCESSORS_ONLN)" binary V= \
  DESTCPU="arm64" \
  ARCH="arm64" \
  VARIATION="pointer-compression" \
  DISTTYPE="$disttype" \
  CUSTOMTAG="$customtag" \
  DATESTRING="$datestring" \
  COMMIT="$commit" \
  RELEASE_URLBASE="$release_urlbase" \
  CONFIG_FLAGS="$config_flags"

mv node-*.tar.?z /out/
