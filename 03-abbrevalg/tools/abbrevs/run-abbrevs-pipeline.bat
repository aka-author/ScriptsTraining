@echo off

set my_root=%~dp0

set input_document=%~dpnx1
set abbrev_table=%~dpnx2

set input_document_stem=%~dpn1
set input_abbrev_list=%~dpn1-abbrevs.txt
set input_abbrev_table=%~dpn1-abbrevs.md

python "%my_root%extract-abbrevs.py" "%input_document%" "%input_abbrev_list%"
python "%my_root%filter-abbrevs-table.py" "%input_abbrev_list%" "%abbrev_table%" "%input_abbrev_table%"
python "%my_root%update-abbrevs.py" "%input_document%" "%input_abbrev_table%"