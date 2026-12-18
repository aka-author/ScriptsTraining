#!/usr/bin/env bash
input_dir=$(realpath "$1")
export LC_ALL=C.UTF-8
for f in "$input_dir"/*; do
  basename "$f"
done