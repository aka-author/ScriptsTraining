@echo off
set ant=C:\Ant\apache-ant-1.10.17\bin\ant.bat
set buildfile=%~dp0ant\build.xml
"%ant%" -f "%buildfile%" %*