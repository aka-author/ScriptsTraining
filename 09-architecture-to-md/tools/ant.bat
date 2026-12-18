@echo off
chcp 65001 >nul
set "ANT_OPTS=-Dfile.encoding=UTF-8 -Dsun.stdout.encoding=UTF-8 -Dsun.stderr.encoding=UTF-8"

rem Сборка через ant (цель all, как build.bat)
"C:\Ant\apache-ant-1.10.17\bin\ant.bat" -f "%~dp0build.xml" all
