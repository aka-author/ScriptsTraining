# Конфигурация сборки документов.
# Здесь задаются только переменные и пути, целей make в этом файле нет.

# cfg.mk подключают несколько makefile.
# Этот флаг не дает make прочитать файл второй раз.
ifndef _cfg_mk_included

	_cfg_mk_included := 1

	#
	# Структура папок проекта
	#

	# Корневая папка примера 06-publishing-pipeline.
	# Она находится на два уровня выше папки tools/make, где лежит этот файл.
	my_root := $(abspath $(dir $(lastword $(MAKEFILE_LIST)))/../..)

	# Папка с инструментами сборки: скриптами, makefile, стилями CSS и XSLT.
	tools := $(my_root)/tools

	# Папка с исходными файлами не в формате Markdown, например с договором DOCX.
	source := $(my_root)/source

	# Папка с промежуточными файлами сборки.
	# Ее можно очистить скриптом clean.sh: при следующей сборке файлы создадутся заново.
	tmp := $(my_root)/tmp
	# Папка с рисунками SVG, которые PlantUML построил из диаграмм.
	tmp_img := $(tmp)/img

	# Папка с файлами, которые правит автор: документами Markdown, таблицей сокращений и диаграммами.
	content := $(my_root)/content
	# Папка с исходными текстами диаграмм PlantUML.
	content_img := $(content)/img

	# Папка с готовыми документами, которые создает make all.
	out := $(my_root)/out
	# Папка с готовыми документами в формате HTML.
	out_html := $(out)/html
	# Папка с готовыми документами в формате PDF.
	out_pdf := $(out)/pdf

	# Название документа, которое Pandoc записывает в метаданные HTML и PDF.
	# Это не заголовок внутри текста технического задания.
	doc_title := Пример

	#
	# Таблица сокращений
	#

	# Полная таблица сокращений проекта.
	# Перед сборкой в нее добавляются новые сокращения из всех документов.
	abbrevs_table_path := $(content)/abbrevs.md

	# Окончание имени файла со списком сокращений одного документа, например tmp/X-abbrevs.txt.
	abbrev_list_postfix := -abbrevs.txt
	# Окончание имени файла с таблицей сокращений одного документа, например tmp/X-abbrevs.md.
	# Эту таблицу вставляют в документ.
	abbrev_table_postfix := -abbrevs.md
	# Шаблон имен всех списков сокращений в папке tmp.
	# По нему скрипт merge-abbrevs-table.py находит списки для объединения.
	abbrev_list_glob := $(tmp)/*$(abbrev_list_postfix)

	# Скрипт, который находит сокращения в документе Markdown и записывает их список в файл .txt.
	extract_abbrevs_script := $(tools)/py/extract-abbrevs.py
	# Скрипт, который оставляет в полной таблице сокращений только строки для одного документа.
	filter_abbrevs_table_script := $(tools)/py/filter-abbrevs-table.py
	# Скрипт, который добавляет в content/abbrevs.md сокращения из всех списков в папке tmp.
	merge_abbrevs_table_script := $(tools)/py/merge-abbrevs-table.py

	# Стиль XSLT: извлекаем таблицу стадий из XML договора в Markdown.
	phases_table_xsl := $(tools)/xsl/extract-phase-table.xsl
	# Скрипт, который вставляет в документ файлы из папки tmp.
	# Какие файлы вставить, указывают директивы include в тексте документа.
	mdinclude_script := $(tools)/py/mdinclude.py

	#
	# Агент Hermes
	#

	# Поставщик языковой модели для агента Hermes.
	# Значение router выбирает OpenRouter, значение openai выбирает OpenAI.
	LLM_provider := openai

	# Папка с заданиями для агента Hermes.
	agentic_dir := $(tools)/agentic
	# Папка с ключами API вне проекта (файлы router.key и chatgpt.key).
	# Ключи лежат за пределами проекта: так они не попадут в репозиторий Git
	# и в другие хранилища, где ключи могут оказаться доступны неопределенному кругу лиц.
	# Конкретный путь задается отдельно для Windows, macOS и Linux.
	OpenRouter_keys :=
	# Задание, по которому агент дописывает расшифровки новых сокращений.
	update_abbrev_table_prompt := $(agentic_dir)/update-abbrev-table.md

	# Команда, которая запускает агента Hermes.
	hermes := hermes
	# Папка, в которую Hermes записывает свои сеансы и журналы.
	hermes_home := $(tmp)
	export HERMES_HOME := $(hermes_home)

	#
	# Инструменты сборки
	#

	# Определяем операционную систему.
	# От нее зависят пути к Java, Pandoc и другим программам сборки.

	ifeq ($(OS),Windows_NT)
		_uname_s := Windows_NT
	else
		_uname_s := $(shell uname -s)
	endif

	# Инструменты сборки Linux

	ifeq ($(_uname_s), Linux)

		# Среда выполнения Java
		java := java

		# Интерпретатор Python
		python := python3

		# Распаковщик ZIP архивов
		unzip := unzip

		# Конвертер документов из Markdown в HTML и DOCX
		pandoc := pandoc

		# Процессор XSLT Saxon-HE.
		# Он извлекает таблицу стадий из договора по стилю XSLT.
		saxon_jar := /opt/saxon/saxon9.jar

		# Программа PlantUML, которая рисует диаграммы в формате SVG.
		plantuml_jar := /opt/plantuml/plantuml.jar

		# Папка с программой XeLaTeX, через которую Pandoc строит PDF.
		tex_bin := /usr/bin
		# Папка с программой rsvg-convert.
		# Pandoc вызывает ее, чтобы вставить рисунки SVG в PDF.
		rsvg_bin := /usr/bin

		# Добавляем в PATH папку с инструментами сборки
		export PATH := $(tex_bin):$(rsvg_bin):/usr/local/bin:/usr/bin:$(PATH)

		# Функция создания папки, если ее еще нет.
		# Вызов: $(call ensure_dir,папка).
		define ensure_dir
			mkdir -p "$1"
    	endef

		# Функция копирования файла.
		# Вызов: $(call COPY_FILE,откуда,куда).
		define COPY_FILE
			cp -f "$1" "$2"
    	endef

		# Идентификатор платформы, для которой выбраны пути к инструментам.
		_platform_tools := linux

		# Папка с ключами OpenRouter в контейнере сборки.
		OpenRouter_keys := /work/clouds/OpenRouter

	endif

	# Инструменты сборки macOS
	# Назначение каждого инструмента описано в блоке Linux выше.

	ifeq ($(_uname_s), Darwin)

		# Среда выполнения Java
		java := java

		# Интерпретатор Python
		python := python3

		# Распаковщик ZIP архивов
		unzip := unzip

		# Конвертер документов из Markdown в HTML и DOCX
		pandoc := pandoc

		saxon_jar := /opt/saxon/saxon9.jar
		plantuml_jar := /opt/homebrew/opt/plantuml/libexec/plantuml.jar

		tex_bin := /Library/TeX/texbin
		rsvg_bin := /opt/homebrew/bin

		# Добавляем в PATH папку с инструментами сборки
		export PATH := $(tex_bin):$(rsvg_bin):/opt/homebrew/bin:/usr/bin:$(PATH)

		# Функция создания папки
		define ensure_dir
			mkdir -p "$1"
    	endef

		# Функция копирования файла
		define COPY_FILE
			cp -f "$1" "$2"
    	endef

		# Идентификатор платформы
		_platform_tools := macos

		# Папка с ключами OpenRouter (та же структура, что C:/autodocs/clouds/OpenRouter на Windows).
		OpenRouter_keys := /Users/misha/autodocs/clouds/OpenRouter

	endif

	# Инструменты сборки Windows
	# Назначение каждого инструмента описано в блоке Linux выше.

	ifeq ($(OS), Windows_NT)

		# Среда выполнения Java
		java := java

		# Интерпретатор Python
		python := C:/Python312/python.exe

		# Распаковщик ZIP архивов
		unzip := c:/zip/unzip.exe

		# Конвертер документов из Markdown в HTML и DOCX
		pandoc := C:/Program Files/Pandoc/pandoc.exe

		saxon_jar := c:/Saxon/saxon9.jar

		plantuml_jar := C:/PlantUML/bin/plantuml.jar

		tex_bin := C:/tex/MiKTeX/miktex/bin/x64
		rsvg_bin := C:/rsvg/bin

		# Добавляем в PATH папку с инструментами сборки
		export PATH := $(tex_bin);$(rsvg_bin);$(PATH)

		# Функция создания папки
		define ensure_dir
			cmd /c if not exist "$(subst /,\,$1)" mkdir "$(subst /,\,$1)"
    	endef

		# Функция копирования файла
		define COPY_FILE
			copy /Y "$(subst /,\,$1)" "$(subst /,\,$2)"
    	endef

		# Идентификатор платформы
		_platform_tools := windows

		# Папка с ключами OpenRouter на локальной машине.
		OpenRouter_keys := C:/autodocs/clouds/OpenRouter

	endif

	ifeq ($(LLM_provider),router)
		openrouter_key_file := $(OpenRouter_keys)/router.key
		# Поставщик модели, который передается команде hermes chat в параметре --provider.
		hermes_provider := openrouter
		# Языковая модель, которая передается команде hermes chat в параметре --model.
		hermes_model := openrouter/free
		ifeq ($(OS),Windows_NT)
			# На Windows в cmd нет утилиты tr; читаем ключ через Python.
			openrouter_api_key := $(shell "$(python)" -c "import pathlib; print(pathlib.Path(r'$(openrouter_key_file)').read_text(encoding='utf-8').strip(), end='')")
		else
			# В контейнере и Linux читаем ключ через Python, как на Windows.
			openrouter_api_key := $(shell "$(python)" -c "import pathlib; print(pathlib.Path(r'$(openrouter_key_file)').read_text(encoding='utf-8').strip(), end='')")
		endif
		export OPENROUTER_API_KEY := $(openrouter_api_key)
	endif

	ifeq ($(LLM_provider),openai)
		openai_key_file := $(OpenRouter_keys)/chatgpt.key
		hermes_provider := openai-api
		hermes_model := gpt-6-luna
		# Читаем ключ через Python (тот же способ, что для OpenRouter).
		openai_api_key := $(shell "$(python)" -c "import pathlib; print(pathlib.Path(r'$(openai_key_file)').read_text(encoding='utf-8').strip(), end='')")
		export OPENAI_API_KEY := $(openai_api_key)
	endif

	ifndef _platform_tools
		$(error неподдерживаемая ОС: OS=$(OS) uname=$(_uname_s))
	endif

# Запрещаем утилите make удалять промежуточные файлы

.NOTINTERMEDIATE:

endif