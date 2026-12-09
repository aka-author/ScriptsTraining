# Поиск сокращений в тексте документа в формате Markdown
#
# python extract-abbrevs.py input.md output.txt


import os
import re
import sys


def read_document_path():

    path = sys.argv[1]

    # Совет: Всегда работайте с абсолютными путями. Относительные
    # пути могут создавать путаницу, потому что сама программа или 
    #скрипт, который ее вызвал, может изменить текущую рабочую папку, 
    # и тогда относительный путь начнет указывать на деревню дедушки.
    # Поэтому делаем так: получили путь или имя файла -- сразу 
    # превращаем его в абсолютный путь. 

    input_document_absolute_path = os.path.abspath(path)

    return input_document_absolute_path


def read_output_path():

    path = sys.argv[2]
    output_file_absolute_path = os.path.abspath(path)
    return output_file_absolute_path


def load_document(document_path):

    file = open(document_path, encoding="utf-8")
    document_text = file.read()
    file.close()

    return document_text


def build_abbrev_pattern():

    # Какие могут быть сокращения: ЕСКД, ЦК КПСС, HTTP, REST API

    # Совет: Избегайте глобальных переменных. Если вам нужно глобальное 
    # значение, напишите функцию, которая его возвращает.

    # Противно, но нужно: регулярное выражение для поиска сокращений
    # В этом регулярном выражении есть три группы. Они обозначены 
    # круглыми скобками. За сокращение отвечает вторая группа.

    abbrev_pattern = r"(^|\s)([A-ZА-Я][A-ZА-Я]+(\s[A-ZА-Я][A-ZА-Я]+)*)"
 
    return abbrev_pattern


def extract_abbrev_from_match(match):

    # match -- это очередное найденное вхождение сокращения в текст.
    # Только оно придет не одно, а в контексте регулярного выражения.
    # Поскольку у нас в регулярном выражении три группы, среди 
    # которых за сокращение отвечает вторая, мы берем из кортежа
    # элемент с индексом 1. 

    abbrev = match[1]

    return abbrev


def extract_abbrevs(document_text):

    abbrev_list = []

    abbrev_pattern = build_abbrev_pattern()

    matches = re.findall(abbrev_pattern, document_text)

    # Настоящий питонист будет на этот цикл фыркать и говорить, 
    # что эту задачу можно решить намного более коротким кодом.
    # Так и есть, но мы сейчас не будем в это вдаваться ради
    # понятности. Посмотрите потом, что такое генераторы.
    # Программист или агент написали бы такой односторчник:
    # abbrev_list = list(dict.fromkeys(
    #     extract_abbrev_from_match(match) for match in matches))

    for match in matches:

        abbrev = extract_abbrev_from_match(match)

        if abbrev not in abbrev_list:
            abbrev_list.append(abbrev)

    return abbrev_list


def save_abbrevs_to_file(abbrev_list, output_path):

    # Кодировка символов! Помните о ней всегда! 
    # При запуске программы в консоли или в терминале
    # среды разработки вы никогда не знаете наверняка, 
    # какая она по умолчанию. А в файле, который вы 
    # пытаетесь обработать, она все-таки, скорее всего, 
    # UTF-8. Надо выставить ее явно, иначе весь текст
    # может крокозябрами пойти.  

    file = open(output_path, "w", encoding="utf-8")
    
    for abbrev in abbrev_list:

        # \n -- это символ перевода строки. Он нужен для того, 
        # чтобы каждое сокращение оказалось в отдельной строке.

        file.write(abbrev + "\n")

    file.close()



# Получим путь к входному документу
document_path = read_document_path()

# Получим путь к выходному файлу
output_path = read_output_path()

# Загрузим текст документа
document_text = load_document(document_path)

# Найдем сокращения в тексте документа
abbrev_list = extract_abbrevs(document_text)

# Запишем список сокращений в выходной файл
save_abbrevs_to_file(abbrev_list, output_path)