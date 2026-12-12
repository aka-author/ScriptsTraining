include $(dir $(lastword $(MAKEFILE_LIST)))cfg.mk

pdf_template := $(tools)/tex/pdf-template.tex

ifndef doc_to_publish
$(error задайте doc_to_publish — путь к markdown для публикации)
endif

html_out := $(out_html)/$(patsubst %.md,%.html,$(notdir $(doc_to_publish)))
pdf_out := $(out_pdf)/$(patsubst %.md,%.pdf,$(notdir $(doc_to_publish)))

$(html_out): $(doc_to_publish)
	$(call ensure_dir,$(out_html))
	"$(pandoc)" "$(doc_to_publish)" -o "$(html_out)"

$(pdf_out): $(doc_to_publish) $(pdf_template)
	$(call ensure_dir,$(out_pdf))
	$(call ensure_dir,$(tmp))
	"$(pandoc)" "$(doc_to_publish)" \
	  --resource-path="$(tmp);$(content)" \
	  --template="$(pdf_template)" \
	  --pdf-engine=xelatex \
	  --pdf-engine-opt=-interaction=nonstopmode \
	  --pdf-engine-opt=-quiet \
	  --pdf-engine-opt=-output-directory="$(tmp)" \
	  --toc \
	  --number-sections \
	  --shift-heading-level-by=-1 \
	  -V lang=ru-RU \
	  -V mainfont="Times New Roman" \
	  -o "$(pdf_out)"