# All of our build recipes, order matters: recipes run sequentially, so put the
# most popular/important ones first. Recipes with a should-build.sh that gates
# them out for a given version are skipped instantly.
#
# centos7-toolchain and centos7-toolchain-arm64 are shared base images, not
# build recipes: they must be listed before the recipes that FROM them so
# prepare-images.sh builds them first, and their should-build.sh always
# declines so build.sh never runs them.
recipes=(
  "centos7-toolchain"
  "centos7-toolchain-arm64"

  # Active recipes, ordered by likely popularity
  "headers"
  "arm64-musl"
  "riscv64"
  "loong64"
  "riscv64-pointer-compression"
  "x64-glibc-217"           # CentOS 7 + GCC 15/Python built from source
  "arm64-glibc-217"         # CentOS 7 arm64 + GCC 15/Python built from source
  "x64-pointer-compression" # CentOS 7 + GCC 15/Python built from source
  "arm64-pointer-compression" # v22.17+, v24.2+, v26

  "musl" # Officially supported, can be dropped after 26 goes EOL

  # Legacy recipes, gated to the v22 line only; these sunset when v22 goes EOL
  # (April 2027) unless their toolchains are modernised for v24+. Recipes whose
  # gates exclude all release lines still receiving builds live in
  # ../recipes-archive/.
  "armv6l"                  # major < 24
  "x64-debug"               # major < 24
)


# This should be updated as new versions of nodejs-dist-indexer are released to
# include new assets published here; this is not done automatically for security
# reasons.
dist_indexer_version=v1.10.0

image_tag_pfx=unofficial-build-recipe-

# Location of the recipes directory relative to this script
__dirname="$(CDPATH= cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
recipes_dir="${__dirname}/../recipes"
queuefile="$(realpath "${__dirname}/../../var/build_queue")"

recipe_exists() {
  local recipe=$1
  [ -d "${recipes_dir}/${recipe}" ]
}
