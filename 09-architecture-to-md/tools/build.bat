@echo off
chcp 1251 >nul


rem ***************************
rem Настраиваем пути в проекте
rem ***************************

rem Получаем корневой каталог проекта
set PROJECT_ROOT=%~dp0..

rem Путь к исходным файлам проекта
set SRC=%PROJECT_ROOT%\src

rem Путь к временным файлам проекта
set TMP=%PROJECT_ROOT%\tmp

rem Путь к выходным файлам проекта
set OUT=%PROJECT_ROOT%\out

rem Путь к инструментам проекта
set TOOLS=%PROJECT_ROOT%\tools

rem Путь к PlantUML
set PLANTUML_JAR=C:\PlantUML\bin\plantuml.jar

rem Путь к Saxon
set SAXON_JAR=c:\Saxon\saxon9.jar

rem Путь к XSLT стилю преобразования ArchiMate в Markdown
set AM_TO_MD_XSL=%TOOLS%\xsl\am-to-md.xsl

rem Путь к Pandoc и нашему шаблону для PDF
set PANDOC_EXE=c:\Program Files\Pandoc\pandoc.exe
set PDF_TEMPLATE=%TOOLS%\tex\pdf-template.tex

rem Pandoc ищет xelatex и rsvg-convert по имени в PATH
set PATH=C:\rsvg\bin;C:\tex\MiKTeX\miktex\bin\x64;%PATH%


rem *****************************
rem Создаем необходимые каталоги
rem *****************************

if not exist "%OUT%" mkdir "%OUT%"
if not exist "%TMP%\img" mkdir "%TMP%\img"


rem ********************************
rem Формируем выходной PDF-документ
rem ********************************

echo Преобразуем диаграммы из PlantUML в SVG
java -XX:-UsePerfData -jar "%PLANTUML_JAR%" -charset UTF-8 -tsvg -o "%TMP%\img" "%SRC%\processes\*.wsd"

echo Преобразуем архитектуру из ArchiMate в Markdown
java -XX:-UsePerfData -jar "%SAXON_JAR%" -s:"%SRC%\arch\EasyKYC.archimate" -xsl:"%AM_TO_MD_XSL%" -o:"%TMP%\archdesc.md"

rem archdesc.md в UTF-8; Pandoc читает вход в кодировке консоли

echo Преобразуем Markdown в PDF
chcp 65001 >nul

rem SVG -> PDF через rsvg-convert в Pandoc; -shell-escape не нужен (требует Inkscape)
"%PANDOC_EXE%" "%TMP%\archdesc.md" ^
  --resource-path="%TMP%\img" ^
  --template="%PDF_TEMPLATE%" ^
  --pdf-engine=xelatex ^
  --pdf-engine-opt=-interaction=nonstopmode ^
  --pdf-engine-opt=-quiet ^
  --pdf-engine-opt=-output-directory="%TMP%" ^
  --toc ^
  --number-sections ^
  --shift-heading-level-by=-1 ^
  -V lang=ru-RU ^
  -V mainfont="Times New Roman" ^
  -o "%OUT%\archdesc.pdf"
if errorlevel 1 exit /b 1

chcp 1251 >nul

echo Преобразуем Markdown в LaTeX (в учебных целях)
chcp 65001 >nul

"%PANDOC_EXE%" "%TMP%\archdesc.md" ^
  --resource-path="%TMP%\img" ^
  --template="%PDF_TEMPLATE%" ^
  -t latex ^
  --toc ^
  --number-sections ^
  --shift-heading-level-by=-1 ^
  -V lang=ru-RU ^
  -V mainfont="Times New Roman" ^
  -o "%TMP%\input.tex"
chcp 1251 >nul

@echo Готово!
