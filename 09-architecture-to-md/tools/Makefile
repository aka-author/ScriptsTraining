.DEFAULT_GOAL := all

SHELL := cmd.exe
.SHELLFLAGS := /c

# ***************************
# Настраиваем пути в проекте
# ***************************

# Путь к инструментам проекта и корневой каталог проекта
TOOLS := $(dir $(abspath $(lastword $(MAKEFILE_LIST))))
ROOT  := $(TOOLS)..

# Путь к исходным файлам проекта
SRC := $(ROOT)/src
PROCESSES := $(SRC)/processes
PROC_WIN := $(subst /,\,$(PROCESSES))

# Путь к временным файлам проекта
TMP := $(ROOT)/tmp
IMG := $(TMP)/img

# Путь к выходным файлам проекта
OUT := $(ROOT)/out

# Путь к PlantUML
PLANTUML := C:/PlantUML/bin/plantuml.jar
# Путь к Saxon
SAXON := c:/Saxon/saxon9.jar
# Путь к XSLT стилю преобразования ArchiMate в Markdown
XSL := $(TOOLS)/xsl/am-to-md.xsl

# Путь к Pandoc и нашему шаблону для PDF
PANDOC := C:/Program Files/Pandoc/pandoc.exe
TEMPLATE := $(TOOLS)/tex/pdf-template.tex

# Pandoc ищет xelatex и rsvg-convert по имени в PATH
export PATH := C:/rsvg/bin:C:/tex/MiKTeX/miktex/bin/x64:$(PATH)

ARCH := $(SRC)/arch/EasyKYC.archimate
MD   := $(TMP)/archdesc.md
PDF  := $(OUT)/archdesc.pdf
TEX  := $(TMP)/input.tex

PANDOC_OPTS := --resource-path="$(IMG)" \
	--template="$(TEMPLATE)" \
	--toc \
	--number-sections \
	--shift-heading-level-by=-1 \
	-V lang=ru-RU \
	-V mainfont="Times New Roman"

.PHONY: all diagrams md pdf tex

# *****************************
# Создаем необходимые каталоги
# *****************************

$(TMP) $(OUT) $(IMG):
	@if not exist "$(subst /,\,$@)" mkdir "$(subst /,\,$@)"

# ********************************
# Формируем выходной PDF-документ
# ********************************

diagrams: | $(IMG)
	@echo Преобразуем диаграммы из PlantUML в SVG
	@chcp 1251 >nul
	@java -XX:-UsePerfData -jar "$(PLANTUML)" -charset UTF-8 -tsvg -o "$(subst /,\,$(IMG))" "$(PROC_WIN)\*.wsd"

$(MD): $(ARCH) $(XSL) | $(TMP)
	@echo Преобразуем архитектуру из ArchiMate в Markdown
	java -XX:-UsePerfData -jar "$(SAXON)" -s:"$(ARCH)" -xsl:"$(XSL)" -o:"$(MD)"

md: $(MD)

# archdesc.md в UTF-8; Pandoc читает вход в кодировке консоли
$(PDF): diagrams $(MD) $(TEMPLATE) | $(OUT)
	@echo Преобразуем Markdown в PDF
	@chcp 65001 >nul
# SVG -> PDF через rsvg-convert в Pandoc; -shell-escape не нужен (требует Inkscape)
	"$(PANDOC)" "$(MD)" \
	  $(PANDOC_OPTS) \
	  --pdf-engine=xelatex \
      --template="$(TEMPLATE)" \
	  --pdf-engine-opt=-interaction=nonstopmode \
	  --pdf-engine-opt=-quiet \
	  --pdf-engine-opt=-output-directory="$(TMP)" \
	  -o "$(PDF)"
	@chcp 1251 >nul

pdf: $(PDF)

$(TEX): diagrams $(MD) $(TEMPLATE) | $(TMP)
	@echo Преобразуем Markdown в LaTeX (в учебных целях)
	@chcp 65001 >nul
	"$(PANDOC)" "$(MD)" \
	  $(PANDOC_OPTS) \
	  -t latex \
	  -o "$(TEX)"
	@chcp 1251 >nul

tex: $(TEX)

all: $(PDF) $(TEX)
	@echo Готово!
