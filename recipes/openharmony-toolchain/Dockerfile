# OHOS LLVM 19 requires libxml2.so.2; Ubuntu 26.04 ships libxml2.so.16.
FROM ubuntu:24.04

ARG GID=1000
ARG UID=1000
ARG DEBIAN_FRONTEND=noninteractive

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
         adduser \
         build-essential \
         ca-certificates \
         ccache \
         curl \
         gcc-13 \
         g++-13 \
         libxml2 \
         make \
         python3 \
         unzip \
         xz-utils \
    && rm -rf /var/lib/apt/lists/*

RUN (addgroup --gid $GID node || groupmod -n node $(getent group $GID | cut -d: -f1)) \
    && (adduser --gid $GID --uid $UID --disabled-password --gecos "" node || usermod -l node -g $GID -d /home/node -m $(getent passwd $UID | cut -d: -f1))

ARG SDK_URL=https://repo.huaweicloud.com/openharmony/os/7.0-Release/ohos-sdk-windows_linux-public.tar.gz
ARG SDK_SHA256=130a438cbcddd46a2a5b09ee9925339cddf4cca99223329b860f96a5c72f338f
RUN curl -fL --retry 3 "$SDK_URL" -o /tmp/ohos-sdk.tar.gz \
    && echo "$SDK_SHA256  /tmp/ohos-sdk.tar.gz" | sha256sum -c - \
    && mkdir -p /opt/openharmony/sdk-native \
    && tar -zxf /tmp/ohos-sdk.tar.gz -C /opt/openharmony ohos-sdk/linux \
    && cd /opt/openharmony/ohos-sdk/linux \
    && unzip -q toolchains-*.zip \
    && unzip -q native-*.zip -d /opt/openharmony/sdk-native \
    && rm -f ./*.zip /tmp/ohos-sdk.tar.gz

ARG LLVM19_URL=https://repo.huaweicloud.com/openharmony/compiler/clang/19.1.4-79830f/linux/clang_linux-x86_64-79830f-20260223.tar.gz
ARG LLVM19_SHA256=b718e3402be9ef07f42c7a3167332cd9b4e9d340166fae65c84dd72b494bf3fc
RUN curl -fL --retry 3 "$LLVM19_URL" -o /tmp/llvm-19.tar.gz \
    && echo "$LLVM19_SHA256  /tmp/llvm-19.tar.gz" | sha256sum -c - \
    && mkdir -p /opt/openharmony/llvm-19/llvm \
    && tar -zxf /tmp/llvm-19.tar.gz -C /opt/openharmony/llvm-19/llvm --strip-components=1 \
    && rm -f /tmp/llvm-19.tar.gz

ARG NDK19_URL=https://repo.huaweicloud.com/openharmony/compiler/clang/19.1.4-79830f/linux/libcxx-ndk_linux-x86_64-79830f-20260223.tar.gz
ARG NDK19_SHA256=906081e5deb3e8484ead36dfd5b6afdbfbe2f7e0d44d57846133e20a538d3d20
RUN curl -fL --retry 3 "$NDK19_URL" -o /tmp/libcxx-ndk.tar.gz \
    && echo "$NDK19_SHA256  /tmp/libcxx-ndk.tar.gz" | sha256sum -c - \
    && mkdir -p /opt/openharmony/llvm-19/ndk \
    && tar -zxf /tmp/libcxx-ndk.tar.gz -C /opt/openharmony/llvm-19/ndk --strip-components=1 \
    && rm -f /tmp/libcxx-ndk.tar.gz \
    && grep -q '_LIBCPP_ABI_NAMESPACE __n1' \
         /opt/openharmony/llvm-19/ndk/include/libcxx-ohos/include/c++/v1/__config_site

COPY --chown=node:node run.sh /home/node/run.sh

VOLUME /home/node/.ccache
VOLUME /out
VOLUME /home/node/node.tar.xz

USER node
WORKDIR /home/node

ENTRYPOINT [ "/home/node/run.sh" ]
