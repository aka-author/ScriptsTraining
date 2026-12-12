# Таблица сокращений для документа: content/X.md -> tmp/X-abbrevs.md
#
# make -f abbrevs.mk "<my_root>/tmp/X-abbrevs.md"

include $(dir $(lastword $(MAKEFILE_LIST)))cfg.mk

abbrevs_table_path := $(content)/abbrevs.md
extract_abbrevs_py := $(tools)/py/extract-abbrevs.py
filter_abbrevs_table_py := $(tools)/py/filter-abbrevs-table.py

# Найдем сокращения, которые встречаются в документе
$(tmp)/%-abbrevs.txt: $(content)/%.md $(extract_abbrevs_py)
	$(call ensure_dir,$(tmp))
	"$(python)" "$(extract_abbrevs_py)" "$<" "$@"

# Оставим в полной таблице только найденные сокращения
$(tmp)/%-abbrevs.md: $(tmp)/%-abbrevs.txt $(abbrevs_table_path) $(filter_abbrevs_table_py)
	$(call ensure_dir,$(tmp))
	"$(python)" "$(filter_abbrevs_table_py)" "$<" "$(abbrevs_table_path)" "$@"