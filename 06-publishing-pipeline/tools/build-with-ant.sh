#!/usr/bin/env bash

my_root=$(readlink -f "$(dirname "${BASH_SOURCE[0]}")/..")

ant -f "$my_root/tools/ant/build.xml" "$@"
