@echo off
set input_dir=%~f1
for /f "delims=" %%f in ('dir /b /a-d /on "%input_dir%"') do (
    echo %%f
)