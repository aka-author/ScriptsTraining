# -*- coding: utf-8 -*-
"""
Выгрузка страницы задания Confluence и дерева ссылок (BFS + внешние URL один уровень).

См. sample/docs/design/skill/confluence-fetch-tree.md
"""
from __future__ import annotations

import argparse
import json
import sys
import urllib.error
import urllib.request
from collections import deque
from datetime import datetime, timezone
from pathlib import Path
from urllib.parse import urlparse

from confluence_config import CONFLUENCE_TOKEN_FILE, SITE, api_content_base, api_headers
from confluence_links import (
    extract_links_from_storage,
    is_same_confluence_site,
    is_skipped_navigation,
    normalize_url,
    page_id_from_url,
    url_hash,
)

API = api_content_base()
SITE_NETLOC = urlparse(SITE).netloc
MAX_EXTERNAL_BYTES = 2_000_000
USER_AGENT = "SPELLBASE-Confluence-Fetch/1.0"


def api_get(path_query: str) -> dict:
    url = f"{API}/{path_query}"
    req = urllib.request.Request(url, headers=api_headers())
    with urllib.request.urlopen(req, timeout=90) as r:
        return json.loads(r.read().decode("utf-8"))


def fetch_confluence_page(page_id: str) -> dict:
    expand = "body.storage,version,space,title"
    last_err: urllib.error.HTTPError | None = None
    for status in ("current", "draft", "any"):
        q = f"{page_id}?expand={expand}"
        if status != "current":
            q += f"&status={status}"
        try:
            return api_get(q)
        except urllib.error.HTTPError as e:
            last_err = e
            if e.code in (404, 400) and status != "any":
                continue
            if e.code in (401, 403):
                raise SystemExit(
                    f"Confluence API {e.code}: проверьте CONFLUENCE_API_TOKEN "
                    f"(или {CONFLUENCE_TOKEN_FILE}) и доступ к странице"
                ) from e
            raise
    if last_err:
        raise last_err
    raise RuntimeError(f"page {page_id} not found")


def page_web_url(data: dict) -> str:
    space_key = data.get("space", {}).get("key", "")
    pid = data["id"]
    return f"{SITE}/wiki/spaces/{space_key}/pages/{pid}"


def save_confluence_page(
    out_pages: Path,
    data: dict,
    depth: int,
    parent_id: str | None,
    outbound: dict | None = None,
) -> dict:
    pid = data["id"]
    ddir = out_pages / pid
    ddir.mkdir(parents=True, exist_ok=True)
    meta = {
        "confluence_page_id": pid,
        "title": data.get("title"),
        "status": data.get("status"),
        "version": data.get("version", {}).get("number"),
        "space_key": data.get("space", {}).get("key"),
        "confluence_url": page_web_url(data),
        "depth": depth,
        "parent_page_id": parent_id,
    }
    html = data.get("body", {}).get("storage", {}).get("value", "")
    (ddir / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2), encoding="utf-8")
    (ddir / "body.storage.html").write_text(html, encoding="utf-8")
    (ddir / "title.txt").write_text(meta["title"] or "", encoding="utf-8")
    if outbound is not None:
        (ddir / "outbound_links.json").write_text(
            json.dumps(outbound, ensure_ascii=False, indent=2), encoding="utf-8"
        )
    return meta


def fetch_external(url: str, from_page_id: str, out_ext: Path) -> dict:
    h = url_hash(url)
    ddir = out_ext / h
    ddir.mkdir(parents=True, exist_ok=True)
    req = urllib.request.Request(
        url,
        headers={"User-Agent": USER_AGENT, "Accept": "text/html,application/xhtml+xml,*/*"},
    )
    meta = {
        "url": url,
        "from_page_id": from_page_id,
        "url_hash": h,
    }
    try:
        with urllib.request.urlopen(req, timeout=60) as r:
            meta["http_status"] = r.status
            meta["content_type"] = r.headers.get("Content-Type", "")
            raw = r.read(MAX_EXTERNAL_BYTES + 1)
            if len(raw) > MAX_EXTERNAL_BYTES:
                meta["truncated"] = True
                raw = raw[:MAX_EXTERNAL_BYTES]
            else:
                meta["truncated"] = False
            ctype = (meta["content_type"] or "").lower()
            if "html" in ctype or raw.strip()[:15].lower().startswith(b"<!doctype") or b"<html" in raw[:500].lower():
                (ddir / "body.html").write_bytes(raw)
                meta["body_file"] = "body.html"
            else:
                (ddir / "body.bin").write_bytes(raw)
                meta["body_file"] = "body.bin"
    except Exception as e:
        meta["error"] = str(e)
        meta["http_status"] = getattr(e, "code", None)
    (ddir / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2), encoding="utf-8")
    return meta


def resolve_root_id(url: str) -> str:
    pid = page_id_from_url(url)
    if not pid:
        raise SystemExit(f"Не удалось извлечь page id из URL: {url}")
    return pid


def crawl(
    root_url: str,
    output: Path,
    max_external: int,
    dry_run: bool,
) -> dict:
    root_id = resolve_root_id(root_url)
    root_url = normalize_url(root_url, SITE)

    manifest: dict = {
        "root_url": root_url,
        "root_page_id": root_id,
        "fetched_at": datetime.now(timezone.utc).isoformat(),
        "confluence_pages": [],
        "external": [],
        "skipped": [],
        "log": [],
        "errors": [],
    }

    if dry_run:
        data = fetch_confluence_page(root_id)
        html = data["body"]["storage"]["value"]
        base = page_web_url(data)
        ids, curls, ext = extract_links_from_storage(html, base, SITE_NETLOC)
        manifest["log"].append(f"dry-run: root {root_id} title={data.get('title')}")
        manifest["log"].append(f"dry-run: confluence links {len(ids)} ids, external {len(ext)}")
        manifest["planned_confluence_ids"] = ids
        manifest["planned_external_urls"] = ext
        manifest["planned_confluence_urls"] = curls
        output.mkdir(parents=True, exist_ok=True)
        (output / "manifest.json").write_text(
            json.dumps(manifest, ensure_ascii=False, indent=2), encoding="utf-8"
        )
        return manifest

    out_pages = output / "pages"
    out_ext = output / "external"
    output.mkdir(parents=True, exist_ok=True)

    visited: set[str] = set()
    queued: set[str] = {root_id}
    queue: deque[tuple[str, int, str | None]] = deque([(root_id, 0, None)])
    external_seen: set[str] = set()
    external_pending: list[tuple[str, str]] = []  # url, from_page_id

    while queue:
        pid, depth, parent = queue.popleft()
        if pid in visited:
            manifest["skipped"].append({"url": f"page:{pid}", "reason": "already_visited"})
            continue
        visited.add(pid)
        try:
            data = fetch_confluence_page(pid)
        except Exception as e:
            manifest["errors"].append({"target": f"page:{pid}", "message": str(e)})
            manifest["log"].append(f"ERROR page {pid}: {e}")
            continue

        html = data["body"]["storage"]["value"]
        base = page_web_url(data)
        child_ids, child_urls, ext_urls = extract_links_from_storage(html, base, SITE_NETLOC)
        outbound = {
            "confluence_page_ids": child_ids,
            "confluence_urls": child_urls,
            "external_urls": ext_urls,
        }
        meta = save_confluence_page(out_pages, data, depth, parent, outbound)
        manifest["confluence_pages"].append(meta)
        manifest["log"].append(f"OK confluence depth={depth} id={pid} title={meta.get('title')}")

        for curl in child_urls:
            if is_skipped_navigation(curl):
                manifest["skipped"].append({"url": curl, "reason": "navigation"})

        for cid in child_ids:
            if cid not in visited and cid not in queued:
                queued.add(cid)
                queue.append((cid, depth + 1, pid))

        for ext in ext_urls:
            if ext not in external_seen:
                external_seen.add(ext)
                external_pending.append((ext, pid))

    ext_count = 0
    for ext_url, from_pid in external_pending:
        if ext_count >= max_external:
            manifest["skipped"].append({"url": ext_url, "reason": "max_external"})
            continue
        if is_same_confluence_site(ext_url, SITE_NETLOC):
            continue
        ext_count += 1
        try:
            em = fetch_external(ext_url, from_pid, out_ext)
            manifest["external"].append(em)
            if em.get("error"):
                manifest["errors"].append({"target": ext_url, "message": em["error"]})
                manifest["log"].append(f"ERROR external {ext_url}: {em['error']}")
            else:
                manifest["log"].append(f"OK external {ext_url} status={em.get('http_status')}")
        except Exception as e:
            manifest["errors"].append({"target": ext_url, "message": str(e)})
            manifest["log"].append(f"ERROR external {ext_url}: {e}")

    (output / "manifest.json").write_text(
        json.dumps(manifest, ensure_ascii=False, indent=2), encoding="utf-8"
    )
    return manifest


def main(argv: list[str] | None = None) -> int:
    p = argparse.ArgumentParser(description="Выгрузка задания Confluence и дерева ссылок")
    g = p.add_mutually_exclusive_group(required=True)
    g.add_argument("--url", help="URL страницы задания")
    g.add_argument("--page-id", help="Numeric page id (вместо --url)")
    p.add_argument(
        "--output",
        type=Path,
        default=None,
        help="Каталог выгрузки (по умолчанию sample/knowledge-base/live/{page_id})",
    )
    p.add_argument("--max-external", type=int, default=50)
    p.add_argument("--dry-run", action="store_true", help="Только план обхода корня")
    args = p.parse_args(argv)

    if args.page_id:
        root_id = str(args.page_id).strip()
        from confluence_config import SPACE

        root_url = f"{SITE}/wiki/spaces/{SPACE}/pages/{root_id}"
    else:
        root_url = args.url
        root_id = resolve_root_id(root_url)
    out = args.output
    if out is None:
        out = Path(__file__).resolve().parent.parent / "knowledge-base" / "live" / root_id

    manifest = crawl(root_url, out, args.max_external, args.dry_run)
    if not args.dry_run:
        print("manifest", out / "manifest.json")
    print("pages", len(manifest.get("confluence_pages", manifest.get("planned_confluence_ids", []))))
    print("external", len(manifest.get("external", manifest.get("planned_external_urls", []))))
    print("errors", len(manifest.get("errors", [])))
    if not manifest.get("confluence_pages") and not args.dry_run:
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
