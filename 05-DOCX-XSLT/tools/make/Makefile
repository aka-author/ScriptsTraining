# Извлечение таблицы стадий работ из договора в формате DOCX
#
# make -C <my_root>/tools/make

# Абсолютный путь к корневой папке проекта
my_root := $(abspath $(dir $(lastword $(MAKEFILE_LIST)))/../..)

# Папки проекта
sources := $(my_root)/sources
out := $(my_root)/out
tools := $(my_root)/tools
tmp := $(my_root)/tmp

# Инструменты сборки
ifeq ($(OS),Windows_NT)
  unzip := c:/zip/unzip.exe
  saxon_jar := c:/Saxon/saxon9.jar
  ensure_dir = cmd /c if not exist "$(subst /,\,$1)" mkdir "$(subst /,\,$1)"
else
  unzip := unzip
  saxon_jar := /opt/saxon/saxon9.jar
  ensure_dir = mkdir -p "$1"
endif

# Входные и выходные файлы
contract_docx := $(sources)/PetTax_System_Development_Contract.docx
contract_xml := $(tmp)/word/document.xml
xsl := $(tools)/xsl/extract-phase-table.xsl
phases_md := $(out)/phases.md

# Распакуем из DOCX договора его XML
$(contract_xml): $(contract_docx)
	"$(unzip)" -o -q -DD "$(contract_docx)" word/document.xml -d "$(tmp)"

# Вытащим из договора таблицу со стадиями работ
$(phases_md): $(contract_xml) $(xsl)
	$(call ensure_dir,$(out))
	java -XX:-UsePerfData -jar "$(saxon_jar)" -s:"$(contract_xml)" -xsl:"$(xsl)" -o:"$(phases_md)"

.PHONY: all
all: $(phases_md)