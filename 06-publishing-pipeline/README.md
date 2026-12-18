# Публикация технического задания: Hermes, make/Ant, HTML и PDF

## Назначение примера

Пример демонстрирует учебный конвейер публикации технического задания `tz-nalog-domashniy-pitomets.md`: Python пополняет справочник `content/abbrevs.md` недостающими сокращениями, агент **Hermes** дописывает их расшифровки, **GNU make** или **Apache Ant** собирают Markdown ТЗ (стадии из DOCX, таблица сокращений, диаграммы PlantUML) и выпускают HTML и PDF. Оба способа запуска дают один результат — достаточно одного.

## Среды выполнения

- [x] Учебный контейнер
- [x] Локально Windows
- [x] Локально Linux
- [x] Локально macOS

На macOS участнику может понадобиться доводка `./tools/build-with-make.sh` и `./tools/build-with-ant.sh`. Пути к программам — в `tools/make/cfg.mk` и `tools/ant/cfg.xml`; расположение make и Ant в Windows — в `tools/build-with-make.bat` и `tools/build-with-ant.bat`.

## Ключи API и секреты

Для работы **Hermes** получите ключ API в личном кабинете выбранного поставщика (OpenAI или OpenRouter). Ключи **намеренно отсутствуют** в поставке примеров: make и Ant читают их из файлов `router.key` (OpenRouter) и `chatgpt.key` (OpenAI) в каталоге, путь к которому задает параметр `OpenRouter_keys` в `tools/make/cfg.mk` и `tools/ant/cfg.xml`, в зависимости от `LLM_provider`. Настройте `OpenRouter_keys` на каталог **вне репозитория**, где хранятся ваши ключи. Не вписывайте ключи в скрипты и не добавляйте их в репозиторий. Продумайте меры защиты собственных ключей во избежание утечек и финансового ущерба при использовании платных API. Поставщика и модель задают `LLM_provider`, `hermes_provider` и `hermes_model` в `cfg.mk` и зеркально в `cfg.xml`.

## Входные данные

|Путь                                            |Назначение                                                        |
|------------------------------------------------|------------------------------------------------------------------|
|`content/tz-nalog-domashniy-pitomets.md`        |Исходный текст ТЗ с директивами include на вставки из `tmp/`      |
|`content/abbrevs.md`                            |Общая таблица сокращений                                          |
|`content/img/*.puml`                            |Исходники PlantUML для ТЗ                                         |
|`source/PetTax_System_Development_Contract.docx`|Договор с таблицей стадий работ                                   |
|`tools/agentic/update-abbrev-table.md`          |Задание Hermes на расшифровки новых сокращений                    |
|`tools/make/Makefile`, `tools/make/cfg.mk`      |Цели make и настройки (Hermes, пути, ключи)                       |
|`tools/ant/build.xml`, `tools/ant/cfg.xml`      |Те же стадии в Ant                                                |

## Выходные данные

|Путь                                                                                      |Назначение                                                                                       |
|------------------------------------------------------------------------------------------|-------------------------------------------------------------------------------------------------|
|`content/abbrevs.md`                                                                      |Общая таблица, дополненная новыми сокращениями и их расшифровками                                |
|`out/html/tz-nalog-domashniy-pitomets.html`, `out/pdf/tz-nalog-domashniy-pitomets.pdf`    |Техническое задание с таблицами стадий, сокращений и диаграммами                                 |
|`out/html/css/`, `out/html/img/`                                                          |Стили и SVG, которые Pandoc подключает в HTML в `out/html/`                                      |
|`tmp/`                                                                                    |Списки сокращений, извлеченная таблица стадий и собранный текст ТЗ перед публикацией             |

## Как решена задача

1. **Таблица сокращений.** `extract-abbrevs.py` обходит `content/*.md` и пишет списки в `tmp/*-abbrevs.txt`; `merge-abbrevs-table.py` дописывает недостающие сокращения в `content/abbrevs.md`.
2. **Hermes.** При появлении новых сокращений make или Ant запускают агента Hermes с заданием `tools/agentic/update-abbrev-table.md`, если он доступен; Hermes дописывает расшифровки в `content/abbrevs.md` (режим запуска предусматривает выполнение действий без подтверждения пользователя). Иначе расшифровки вносят вручную. После добавления новых сокращений сборка останавливается независимо от заполнения расшифровок агентом. Проверьте таблицу, при необходимости дополните расшифровки и запустите сборку повторно.
3. **Сборка ТЗ в Markdown.** Unzip распаковывает договор; Saxon извлекает `tmp/phases.md`; скрипты фильтруют сокращения для ТЗ; `mdinclude.py` собирает `tmp/tz-nalog-domashniy-pitomets.md`.
4. **Диаграммы и публикация.** PlantUML пишет SVG в `tmp/img/`; Pandoc формирует HTML и PDF в `out/html/` и `out/pdf/` (цели публикации в make — `tools/make/publish.mk`, в Ant — `tools/ant/publish.xml`).

Выполните команды из корня примера.

|Среда                          |Способ|Команда                      |
|-------------------------------|------|-----------------------------|
|Windows                        |make  |`.\tools\build-with-make.bat`|
|Linux, учебный контейнер, macOS|make  |`./tools/build-with-make.sh` |
|Windows                        |Ant   |`.\tools\build-with-ant.bat` |
|Linux, учебный контейнер, macOS|Ant   |`./tools/build-with-ant.sh`  |

Очистка: `.\tools\clean.bat` или `./tools/clean.sh`.

## Перечень использованных программных продуктов

|Продукт                   |Роль в примере                                                                |
|--------------------------|------------------------------------------------------------------------------|
|Hermes Agent              |Дописывание расшифровок новых сокращений в `content/abbrevs.md`               |
|GNU make                  |Управление сборкой                                                            |
|Apache Ant                |Управление сборкой                                                            |
|Python 3                  |Извлечение сокращений, пополнение и фильтрация справочника, подстановка таблиц|
|Pandoc                    |Преобразование собранного Markdown в HTML и PDF                               |
|Java                      |Запуск PlantUML и Saxon                                                       |
|PlantUML                  |Диаграммы в SVG                                                               |
|Saxon                     |Извлечение таблицы стадий работ из договора                                   |
|Unzip                     |Извлечение XML из DOCX                                                        |
|XeLaTeX (MiKTeX, TeX Live)|Верстка PDF                                                                   |
|Librsvg (rsvg-convert)    |Подготовка SVG для PDF                                                        |
