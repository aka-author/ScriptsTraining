@echo off
set "TOOLS=%~dp0"
set "CONTENT=%TOOLS%..\content\"
python "%TOOLS%extract-abbrevs.py" "%CONTENT%tz-nalog-domashniy-pitomets.md" "%CONTENT%tz-nalog-domashniy-pitomets.md.abbrevs.txt"
python "%TOOLS%filter-abbrevs-table.py" "%CONTENT%tz-nalog-domashniy-pitomets.md.abbrevs.txt" "%CONTENT%abbrevs.md"