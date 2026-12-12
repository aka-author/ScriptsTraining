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

    separator_pattern = r"^\|[-]+\|[-]+\|$"

    return separator_pattern


def is_table_separator_line(line):

    pattern = build_table_separator_pattern()

    match = re.match(pattern, line)
        
    return match is not None


def split_abbrev_table_lines(table_lines):

    header_lines = []
    abbrev_lines = []

    if len(table_lines) == 0:
        return header_lines, abbrev_lines

    line_index = 0

    while True:

        line = table_lines[line_index]
        header_lines.append(line)
        line_index = line_index + 1

        if is_table_separator_line(line) or line_index >= len(table_lines):
            break

    for line_index in range(line_index, len(table_lines)):

        line = table_lines[line_index]
        abbrev_lines.append(line)

    return header_lines, abbrev_lines


def build_first_cell_letter_pattern():

    pattern = r"^\|\s*\**\s*([^\W\d_]+)\s*\**\s*\|"

    return pattern


def extract_letter_substring_from_match(match):

    letter_substring = match[1]

    return letter_substring


def extract_letter_substring_from_first_cell(line):

    letter_substring = ""

    pattern = build_first_cell_letter_pattern()

    match = re.match(pattern, line)

    if match is not None:
        letter_substring = extract_letter_substring_from_match(match)

    return letter_substring


def filter_abbrev_lines(abbrev_lines, used_abbrevs):

    kept_lines = []

    for line in abbrev_lines:

        letter_substring = extract_letter_substring_from_first_cell(line)

        if letter_substring in used_abbrevs:
            kept_lines.append(line)

    return kept_lines


def save_abbrev_table(used_abbrev_table_path, header_lines, used_abbrev_lines):

    file = open(used_abbrev_table_path, "w", encoding="utf-8")

    for line in header_lines:
        file.write(line + "\n")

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

    used_abbrevs = load_used_abbrevs(used_abbrev_list_path)
    
    complete_abbrev_table_lines = load_lines(complete_abbrev_table_path)

    header_lines, abbrev_lines = split_abbrev_table_lines(complete_abbrev_table_lines)

    used_abbrev_lines = filter_abbrev_lines(abbrev_lines, used_abbrevs)

    save_abbrev_table(used_abbrev_table_path, header_lines, used_abbrev_lines)


main()