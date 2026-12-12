# Сборка технического задания в формате Markdown

include $(dir $(lastword $(MAKEFILE_LIST)))cfg.mk
include $(dir $(lastword $(MAKEFILE_LIST)))abbrevs.mk

xsl := $(tools)/xsl/extract-phase-table.xsl
mdinclude_py := $(tools)/py/mdinclude.py

tz_stem_filename := tz-nalog-domashniy-pitomets

tz_content_md_path := $(content)/$(tz_stem_filename).md
tz_complete_path := $(tmp)/$(tz_stem_filename).md
tz_abbrevs_md_path := $(tmp)/$(tz_stem_filename)-abbrevs.md

contract_docx_path := $(source)/PetTax_System_Development_Contract.docx
contract_unpack_dir := $(tmp)/$(basename $(notdir $(contract_docx_path)))
contract_xml_path := $(contract_unpack_dir)/word/document.xml

phases_md_path := $(tmp)/phases.md

# Распакуем DOCX договора в XML
$(contract_xml_path): $(contract_docx_path)
	$(call ensure_dir,$(contract_unpack_dir))
	"$(unzip)" -o -q -DD "$(contract_docx_path)" -d "$(contract_unpack_dir)"

# Вытащим из договора таблицу со стадиями работ
$(phases_md_path): $(contract_xml_path) $(xsl)
	$(call ensure_dir,$(tmp))
	"$(java)" -XX:-UsePerfData -jar "$(saxon_jar)" -s:"$(contract_xml_path)" -xsl:"$(xsl)" -o:"$(phases_md_path)"

# Вставим в ТЗ все компоненты: стадии, сокращения и т.п.
$(tz_complete_path): $(phases_md_path) $(tz_abbrevs_md_path) $(tz_content_md_path) $(mdinclude_py)
	$(call ensure_dir,$(tmp))
	$(call COPY_FILE,$(tz_content_md_path),$(tz_complete_path))
	"$(python)" "$(mdinclude_py)" "$(tz_complete_path)"

