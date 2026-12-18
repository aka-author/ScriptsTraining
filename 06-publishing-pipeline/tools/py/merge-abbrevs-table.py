# Дополнение таблицы сокращений по объединенным спискам из файлов
#
# python merge-abbrevs-table.py complete-abbrevs-table.md glob-pattern [output-table.md]
#
# glob-pattern -- маска имен файлов со списками сокращений,
# например tmp/*-abbrevs.txt
#
# Если output-table.md не указан, перезаписывается complete-abbrevs-table.md
#
# Программа собирает сокращения из нескольких текстовых списков
# (по одному на документ), добавляет в полную таблицу те,
# которых там еще нет, и сортирует строки по колонке «Сокращение».
# Расшифровки у уже существующих строк не меняются.
# Разбор строк таблицы устроен так же, как в filter-abbrevs-table.py.
#
# Код выхода: 0 — новых строк нет; 2 — в таблицу добавлена хотя бы одна строка.


import glob
import os
import re
import sys


def read_complete_abbrev_table_path():

    # Первый аргумент -- путь к полной таблице сокращений (abbrevs.md)
    path = sys.argv[1]

    # Совет: работаем с абсолютным путем, как в остальных скриптах пайплайна.
    absolute_path = os.path.abspath(path)

    return absolute_path


def read_abbrev_list_glob_pattern():

    # Второй аргумент -- маска файлов со списками сокращений
    pattern = sys.argv[2]
    absolute_pattern = os.path.abspath(pattern)

    return absolute_pattern


def read_output_abbrev_table_path(complete_abbrev_table_path):

    # Третий аргумент необязателен: без него перезаписываем исходную таблицу.
    if len(sys.argv) < 4:
        return complete_abbrev_table_path

    path = sys.argv[3]
    absolute_path = os.path.abspath(path)

    return absolute_path


def load_lines(path):

    # Читаем весь текст файла в кодировке UTF-8
    file = open(path, encoding="utf-8")
    text = file.read()
    file.close()

    # Делим текст на строки без символов перевода строки в конце
    lines = text.splitlines()

    return lines


def load_abbrevs_from_list_file(list_file_path):

    lines = load_lines(list_file_path)
    abbrevs = []

    for line in lines:

        # В списке одна строка -- одно сокращение
        abbrev = line.strip()

        if abbrev != "":
            abbrevs.append(abbrev)

    return abbrevs


def collect_abbrev_list_paths(glob_pattern):

    # glob.glob находит все файлы, чьи пути подходят под маску.
    list_paths = glob.glob(glob_pattern)

    return list_paths


def merge_abbrevs_from_list_files(list_paths):

    # Единый список сокращений без повторов.
    # Порядок здесь не важен:
    # строки таблицы сортируются позже, в sort_abbrev_lines.
    merged_abbrevs = []

    for list_path in list_paths:

        abbrevs = load_abbrevs_from_list_file(list_path)

        for abbrev in abbrevs:

            # Каждое сокращение учитываем один раз
            if abbrev not in merged_abbrevs:
                merged_abbrevs.append(abbrev)

    return merged_abbrevs


def build_document_abbrev_pattern():

    # Тот же шаблон, что в extract-abbrevs.py, для текста расшифровок
    pattern = r"(^|[\s\*\(\[])([A-ZА-Я][A-ZА-Я]+)"

    return pattern


def extract_abbrev_from_document_match(match):

    abbrev = match[2]

    return abbrev


def extract_abbrevs_from_document_text(document_text):

    abbrev_list = []

    abbrev_pattern = build_document_abbrev_pattern()

    matches = re.finditer(abbrev_pattern, document_text)

    for match in matches:

        abbrev = extract_abbrev_from_document_match(match)

        if abbrev not in abbrev_list:
            abbrev_list.append(abbrev)

    return abbrev_list


def build_second_cell_pattern():

    pattern = r"^\|[^|]*\|([^|]*)\|"

    return pattern


def extract_expansion_from_second_cell(line):

    expansion = ""

    second_cell_pattern = build_second_cell_pattern()

    match = re.match(second_cell_pattern, line)

    if match is not None:
        expansion = match[1].strip()

    return expansion


def merge_abbrevs_from_expansion_cells(abbrev_lines, merged_abbrevs):

    abbrevs_in_table = load_abbrevs_from_table_rows(abbrev_lines)

    for line in abbrev_lines:

        expansion = extract_expansion_from_second_cell(line)

        if expansion == "":
            continue

        abbrevs_in_expansion = extract_abbrevs_from_document_text(expansion)

        for abbrev in abbrevs_in_expansion:

            if abbrev not in abbrevs_in_table and abbrev not in merged_abbrevs:
                merged_abbrevs.append(abbrev)

    return merged_abbrevs


def build_table_separator_pattern():

    # Шаблон для распознавания разделительной строки таблицы
    pattern = r"^\|[-]+\|[-]+\|$"

    return pattern


def is_table_separator_line(line):

    pattern = build_table_separator_pattern()

    # Сравниваем строку с шаблоном разделителя (строка из дефисов)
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

    # За сокращение отвечает первая захватывающая группа в шаблоне
    letter_substring = match[1]

    return letter_substring


def extract_letter_substring_from_first_cell(line):

    letter_substring = ""

    first_cell_letter_pattern = build_first_cell_letter_pattern()

    match = re.match(first_cell_letter_pattern, line)

    if match is not None:
        letter_substring = extract_letter_substring_from_match(match)

    return letter_substring


def load_abbrevs_from_table_rows(abbrev_lines):

    # Собираем сокращения, которые уже есть в таблице (по первой колонке)
    abbrevs_in_table = []

    for line in abbrev_lines:

        abbrev = extract_letter_substring_from_first_cell(line)

        if abbrev != "" and abbrev not in abbrevs_in_table:
            abbrevs_in_table.append(abbrev)

    return abbrevs_in_table


def build_new_abbrev_table_line(abbrev):

    # Новая строка без расшифровки;
    # ее позже может дополнить агент или автор вручную.
    line = "| **" + abbrev + "** | |"

    return line


def append_missing_abbrev_lines(abbrev_lines, merged_abbrevs):

    abbrevs_in_table = load_abbrevs_from_table_rows(abbrev_lines)

    result_lines = []

    added_count = 0

    # Сначала переносим все существующие строки таблицы без изменений
    for line in abbrev_lines:
        result_lines.append(line)

    for abbrev in merged_abbrevs:

        # Добавляем строку только для сокращения, которого еще нет в таблице.
        # Новая строка попадает в конец;
        # на место по алфавиту ее поставит sort_abbrev_lines.
        if abbrev not in abbrevs_in_table:
            new_line = build_new_abbrev_table_line(abbrev)
            result_lines.append(new_line)
            added_count = added_count + 1

    return result_lines, added_count


def abbrev_sort_key_from_line(line):

    # Эту функцию вызывает sorted() в sort_abbrev_lines --
    # по одному разу для каждой строки таблицы.
    # Она возвращает сокращение из первой ячейки:
    # для «| **ТЗ** | Техническое задание |» это «ТЗ».
    # sorted() сравнивает между собой эти сокращения,
    # а не строки таблицы целиком.
    # Если сокращение в строке не найдено, возвращается пустая строка --
    # такая строка встанет первой.
    abbrev = extract_letter_substring_from_first_cell(line)

    return abbrev


def sort_abbrev_lines(abbrev_lines):

    # Здесь выполняется сортировка строк таблицы.
    # sorted() возвращает новый список строк, упорядоченный по возрастанию.
    # Параметр key говорит, по чему сравнивать:
    # sorted() вызывает abbrev_sort_key_from_line для каждой строки
    # и упорядочивает строки по полученным сокращениям.
    # Сокращения сравниваются посимвольно по кодам Unicode:
    # латиница раньше кириллицы, прописные буквы раньше строчных.
    sorted_lines = sorted(abbrev_lines, key=abbrev_sort_key_from_line)

    return sorted_lines


def save_abbrev_table(output_path, header_lines, abbrev_lines):

    # Кодировка UTF-8 задается явно,
    # как в extract-abbrevs.py и filter-abbrevs-table.py.
    file = open(output_path, "w", encoding="utf-8")

    # Записываем заголовочные строки
    for line in header_lines:
        file.write(line + "\n")

    # Записываем строки сокращений
    for line in abbrev_lines:
        file.write(line + "\n")

    file.close()


def main():

    complete_abbrev_table_path = read_complete_abbrev_table_path()

    if not os.path.isfile(complete_abbrev_table_path):
        print("Ошибка: таблица сокращений не найдена.")
        sys.exit(1)

    glob_pattern = read_abbrev_list_glob_pattern()

    if glob_pattern == "":
        print("Ошибка: не указана маска файлов со списками сокращений.")
        sys.exit(1)

    output_abbrev_table_path = read_output_abbrev_table_path(complete_abbrev_table_path)

    # Находим все файлы со списками сокращений по маске
    list_paths = collect_abbrev_list_paths(glob_pattern)

    # Собираем единый список сокращений по всем найденным файлам
    merged_abbrevs = merge_abbrevs_from_list_files(list_paths)

    # Загружаем строки полной таблицы сокращений
    complete_abbrev_table_lines = load_lines(complete_abbrev_table_path)

    # Разделяем строки таблицы на заголовочные и сокращения
    header_lines, abbrev_lines = split_abbrev_table_lines(complete_abbrev_table_lines)

    # Сокращения из текста расшифровок, для которых еще нет строки в таблице
    merged_abbrevs = merge_abbrevs_from_expansion_cells(abbrev_lines, merged_abbrevs)

    # Добавляем в таблицу строки для сокращений, которых в ней еще не было
    result_abbrev_lines, added_count = append_missing_abbrev_lines(abbrev_lines, merged_abbrevs)

    # Сортируем строки таблицы по алфавиту сокращений из первой колонки
    # (см. sort_abbrev_lines)
    sorted_abbrev_lines = sort_abbrev_lines(result_abbrev_lines)

    # Сохраняем обновленную таблицу сокращений
    save_abbrev_table(output_abbrev_table_path, header_lines, sorted_abbrev_lines)

    if added_count > 0:
        sys.exit(2)


# Запускаем программу
main()