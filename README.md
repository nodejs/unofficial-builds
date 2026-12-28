# Node.js unofficial-builds project

**<https://unofficial-builds.nodejs.org/>**

_**This project is experimental: its output is not guaranteed to remain consistent and its existence is not guaranteed into the future.** This project is in need of a community of maintainers to keep it viable. If you would like to join, please submit pull requests to improve the work here._

* [About](#about)
* [Builds](#builds)
  * [Release line support](#release-line-support)
* [How](#how)
* [How to add new target](#how-to-add-new-target)
* [Manual build triggers](#manual-build-triggers)
* [Local use](#local-use)
  * [Setup for local builds](#setup-for-local-builds)
  * [Building](#building)
* [Local installation](#local-installation)
* [Team](#team)
* [Emeritus](#emeritus)

## About

The **unofficial-builds** project aims to provide Node.js binaries for some platforms not made available officially by the Node.js project at nodejs.org. Node.js is used on a large variety of platforms, but the Node.js project, in consultation with the [Node.js Build Working Group](https://github.com/nodejs/build), maintains a limited set of platforms that it tests code on and produces binaries for.

This list of officially supported platforms is available in the Node.js [BUILDING.md](https://github.com/nodejs/node/blob/main/BUILDING.md#platform-list), where you can also find details in the [official nodejs.org binaries](https://github.com/nodejs/node/blob/main/BUILDING.md#official-binary-platforms-and-toolchains) section. Some platforms are "supported" in that they are tested by the Node.js test infrastructure, but they don't have binaries produced for nodejs.org. Other platforms receive minimal or no official support.

**unofficial-builds** attempts to provide basic Node.js binaries for some platforms that are either not supported or only partially supported by Node.js. This project **does not provide any guarantees** and its results are not rigorously tested. Builds made available at nodejs.org have very high quality standards for code quality, support on the relevant platforms and for timing and methods of delivery. Builds made available by unofficial-builds have minimal or no testing; the platforms may have no inclusion in the official Node.js test infrastructure. These builds are made available for the convenience of their user community but those communities are expected to assist in their maintenance.

## Builds

Native addons built for official Node.js binaries may be incompatible with unofficial builds, even when `NODE_MODULE_VERSION` matches. Loading an incompatible addon can crash Node.js. Rebuild V8 and `nan` addons from source with the headers and `config.gypi` bundled with the selected build.

* **linux-x64-musl**: Linux x64 binaries compiled against [musl libc](https://www.musl-libc.org/). Primarily useful for users of Alpine Linux. These Node.js builds require the `libstdc++` package to be installed on Alpine Linux, which is not installed by default. You can add this by running `apk add libstdc++`.
* **linux-arm64-musl**: Linux arm64 binaries compiled against [musl libc](https://www.musl-libc.org/). Primarily useful for users of Alpine Linux on arm64 hardware (e.g. Apple Silicon, AWS Graviton). Requires `libstdc++` on Alpine (`apk add libstdc++`).
* **linux-x64-glibc-217**: Linux x64, compiled with glibc 2.17 to support [older Linux distros](https://en.wikipedia.org/wiki/Glibc#Version_history), QNAP QTS 4.x and 5.x, Synology DSM 7, and other environments where a newer glibc is unavailable.
* **linux-x64-debug**: Linux x64 `Debug` binaries compiled with `--gdb --debug --debug-node` enabled so that they include debug symbols for native module and core node debugging. Tarballs replace the Release `node` with a Debug built binary. Designed with GitHub Actions `actions/setup-node` in mind for investigating CI segfaults.
* **linux-x64-pointer-compression**: Linux x64 binaries compiled with V8 pointer compression enabled (`--experimental-enable-pointer-compression`).
* **linux-arm64-pointer-compression**: Linux ARM64 binaries cross-compiled on amd64 Ubuntu 24.04 (glibc 2.39) with GCC 14 and `--experimental-enable-pointer-compression`. The V8 heap is limited to 4 GiB.
* **linux-armv6l**: Linux ARMv6 binaries, cross-compiled on Ubuntu 22.04 with a [custom GCC 12 toolchain](https://github.com/rvagg/rpi-newer-crosstools). Binaries are optimized for `armv6zk` which is suitable for Raspberry Pi devices (1, 1+ and Zero in particular).
* **linux-riscv64**: Linux RISC-V 64-bit, cross-compiled on Ubuntu 24.04 with GCC 14.
* **linux-riscv64-pointer-compression**: Linux RISC-V 64-bit, cross-compiled on Ubuntu 24.04 with clang-19 and  --experimental-pointer-compression enabled to reduce RAM usage.
* **linux-loong64**: Linux LoongArch64, cross-compiled with the Loongson toolchain.
* **openharmony-arm64**: OpenHarmony ARM64 binaries, cross-compiled on amd64 Ubuntu 24.04 with the OpenHarmony 7.0 SDK and LLVM 19. Temporal support is disabled.
* **openharmony-x64**: OpenHarmony x64 binaries, cross-compiled on amd64 Ubuntu 24.04 with the OpenHarmony 7.0 SDK and LLVM 19. Temporal support is disabled.

"Experimental" status for Node.js is defined as:
> Experimental: May not compile or test suite may not pass. The core team does not create releases for these platforms. Test failures on experimental platforms do not block releases. Contributions to improve support for these platforms are welcome.

Therefore, it is possible that unofficial-builds may occasionally fail to produce binaries and fixes to support these platforms may need to be contributed to Node.js.

### Release line support

Not all recipes can build for all Node.js release lines. As Node.js evolves, its build requirements increase (newer C++ standards, newer Python versions, etc.), and some of the older toolchains used by these recipes can no longer keep up. This project is community-maintained and relies on contributors to update recipes when they break. Some recipes have been disabled for newer Node.js versions simply because nobody has yet done the work to modernize their build environments. Pull requests to re-enable recipes for newer release lines are welcome.

Builds are published at <https://unofficial-builds.nodejs.org/download/release/>.

| Recipe | Supported versions | Notes |
| ------ | ------------------ | ----- |
| linux-x64-musl | All | Officially supported as of 22.23.4, 24.22.0, 26.11.0 |
| linux-arm64-musl | All | Added in [#189] |
| linux-loong64 | >= v23; also v20.10+, v21, v22.14+ | Toolchain upgraded in [#172] |
| linux-riscv64 | >= v17 | Note: 26 will require [extra CXXFLAGS](https://github.com/nodejs/build/issues/4099#issuecomment-3619150119) |
| linux-riscv64-pointer-compression | >= v22 | Built with clang instead of GCC ([#222]) |
| linux-x64-glibc-217 | v18 - v23 | v24+: Python too old in CentOS 7 container ([#177], [#176]) |
| linux-x64-debug | v18 - v23 | v24+: C++ compiler too old ([#180]) |
| linux-x64-pointer-compression | v14 - v22 | v23+: CentOS 7 toolchain too old ([#155], [#158]) |
| linux-arm64-pointer-compression | v22.17+, v24.2+, v26.x | Added in [#260] |
| openharmony-arm64 | v22.20+, v24.9+, v26.x | Cross-compiled with OpenHarmony LLVM 19 |
| openharmony-x64 | v22.20+, v24.9+, v26.x | Cross-compiled with OpenHarmony LLVM 19 |
| linux-armv6l | v16 - v23 | v24+: cross-compiler failure ([#179]) |

### Archived recipes

Recipes whose version gates exclude every Node.js release line still receiving
new releases are moved to [`recipes-archive/`](recipes-archive/). Their
historical binaries remain published and indexed. To resurrect one, move it
back into `recipes/`, add it to the recipe list in `bin/_config.sh`, and
modernise its toolchain for current Node.js build requirements.

| Recipe | Built | Archived |
| ------ | ----- | -------- |
| linux-x86 | < v22 | 2026: v20 was the last eligible line, EOL April 2026; toolchain incompatibilities from v22 ([#155]) |
| linux-x64-usdt | <= v18 | 2026: v18 EOL April 2025; no longer maintained |

[#155]: https://github.com/nodejs/unofficial-builds/pull/155
[#158]: https://github.com/nodejs/unofficial-builds/pull/158
[#172]: https://github.com/nodejs/unofficial-builds/pull/172
[#222]: https://github.com/nodejs/unofficial-builds/pull/222
[#176]: https://github.com/nodejs/unofficial-builds/issues/176
[#177]: https://github.com/nodejs/unofficial-builds/pull/177
[#179]: https://github.com/nodejs/unofficial-builds/pull/179
[#180]: https://github.com/nodejs/unofficial-builds/pull/180
[#189]: https://github.com/nodejs/unofficial-builds/pull/189

## How

This project makes use of a server provided by the Node.js Build Working Group to compile and host binaries. Currently all binaries are produced on that server within specialized Docker containers. The possibility of future expansion to platforms that require alternative infrastructure to build is not excluded.

The server is configured according to the Ansible [unofficial-builds](https://github.com/nodejs/build/tree/main/ansible/roles/unofficial-builds) role in the [nodejs/build](https://github.com/nodejs/build) repository. This is executed via the [create-unofficial-builds.yml](https://github.com/nodejs/build/blob/main/ansible/playbooks/create-unofficial-builds.yml) playbook.

The build process operates as the `nodejs` user and in `/home/nodejs` which has the following layout:

* `bin/` - currently only contains [`deploy-unofficial-builds.sh`](https://github.com/nodejs/build/tree/main/ansible/roles/unofficial-builds/files/deploy-unofficial-builds.sh) which is responsible for updating `unofficial-builds/` with this repository when it's updated (see below).
* `download/` - the directory served at <https://unofficial-builds.nodejs.org/download/>
* `logs/` - the directory served at <https://unofficial-builds.nodejs.org/logs/> and containing logs for deploys of this repository [github-webhook.log](http://unofficial-builds.nodejs.org/logs/github-webhook.log) and a directory for each build, identified by a datetime string combined with the Node.js version string of the compiled version. These log directories contain a primary `build.log` and a log file for each compile build "recipe" which is the output of the Docker container for that build.
* `staging/` - a directory where build assets are placed by the Docker containers prior to promotion to `download/` along with a SHASUMS256.txt file and updated index.json and index.tab files.
* `unofficial-builds/` - a clone of this repository, updated automatically when `main` is updated here.
* `var/` - where state files are stored for the build queue, build locking and release checking.

The build process can be described as:

1. This repository is cloned onto the unofficial-builds server whenever it is updated (triggered via [github-webhook](https://github.com/rvagg/github-webhook)) and Docker images contained within the [`/recipes`](/recipes) directory are built by means of the [`/bin/deploy.sh`](/bin/deploy.sh) script which in turn calls the [`/bin/prepare-images.sh`](/bin/prepare-images.sh) script.
2. A periodic service runs every 5 minutes via systemd on the server which calls [`/bin/periodic.sh`](/bin/periodic.sh) script.
3. `periodic.sh` calls [`/bin/check-releases.sh`](/bin/check-releases.sh) for each release line being checked ("release", "rc", etc.). Any new versions that check-releases.sh finds are added to the build queue via [`/bin/queue-push.sh`](/bin/queue-push.sh) (the build queue uses a locking mechanism to prevent concurrent changes).
4. `periodic.sh` calls [`/bin/build-if-queued.sh`](/bin/build-if-queued.sh) which will execute a build if there is at least one build in the queue and no builds are currently running. [`/bin/queue-pop.sh`](/bin/queue-pop.sh) is used to atomically remove the next build from the queue. Note that only zero or one build per periodic run is executed. If the queue has more than one build, these will be deferred until later periodic runs.
5. When `build-if-queued.sh` encounters a build in the queue that it can execute, it calls [`/bin/build.sh`](/bin/build.sh) to perform the build. This script iterates through the images that have been pre-built from the [`/recipes`](/recipes) directory, starting with the [`/recipes/fetch-source`](/recipes/fetch-source) recipe that fetches the source file for the given version and validates official releases using GPG keys. Optionally, a recipe might have a `should-build` file which is used to determine if the recipe should run for a specific Node.js version. Each recipe is passed this source and is given a staging directory to place its binaries in. After all recipes are finished, builds are promoted to the <https://unofficial-builds.nodejs.org/download/> directory along with a SHASUMS256.txt file and the index.tab and index.json files for that release type are updated.

## How to add new target

1. Add target dir in recipe, and ensure that the necessary functions are implemented according to the above process description.
2. Add target to the bottom of the recipes list in `bin/_config.sh`.  If the build should be prioritized place the recipe higher up and make note of it in the comments of the PR so there is a record of why the build should happen earlier.
3. In order for the `index.dat` and `index.json` to index the new target, you will likely need to modify [nodejs-dist-indexer](https://github.com/nodejs/nodejs-dist-indexer/blob/main/transform-filename.js) so it understands the new filenames.
4. After a nodejs-dist-indexer release, the new version will need to be listed in `bin/_config.sh`.
5. Add or modify the README if necessary.

## Manual build triggers

Admins with access to the server can manually trigger a build using the [`/bin/queue-push.sh`](/bin/queue-push.sh) command. e.g.

```sh
su nodejs # perform the action as the "nodejs" user so as to retain proper queue permissions
cd ~
unofficial-builds/bin/queue-push.sh -v v16.4.0 # queue a new build for "v16.4.0" - the "v" in the tag is necessary
```

Optionally it is possible to (re)build recipes for historical versions that are already hosted.

**Important:** Be aware that re-building historical releases will change the digest in the SHASUMS. A consistent digest is required by some consumers of builds, so certain recipes should not be rebuilt. Notably those that are used by the [docker-node](https://github.com/nodejs/docker-node) project, such as `musl`. A change in digest will lead to verification errors downstream. If you are unsure, check with other team members.

This can be done by adding the `-r` flag to the `queue-push.sh` command. e.g.

```sh
su nodejs # perform the action as the "nodejs" user so as to retain proper queue permissions
cd ~
unofficial-builds/bin/queue-push.sh -v v16.4.0 -r x64-debug -r musl # will only build the `x64-debug` and `musl` recipes for "v16.4.0"
```

This places "v16.4.0" into `~/var/build_queue` which will be read on the next invocation of the build check timer. It may take up to 5 minutes for the build to start, at which point the log should be visible at <https://unofficial-builds.nodejs.org/logs/>.

The same process can be used to queue `rc` or `test` builds.

## Local use

This repository is primarily intended for use on the unofficial-builds server but it can be used locally for testing purposes. The `bin/local_build.sh` script is designed to mirror the server build process but with local trigger and for one specific recipe at a time.

### Setup for local builds

On deploy, this repository is placed within a the `unofficial-builds` home directory, it is intended to operate from a subdirectory of where the assets are built, its `$workdir` is the parent directory of wherever it is located. The `local_build.sh` script will create some directories within its `$workdir` so it's best to create a new directory for it to operate in. So the steps for local build will be in general:

* Install docker from [https://docs.docker.com](https://docs.docker.com/engine/install/)
* Create the `$workdir` directory inside your home as normal user, you will have then:
  * unofficial-builds/ _(this repository, created after cloned with git, inside `$workdir`)_
  * staging/src/ _(source files for builds, will be created by `local_build.sh`)_
  * staging/`$disttype`/`$version`/ _(staging directory for builds, will be created by `local_build.sh`)_
  * .ccache/ _(ccache cache directory to speed up repeat builds, will be created by `local_build.sh`)_

e.g. Login as normal user and clone this repository using the following commands to place it within an `unofficial-builds-home` directory:

```sh
rm -fr ~/Devel/unofficial-builds-home
mkdir -p ~/Devel/unofficial-builds-home
cd ~/Devel/unofficial-builds-home
git clone https://github.com/nodejs/unofficial-builds
```

In the script presented, the `$workdir` will be `~/Devel/unofficial-builds-home` and it can be customized with a `-w <newdir>` argument to `local_build.sh`, with the limitation that this script, although they build Nodejs binaries for other platforms, the commands presented will only execute on a 64-bit Linux environment based on x86 cpus. All of those commands are running as a normal user.

### Building

Once you have cloned this repository, you can build a specific recipe by running `bin/local_build.sh` with the recipe (an existing one or one you create within the `recipes/` subdirectory) name and the Node.js version you want to build. e.g. (following previous example commands)

```sh
cd ~/Devel/unofficial-builds-home/unofficial-builds
bin/local_build.sh -r musl -v v21.0.0
```

A successful build will place the source in `$workdir/staging/src/` and binaries in `$workdir/staging/release/v21.0.0/` (where `$workdir` currently is `~/Devel/unofficial-builds-home`). All of those commands are running as a normal user.

You must erase all dockers layers before running a new recipe. Take into consideration that not all recipes can be built for all versions.

## Local installation

<https://unofficial-builds.nodejs.org/download/> hosts compressed archives that may be downloaded and installed by end-users. Each downloadable archive contains bin/, include/, lib/, share/ directories.

For frequent production use, please mirror the executables to your own servers.

### install-node.sh

The [`install-node.sh`](www/install-node.sh) script, served at <https://unofficial-builds.nodejs.org/install-node.sh>, auto-detects your platform, including unofficial variants (musl, glibc-217 for older distros, ARMv6, RISC-V, LoongArch), resolves the newest version that has a build for it, verifies the download against `SHASUMS256.txt`, and installs to `/usr/local` (change with `--dir`).

```sh
# read it first, then run it
curl -fsSLO https://unofficial-builds.nodejs.org/install-node.sh
less install-node.sh
bash install-node.sh          # or: sudo bash install-node.sh
```

See `--help` for version pinning (`--line 22`), nightlies and release candidates (`--nightly`, `--rc`), and forcing a variant (`--platform x64-glibc-217`). One-liner if you are comfortable with it:

```sh
curl -fsSL https://unofficial-builds.nodejs.org/install-node.sh | bash -s -- --yes
```

The script verifies download _integrity_ against `SHASUMS256.txt` fetched from the same server; it does not verify publisher GPG signatures.

### Manual installation

Unzip the archive into /usr/local/, thereby creating the various directories such as bin/, lib/, etc. (Note that this will include extraneous files at the top-level, including CHANGELOG.md, README.md and LICENSE.)

## Team

unofficial-builds is maintained by:

* [@rvagg](https://github.com/rvagg)
* [@richardlau](https://github.com/richardlau)
* [@sxa](https://github.com/sxa)
* [@shipujin](https://github.com/shipujin)
* [@matthewkeil](https://github.com/matthewkeil)
* ... _contribute something and add yourself here!_

## Emeritus

* [@mmarchini](https://github.com/mmarchini)
