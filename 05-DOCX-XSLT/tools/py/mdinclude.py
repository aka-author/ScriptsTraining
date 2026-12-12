# Подстановка в Markdown содержимого файлов по ссылкам [текст](файл.md)
#
# python mdinclude.py document.md

import os
import re
import sys


def read_document_path():

    path = sys.argv[1]
    document_absolute_path = os.path.abspath(path)

    return document_absolute_path


def load_document(document_path):

    file = open(document_path, encoding="utf-8")
    document_text = file.read()
    file.close()

    return document_text


def save_document(document_path, document_text):

    file = open(document_path, "w", encoding="utf-8")
    file.write(document_text)
    file.close()


def build_md_link_pattern():

    link_pattern = r"\[[^\]]*\]\(([^)]+\.md)\)"

    return link_pattern


def expand_includes(document_text, base_dir):

    link_pattern = build_md_link_pattern()

    expanded_parts = []
    last_end = 0

    for match in re.finditer(link_pattern, document_text):

        expanded_parts.append(document_text[last_end:match.start()])

        included_name = match.group(1)
        included_path = os.path.abspath(os.path.join(base_dir, included_name))
        included_base_dir = os.path.dirname(included_path)
        included_text = load_document(included_path)
        expanded_parts.append(expand_includes(included_text, included_base_dir))

        last_end = match.end()

    expanded_parts.append(document_text[last_end:])

    return "".join(expanded_parts)


def main():

    document_path = read_document_path()
    document_text = load_document(document_path)
    base_dir = os.path.dirname(document_path)
    expanded_text = expand_includes(document_text, base_dir)
    save_document(document_path, expanded_text)


# Запускаем программу

main()