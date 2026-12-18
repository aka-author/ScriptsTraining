@echo off
chcp 1251 >nul

C:\make\bin\make.exe -C "%~dp0." pdf
