# Налог на домашних питомцев.
# Сборка комплекта документов проекта.
# Главный Makefile.

# Включаем файл конфигурации (пути к основным папкам и программам).
include $(dir $(lastword $(MAKEFILE_LIST)))cfg.mk

# Включаем сборку технического задания.
include $(dir $(lastword $(MAKEFILE_LIST)))tz.mk

# Пути к скомпонованным документам Markdown.
# Скомпонованные -- это те, в которые уже вставлены сокращения и др.
# Пока в списке только техническое задание.
composed_document_paths := $(tz_complete_path)

# Цель компонует все документы проекта и сохраняет их в tmp.
.PHONY: compose-documents
compose-documents: $(composed_document_paths)

# Включаем компоновку таблицы сокращений.
# В таблицу сокращений надо добавить все сокращения из всех 
# документов проекта и указать их расшифровки.
include $(dir $(lastword $(MAKEFILE_LIST)))update-abbrev-table.mk

# Цель преобразует диаграммы PlantUML в формат SVG.
.PHONY: plantuml_img
plantuml_img:
	$(call ensure_dir,$(tmp_img))
	"$(java)" -jar "$(plantuml_jar)" -charset UTF-8 -tsvg -o "$(tmp_img)" "$(content_img)"/*.puml

# Путь к готовому техническому заданию в формате HTML.
# Имя файла совпадает с именем, которое строит publish.mk.
tz_html_output_path := $(out_html)/$(tz_stem_filename).html
# Путь к готовому техническому заданию в формате PDF.
tz_pdf_output_path := $(out_pdf)/$(tz_stem_filename).pdf

# Цель собирает техническое задание в форматах HTML и PDF.
# Перед публикацией делаем следующее:
# - обновляем таблицу сокращений; 
# - компонуем техническое задание; 
# - преобразуем диаграммы PlantUML в формат SVG.
# Саму сборку выполняет Pandoc по правилам из publish.mk.
$(tz_html_output_path) $(tz_pdf_output_path): sync-abbrev-table compose-documents plantuml_img $(tz_complete_path)
	"$(MAKE)" -f "$(dir $(lastword $(MAKEFILE_LIST)))publish.mk" doc_to_publish="$(tz_complete_path)" "$@"

# Конечная цель, которая собирает все документы проекта.
.PHONY: all
all: plantuml_img $(tz_html_output_path) $(tz_pdf_output_path)

# По умолчанию достигаем конечной цели.
.DEFAULT_GOAL := all