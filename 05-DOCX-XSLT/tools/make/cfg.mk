# Конфигурация сборки документов

# Защита от ошибок при многократном включении этого файла
ifndef _cfg_mk_included

	_cfg_mk_included := 1

	#
	# Структура папок проекта
	#

	# Абсолютный путь к корневой папке проекта
	my_root := $(abspath $(dir $(lastword $(MAKEFILE_LIST)))/../..)

	# Абсолютный путь к папке с инструментами сборки
	tools := $(my_root)/tools

	# Абсолютный путь к папке с исходными документами
	source := $(my_root)/source

	# Абсолютные пути к временным папкам
	tmp := $(my_root)/tmp
	tmp_img := $(tmp)/img

	# Абсолютный путь к папке с содержимым документов
	content := $(my_root)/content
	content_img := $(content)/img

	# Абсолютные пути к папкам с результатами сборки
	out := $(my_root)/out
	out_html := $(out)/html
	out_pdf := $(out)/pdf

	#
	# Инструменты сборки
	#

	# Сначала поймем, какая у нас ОС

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

		# XSLT-процессор для преобразования DOCX в HTML
		saxon_jar := /opt/saxon/saxon9.jar

		# Конвертер диаграмм PlantUML в PNG
		plantuml_jar := /opt/plantuml/plantuml.jar

		# Издательская система TeX
		tex_bin := /usr/bin
		rsvg_bin := /usr/bin

		# Добавляем в PATH папку с инструментами сборки
		export PATH := $(tex_bin):$(rsvg_bin):/usr/local/bin:/usr/bin:$(PATH)

		# Функция создания папки
		define ensure_dir
			mkdir -p "$1"
    	endef

		# Функция копирования файла
		define COPY_FILE
			cp -f "$1" "$2"
    	endef

		# Идентификатор платформы
		_platform_tools := linux

	endif

	# Инструменты сборки macOS

	ifeq ($(_uname_s), Darwin)

		# Среда выполнения Java
		java := java

		# Интерпретатор Python
		python := python3

		# Распаковщик ZIP архивов
		unzip := unzip

		# Конвертер документов из Markdown в HTML и DOCX
		pandoc := pandoc

		# XSLT-процессор для преобразования DOCX в HTML
		saxon_jar := /opt/saxon/saxon9.jar
		plantuml_jar := /opt/homebrew/opt/plantuml/libexec/plantuml.jar

		# Издательская система TeX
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

	endif

	# Инструменты сборки Windows

	ifeq ($(OS), Windows_NT)

		# Среда выполнения Java
		java := java

		# Интерпретатор Python
		python := C:/Python312/python.exe

		# Распаковщик ZIP архивов
		unzip := c:/zip/unzip.exe

		# Конвертер документов из Markdown в HTML и DOCX
		pandoc := C:/Program Files/Pandoc/pandoc.exe

		# XSLT-процессор для преобразования DOCX в HTML
		saxon_jar := c:/Saxon/saxon9.jar

		# Конвертер диаграмм PlantUML в PNG
		plantuml_jar := C:/PlantUML/bin/plantuml.jar

		# Издательская система TeX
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

	endif

	ifndef _platform_tools
		$(error неподдерживаемая ОС: OS=$(OS) uname=$(_uname_s))
	endif

# Запрещаем утилите make удалять промежуточные файлы

.NOTINTERMEDIATE:

endif