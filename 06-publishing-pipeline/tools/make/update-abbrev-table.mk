# Обновление полной таблицы сокращений.
#
# Порядок выполнения:
# 1. Для каждого документа составляем список используемых сокращений.
# 2. Формируем единый список всех сокращений, используемых в проекте.
# 3. Добавляем в таблицу сокращений те сокращения, которых в ней еще нет.
# 4. Дописываем расшифровки для новых сокращений:
#    - если доступен агент Hermes, то расшифровки составляет он;
#    - если агента нет, то расшифровки составляет ответственный автор.
#
# Если таблица сокращений была пополнена, то сборка останавливается,
# чтобы ответственный автор проверил таблицу и дополнил расшифровки.

# Включаем построение таблицы сокращений для одного документа.
include $(dir $(lastword $(MAKEFILE_LIST)))abbrevs.mk

# Пути ко всем документам в папке content.
source_documents_paths := $(wildcard $(content)/*.md)

# Пути к спискам сокращений, по одному на каждый документ.
abbrev_list_paths := $(patsubst $(content)/%.md,$(tmp)/%$(abbrev_list_postfix),$(source_documents_paths))

# Цель создает списки сокращений для всех документов из папки content.
# Списки сохраняются в файлы tmp/*-abbrevs.txt.
.PHONY: extract-abbrev-lists
extract-abbrev-lists: $(abbrev_list_paths)

# Цели находят сокращения в документах content/что-нибудь.md
# и записывает их в файл tmp/что-нибудь-abbrevs.txt.
# Запись %$(abbrev_list_postfix) означает, что для каждого 
# списка сокращений определена своя (!) цель. 
# Знак % слева и справа означает одно и то же имя. 
# Обозначение "$<" указывает не первую зависимость 
# (в данном случае -- документ Markdown).
# Обозначение "$@" указывает на имя файла, которое будет создан.
$(tmp)/%$(abbrev_list_postfix): $(content)/%.md $(extract_abbrevs_script)
	$(call ensure_dir,$(tmp))
	"$(python)" "$(extract_abbrevs_script)" "$<" "$@"

# Текст предупреждения ответственному автору. 
define print_abbrev_table_supplemented_message
$(info )
$(info ==========================================================================)
$(info ВНИМАНИЕ! Таблица сокращений была пополнена. Проверьте таблицу сокращений.)
$(info После этого запустите сборку документов повторно.)
$(info ==========================================================================)
$(info )
endef

# Цель добавляет в таблицу сокращений (путь в переменной abbrevs_table_path)
# сокращения из всех списков в папке tmp.
# Скрипт merge-abbrevs-table.py завершается с кодом 0, если новых сокращений нет,
# и с кодом 2, если он добавил новые сокращения.
# Скрипт запускаем функцией make $(shell ...), а код завершения скрипта
# получаем из встроенной переменной .SHELLSTATUS.
# Код сохраняется в переменной merge_abbrev_status для следующих целей.
.PHONY: merge-abbrev-table
merge-abbrev-table: extract-abbrev-lists
	$(eval merge_abbrev_output := $(shell "$(python)" "$(merge_abbrevs_table_script)" "$(abbrevs_table_path)" "$(abbrev_list_glob)"))
	$(eval merge_abbrev_status := $(.SHELLSTATUS))
	$(if $(merge_abbrev_output),$(info $(merge_abbrev_output)))

# Задаем правило: 
# таблицу пополнили, если в merge_abbrev_status код 2 (значение непустое).
abbrev_table_supplemented = $(filter 2,$(merge_abbrev_status))

# Задаем правило: 
# Hermes установлен, если в hermes_check_status код 0 (значение непустое).
hermes_installed = $(filter 0,$(hermes_check_status))

# Определяем команду, которая проверяет, установлен ли Hermes.
# Команда запускает Hermes с ключом --version.
# Код завершения 0 означает, что Hermes установлен; записываем его
# в hermes_check_status (см. check_hermes_installed).
hermes_version_command = "$(hermes)" --version

# Определяем команду, которая запускает Hermes с заданием на дописывание расшифровок.
# Аргументы Hermes:
#   chat — команда Hermes, которая передает агенту задание и запускает его выполнение;
#   --toolsets coding — включаем набор инструментов для работы с файлами;
#   --provider — поставщик модели;
#   --model — имя модели, которую будем использовать;
#   --accept-hooks — разрешаем хуки из config.yaml без запроса подтверждения;
#   --yolo — разрешаем выполнять команды без запроса подтверждения;
#   -q — задание агенту одним запросом, без диалога.
hermes_fill_command = "$(hermes)" chat \
	--toolsets coding \
	--provider "$(hermes_provider)" \
	--model "$(hermes_model)" \
	--accept-hooks \
	--yolo \
	-q "$$(cat "$(update_abbrev_table_prompt)")"

# Выполняем команду hermes_version_command и вычисляем ее код в hermes_check_status.
check_hermes_installed = \
	$(eval hermes_version_output := $(shell $(hermes_version_command))) \
	$(eval hermes_check_status := $(.SHELLSTATUS))

# Цель дописывает расшифровки новых сокращений с помощью агента Hermes.
# Если таблица не пополнена или Hermes не установлен, цель ничего не делает.
.PHONY: fill-abbrev-expansions
fill-abbrev-expansions: merge-abbrev-table

# Если таблица пополнена, то проверяем, установлен ли Hermes.
	$(if $(abbrev_table_supplemented),$(check_hermes_installed))

# Если таблица пополнена, и Hermes установлен, то запускаем Hermes,
# чтобы он дописал расшифровки новых сокращений.
	$(if $(and $(abbrev_table_supplemented),$(hermes_installed)),$(hermes_fill_command))

# Печатаем предупреждение и останавливаем сборку (подставляем в $(if ...) ниже).
stop_for_abbrev_review = \
	$(print_abbrev_table_supplemented_message) \
	$(error Сборка остановлена.)

# Цель проверяет, была ли пополнена таблица сокращений.
# Если таблица была пополнена, то печатаем предупреждение 
# ответственному автору и останавливаем сборку, чтобы он 
# проверил таблицу.
.PHONY: sync-abbrev-table
sync-abbrev-table: fill-abbrev-expansions
	$(if $(abbrev_table_supplemented),$(stop_for_abbrev_review))