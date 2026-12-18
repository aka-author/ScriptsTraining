# Публикация одного документа Markdown в форматах HTML и PDF с помощью Pandoc.
# Этот файл вызывает Makefile и передает путь к документу в переменной doc_to_publish.
include $(dir $(lastword $(MAKEFILE_LIST)))cfg.mk

# Шаблон LaTeX, который задает оформление PDF: обложку и колонтитулы.
pdf_latex_template := $(tools)/tex/pdf-template.tex

ifndef doc_to_publish
$(error задайте doc_to_publish — путь к markdown для публикации)
endif

# Переменную doc_to_publish задает Makefile.
# Обычно это путь к собранному документу Markdown в папке tmp.

# Путь к документу в формате HTML в папке out/html.
# Имя файла совпадает с именем публикуемого документа, но с расширением .html.
html_output_path := $(out_html)/$(patsubst %.md,%.html,$(notdir $(doc_to_publish)))
# Путь к документу в формате PDF в папке out/pdf.
# Имя файла совпадает с именем публикуемого документа, но с расширением .pdf.
pdf_output_path := $(out_pdf)/$(patsubst %.md,%.pdf,$(notdir $(doc_to_publish)))

# Файл стилей для HTML, который хранится в папке tools.
techdoc_css_source_path := $(tools)/css/techdoc.css
# Копия файла стилей рядом с документом HTML.
techdoc_css_output_path := $(out_html)/css/techdoc.css
# Пути к копиям диаграмм SVG рядом с документом HTML.
# Для каждого рисунка из папки tmp/img строится путь в папке out/html/img.
html_diagram_svg_outputs := $(patsubst $(tmp_img)/%,$(out_html)/img/%,$(wildcard $(tmp_img)/*.svg))

# Копирует файл стилей в папку out/html/css, чтобы документ HTML мог на него ссылаться.
$(techdoc_css_output_path): $(techdoc_css_source_path)
	$(call ensure_dir,$(out_html)/css)
	$(call COPY_FILE,$<,$@)

# Копирует диаграмму из папки tmp/img в папку out/html/img, чтобы документ HTML мог ее показать.
$(out_html)/img/%.svg: $(tmp_img)/%.svg
	$(call ensure_dir,$(out_html)/img)
	$(call COPY_FILE,$<,$@)

# Публикует документ в формате HTML.
# Перед этим копирует рядом с ним файл стилей и диаграммы.
$(html_output_path): $(doc_to_publish) $(techdoc_css_output_path) $(html_diagram_svg_outputs)
	$(call ensure_dir,$(out_html))
	"$(pandoc)" "$(doc_to_publish)" -o "$(html_output_path)" --standalone --css=css/techdoc.css --metadata title="$(doc_title)" --lua-filter="$(tools)/pandoc/req-tables.lua"

# Публикует документ в формате PDF.
# Pandoc строит PDF через XeLaTeX по шаблону pdf-template.tex и добавляет оглавление.
$(pdf_output_path): $(doc_to_publish) $(pdf_latex_template)
	$(call ensure_dir,$(out_pdf))
	$(call ensure_dir,$(tmp))
	"$(pandoc)" "$(doc_to_publish)" \
	  --metadata title="$(doc_title)" \
	  --resource-path="$(tmp);$(content)" \
	  --template="$(pdf_latex_template)" \
	  --pdf-engine=xelatex \
	  --pdf-engine-opt=-interaction=nonstopmode \
	  --pdf-engine-opt=-output-directory="$(tmp)" \
	  --toc \
	  --number-sections \
	  --shift-heading-level-by=-1 \
	  -V lang=ru-RU \
	  -V fontpath="$(tools)/fonts/" \
	  -o "$(pdf_output_path)"