# Удаляет из таблицы сокращений лишние строки 
#
# python filter-abbrevs-table.py doc-abbrevs.txt complete-abbrevs-table.md used-abbrevs-table.md


import os
import re
import sys


def read_used_abbrev_list_path():

    path = sys.argv[1]
    absolute_path = os.path.abspath(path)

    return absolute_path


def read_complete_abbrev_table_path():

    path = sys.argv[2]
    absolute_path = os.path.abspath(path)

    return absolute_path


def read_used_abbrev_table_path():

    path = sys.argv[3]
    absolute_path = os.path.abspath(path)

    return absolute_path


def load_lines(path):

    file = open(path, encoding="utf-8")
    text = file.read()
    file.close()

    lines = text.splitlines()

    return lines


def load_used_abbrevs(used_abbrev_list_path):

    lines = load_lines(used_abbrev_list_path)
    used_abbrevs = []

    for line in lines:

        abbrev = line.strip()

        if abbrev != "":
            used_abbrevs.append(abbrev)

    return used_abbrevs


def build_table_separator_pattern():

    # Шаблон для распознавания разделительной строки таблицы
    pattern = r"^\|[-]+\|[-]+\|$"

    return pattern


def is_table_separator_line(line):

    pattern = build_table_separator_pattern()

    match = re.match(pattern, line)
        
    return match is not None


def split_abbrev_table_lines(table_lines):

    header_lines = []
    abbrev_lines = []

    # Если в таблице нет строк, заканчиваем сразу
    if len(table_lines) == 0:
        return header_lines, abbrev_lines

    line_index = 0

    # Считываем заголовочные строки таблицы
    while True:

        line = table_lines[line_index]
        
        header_lines.append(line)

        line_index = line_index + 1

        # Наткнулись на разделитель или конец таблицы -- выскочили из цикла
        if is_table_separator_line(line) or line_index >= len(table_lines):
            break

    # Идем до конца таблицы, считываем строки с сокращениями
    for line_index in range(line_index, len(table_lines)):

        abbrev_lines.append(table_lines[line_index])

    return header_lines, abbrev_lines


def build_first_cell_letter_pattern():

    # Шаблон для извлечения буквенной части из первой ячейки строки
    pattern = r"^\|\s*\**\s*([^\W\d_]+)\s*\**\s*\|"

    return pattern


def extract_letter_substring_from_match(match):

    letter_substring = match[1]

    return letter_substring


def extract_letter_substring_from_first_cell(line):

    letter_substring = ""

    first_cell_letter_pattern = build_first_cell_letter_pattern()

    match = re.match(first_cell_letter_pattern, line)

    if match is not None:
        letter_substring = extract_letter_substring_from_match(match)

    return letter_substring


def build_second_cell_pattern():

    # Шаблон для извлечения текста второй ячейки строки (расшифровки)
    pattern = r"^\|[^|]*\|([^|]*)\|"

    return pattern


def extract_expansion_from_second_cell(line):

    expansion = ""

    second_cell_pattern = build_second_cell_pattern()

    match = re.match(second_cell_pattern, line)

    if match is not None:
        # Убираем пробелы вокруг текста расшифровки
        expansion = match[1].strip()

    return expansion


def filter_abbrev_lines(abbrev_lines, used_abbrevs):

    # Список строк с сокращениями, которые мы оставляем в таблице    
    kept_abbrev_lines = []

    for line in abbrev_lines:

        # Извлекаем буквенную часть из первой ячейки строки
        letter_substring = extract_letter_substring_from_first_cell(line)

        # Извлекаем расшифровку из второй ячейки строки
        expansion = extract_expansion_from_second_cell(line)

        # Строку с пустой расшифровкой выбрасываем
        if expansion == "":
            continue

        # Если такое сокращение есть в документе, то оставляем строку
        if letter_substring in used_abbrevs:
            kept_abbrev_lines.append(line)

    return kept_abbrev_lines


def save_abbrev_table(used_abbrev_table_path, header_lines, used_abbrev_lines):

    # Открываем файл для записи
    file = open(used_abbrev_table_path, "w", encoding="utf-8")

    # Записываем заголовочные строки
    for line in header_lines:
        file.write(line + "\n")

    # Записываем строки сокращений
    for line in used_abbrev_lines:
        file.write(line + "\n")

    file.close()


def main():

    used_abbrev_list_path = read_used_abbrev_list_path()

    if not os.path.isfile(used_abbrev_list_path):
        print("Ошибка: список используемых сокращений не найден.")
        sys.exit(1)

    complete_abbrev_table_path = read_complete_abbrev_table_path()

    if not os.path.isfile(complete_abbrev_table_path):
        print("Ошибка: полная таблица сокращений не найдена.")
        sys.exit(1)

    used_abbrev_table_path = read_used_abbrev_table_path()

    if used_abbrev_table_path == "":
        print("Ошибка: не указан выходной файл.")
        sys.exit(1)

    # Загружаем список сокращений, которые используются в документе
    used_abbrevs = load_used_abbrevs(used_abbrev_list_path)
    
    # Загружаем строки полной таблицы сокращений
    complete_abbrev_table_lines = load_lines(complete_abbrev_table_path)

    # Разделяем строки таблицы сокращений на заголовочные и сокращения
    header_lines, abbrev_lines = split_abbrev_table_lines(complete_abbrev_table_lines)

    # Фильтруем строки таблицы сокращений
    used_abbrev_lines = filter_abbrev_lines(abbrev_lines, used_abbrevs)

    # Сохраняем отфильтрованную таблицу сокращений
    save_abbrev_table(used_abbrev_table_path, header_lines, used_abbrev_lines)


main()