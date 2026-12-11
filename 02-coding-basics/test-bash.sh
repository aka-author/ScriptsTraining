#!/usr/bin/env bash

# Тестируем все скрипты в Linux / Bash

my_root=$(readlink -f "$(dirname "$0")")

tools=$my_root/tools
content=$my_root/content
output=$my_root/out

# Скрипт Bash

"$tools/merge-content.sh" "$content" "$output/poem-bash.txt"

if [ $? -ne 0 ]; then
  echo "Ошибка при выполнении merge-content.sh"
fi

# Скрипт Python

python3 "$tools/merge-content.py" "$content" "$output/poem-py.txt"

if [ $? -ne 0 ]; then
  echo "Ошибка при выполнении merge-content.py"
fi