#!/usr/bin/env bash

# Подстановка таблицы сокращений в документ
#
# Входные данные:
# - документ в формате Markdown со ссылкой на таблицу сокращений
#   вида [Сокращения](tz-nalog-domashniy-pitomets-abbrevs.md);
# - полная таблица сокращений.
# Выходные данные:
# - документ, в котором ссылка заменена таблицей только тех
#   сокращений, которые в нем встречаются.

# Абсолютный путь к корневой папке проекта
my_root=$(readlink -f "$(dirname "${BASH_SOURCE[0]}")/..")

# Путь к папке с контентом
content=$my_root/content

# Путь к папке с инструментами
tools=$my_root/tools

# Путь к временной папке
tmp=$my_root/tmp

# Путь к папке с результатом
out=$my_root/out

# Имя файла документа (без расширения)
doc_name=tz-nalog-domashniy-pitomets

# Создаем временную и результирующую папки, если их нет
mkdir -p "$tmp"
mkdir -p "$out"

# Найдем сокращения, которые встречаются в документе
python3 "$tools/py/extract-abbrevs.py" "$content/$doc_name.md" "$tmp/$doc_name-abbrevs.txt"

# Оставим в полной таблице только найденные сокращения
python3 "$tools/py/filter-abbrevs-table.py" "$tmp/$doc_name-abbrevs.txt" "$content/abbrevs.md" "$tmp/$doc_name-abbrevs.md"

# Заменим ссылку в документе таблицей сокращений
python3 "$tools/py/mdinclude.py" "$content/$doc_name.md" "$out/$doc_name.md" "$tmp"
