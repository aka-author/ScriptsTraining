@echo off

set my_root=%~dp0..

echo.
echo *******************************************************************
echo  Publishing %~nx1 to DOCX...
echo *******************************************************************
echo.

timeout /t 2 /nobreak >nul

goto :publish

:publish

set src=%~dpnx1

echo Publishing %src%

call "%my_root%\tools\pipeline\md2docx.bat" ^
   "%src%" ^
   "%my_root%\template\tz.docx" ^
   "%my_root%\docx"

:open

echo.
echo Displaying the DOCX in Microsoft Word...

start "C:\Program Files\Microsoft Office\root\Office16\WINWORD.EXE" "%my_root%\docx\%~n1.docx"

timeout /t 2 /nobreak >nul
echo Done.