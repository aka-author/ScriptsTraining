@echo off

rem Подстановка таблицы сокращений в документ
rem
rem Входные данные:
rem - документ в формате Markdown со ссылкой на таблицу сокращений
rem   вида [Сокращения](tz-nalog-domashniy-pitomets-abbrevs.md);
rem - полная таблица сокращений.
rem Выходные данные:
rem - документ, в котором ссылка заменена таблицей только тех
rem   сокращений, которые в нем встречаются.

rem Абсолютный путь к корневой папке проекта
set my_root=%~dp0..

rem Путь к папке с контентом
set content=%my_root%\content

rem Путь к папке с инструментами
set tools=%my_root%\tools

rem Путь к временной папке
set tmp=%my_root%\tmp

rem Путь к папке с результатом
set out=%my_root%\out

rem Имя файла документа (без расширения)
set doc_name=tz-nalog-domashniy-pitomets

rem Создаем временную и результирующую папки, если их нет
if not exist "%tmp%" mkdir "%tmp%"
if not exist "%out%" mkdir "%out%"

rem Найдем сокращения, которые встречаются в документе
python "%tools%\py\extract-abbrevs.py" "%content%\%doc_name%.md" "%tmp%\%doc_name%-abbrevs.txt"

rem Оставим в полной таблице только найденные сокращения
python "%tools%\py\filter-abbrevs-table.py" "%tmp%\%doc_name%-abbrevs.txt" "%content%\abbrevs.md" "%tmp%\%doc_name%-abbrevs.md"

rem Заменим ссылку в документе таблицей сокращений
python "%tools%\py\mdinclude.py" "%content%\%doc_name%.md" "%out%\%doc_name%.md" "%tmp%"
