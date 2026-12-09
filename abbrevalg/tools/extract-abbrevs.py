# python extract-abbrevs.py input.md

import re
import sys

def get_abbrev_pattern():

    # ЕСКД, ЦК КПСС, HTTP, REST API
    
    return r"(^|\s)([A-ZА-Я][A-ZА-Я]+(\s[A-ZА-Я][A-ZА-Я]+)*)"


def get_document_path():
    return sys.argv[1]


def load_document(document_path):
    file = open(document_path, encoding="utf-8")
    text = file.read()
    file.close()
    return text


def extract_abbrev_from_match(match):
    return match[1]


def extract_abbrevs(document_text):

    abbrev_list = []

    pattern = get_abbrev_pattern()

    matches = re.findall(pattern, document_text)

    for match in matches:

        abbrev = extract_abbrev_from_match(match)

        if abbrev not in abbrev_list:
            abbrev_list.append(abbrev)

    return abbrev_list


def save_abbrevs_to_file(abbrev_list, document_path):

    output_path = document_path + ".abbrevs.txt"
    
    file = open(output_path, "w", encoding="utf-8")
    
    for word in abbrev_list:
        file.write(word + "\n")

    file.close()


documentPath = get_document_path()
documentText = load_document(documentPath)
abbrevList = extract_abbrevs(documentText)
save_abbrevs_to_file(abbrevList, documentPath)