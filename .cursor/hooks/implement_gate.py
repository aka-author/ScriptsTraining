#!/usr/bin/env python3
"""Cursor hooks: enforce .cursor/rules/kbr.mdc §1 (Mutabor gate)."""
from __future__ import annotations

import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
STATE_DIR = ROOT / ".cursor" / "state"
FLAG_FILE = STATE_DIR / "mutabor-active"

MUTABOR_RE = re.compile(r"Мутабор", re.IGNORECASE)

MUTATING_TOOLS = frozenset({
    "Write",
    "StrReplace",
    "Delete",
    "EditNotebook",
    "Shell",
    "GenerateImage",
    "Task",
    "SwitchMode",
    "CallMcpTool",
})

DENY_USER = (
    "Заблокировано: в этом сообщении нет Мутабор. "
    "См. .cursor/rules/kbr.mdc §1. Напишите Мутабор в том же сообщении, что и задачу."
)
DENY_AGENT = (
    "BLOCKED by Мутабор hook (kbr.mdc §1): no Мутабор in the current user message. "
    "Do not call mutating tools. Reply with text only."
)


def load_input() -> dict:
    raw = sys.stdin.read()
    if not raw.strip():
        return {}
    return json.loads(raw)


def emit(obj: dict) -> None:
    sys.stdout.write(json.dumps(obj, ensure_ascii=False))


def prompt_text(data: dict) -> str:
    for key in ("prompt", "user_message", "message", "text"):
        value = data.get(key)
        if isinstance(value, str) and value.strip():
            return value
    return ""


def tool_name(data: dict) -> str:
    return data.get("tool_name") or data.get("toolName") or data.get("tool") or ""


def has_mutabor(text: str) -> bool:
    return bool(MUTABOR_RE.search(text or ""))


def set_flag(active: bool) -> None:
    STATE_DIR.mkdir(parents=True, exist_ok=True)
    if active:
        FLAG_FILE.write_text("1", encoding="utf-8")
    elif FLAG_FILE.exists():
        FLAG_FILE.unlink()


def flag_active() -> bool:
    return FLAG_FILE.is_file()


def on_submit(data: dict) -> None:
    set_flag(has_mutabor(prompt_text(data)))
    emit({"continue": True})


def on_pretool(data: dict) -> None:
    tool = tool_name(data)
    if tool in MUTATING_TOOLS and not flag_active():
        emit({
            "permission": "deny",
            "user_message": DENY_USER,
            "agent_message": DENY_AGENT,
        })
        return
    emit({"permission": "allow"})


def on_shell(data: dict) -> None:
    if not flag_active():
        emit({
            "permission": "deny",
            "user_message": DENY_USER,
            "agent_message": DENY_AGENT,
        })
        return
    emit({"permission": "allow"})


def on_stop(_data: dict) -> None:
    set_flag(False)
    emit({})


def main() -> int:
    event = (sys.argv[1] if len(sys.argv) > 1 else "pretool").lower()
    data = load_input()
    handlers = {
        "submit": on_submit,
        "pretool": on_pretool,
        "shell": on_shell,
        "stop": on_stop,
    }
    handler = handlers.get(event, on_pretool)
    try:
        handler(data)
    except Exception as exc:  # fail closed for mutating paths
        if event in {"pretool", "shell"}:
            emit({
                "permission": "deny",
                "user_message": f"Мутабор hook error: {exc}",
                "agent_message": DENY_AGENT,
            })
        else:
            emit({"continue": True})
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
