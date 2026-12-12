#!/usr/bin/env bash

my_root=$(readlink -f "$(dirname "${BASH_SOURCE[0]}")/..")

rm -rf "$my_root/tmp" "$my_root/out"