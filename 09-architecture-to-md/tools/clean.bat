@echo off
chcp 65001 >nul

rem Получаем корневой каталог проекта
set PROJECT_ROOT=%~dp0..

rem Удаляем временные и выходные каталоги
if exist "%PROJECT_ROOT%\tmp" rmdir /s /q "%PROJECT_ROOT%\tmp"
if exist "%PROJECT_ROOT%\out" rmdir /s /q "%PROJECT_ROOT%\out"

@echo Готово!
