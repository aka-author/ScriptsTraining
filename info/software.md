# Программные средства учебного курса

В контейнере установлены программы для примеров, отмеченных в README как поддерживаемые в учебном контейнере. На рабочем компьютере устанавливают средства, нужные для тех же примеров на выбранной ОС; примеры **07**, **08** и **09** по README рассчитаны на Windows, пример **10** дополнительно требует Node.js и npm.

## Программы в контейнере

Программы в контейнере доступны из командной строки. В таблице ниже перечислены средства, которые участвуют в примерах (часть из них вызывают скрипты и make/Ant, а не слушатель напрямую); служебные зависимости образа не перечислены.

|Программа   |Назначение                                                                               |Команда запуска                                                    |
|------------|-----------------------------------------------------------------------------------------|-------------------------------------------------------------------|
|Java        |Запуск Saxon, PlantUML и Apache Ant                                                      |`java -jar <файл>.jar`                                             |
|Python 3    |Интерпретатор скриптов примеров                                                          |`python3 <скрипт>.py`                                              |
|Pandoc      |Преобразование Markdown в HTML, DocBook XML и PDF (с помощью XeLaTeX)                    |`pandoc <параметры>`                                               |
|XeLaTeX     |Верстка PDF из LaTeX, подготовленного Pandoc                                             |`xelatex <файл>.tex`                                               |
|Saxon-HE 9  |XSLT-процессор                                                                           |`java -jar /opt/saxon/saxon9.jar -s:<вход> -xsl:<стиль> -o:<выход>`|
|PlantUML    |Генератор диаграмм из текстового описания                                                |`plantuml <файл>.puml`                                             |
|Graphviz    |Раскладка графов для PlantUML и преобразование DOT в изображения (пример 08)             |`dot <параметры>`                                                  |
|rsvg-convert|Преобразование SVG при публикации PDF                                                    |`rsvg-convert <параметры>`                                         |
|xmllint     |Проверка XML по схеме XSD (пример 04)                                                    |`xmllint <параметры>`                                              |
|GNU Make    |Система сборки по файлам Makefile                                                        |`make -C <папка>`                                                  |
|Apache Ant  |Система сборки по файлам XML                                                             |`ant -f <файл>.xml`                                                |
|unzip       |Распаковщик архивов ZIP и файлов DOCX                                                    |`unzip <архив>`                                                    |
|zip         |Упаковщик архивов ZIP                                                                    |`zip <архив> <файлы>`                                              |
|curl        |Средство передачи данных по HTTP и HTTPS                                                 |`curl <адрес>`                                                     |
|mc          |Файловый менеджер Midnight Commander                                                     |`mc`                                                               |
|micro       |Текстовый редактор                                                                       |`micro <файл>`                                                     |
|Hermes Agent|Заполнение расшифровок новых сокращений в примере `06` (сами сокращения добавляет Python)|`hermes chat <параметры>`                                          |
|Node.js     |Среда выполнения Docusaurus в примере `10`                                               |`node <скрипт>`                                                    |
|npm         |Установка зависимостей и сценарии npm в примере `10-Docusaurus`                          |`npm install`, `npm run build`                                     |
|Git         |Система управления версиями: фиксация изменений, ветки, история                          |`git <подкоманда>`                                                 |

Поставка в `/work/samples-2026-12` при сборке образа **без** каталога `.git` не заменяет рабочий репозиторий для упражнений по Git: репозиторий курса подключают к контейнеру томом (`-v` с хоста). Перед первым коммитом задайте `git config --global user.name "<имя>"` и `git config --global user.email "<адрес электронной почты>"`. При «dubious ownership» у **примонтированного** доверенного репозитория добавьте только его путь: `git config --global --add safe.directory /work/…`. Состав образа — в `docker/Dockerfile`.

В примере `06-publishing-pipeline` ключи для Hermes задают make (`cfg.mk`) и Ant (`cfg.xml`); `HERMES_HOME` передают при запуске агента. Hermes **не обязателен**: расшифровки можно внести вручную (см. README примера 06). Команда `hermes` уже есть в контейнере.

В примере `10-Docusaurus` нужен Node.js **не ниже 20.0** (проверьте `node --version` и `npm --version`). Из корня примера: `npm install`, затем `npm run start` или `npm run build`.

Переменные окружения контейнера приведены в таблице ниже.

|Переменная    |Значение                    |
|--------------|----------------------------|
|`PLANTUML_JAR`|`/opt/plantuml/plantuml.jar`|
|`GRAPHVIZ_DOT`|`/usr/bin/dot`              |
|`LANG`        |`C.UTF-8`                   |
|`LC_ALL`      |`C.UTF-8`                   |
|`TZ`          |`Europe/Moscow`             |

## Установка программ на рабочий компьютер

Для запуска примеров без контейнера на рабочий компьютер устанавливают программы, которые участвуют в сборке на выбранной ОС. Файловый менеджер, текстовый редактор и curl для сборки не нужны.

Скрипты вызывают программы по-разному: одни — по **абсолютным путям** из конфигурации примера, другие — по **имени команды** из `PATH`. При отличии локальных путей сверяйте настройки с README соответствующего примера; менять скрипты курса не требуется.

**GNU make** для примера `06` должен быть не ниже **4.2** (в `update-abbrev-table.mk` используется `.SHELLSTATUS`). Проверка `make --version` должна показать версию 4.2 или новее, а не только факт наличия make.

Дополнительно для локальной работы (не для всех примеров сразу):

|Продукт                                      |Зачем                                                                                               |
|---------------------------------------------|----------------------------------------------------------------------------------------------------|
|Git                                          |Упражнения по Git вне контейнера                                                                    |
|Node.js (≥ 20.0) и npm                       |Пример `10-Docusaurus`                                                                              |
|Hermes CLI                                   |Автоматическое заполнение расшифровок в примере `06` (необязательно; ключи — README примера `06`)   |
|Microsoft Word (настольная версия, Windows)  |Пример `07` (макрос VBA) и пример `08` (автоматизация Word)                                         |
|Cursor                                       |Агентский этап примера `08`                                                                         |
|Windows Script Host (компонент Windows)      |Должен быть доступен в системе для сборки DOCX в примере `08`; отдельно не загружают                |
|Шрифт Times New Roman                        |Пример `09` в Windows; не устанавливают отдельно, если шрифт уже в системе                          |

В процедурах ниже шаги **без пометки «по выбору»** относятся к основным примерам на данной ОС. Команды `hermes --version`, `node --version` и `npm --version` выполняйте только если устанавливали Hermes или Node.js для соответствующего примера.

### Saxon-HE 9 и PlantUML (общие сведения)

Версии, как в учебном контейнере: Saxon-HE **9.9.1-8**, PlantUML **1.2026.2**.

**Saxon-HE 9** — сохраните JAR под именем `saxon9.jar`:

- URL: `https://repo1.maven.org/maven2/net/sf/saxon/Saxon-HE/9.9.1-8/Saxon-HE-9.9.1-8.jar`
- Linux и macOS: каталог `/opt/saxon/`
- Windows: каталог `C:\Saxon\`

**PlantUML** — сохраните JAR как `plantuml.jar`:

- URL: `https://github.com/plantuml/plantuml/releases/download/v1.2026.2/plantuml-1.2026.2.jar`
- Linux и macOS (путь в `01-publishing-docs/tools/publish.sh`): `/opt/plantuml/plantuml.jar`
- Windows: `C:\PlantUML\bin\plantuml.jar`

Примеры размещения (Linux или macOS с `sudo`):

```bash
sudo mkdir -p /opt/saxon /opt/plantuml
sudo curl -fsSL -o /opt/saxon/saxon9.jar \
  https://repo1.maven.org/maven2/net/sf/saxon/Saxon-HE/9.9.1-8/Saxon-HE-9.9.1-8.jar
sudo curl -fsSL -o /opt/plantuml/plantuml.jar \
  https://github.com/plantuml/plantuml/releases/download/v1.2026.2/plantuml-1.2026.2.jar
```

Процедуры по ОС — ниже.

### Linux

Процедура рассчитана на **Ubuntu 24.04**; в других дистрибутивах набор пакетов и версии могут отличаться — адаптируйте установку. Перед началом: права `sudo`, доступ в интернет.

1. `sudo apt-get update`

2. Пакеты сборки:

   ```bash
   sudo apt-get install -y openjdk-21-jre-headless python3 python3-venv pandoc texlive-xetex texlive-latex-extra texlive-lang-cyrillic texlive-fonts-recommended fonts-liberation librsvg2-bin libxml2-utils graphviz make ant unzip zip curl ca-certificates
   ```

3. Saxon и PlantUML — команды из раздела «Saxon-HE 9 и PlantUML (общие сведения)».

4. **По выбору — пример `10`:** Node.js **≥ 20.0**. Пакет `nodejs` из Ubuntu 24.04 (ветка 18) не подходит. По [инструкции NodeSource](https://github.com/nodesource/distributions) для поддерживаемой LTS (например ветки **24**) **выполните** скрипт `setup_24.x` — он настраивает apt-репозиторий NodeSource; затем установите пакет `nodejs`:

   ```bash
   curl -fsSL https://deb.nodesource.com/setup_24.x | sudo -E bash -
   sudo apt-get install -y nodejs
   node --version
   npm --version
   ```

5. **По выбору — пример `06` (Hermes):** [официальная установка CLI](https://hermes-agent.nousresearch.com/docs/getting-started/installation) или способ учебного контейнера (venv и `hermes-agent` из PyPI; не входит в официально поддерживаемые способы). Ключи — README примера `06`.

6. **По выбору — упражнения по Git:**

   ```bash
   sudo apt-get install -y git
   ```

7. Проверка обязательных средств:

   ```bash
   java -version
   python3 --version
   pandoc --version
   xelatex --version
   xmllint --version
   dot -V
   rsvg-convert --version
   unzip -v | head -n 1
   java -jar /opt/saxon/saxon9.jar -?
   java -jar /opt/plantuml/plantuml.jar -version
   make --version | head -n 1
   ant -version
   ```

8. **По выбору:** после установки Hermes — `hermes --version`; после установки Git — `git --version`.

### macOS

Homebrew (`https://brew.sh/`), при необходимости — [Apple Command Line Tools](https://developer.apple.com/documentation/xcode/installing-the-command-line-tools). Префикс: `$(brew --prefix)`.

1. `brew install --cask temurin@21`

2. `brew install python pandoc librsvg graphviz ant make`

3. GNU make **≥ 4.2**: при необходимости добавьте в `PATH` каталог `gnubin` из `brew info make` (часто `$(brew --prefix)/opt/make/libexec/gnubin`). Проверка: `make --version | head -n 1`.

4. `brew install --cask mactex-no-gui`

5. Saxon — команды из раздела «Saxon-HE 9 и PlantUML (общие сведения)» в `/opt/saxon/saxon9.jar`.

6. **PlantUML — две установки с разным назначением (не дублируйте без нужды):**
   - пример **`01-publishing-docs`**: JAR `/opt/plantuml/plantuml.jar` — разместите по общему разделу (как в `publish.sh`);
   - пример **`06-publishing-pipeline`**: отдельно выполните `brew install plantuml`; в `cfg.mk` и `cfg.xml` для macOS задан JAR Homebrew (типично `$(brew --prefix)/opt/plantuml/libexec/plantuml.jar`) и `rsvg-convert` из Homebrew. При другом префиксе Homebrew сверьте `plantuml_jar`, `rsvg_bin` и остальные пути в конфигурации примера `06`.

7. **По выбору — пример `10`:** поддерживаемая LTS Node.js **≥ 20.0**, например `brew install node@24`, добавьте `$(brew --prefix node@24)/bin` в `PATH`, затем `node --version` и `npm --version`.

8. **По выбору — Hermes:** [официальная установка](https://hermes-agent.nousresearch.com/docs/getting-started/installation) или способ учебного контейнера (см. Linux).

9. **По выбору — Git:** проверьте `git --version` (часто доступен после Command Line Tools); при необходимости `brew install git`.

10. Проверка обязательных средств:

   ```bash
   java -version
   python3 --version
   pandoc --version
   /Library/TeX/texbin/xelatex --version
   xmllint --version
   dot -V
   rsvg-convert --version
   unzip -v | head -n 1
   java -jar /opt/saxon/saxon9.jar -?
   make --version | head -n 1
   ant -version
   ```

   PlantUML: проверьте JAR выбранного примера — `java -jar /opt/plantuml/plantuml.jar -version` для **`01`** или `java -jar "$(brew --prefix)/opt/plantuml/libexec/plantuml.jar" -version` для **`06`** (путь сверьте с `cfg.mk`).

11. **По выбору:** `hermes --version`, `git --version`.

### Windows

Рекомендуемый порядок: Java → Python → Pandoc → MiKTeX → Saxon → Graphviz → PlantUML → rsvg-convert → xmllint → UnZip → GNU make (≥ 4.2) → Ant → Git (по выбору) → Node.js (по выбору, пример `10`) → Hermes (по выбору).

Для примера `06` через **make** с Hermes в `update-abbrev-table.mk` используется командная подстановка `$(cat …)`; обычный **cmd** ее не поддерживает. Нужна среда с совместимым GNU make и оболочкой либо сборка через **Ant** (README примера `06`).

#### Установка Java

1. Скачайте `jdk-21_windows-x64_bin.exe` с `https://www.oracle.com/java/technologies/downloads/` и запустите установщик.

2. Проверка: `java -version`.

#### Установка Python

Пример `06` в `cfg.mk` вызывает **`C:\Python312\python.exe`**; другие примеры Windows часто используют команду **`python`** из `PATH`.

1. Скачайте Python 3.12 с `https://www.python.org/downloads/`, запустите установщик, включите **Add python.exe to PATH**, задайте каталог установки `C:\Python312` (или сверьте `python` в `cfg.mk` / `cfg.xml` с фактическим путем локально).

2. Проверка: `python --version` и `C:\Python312\python.exe --version` (или ваш настроенный путь).

#### Установка Pandoc

1. Скачайте `pandoc-<версия>-windows-x86_64.msi` с `https://github.com/jgm/pandoc/releases` и запустите установщик (по умолчанию `C:\Program Files\Pandoc`).

2. Проверка: `pandoc --version`.

#### Установка MiKTeX

1. Скачайте `basic-miktex-<версия>-x64.exe` с `https://miktex.org/download`, запустите установщик: **Install for me only**, каталог `C:\tex\MiKTeX`.

2. MiKTeX Console → **Settings** → **You can install missing packages on-the-fly** → **Yes**.

3. Проверка: `C:\tex\MiKTeX\miktex\bin\x64\xelatex.exe --version`.

#### Установка Saxon-HE 9

1. Создайте `C:\Saxon`. Скачайте JAR по URL из раздела «Saxon-HE 9 и PlantUML (общие сведения)» и сохраните как `C:\Saxon\saxon9.jar`.

2. Проверка: `java -jar C:\Saxon\saxon9.jar -?`.

#### Установка Graphviz

Пример `08`: `C:\Graphviz\bin\dot.exe` в `tools/cfg/cfg.bat`.

1. Скачайте установщик с `https://graphviz.org/download/` и установите в `C:\Graphviz` (или сверьте `graphvizDotExe` в `cfg.bat`).

2. Проверка: `C:\Graphviz\bin\dot.exe -V`.

#### Установка PlantUML

1. Создайте `C:\PlantUML\bin`. Скачайте `plantuml-1.2026.2.jar` (URL в общем разделе) и сохраните как `C:\PlantUML\bin\plantuml.jar`.

2. Проверка: `java -jar C:\PlantUML\bin\plantuml.jar -version` и взаимодействие с Graphviz: `java -jar C:\PlantUML\bin\plantuml.jar -testdot`.

#### MSYS2 (предварительно для rsvg-convert и xmllint)

1. Установите [MSYS2](https://www.msys2.org/) в каталог `C:\msys64` (если каталог другой — замените путь в шагах ниже).

2. В терминале **MSYS2 UCRT64** выполните полное обновление по [инструкции MSYS2](https://www.msys2.org/docs/updating/): `pacman -Syu`; когда pacman предложит закрыть терминалы, подтвердите закрытие, снова откройте **MSYS2 UCRT64** и повторите `pacman -Syu`, пока обновление не завершится без запроса на перезапуск.

#### Установка rsvg-convert

Пример `06` ожидает `C:\rsvg\bin` в `cfg.mk`.

1. В **MSYS2 UCRT64** (после обновления из предыдущего раздела):

   ```bash
   pacman -S --noconfirm mingw-w64-ucrt-x86_64-librsvg
   ```

2. Создайте `C:\rsvg\bin`. В **MSYS2 UCRT64** скопируйте `rsvg-convert.exe` и зависимости из каталога UCRT64:

   ```bash
   mkdir -p /c/rsvg/bin
   cp /ucrt64/bin/rsvg-convert.exe /c/rsvg/bin/
   ldd /ucrt64/bin/rsvg-convert.exe | awk '/=>/ { print $3 }' | while read dll; do
     case "$dll" in
       /ucrt64/bin/*) cp -f "$dll" /c/rsvg/bin/ ;;
     esac
   done
   ```

3. Проверка в **cmd** Windows (не в терминале MSYS2), чтобы в `PATH` не мешали библиотеки MSYS2:

   ```bat
   C:\rsvg\bin\rsvg-convert.exe --version
   ```

   Преобразование SVG в PDF — либо готовый SVG из учебных материалов (из корня репозитория курса), либо штатная сборка PDF в примере `06` по README; оба варианта не нужны.

   ```bat
   C:\rsvg\bin\rsvg-convert.exe -f pdf -o C:\rsvg\test.pdf 06-publishing-pipeline\content\img\pitomets.svg
   ```

   Должен появиться файл `C:\rsvg\test.pdf`. Если средства для примера `06` уже установлены, достаточно сборки PDF по README примера `06-publishing-pipeline` — отдельный вызов с `test.pdf` не обязателен.

#### Установка xmllint

Пример `04` ожидает `C:\libxml\bin\xmllint.exe` в `publish-zoo.bat`.

1. В **MSYS2 UCRT64**:

   ```bash
   pacman -S --noconfirm mingw-w64-ucrt-x86_64-libxml2
   ```

2. Создайте `C:\libxml\bin`. В **MSYS2 UCRT64**:

   ```bash
   mkdir -p /c/libxml/bin
   cp /ucrt64/bin/xmllint.exe /c/libxml/bin/
   ldd /ucrt64/bin/xmllint.exe | awk '/=>/ { print $3 }' | while read dll; do
     case "$dll" in
       /ucrt64/bin/*) cp -f "$dll" /c/libxml/bin/ ;;
     esac
   done
   ```

3. Проверка в **cmd** Windows (не в терминале MSYS2):

   ```bat
   C:\libxml\bin\xmllint.exe --version
   cd /d <корень репозитория курса>\04-ZOO-XSLT
   C:\libxml\bin\xmllint.exe --schema tools\xsd\zoo.xsd --noout src\zoo.xml
   ```

   Критерий — успешная валидация XML (команда завершается без ошибок). Альтернатива: запуск `tools\publish-zoo.bat` по README примера `04-ZOO-XSLT`.

#### Установка UnZip

1. Скачайте дистрибутив Info-ZIP UnZip для Windows (например `https://sourceforge.net/projects/gnuwin32/files/unzip/`), распакуйте `unzip.exe` в `C:\zip`.

2. Проверка: `C:\zip\unzip.exe -v`.

#### Установка GNU Make

Версия **не ниже 4.2** (не любая «4.x»). Старые GnuWin32 не подходят.

1. Установите GNU make ≥ 4.2 для Windows, например из [EzWinPorts](https://sourceforge.net/projects/ezwinports/files/), так чтобы вместе с `make.exe` в `C:\make\bin` оказались необходимые сопутствующие файлы дистрибутива.

2. Проверка: `C:\make\bin\make.exe --version` — первая строка 4.2 или новее.

#### Установка Apache Ant

1. Скачайте [архив Apache Ant 1.10.17](https://archive.apache.org/dist/ant/binaries/apache-ant-1.10.17-bin.zip) и распакуйте его в `C:\Ant`.

2. Проверка: `C:\Ant\apache-ant-1.10.17\bin\ant.bat -version`.

#### Установка Git (по выбору)

Упражнения по Git вне контейнера; при настройке среды для make с Hermes может понадобиться совместимая оболочка.

1. Скачайте установщик с `https://git-scm.com/install/win` и запустите его.

2. Проверка: `git --version`.

#### Установка Node.js (по выбору, пример `10`)

1. Скачайте поддерживаемый LTS-установщик **≥ 20.0** с `https://nodejs.org/` и запустите его.

2. Проверка: `node --version`, `npm --version`.

#### Установка Hermes CLI (по выбору)

[Официальная установка](https://hermes-agent.nousresearch.com/docs/getting-started/installation) или venv и `hermes-agent` из PyPI (учебный контейнер). Ключи — README примера `06`. Проверка после установки: `hermes --version`.
