@echo off

rem Простейший скрипт публикации документа
rem 
rem Наша задача -- просто опубликовать что-нибудь с помощью скрипта.
rem Тем не менее, даже такой скрипт может быть полезен, если вы
rem часть публикуем эти материалы, или у нас больше таких материалов.
rem
rem Входные данные:
rem - техническое задание в формате Markdown;
rem - две диаграммы в PlantUML.
rem Выходные данные:
rem - техническое задание в формате HTML
rem - обе диаграммы в формате SVG

rem Путь к конвертеру Markdown в HTML
set pandoc=c:\Program Files\Pandoc\pandoc.exe

rem Путь к Java
set java=java

rem Путь к PlantUML
set plant_uml_jar=C:\PlantUML\bin\plantuml.jar

rem Абсолютный путь к корневой папке проекта

rem Дальше мы будем использовать этот путь в качестве основы
rem для всех остальных путей. Они тоже получатся абсолютными.
rem Абсолютные пути удобны, потому что они не зависят от текущей
rem рабочей папки, которая при определенных условиях может
rem измениться, а мы как разработчики на это не рассчитываем.
rem Поэтому использование относительных путей может привести к
rem трудно диагностируемым ошибкам. А с такой техникой мы сразу
rem получаем абсолютный корень и крепко за него держимся.
rem Дальше мы будем применять этот прием постоянно.

set my_root=%~dp0..

rem Путь к папке с контентом
set content=%my_root%\content

rem Путь к исходному документу
set src_document=%content%\opz-25-nalog-domashniy-pitomets.md

rem Параметр заголовка документа для HTML (элемент title)
set doc_title=Разработка (доработка) прикладного программного обеспечения МАПитом для автоматизации процесса «Налог на домашнего питомца». Описание постановки задачи

rem Путь к папке, в которую мы записываем результаты
set out=%my_root%\out
if not exist "%out%" mkdir "%out%"

rem Таблица стилей для HTML
set css=%my_root%\css\techdoc.css
set css_out=%out%\css\techdoc.css
if not exist "%out%\css" mkdir "%out%\css"
copy /Y "%css%" "%css_out%"

rem Публикуем документ из Markdown в HTML
set html_out=%out%\opz-25-nalog-domashniy-pitomets.html
"%pandoc%" "%src_document%" -o "%html_out%" --standalone --css=css/techdoc.css --metadata title="%doc_title%"

rem Публикуем диаграммы PlantUML в SVG
"%java%" -jar "%plant_uml_jar%" -charset UTF-8 -tsvg -o "%out%\img" "%content%\img\*.puml"