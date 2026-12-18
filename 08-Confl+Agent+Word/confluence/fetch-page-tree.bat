@echo off
setlocal
cd /d "%~dp0"
if "%~1"=="" (
  echo Usage: fetch-page-tree.bat PAGE_ID
  echo    or: fetch-page-tree.bat URL "https://.../pages/425985"
  exit /b 1
)
set ARG=%~1
echo %ARG%| findstr /r "^[0-9][0-9]*$" >nul
if %errorlevel%==0 (
  python "%~dp0fetch-page-tree.py" --page-id %ARG%
) else (
  python "%~dp0fetch-page-tree.py" --url "%ARG%"
)
exit /b %errorlevel%
