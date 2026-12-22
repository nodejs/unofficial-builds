# ${image_tag_pfx}centos7-toolchain-arm64, built first per bin/_config.sh
FROM --platform=linux/arm64 unofficial-build-recipe-centos7-toolchain-arm64

COPY --chmod=755  --chown=node:node  run_other.sh  run_versions.sh  /home/node/

VOLUME /home/node/.ccache
VOLUME /out
VOLUME /home/node/node.tar.xz

USER node

ENTRYPOINT [ "/home/node/run.sh" ]
