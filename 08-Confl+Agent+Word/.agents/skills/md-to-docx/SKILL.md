---
name: md-to-docx
description: Собрать DOCX из сохраненного Markdown на активной вкладке через publish-docx.bat.
disable-model-invocation: true
---

# Markdown → DOCX

Выполнять, если пользователь вызвал `/md-to-docx` или попросил собрать DOCX из открытого файла.

1. На активной вкладке — файл `.md`; сохранить на диск, если есть несохраненные изменения.
2. Из корня папки `sample` выполнить:

```bat
use-cases\publish-docx.bat "<полный путь к этому .md>"
```

3. Результат: `docx\<имя_файла>.docx`. Скрипты и шаблон не менять.
