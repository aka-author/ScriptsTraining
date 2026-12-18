@echo off
set my_root=%~dp0..
set make=C:\make\bin\make.exe
"%make%" -C "%my_root%\tools\make" %*
exit /b %ERRORLEVEL%