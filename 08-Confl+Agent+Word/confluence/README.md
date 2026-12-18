# Скрипты Confluence (демо)

Токен **не хранить в `sample/`**. Порядок поиска (см. `confluence_config.py`):

1. `CONFLUENCE_API_TOKEN`
2. `SPELLBASE/work/confapi/confapitoken.txt` (основной путь)
3. `SPELLBASE/confluence/apitoken.txt` (устаревший)

| Файл | Назначение |
|------|------------|
| `confluence_config.py` | Сайт, e-mail, поиск токена, заголовки API; для scoped-токенов (`ATATT…`) — REST через `api.atlassian.com/ex/confluence/{cloudId}/…` |
| **`fetch-page-tree.py`** | Задание по URL → BFS по Confluence + внешние ссылки (1 уровень) → `knowledge-base/live/{id}/` |
| `fetch-page-tree.bat` | Обертка: `PAGE_ID` или полный URL |
| `confluence_links.py` | Разбор ссылок из `body.storage` (модуль для fetch) |
| `test_confluence_fetch.py` | Офлайн-тесты разбора ссылок (`python test_confluence_fetch.py`) |

Запуск fetch (из `sample/` или с полным путем):

```text
python confluence\fetch-page-tree.py --url "https://docs-demotest.atlassian.net/wiki/spaces/~712020df3181735d0146aa81dde85d902680ce/pages/425985"

confluence\fetch-page-tree.bat 425985
```

Описание алгоритма: `docs/design/skill/confluence-fetch-tree.md`.  
Выход: `knowledge-base/live/{page_id}/` (см. `knowledge-base/README.md`).

Устаревшие скрипты (publish, export, probe): `SPELLBASE/trash/2026-10-07/confluence/`.
