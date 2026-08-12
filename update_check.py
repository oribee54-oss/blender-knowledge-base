# -*- coding: utf-8 -*-
"""Kiểm tra bản Blender mới từ blender.org.
Nếu có bản mới chưa có trong DB: tải release notes về, lưu vào pending_updates
với trạng thái needs_review để biên soạn sau (bằng Claude Code).
"""
import re
import sqlite3
import urllib.request
from datetime import datetime, timezone
from html.parser import HTMLParser
from pathlib import Path

DB_FILE = Path(__file__).parent / "blender_knowledge.db"
RELEASES_URL = "https://www.blender.org/download/releases/"
UA = {"User-Agent": "Mozilla/5.0 (BlenderKnowledgeBase/1.0)"}


class _TextExtractor(HTMLParser):
    def __init__(self):
        super().__init__()
        self.parts = []
        self._skip = 0

    def handle_starttag(self, tag, attrs):
        if tag in ("script", "style", "nav", "footer", "header"):
            self._skip += 1

    def handle_endtag(self, tag):
        if tag in ("script", "style", "nav", "footer", "header") and self._skip:
            self._skip -= 1

    def handle_data(self, data):
        if not self._skip:
            t = data.strip()
            if t:
                self.parts.append(t)


def fetch(url):
    req = urllib.request.Request(url, headers=UA)
    with urllib.request.urlopen(req, timeout=30) as r:
        return r.read().decode("utf-8", errors="replace")


def html_to_text(html):
    p = _TextExtractor()
    p.feed(html)
    return "\n".join(p.parts)


def list_online_versions():
    """Trả về danh sách version (vd '5.2') tìm thấy trên trang releases."""
    html = fetch(RELEASES_URL)
    found = re.findall(r"/download/releases/(\d+)-(\d+)/", html)
    versions = sorted({f"{a}.{b}" for a, b in found}, key=lambda v: tuple(map(int, v.split("."))), reverse=True)
    return versions


def check_updates():
    con = sqlite3.connect(DB_FILE)
    known = {v for (v,) in con.execute("SELECT version FROM versions")}
    pending = {v for (v,) in con.execute("SELECT version FROM pending_updates")}
    now = datetime.now(timezone.utc).isoformat(timespec="seconds")
    con.execute("UPDATE versions SET checked_at=?", (now,))

    new_versions = []
    for v in list_online_versions():
        # chỉ quan tâm bản >= 5.0 và chưa có trong DB
        if tuple(map(int, v.split("."))) < (5, 0):
            continue
        if v in known or v in pending:
            continue
        url = f"{RELEASES_URL}{v.replace('.', '-')}/"
        try:
            raw = html_to_text(fetch(url))
        except Exception as e:
            raw = f"(Failed to fetch notes: {e})"
        con.execute(
            "INSERT INTO pending_updates(version, url, raw_content) VALUES (?,?,?)",
            (v, url, raw),
        )
        con.execute(
            "INSERT OR IGNORE INTO versions(version, status) VALUES (?, 'pending')", (v,)
        )
        new_versions.append(v)

    con.commit()
    n_pending = con.execute(
        "SELECT COUNT(*) FROM pending_updates WHERE status='needs_review'"
    ).fetchone()[0]
    con.close()
    return {"new": new_versions, "pending_review": n_pending, "checked_at": now}


if __name__ == "__main__":
    result = check_updates()
    if result["new"]:
        print("New Blender versions found:", ", ".join(result["new"]))
        print("Release notes saved to pending_updates (needs_review).")
        print('Next: run Claude Code and say "cap nhat knowledge base" to author entries.')
    else:
        print("No new Blender versions. Knowledge base is up to date.")
    print(f"Pending review items: {result['pending_review']}")
