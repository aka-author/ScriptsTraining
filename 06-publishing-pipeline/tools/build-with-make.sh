#!/usr/bin/env bash

my_root=$(readlink -f "$(dirname "${BASH_SOURCE[0]}")/..")

make -f "$my_root/tools/make/Makefile" "$@"
