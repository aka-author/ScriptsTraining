@echo off

set project_root=%~dp0..

set src=%project_root%\src
set tmp=%project_root%\tmp
set out=%project_root%\out
set tools=%project_root%\tools

set xmllint=C:\libxml\bin\xmllint.exe
set saxon_jar=c:\Saxon\saxon9.jar

"%xmllint%" -schema "%tools%/xsd/zoo.xsd" --noout "%src%\zoo.xml" 2>"%tmp%\errors.txt" 

if errorlevel 1 (
  echo The Zoo is not valid!
  exit /b 1
)

echo The Zoo works fine!

java -XX:-UsePerfData -jar "%saxon_jar%" -s:"%src%\zoo.xml" -xsl:"%tools%\xsl\zoo.xsl" -o:"%out%\address-book.txt"


