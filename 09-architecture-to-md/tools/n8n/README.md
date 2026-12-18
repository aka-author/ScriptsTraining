# n8n workflow for arch2md

This directory contains an n8n implementation equivalent to `tools/Makefile`.

Import `arch2md-makefile-equivalent.workflow.json` into n8n, then run the workflow from the manual trigger.

The workflow executes these steps:

1. Create `tmp`, `tmp/img`, and `out`.
2. Split into parallel branches: render `src/processes/*.wsd` to SVG with PlantUML and transform `src/arch/EasyKYC.archimate` to `tmp/archdesc.md` with Saxon.
3. Join after pictures and XSLT are both done.
4. Split into parallel branches: convert Markdown to `out/archdesc.pdf` and convert Markdown to `tmp/input.tex` with Pandoc.
5. Join after PDF and final TeX are both done, then finish.

The workflow calls the PowerShell scripts in `scripts/` so Windows paths and quoting stay explicit.

Expected local tools are the same as in the Makefile:

- `C:\PlantUML\bin\plantuml.jar`
- `C:\Saxon\saxon9.jar`
- `C:\Program Files\Pandoc\pandoc.exe`
- `C:\rsvg\bin`
- `C:\tex\MiKTeX\miktex\bin\x64`

## Local n8n startup

Recent n8n versions do not support fully disabling the login screen. For local use, `start-local-n8n.bat` starts n8n bound to `127.0.0.1` and sets a long session duration so the browser should stay signed in after the first login.

The workflow uses Function nodes that call local PowerShell scripts. `start-local-n8n.bat` sets `NODE_FUNCTION_ALLOW_BUILTIN=child_process`, which is required for those Function nodes.
