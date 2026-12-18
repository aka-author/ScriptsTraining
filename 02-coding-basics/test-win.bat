@echo off

rem Тестируем все скрипты в Windows

set my_root=%~dp0

set tools=%my_root%\tools
set content=%my_root%\content
set output=%my_root%\out

rem Bat-файл

call "%tools%\merge-content.bat" "%content%" "%output%\poem-bat.txt"

if errorlevel 1 (
    echo Ошибка при выполнении merge-content.bat
)

rem Скрипт VBS для Windows Script Host

cscript "%tools%\merge-content.vbs" "%content%" "%output%\poem-vbs.txt"

if errorlevel 1 (
    echo Ошибка при выполнении merge-content.vbs
)   

rem Скрипт Python

python "%tools%\merge-content.py" "%content%" "%output%\poem-py.txt"

if errorlevel 1 (
    echo Ошибка при выполнении merge-content.py
)

