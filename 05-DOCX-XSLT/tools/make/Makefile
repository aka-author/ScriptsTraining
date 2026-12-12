# Сборка комплекта документов

include $(dir $(lastword $(MAKEFILE_LIST)))cfg.mk
include $(dir $(lastword $(MAKEFILE_LIST)))tz.mk

# Подготовим рисунки для всех документов
.PHONY: plantuml_img
plantuml_img:
	$(call ensure_dir,$(tmp_img))
	"$(java)" -jar "$(plantuml_jar)" -charset UTF-8 -tsvg -o "$(tmp_img)" "$(content_img)"/*.puml

# Опубликуем ТЗ в HTML и PDF
tz_html := $(out_html)/$(tz_stem_filename).html
tz_pdf := $(out_pdf)/$(tz_stem_filename).pdf

$(tz_html) $(tz_pdf): $(tz_complete_path) plantuml_img
	"$(MAKE)" -f "$(dir $(lastword $(MAKEFILE_LIST)))publish.mk" doc_to_publish="$(tz_complete_path)" "$@"

# Полная сборка комплекта документов
.PHONY: all
all: plantuml_img $(tz_html) $(tz_pdf)

.DEFAULT_GOAL := all