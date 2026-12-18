# -*- coding: utf-8 -*-
"""Публикация типовых требований из sugestions/stereoreq.md в Confluence (REST API)."""
from __future__ import annotations

import html
import json
import re
import time
import urllib.error
import urllib.request
from pathlib import Path

from confluence_config import SITE, api_content_base, api_headers, rest_api_root

ROOT = Path(__file__).resolve().parent.parent
STERE = ROOT / "sugestions" / "stereoreq.md"

PARENT_KINDS = "13762562"
PARENT_GENERAL = "13205505"

BANNER_RE = re.compile(
    r"<p><em>\s*Учебный типовый набор требований для семинара\.\s*"
    r"Не является нормативным документом заказчика\.\s*</em></p>",
    re.IGNORECASE,
)

BODY_REPLACEMENTS: list[tuple[re.Pattern[str], str]] = [
    (
        re.compile(
            r"Требования к патентоспособности результатов разработки не устанавливаются, "
            r"поскольку учебный пример не предусматривает создание патентоспособных результатов\."
        ),
        "Требования к патентоспособности результатов разработки не устанавливаются, "
        "если создание патентоспособных результатов не входит в предмет договора на создание АС.",
    ),
]

ARTICLES: list[tuple[str, str, str, int, int]] = [
    # title, parent_id, slug, start_line, end_line (1-based inclusive)
    ("Типовые требования к лингвистическому обеспечению", PARENT_KINDS, "ling", 242, 258),
    ("Типовые требования к программному обеспечению", PARENT_KINDS, "po", 259, 309),
    ("Типовые требования к техническому обеспечению", PARENT_KINDS, "to", 310, 331),
    ("Типовые требования к организационному обеспечению", PARENT_KINDS, "oo", 332, 374),
    ("Типовые требования к методическому обеспечению", PARENT_KINDS, "mo", 375, 388),
    ("Типовые требования к персоналу и пользователям", PARENT_GENERAL, "op", 415, 430),
    ("Типовые требования к показателям назначения", PARENT_GENERAL, "pn", 431, 451),
    ("Типовые требования к надежности", PARENT_GENERAL, "nr", 452, 466),
    ("Типовые требования по безопасности", PARENT_GENERAL, "bs", 467, 478),
    ("Типовые требования к эргономике и технической эстетике", PARENT_GENERAL, "er", 479, 493),
    ("Типовые требования к транспортабельности", PARENT_GENERAL, "tr", 494, 499),
    ("Типовые требования к эксплуатации и техническому обслуживанию", PARENT_GENERAL, "ex", 500, 515),
    ("Типовые требования к защите информации от НСД", PARENT_GENERAL, "ib", 516, 680),
    ("Типовые требования к сохранности информации при авариях", PARENT_GENERAL, "si", 681, 697),
    ("Типовые требования к защите от внешних воздействий", PARENT_GENERAL, "vv", 698, 707),
    ("Типовые требования к патентной чистоте", PARENT_GENERAL, "pc", 708, 721),
    ("Типовые требования к стандартизации и унификации", PARENT_GENERAL, "un", 722, 733),
    ("Типовые дополнительные требования (документирование, диагностика, сопровождаемость)", PARENT_GENERAL, "do", 734, 771),
]


def api_request(method: str, url: str, data: dict | None = None, retries: int = 5) -> dict:
    body = None
    headers = dict(api_headers())
    if data is not None:
        body = json.dumps(data).encode("utf-8")
        headers["Content-Type"] = "application/json"
    last: Exception | None = None
    for attempt in range(retries):
        req = urllib.request.Request(url, data=body, headers=headers, method=method)
        try:
            with urllib.request.urlopen(req, timeout=120) as r:
                raw = r.read().decode("utf-8")
                return json.loads(raw) if raw.strip() else {}
        except urllib.error.HTTPError as e:
            err = e.read().decode("utf-8", errors="replace")
            raise SystemExit(f"HTTP {e.code} {url}\n{err[:4000]}") from e
        except (urllib.error.URLError, TimeoutError) as e:
            last = e
            time.sleep(3 * (attempt + 1))
    raise SystemExit(f"API failed after {retries} attempts: {last}") from last


def fetch_page(page_id: str) -> dict:
    q = f"{api_content_base()}/{page_id}?expand=body.storage,version,space,children.page"
    return api_request("GET", q)


def child_titles(parent_id: str) -> dict[str, str]:
    data = fetch_page(parent_id)
    out: dict[str, str] = {}
    for c in data.get("children", {}).get("page", {}).get("results", []):
        out[c["title"]] = c["id"]
    return out


def strip_heading_numbers(line: str) -> str:
    m = re.match(r"^(#{1,6})\s+\d+(?:\.\d+)*\.?\s*(.*)$", line)
    if m:
        return f"{m.group(1)} {m.group(2).strip()}"
    m = re.match(r"^#\s+\d+\.\s+", line)
    if m:
        return re.sub(r"^#\s+\d+\.\s+", "# ", line)
    return line


def md_table_to_html(rows: list[list[str]]) -> str:
    if not rows:
        return ""
    head = rows[0]
    body = rows[1:]
    out = ["<table><tbody>"]
    out.append("<tr>" + "".join(f"<th><p>{html.escape(c)}</p></th>" for c in head) + "</tr>")
    for row in body:
        out.append("<tr>" + "".join(f"<td><p>{html.escape(c)}</p></td>" for c in row) + "</tr>")
    out.append("</tbody></table>")
    return "".join(out)


def inline_md(text: str) -> str:
    text = html.escape(text)
    text = re.sub(r"\*\*(.+?)\*\*", r"<strong>\1</strong>", text)
    text = re.sub(
        r"\[([^\]]+)\]\(([^)]+)\)",
        lambda m: f'<a href="{html.escape(m.group(2), quote=True)}">{html.escape(m.group(1))}</a>',
        text,
    )
    return text


def md_to_storage(md: str) -> str:
    lines = [strip_heading_numbers(l.rstrip("\n")) for l in md.splitlines()]
    parts: list[str] = []
    i = 0
    _table: list[list[str]] | None = None

    def flush_table():
        nonlocal _table
        if _table:
            parts.append(md_table_to_html(_table))
            _table = None

    while i < len(lines):
        line = lines[i]
        if not line.strip():
            flush_table()
            i += 1
            continue
        if line.strip() == "---":
            flush_table()
            i += 1
            continue
        if line.startswith("|"):
            flush_table()
            _table = []
            while i < len(lines) and lines[i].startswith("|"):
                cells = [c.strip() for c in lines[i].strip().strip("|").split("|")]
                if all(set(c) <= set("-: ") for c in cells):
                    i += 1
                    continue
                _table.append(cells)
                i += 1
            flush_table()
            continue
        hm = re.match(r"^(#{2,4})\s+(.+)$", line)
        if hm:
            flush_table()
            level = len(hm.group(1))
            tag = f"h{min(level, 4)}"
            parts.append(f"<{tag}>{inline_md(hm.group(2))}</{tag}>")
            i += 1
            continue
        if re.match(r"^[-*]\s+", line):
            flush_table()
            items: list[str] = []
            while i < len(lines) and re.match(r"^[-*]\s+", lines[i]):
                items.append(re.sub(r"^[-*]\s+", "", lines[i]).strip())
                i += 1
            parts.append("<ul>" + "".join(f"<li><p>{inline_md(it)}</p></li>" for it in items) + "</ul>")
            continue
        flush_table()
        para = [line]
        i += 1
        while i < len(lines) and lines[i].strip() and not lines[i].startswith(("#", "|", "-", "*")) and lines[i].strip() != "---":
            para.append(lines[i])
            i += 1
        text = " ".join(para)
        parts.append(f"<p>{inline_md(text)}</p>")
    flush_table()
    return "".join(parts)


def extract_md(start: int, end: int) -> str:
    all_lines = STERE.read_text(encoding="utf-8").splitlines()
    chunk = all_lines[start - 1 : end]
    # убрать верхний заголовок раздела с номером — заголовок уже в title страницы
    if chunk and chunk[0].startswith("##"):
        chunk = chunk[1:]
    return "\n".join(chunk).strip()


def create_page(space_key: str, parent_id: str, title: str, body_html: str) -> dict:
    url = rest_api_root() + "/content"
    payload = {
        "type": "page",
        "title": title,
        "space": {"key": space_key},
        "ancestors": [{"id": parent_id}],
        "body": {"storage": {"value": body_html, "representation": "storage"}},
    }
    return api_request("POST", url, payload)


def cleanse_storage_html(body: str) -> str:
    body = BANNER_RE.sub("", body, count=1)
    for pat, repl in BODY_REPLACEMENTS:
        body = pat.sub(repl, body)
    return body


def put_page(page_id: str, title: str, version: int, body: str) -> None:
    url = f"{api_content_base()}/{page_id}"
    payload = {
        "id": page_id,
        "type": "page",
        "title": title,
        "version": {"number": version + 1},
        "body": {"storage": {"value": body, "representation": "storage"}},
    }
    api_request("PUT", url, payload)


def strip_disclaimers_on_site() -> None:
    roots = (PARENT_KINDS, PARENT_GENERAL)
    for root in roots:
        data = fetch_page(root)
        pages = [(root, data["title"])] + [
            (c["id"], c["title"]) for c in data.get("children", {}).get("page", {}).get("results", [])
        ]
        for pid, _title in pages:
            page = fetch_page(pid)
            old = page["body"]["storage"]["value"]
            new = cleanse_storage_html(old)
            if new != old:
                put_page(pid, page["title"], page["version"]["number"], new)
                print(f"UPDATED {pid}")
            else:
                print(f"OK {pid}")
            time.sleep(0.3)


def update_parent(parent_id: str, intro: str, links: list[tuple[str, str, str]]) -> None:
    parent = fetch_page(parent_id)
    ver = parent["version"]["number"]
    space_key = parent["space"]["key"]
    items = []
    for pid, title, _ in links:
        href = f"{SITE}/wiki/spaces/{space_key}/pages/{pid}"
        items.append(
            f'<li><p><a href="{html.escape(href, quote=True)}">{html.escape(title)}</a></p></li>'
        )
    body = (
        f"<p>{html.escape(intro)}</p>"
        "<p>Статьи типового набора:</p>"
        "<ul>"
        + "".join(items)
        + "</ul>"
    )
    url = f"{api_content_base()}/{parent_id}"
    payload = {
        "id": parent_id,
        "type": "page",
        "title": parent["title"],
        "version": {"number": ver + 1},
        "body": {"storage": {"value": body, "representation": "storage"}},
    }
    api_request("PUT", url, payload)


def main() -> None:
    if not STERE.is_file():
        raise SystemExit(f"Нет файла {STERE}")

    created: list[tuple[str, str, str, str]] = []  # parent_id, page_id, title, slug

    for title, parent_id, slug, start, end in ARTICLES:
        existing = child_titles(parent_id)
        if title in existing:
            pid = existing[title]
            created.append((parent_id, pid, title, slug))
            print(f"SKIP {slug}: already {pid}")
            continue
        md = extract_md(start, end)
        body = md_to_storage(md)
        parent = fetch_page(parent_id)
        space_key = parent["space"]["key"]
        data = create_page(space_key, parent_id, title, body)
        pid = data["id"]
        created.append((parent_id, pid, title, slug))
        print(f"OK {slug}: {title} -> {pid}")
        time.sleep(0.5)

    kinds_links = [(pid, t, s) for p, pid, t, s in created if p == PARENT_KINDS]
    general_links = [(pid, t, s) for p, pid, t, s in created if p == PARENT_GENERAL]

    update_parent(
        PARENT_KINDS,
        "Типовые требования к видам обеспечения автоматизированной системы (лингвистическое, "
        "программное, техническое, организационное и методическое обеспечение). "
        "Математическое, информационное и метрологическое обеспечение в типовом наборе не приведены: "
        "их содержание определяется предметной областью конкретной АС.",
        kinds_links,
    )
    update_parent(
        PARENT_GENERAL,
        "Типовые общие технические требования к ведомственной автоматизированной системе среднего масштаба. "
        "Требования учитывают возможную обработку персональных данных, размещение технических средств на территории РФ "
        "и ограничения на общее программное обеспечение (открытый исходный код или реестр российского ПО).",
        general_links,
    )
    print("Parents updated.")


if __name__ == "__main__":
    import sys

    if len(sys.argv) > 1 and sys.argv[1] == "--strip-disclaimers":
        strip_disclaimers_on_site()
    else:
        main()
