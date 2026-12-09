# python filter-abbrevs-table.py <doc.md.abbrevs.txt> <abbrevs-table.md>
#
# Keeps the table header (everything up to and including the |---| row)
# and the data rows whose **abbrev** is listed in doc.md.abbrevs.txt.
# Writes doc.md.abbrevs.md.

import os
import sys


def read_abbrev_list_path():

    path = sys.argv[1]
    absolute_path = os.path.abspath(path)
    return absolute_path


def read_table_path():

    path = sys.argv[2]
    absolute_path = os.path.abspath(path)
    return absolute_path


def build_output_path(abbrev_list_path):

    suffix = ".abbrevs.txt"
    document_path = abbrev_list_path

    if abbrev_list_path.endswith(suffix):
        document_path = abbrev_list_path[0 : len(abbrev_list_path) - len(suffix)]

    output_path = document_path + ".abbrevs.md"
    return output_path


def load_lines(path):

    file = open(path, encoding="utf-8")
    text = file.read()
    file.close()

    lines = text.splitlines()
    return lines


def load_allowed_abbrevs(abbrev_list_path):

    lines = load_lines(abbrev_list_path)
    allowed = []

    for line in lines:
        allowed.append(line.strip())

    return allowed


def is_separator_row(line):

    separator = False

    if line.startswith("|") and "---" in line:
        separator = True

    return separator


def extract_header_lines(table_lines):

    header = []

    for line in table_lines:
        header.append(line)

        if is_separator_row(line):
            break

    return header


def extract_data_lines(table_lines, header_lines):

    start = len(header_lines)
    data = table_lines[start:]
    return data


def extract_abbrev_from_row(line):

    abbrev = None

    first = line.find("**")
    second = line.find("**", first + 2)

    if first >= 0 and second >= 0:
        abbrev = line[first + 2 : second].strip()

    return abbrev


def filter_data_lines(data_lines, allowed_abbrevs):

    kept = []

    for line in data_lines:

        abbrev = extract_abbrev_from_row(line)

        if abbrev in allowed_abbrevs:
            kept.append(line)

    return kept


def save_table(output_path, header_lines, data_lines):

    file = open(output_path, "w", encoding="utf-8")

    for line in header_lines:
        file.write(line + "\n")

    for line in data_lines:
        file.write(line + "\n")

    file.close()


abbrev_list_path = read_abbrev_list_path()
table_path = read_table_path()
output_path = build_output_path(abbrev_list_path)

allowed_abbrevs = load_allowed_abbrevs(abbrev_list_path)
table_lines = load_lines(table_path)

header_lines = extract_header_lines(table_lines)
data_lines = extract_data_lines(table_lines, header_lines)
filtered_lines = filter_data_lines(data_lines, allowed_abbrevs)

save_table(output_path, header_lines, filtered_lines)
