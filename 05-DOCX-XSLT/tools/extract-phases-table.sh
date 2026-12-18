#!/usr/bin/env bash

my_root=$(readlink -f "$(dirname "${BASH_SOURCE[0]}")/..")

make -C "$my_root/tools/make" "$@"