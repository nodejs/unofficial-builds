#!/usr/bin/env bash

set -e
set -x

release_urlbase="$1"
disttype="$2"
customtag="$3"
datestring="$4"
commit="$5"
fullversion="$6"
source_url="$7"
source_urlbase="$8"

case "${OPENHARMONY_ARCH}" in
  arm64)
    triple=aarch64-linux-ohos
    sdk_triple=aarch64-linux-ohos
    dest_cpu=arm64
    ;;
  x64)
    triple=x86_64-linux-ohos
    sdk_triple=x86_64-linux-ohos
    dest_cpu=x64
    ;;
  *)
    echo "Unsupported OpenHarmony architecture: ${OPENHARMONY_ARCH}" >&2
    exit 1
    ;;
esac

PYTHON=${PYTHON:-python3}
export PYTHON

toolchain=/opt/openharmony
llvm="$toolchain/llvm-19/llvm"
sysroot="$toolchain/sdk-native/native/sysroot"
ndk_cxx_include="$toolchain/llvm-19/ndk/include/libcxx-ohos/include/c++/v1"
llvm_cxx_include="$llvm/include/libcxx-ohos/include/c++/v1"
sdk_cxx_lib="$toolchain/sdk-native/native/llvm/lib/${sdk_triple}"
libcxx_flags="-nostdinc++ -isystem $ndk_cxx_include -isystem $llvm_cxx_include -L$sdk_cxx_lib"
target_flags="-target $triple --sysroot=$sysroot -D__MUSL__ -fno-emulated-tls $libcxx_flags"

cd /home/node
tar -xf node.tar.xz
cd "node-${fullversion}"

export CCACHE_BASEDIR="$PWD"
export CC="ccache $llvm/bin/clang $target_flags"
export CXX="ccache $llvm/bin/clang++ $target_flags"
export CC_host="ccache gcc-13"
export CXX_host="ccache g++-13"

major=${fullversion%%.*}
major=${major#v}
if [[ "$major" -eq 22 ]]; then
  sed -i \
    's/OS in "linux freebsd openbsd solaris android aix os400 cloudabi"/OS in "linux openharmony freebsd openbsd solaris android aix os400 cloudabi"/' \
    common_node.gypi
  if ! grep -Eq 'OS in "[^"]*openharmony' common_node.gypi; then
    echo "Failed to enable C++20 for OpenHarmony" >&2
    exit 1
  fi
fi

tag="$customtag"
if [[ "$disttype" != release && "$disttype" != custom ]]; then
  tag="${disttype}${datestring}${commit}"
fi

# Disable OpenSSL assembly to avoid SIGILL on heterogeneous OHOS CPUs:
# https://github.com/openssl/openssl/issues/34510
# Remove after https://github.com/openssl/openssl/pull/34543 is included
# in all supported Node.js release lines and validated on affected devices.
configure_args=(
  "--dest-cpu=$dest_cpu"
  --dest-os=openharmony
  --cross-compiling
  --openssl-no-asm
  --prefix=/
  "--tag=$tag"
  "--release-urlbase=$release_urlbase"
)

$PYTHON ./configure "${configure_args[@]}"
make -j"$(getconf _NPROCESSORS_ONLN)"

package="node-${fullversion}-openharmony-${OPENHARMONY_ARCH}"
make install DESTDIR="$package" PORTABLE=1

node_bin="$package/bin/node"
needed=$("$llvm/bin/llvm-readelf" -d "$node_bin" \
  | sed -n 's/.*Shared library: \[\(.*\)\]/\1/p')
expected=$(printf 'libc++_shared.so\nlibc.so\n')
if [[ "$needed" != "$expected" ]]; then
  echo "Expected NEEDED exactly libc++_shared.so + libc.so, got:" >&2
  printf '%s\n' "$needed" >&2
  exit 1
fi

# Some OpenHarmony downstream distributions, such as HarmonyOS, verify the
# ELF code signature. Sign the executable before packaging it.
"$toolchain/ohos-sdk/linux/toolchains/lib/binary-sign-tool" sign \
  -inFile "$node_bin" \
  -outFile "$node_bin" \
  -selfSign 1

cp README.md LICENSE "$package/"
if [[ -f CHANGELOG.md ]]; then
  cp CHANGELOG.md "$package/"
fi

tar -zcf "${package}.tar.gz" "$package"
tar -Jcf "${package}.tar.xz" "$package"
mv "${package}.tar.gz" "${package}.tar.xz" /out/
