#!/usr/bin/env bash

# Проверка zoo.xml по XSD и преобразование через XSLT (Saxon).

export LC_ALL=C.UTF-8

my_root=$(readlink -f "$(dirname "${BASH_SOURCE[0]}")/..")

src=$my_root/src
tmp=$my_root/tmp
out=$my_root/out
tools=$my_root/tools

xmllint_bin=xmllint
saxon_jar=/opt/saxon/saxon9.jar

mkdir -p "$tmp"
mkdir -p "$out"

if ! "$xmllint_bin" --schema "$tools/xsd/zoo.xsd" --noout "$src/zoo.xml" 2>"$tmp/errors.txt"; then
  echo "The Zoo is not valid!"
  exit 1
fi

echo "The Zoo works fine!"

java -XX:-UsePerfData -jar "$saxon_jar" -s:"$src/zoo.xml" -xsl:"$tools/xsl/zoo.xsl" -o:"$out/address-book.txt"