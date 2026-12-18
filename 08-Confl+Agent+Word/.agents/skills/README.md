# Agent Skills (VS Code / Codex)

Скиллы в `.agents/skills/` — для VS Code Agent Skills и Codex. Не дублировать в `.cursor/skills/`.

| Скилл | Назначение |
|-------|------------|
| [opz-from-confluence](opz-from-confluence/SKILL.md) | Задание Confluence → `fetch-page-tree.py` → ОПЗ в `content/` по `OPZ-template.md` / `OPZ-requirements.md`; перед сдачей — `content/check_opz_frontmatter.py` |
| [md-to-docx](md-to-docx/SKILL.md) | Утвержденный ОПЗ `.md` → DOCX через `use-cases/publish-docx.bat` |

План, команды воспроизведения и приемка: [docs/design/skill/plan-opz-agent-skill.md](../../docs/design/skill/plan-opz-agent-skill.md).  
Fetch: [confluence-fetch-tree.md](../../docs/design/skill/confluence-fetch-tree.md).
