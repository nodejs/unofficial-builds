#!/bin/bash -e

__dirname=$1
fullversion=$2

. "${__dirname}/_decode_version.sh"
decode "$fullversion"

case "$major" in
  22) test "$minor" -ge 20 ;;
  24) test "$minor" -ge 9 ;;
  26) exit 0 ;;
  *) exit 1 ;;
esac
