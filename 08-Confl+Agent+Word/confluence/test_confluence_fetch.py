# -*- coding: utf-8 -*-
"""Тесты разбора ссылок (без сети). Запуск: python test_confluence_fetch.py"""
import unittest
from pathlib import Path

from confluence_links import (
    extract_links_from_storage,
    is_skipped_navigation,
    page_id_from_url,
)

SNAPSHOT = (
    Path(__file__).resolve().parent.parent
    / "knowledge-base"
    / "live"
    / "425985"
    / "pages"
    / "425985"
    / "body.storage.html"
)
SITE = "docs-demotest.atlassian.net"


class TestConfluenceLinks(unittest.TestCase):
    def test_page_id_from_url(self):
        u = "https://docs-demotest.atlassian.net/wiki/spaces/~712020/pages/425985/foo"
        self.assertEqual(page_id_from_url(u), "425985")

    def test_skip_navigation(self):
        self.assertTrue(
            is_skipped_navigation(
                "https://docs-demotest.atlassian.net/wiki/spaces/FOO/overview"
            )
        )
        self.assertFalse(
            is_skipped_navigation(
                "https://docs-demotest.atlassian.net/wiki/spaces/FOO/pages/123"
            )
        )

    def test_assignment_snapshot_links(self):
        if not SNAPSHOT.is_file():
            self.skipTest("no snapshot html")
        html = SNAPSHOT.read_text(encoding="utf-8")
        base = "https://docs-demotest.atlassian.net/wiki/spaces/x/pages/425985"
        ids, urls, ext = extract_links_from_storage(html, base, SITE)
        self.assertEqual(ids, ["491521", "1081346"])
        self.assertEqual(len(urls), 2)
        self.assertEqual(ext, [])


if __name__ == "__main__":
    unittest.main()
