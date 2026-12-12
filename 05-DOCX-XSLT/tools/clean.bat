@echo off
set my_root=%~dp0..
set tmp=%my_root%\tmp
set out=%my_root%\out
rd /s /q "%tmp%"
rd /s /q "%out%"