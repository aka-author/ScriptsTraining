# -*- coding: utf-8 -*-
import base64
import json
import os
import urllib.request
from pathlib import Path

SITE = "https://docs-demotest.atlassian.net"
EMAIL = "mikhail.ostrogorskiy@gmail.com"
SPACE = "~712020df3181735d0146aa81dde85d902680ce"

_CLOUD_ID: str | None = None

CONFLUENCE_TOKEN_FILE = Path(r"C:\autodocs\clouds\Confluence\confapitoken.txt")


def token_file_candidates() -> list[Path]:
    return [CONFLUENCE_TOKEN_FILE]


def read_token() -> str:
    env = os.environ.get("CONFLUENCE_API_TOKEN", "").strip()
    if env:
        return env
    for path in token_file_candidates():
        if path.is_file():
            return path.read_text(encoding="utf-8").strip()
    locations = "\n  - ".join(str(p) for p in token_file_candidates())
    raise FileNotFoundError(
        "Задайте CONFLUENCE_API_TOKEN или положите токен в файл (вне git):\n  - "
        + locations
    )


def uses_scoped_api_token() -> bool:
    """Scoped tokens (ATATT…) require api.atlassian.com, not the site URL."""
    return read_token().startswith("ATATT")


def cloud_id() -> str:
    global _CLOUD_ID
    if _CLOUD_ID:
        return _CLOUD_ID
    url = SITE.rstrip("/") + "/_edge/tenant_info"
    req = urllib.request.Request(url, headers={"Accept": "application/json"})
    with urllib.request.urlopen(req, timeout=30) as r:
        data = json.loads(r.read().decode("utf-8"))
    cid = (data.get("cloudId") or "").strip()
    if not cid:
        raise RuntimeError(f"Не удалось получить cloudId из {url}")
    _CLOUD_ID = cid
    return cid


def rest_api_root() -> str:
    """Базовый URL Confluence REST API v1 (без /content)."""
    if uses_scoped_api_token():
        return f"https://api.atlassian.com/ex/confluence/{cloud_id()}/wiki/rest/api"
    return SITE.rstrip("/") + "/wiki/rest/api"


def api_content_base() -> str:
    """Базовый URL для GET /content/{id}…"""
    return rest_api_root() + "/content"


def api_headers() -> dict:
    auth = base64.b64encode(f"{EMAIL}:{read_token()}".encode()).decode()
    return {
        "Authorization": f"Basic {auth}",
        "Accept": "application/json",
    }
