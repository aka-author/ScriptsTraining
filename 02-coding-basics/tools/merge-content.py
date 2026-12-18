#!/usr/bin/env python3

# Сцепим содержимое всех файлов в папке в один файл.

# Импортируем стандартные питоновские модули
import os
import sys
from datetime import datetime
from pathlib import Path

# Переключаем кодировку консоли на UTF-8
os.environ["LC_ALL"] = "C.UTF-8"

# Абсолютный путь к папке, в которой лежит исполняемый файл скрипта
script_dir = Path(__file__).resolve().parent

# Абсолютный путь к папке на один уровень выше папки скрипта
my_root = script_dir.parent

# Получаем аргументы командной строки
arg_input = sys.argv[1]
arg_output = sys.argv[2]

# Получаем абсолютный путь к входной папке
input_dir = Path(arg_input).resolve()

# Получаем абсолютный путь к выходному файлу
output_file_path = Path(arg_output).resolve()

# Составляем путь к лог-файлу
log_file_path = my_root / "logs" / "merge-content-py.log"

# Выводим информацию о том, что будем делать
print(f"Сцепим файлы из папки {arg_input} в файл {arg_output}.\n")

# Выводим дату и время начала прогона в лог-файл
log_file = open(log_file_path, "a", encoding="utf-8")
log_file.write(f"{datetime.now()}\n")

# Проверяем, что входная папка существует
if not input_dir.is_dir():

    # Выводим сообщение об ошибке
    print(f"Ошибка: входная папка не найдена: {input_dir}.")
    
    # Завершаем скрипт с кодом ошибки 1
    sys.exit(1)

# Проверяем, что выходной файл не существует
if output_file_path.exists():
    print(f"Ошибка: выходной файл уже существует: {output_file_path}.")
    sys.exit(2)

output_file = open(output_file_path, "a", encoding="utf-8")

# Перебираем все файлы во входной папке
for source_file_path in input_dir.iterdir():

    # Печатаем имя текущего файла
    print(f"Читаем файл: {source_file_path.name}.")

    # Открываем текущий файл для чтения
    source_file = open(source_file_path, encoding="utf-8")

    # Дописываем его содержимое в выходной файл
    output_file.write(source_file.read())
    
    # Закрываем текущий файл
    source_file.close()

    # Добавляем в выходной файл перевод строки
    output_file.write("\n")

    # Отчитываемся в лог-файл
    log_file.write(f'"{source_file_path}" -> "{output_file_path}"\n')

# Закрываем выходной файл и лог-файл
output_file.close()
log_file.close()

# Завершаем скрипт с кодом ошибки 0 (успешно)
sys.exit(0)