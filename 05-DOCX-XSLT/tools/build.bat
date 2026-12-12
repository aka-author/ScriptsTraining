@echo off
set make=C:\make\bin\make.exe
set makefile=%~dp0make\Makefile
"%make%" -f "%makefile%" %*