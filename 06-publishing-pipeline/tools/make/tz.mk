# Сборка технического задания в формате Markdown.
# Собираем готовый файл в tmp: таблица стадий из договора DOCX,
# таблица сокращений для этого задания и прочие вставки по директивам include.

# Включаем файл конфигурации (пути к основным папкам и программам).
include $(dir $(lastword $(MAKEFILE_LIST)))cfg.mk

# Имя файла технического задания без расширения.
# Из этого имени строим пути к файлам в папках tmp и out.
tz_stem_filename := tz-nalog-domashniy-pitomets

# Путь к исходному тексту технического задания, который пишет автор.
tz_content_md_path := $(content)/$(tz_stem_filename).md

# Путь к собранному заданию со всеми вставками; его публикует Pandoc.
tz_complete_path := $(tmp)/$(tz_stem_filename).md

# Путь к таблице сокращений, которые встречаются в этом задании.
# Ее вставляем в собранное техническое задание.
tz_abbrevs_md_path := $(tmp)/$(tz_stem_filename)$(abbrev_table_postfix)

# Путь к договору в формате DOCX; из него берем таблицу стадий работ.
contract_docx_path := $(source)/PetTax_System_Development_Contract.docx

# Папка, в которую распаковываем договор.
# Файл DOCX — это ZIP-архив с файлами XML внутри.
contract_unpack_dir := $(tmp)/$(basename $(notdir $(contract_docx_path)))

# Путь к файлу XML с основным текстом договора внутри распакованного DOCX.
contract_xml_path := $(contract_unpack_dir)/word/document.xml

# Путь к таблице стадий работ из договора в формате Markdown.
# Ее вставляем в техническое задание.
contract_phases_markdown_path := $(tmp)/phases.md

# Цель распаковывает договор DOCX и получает файл XML с текстом договора.
$(contract_xml_path): $(contract_docx_path)
	$(call ensure_dir,$(contract_unpack_dir))
	"$(unzip)" -o -q -DD "$(contract_docx_path)" -d "$(contract_unpack_dir)"

# Цель извлекает таблицу стадий работ из XML договора
# и сохраняет ее в формате Markdown (стиль phases_table_xsl, Saxon).
$(contract_phases_markdown_path): $(contract_xml_path) $(phases_table_xsl)
	$(call ensure_dir,$(tmp))
	"$(java)" -XX:-UsePerfData -jar "$(saxon_jar)" -s:"$(contract_xml_path)" -xsl:"$(phases_table_xsl)" -o:"$(contract_phases_markdown_path)"

# Цель собирает техническое задание: вставляем в исходный текст
# таблицу стадий и таблицу сокращений (скрипт mdinclude_script).
$(tz_complete_path): $(contract_phases_markdown_path) $(tz_abbrevs_md_path) $(tz_content_md_path) $(mdinclude_script)
	$(call ensure_dir,$(tmp))
	"$(python)" "$(mdinclude_script)" "$(tz_content_md_path)" "$(tz_complete_path)" "$(tmp)"