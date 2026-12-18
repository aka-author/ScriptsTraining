# Технические неточности в README учебных примеров

Дата проверки: 2026-12-18. Сверка: корневые `README.md` в каталогах `01-publishing-docs` … `10-Docusaurus` с фактическими скриптами и типичным терминалом Cursor/VS Code (PowerShell или bash из корня примера).

**Актуальный план исправления** (с отбором по лаконичности): `work/readme-fix-plan.md`. Замечания рецензента (`readme-review-recommendations.md`) в README переносят только в сжатом виде по этому плану.

## Сквозные ошибки (все или почти все README)

|ID|Суть|Где|Как должно быть|
|---|---|---|---|
|X-01|Запуск `.sh` без префикса `./`|Таблицы «Скрипт» и фразы «очистка» в `01`–`06`, частично пути в тексте|Из корня примера в bash: `./tools/publish.sh`, `./tools/clean.sh` и т. д. Вызов `tools/publish.sh` ищет команду в `PATH`, а не файл в репозитории.|
|X-02|Запуск `.bat` без префикса `.\`|Таблицы запуска в `01`–`06`, `08`, `09`; очистка `tools\clean.bat`|В терминале VS Code/Cursor на Windows (PowerShell по умолчанию): `.\tools\publish.bat`, `.\tools\clean.bat`. Форма `tools\publish.bat` в PowerShell не выполняется как локальный скрипт.|
|X-03|Нет явного условия «текущая папка — корень примера»|Все README с командами запуска|Перед таблицей запуска: одна фраза — сначала `cd` в корень каталога примера, затем команда с `.\` или `./`.|
|X-04|Пути в таблице «Входные данные» смешаны с командами запуска без пояснения|Строки вида `` `tools/publish.sh` `` в колонке «Путь» (`01` и др.)|В колонке пути — только расположение файла; рабочая команда — в «Как решена задача» с `.\` / `./`.|

## По примерам

### `01-publishing-docs/README.md`

|ID|Строка/фрагмент|Ошибка|Исправление|
|---|---|---|---|
|01-01|Выход `out/*.html`|Скрипт `tools/publish.bat` и `publish.sh` публикуют только `content/opz-25-nalog-domashniy-pitomets.md` → один файл `out/opz-25-nalog-domashniy-pitomets.html`. `tz-nalog-domashniy-pitomets.md` в скрипте не указан.|Указать конкретный выходной HTML или явно: второй md — для ручной подстановки в скрипт.|
|01-02|Таблица запуска `tools/publish.sh`|См. X-01|`./tools/publish.sh`|
|01-03|Таблица запуска `tools\publish.bat`|См. X-02|`.\tools\publish.bat`|

### `02-coding-basics/README.md`

|ID|Строка/фрагмент|Ошибка|Исправление|
|---|---|---|---|
|02-01|`tools/test-win.bat`, `tools/test-bash.sh`|Файлы лежат в **корне** примера: `test-win.bat`, `test-bash.sh`, не в `tools/`.|`.\test-win.bat`, `./test-bash.sh`|
|02-02|Запуск `merge-content.bat` / `.sh` без аргументов|`merge-content.*` требуют **два** аргумента: каталог входа и путь к выходному файлу (см. `test-win.bat`, `test-bash.sh`).|`.\tools\merge-content.bat content out\poem-bat.txt` (и аналог для sh/py/vbs). Либо указать только тестовые оболочки как точку входа для учебника.|
|02-03|«(также `.vbs`, `.py`)»|VBS: нужен `cscript tools\merge-content.vbs …` с двумя аргументами; `.bat` сам по себе не запускает vbs. Python: `python3 tools/merge-content.py content out/poem-py.txt` (как в `test-bash.sh`).|Отдельные строки или отсылка к `test-*.bat` / `test-bash.sh`.|
|02-04|Проверка: `tools/test-bash.sh`|См. 02-01 и X-01|`./test-bash.sh`|
|02-05|`content/line1.txt` … `line8.txt`|Во второй части диапазона пропущен префикс `content/`.|`content/line1.txt` … `content/line8.txt`|

### `03-filtering-abbrevs/README.md`

|ID|Строка/фрагмент|Ошибка|Исправление|
|---|---|---|---|
|03-01|Запуск `.bat` / `.sh`|X-02, X-01|`.\tools\filter-abbrevs.bat`, `./tools/filter-abbrevs.sh`|
|03-02|Очистка `tools/clean.bat` или `tools/clean.sh`|X-02, X-01|`.\tools\clean.bat` или `./tools/clean.sh`|

### `04-ZOO-XSLT/README.md`

|ID|Строка/фрагмент|Ошибка|Исправление|
|---|---|---|---|
|04-01|Запуск|X-02, X-01|`.\tools\publish-zoo.bat`, `./tools/publish-zoo.sh`|

### `05-DOCX-XSLT/README.md`

|ID|Строка/фрагмент|Ошибка|Исправление|
|---|---|---|---|
|05-01|Запуск|X-02, X-01|`.\tools\extract-phases-table.bat`, `./tools/extract-phases-table.sh`|
|05-02|Очистка|X-02, X-01|С префиксами `.\` / `./`|

### `06-publishing-pipeline/README.md`

|ID|Строка/фрагмент|Ошибка|Исправление|
|---|---|---|---|
|06-01|Make/Ant таблицы|X-02, X-01|`.\tools\build-with-make.bat`, `./tools/build-with-make.sh` и т. д.|
|06-02|Очистка|X-02, X-01|С префиксами|

### `07-abbrevs-VBA/README.md`

|ID|Строка/фрагмент|Ошибка|Исправление|
|---|---|---|---|
|07-01|—|Запуск через терминал не описан (только Word UI) — неточностей по `.\` / `./` нет.|—|
|07-02|Макрос `InsertAbbreviationTable`|Имя не проверялось по содержимому `.docm` в этой сверке; при расхождении с VBA в документе README введет в заблуждение.|Сверить с макросами в `Техническое_задание_учебный_пример.docm`.|

### `08-Confl+Agent+Word/README.md`

|ID|Строка/фрагмент|Ошибка|Исправление|
|---|---|---|---|
|08-01|Шаг 1 `confluence\fetch-page-tree.bat`|В PowerShell нужен `.\confluence\fetch-page-tree.bat`.|Префикс `.\`, путь от корня примера.|
|08-02|Шаг 3 `use-cases\publish-docx.bat content\tz-...`|Оболочка ожидает аргумент — путь к Markdown (`publish-docx.bat`); в PowerShell: `.\use-cases\publish-docx.bat .\content\tz-nalog-domashniy-pitomets.md` (или абсолютный путь).|Явно: запуск из корня примера, `.\` у bat и у аргумента при необходимости.|
|08-03|Выгрузка «где есть Python»|Для полного шага 1 на Windows всё равно bat из `confluence/`; без конфигурации API выгрузка не заработает (в README не сказано).|При необходимости — одна фраза про конфигурацию Confluence (вне scope запуска, но пробел для участника).|

### `09-architecture-to-md/README.md`

|ID|Строка/фрагмент|Ошибка|Исправление|
|---|---|---|---|
|09-01|Назначение: «через `build.bat`»|Файл лежит в `tools/build.bat`, не в корне.|`tools\build.bat` или полный путь с `.\`.|
|09-02|Таблица запуска|Строки 1–3: X-02 (`.\tools\build.bat` …)|Единообразно `.\tools\…`|
|09-03|N8n: `` `tools/n8n/start-local-n8n.bat` ``|Смешение `/` и отсутствие `.\` для Windows; в PowerShell — `.\tools\n8n\start-local-n8n.bat`.|Обратные слэши и `.\`|
|09-04|Очистка `tools\clean.bat`|X-02|`.\tools\clean.bat`|

### `10-Docusaurus/README.md`

|ID|Строка/фрагмент|Ошибка|Исправление|
|---|---|---|---|
|10-01|«Команды из корня примера»|Уточнение верное; для npm префикс `.\` не нужен.|—|
|10-02|Таблица npm|В `package.json` есть `npm run clear`, в README не перечислен.|Добавить строку или не считать ошибкой запуска (пропуск команды).|

## Рекомендуемое правило для `work/req-for-readmes-in-samples.md` (еще не внесено)

|Требование|Формулировка|
|---|---|
|Корень примера|Команды даны для текущей папки = корень каталога примера.|
|Bash|Локальные скрипты: `./tools/имя.sh` (и `./test-bash.sh` в корне).|
|PowerShell (VS Code/Cursor)|Локальные `.bat`: `.\tools\имя.bat`, `.\confluence\…`, `.\use-cases\…`.|
|Не путать|Колонка «Путь» во входных данных — не дублирует синтаксис вызова из терминала.|

## Что не считалось ошибкой

- Пути к **файлам** в prose (`tools/make/cfg.mk`, `src/zoo.xml`) без `.\`/`./` — это не команды shell.
- `npm install` / `npm run build` — вызов через npm, префикс не требуется.
- Классический `cmd.exe` иногда принимает `tools\file.bat` без `.\`; README ориентирован на типичный терминал редактора (PowerShell), где это неверно.