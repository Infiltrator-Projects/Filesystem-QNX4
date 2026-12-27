#!/bin/sh
# SPDX-License-Identifier: GPL-3.0-or-later
set -eu
case "$1" in
    portable) flags='-O2 -march=x86-64 -mtune=generic';;
    aggressive) flags='-O3 -march=native -flto';;
    *) exit 2;;
esac
test "$(git hash-object Libraries/include/infiltratr/filesystem_module_v2.h)" = 90730b68a53ecf6a6e304c789501f29c17c728c7
make clean
make CFLAGS="$flags" check
make CFLAGS="$flags" carrier
build/test_qnx4 ./build/QNX4.so
build/test_format ./build/QNX4.so
build/test_journal ./build/QNX4.so
sh scripts/package.sh "$2"
