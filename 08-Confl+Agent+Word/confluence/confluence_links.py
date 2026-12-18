# -*- coding: utf-8 -*-
"""Разбор ссылок из Confluence body.storage и нормализация URL."""
from __future__ import annotations

import hashlib
import re
from html.parser import HTMLParser
from urllib.parse import urljoin, urlparse, urlunparse

# Служебные пути Confluence — не контент статьи
_NAV_PATH_RE = re.compile(
    r"/wiki/(spaces/[^/]+/(overview|settings|calendar|pages/?$)|dashboard|home|collector/)",
    re.I,
)
_CREATE_PAGE_RE = re.compile(r"createpage|edit-v2/", re.I)
_PAGE_ID_RE = re.compile(r"/pages/(\d+)(?:/|$|\?)")


def normalize_url(url: str, base: str) -> str:
    u = urljoin(base, url.strip())
    p = urlparse(u)
    return urlunparse((p.scheme, p.netloc.lower(), p.path or "", "", "", ""))


def page_id_from_url(url: str) -> str | None:
    m = _PAGE_ID_RE.search(urlparse(url).path)
    return m.group(1) if m else None


def is_same_confluence_site(url: str, site_netloc: str) -> bool:
    return urlparse(url).netloc.lower() == site_netloc.lower()


def is_skipped_navigation(url: str) -> bool:
    path = urlparse(url).path
    if _NAV_PATH_RE.search(path):
        return True
    if _CREATE_PAGE_RE.search(url):
        return True
    if path.rstrip("/").endswith("/wiki") or path.endswith("/wiki/home"):
        return True
    return False


def url_hash(url: str) -> str:
    return hashlib.sha256(url.encode("utf-8")).hexdigest()[:16]


class _StorageLinkParser(HTMLParser):
    def __init__(self) -> None:
        super().__init__(convert_charrefs=True)
        self.hrefs: list[str] = []
        self.page_ids: list[str] = []

    def handle_starttag(self, tag, attrs):
        ad = dict(attrs)
        if tag == "a" and ad.get("href"):
            self.hrefs.append(ad["href"])
        if tag in ("ri:page", "ri:content") and ad.get("ri:content-id"):
            self.page_ids.append(ad["ri:content-id"])


def extract_links_from_storage(
    html: str, page_base_url: str, site_netloc: str
) -> tuple[list[str], list[str], list[str]]:
    """
    Возвращает:
      confluence_page_ids,
      confluence_urls (с id),
      external_urls,
    skipped: list of (url, reason) — заполняется вызывающим при фильтрации
    """
    parser = _StorageLinkParser()
    try:
        parser.feed(html)
    except Exception:
        # storage может содержать незакрытые теги; добираем regex
        pass

    for m in re.finditer(r'href="([^"]+)"', html):
        parser.hrefs.append(m.group(1))
    for m in re.finditer(r'ri:content-id="(\d+)"', html):
        parser.page_ids.append(m.group(1))

    conf_ids: list[str] = []
    conf_urls: list[str] = []
    external: list[str] = []

    seen_ids: set[str] = set()
    seen_ext: set[str] = set()

    for href in parser.hrefs:
        if not href or href.startswith(("#", "mailto:", "javascript:")):
            continue
        abs_url = normalize_url(href, page_base_url)
        if is_skipped_navigation(abs_url):
            continue
        if is_same_confluence_site(abs_url, site_netloc):
            pid = page_id_from_url(abs_url)
            if pid and pid not in seen_ids:
                seen_ids.add(pid)
                conf_ids.append(pid)
                conf_urls.append(abs_url)
        elif abs_url.startswith(("http://", "https://")):
            if abs_url not in seen_ext:
                seen_ext.add(abs_url)
                external.append(abs_url)

    for pid in parser.page_ids:
        if pid not in seen_ids:
            seen_ids.add(pid)
            conf_ids.append(pid)

    return conf_ids, conf_urls, external
