#!/usr/bin/env bash

set -e
set -x

config_flags=
destCPU=arm64
arch=arm64
variation=glibc-217

# Do not depend on the target system's libstdc++/libgcc (CentOS 7 ships GCC 4.8)
export LDFLAGS='-static-libstdc++ -static-libgcc'

# Node 26+ Temporal crates are built natively; use the selected GCC as linker
export CARGO_TARGET_AARCH64_UNKNOWN_LINUX_GNU_LINKER=gcc
