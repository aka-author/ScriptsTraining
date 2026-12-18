# Построение таблицы сокращений для одного документа.
# Из полной таблицы content/abbrevs.md берутся только сокращения из списка 
# tmp/что-нибудь-abbrevs.txt.
# Результат сохраняется в tmp/что-нибудь-abbrevs.md.
#
# Пример вызова:
# make -f abbrevs.mk "<my_root>/tmp/что-нибудь-abbrevs.md"

# Включаем файл конфигурации (пути к основным папкам и программам).
include $(dir $(lastword $(MAKEFILE_LIST)))cfg.mk

# Цель строит таблицу сокращений для документа.
# В нее попадают только строки полной таблицы для сокращений 
# из списка tmp/что-нибудь-abbrevs.txt.
$(tmp)/%$(abbrev_table_postfix): $(abbrevs_table_path) $(filter_abbrevs_table_script)
	$(call ensure_dir,$(tmp))
	"$(python)" "$(filter_abbrevs_table_script)" "$(tmp)/$*$(abbrev_list_postfix)" "$(abbrevs_table_path)" "$@"