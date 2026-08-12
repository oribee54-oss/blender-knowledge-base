# -*- coding: utf-8 -*-
"""Import blender_knowledge.sql -> blender_knowledge.db (SQLite).
Tự động tách hashtag và tạo chỉ mục tìm kiếm full-text (FTS5).
Có thêm cột không dấu để tìm "phim tat" vẫn khớp "phím tắt".
"""
import sqlite3
import unicodedata
from pathlib import Path

BASE = Path(__file__).parent
SQL_FILE = BASE / "blender_knowledge.sql"
DB_FILE = BASE / "blender_knowledge.db"


def strip_accents(text):
    """Bỏ dấu tiếng Việt: 'phím tắt' -> 'phim tat'."""
    text = text.replace("đ", "d").replace("Đ", "D")
    nfkd = unicodedata.normalize("NFKD", text)
    return "".join(c for c in nfkd if not unicodedata.combining(c))


def main():
    if DB_FILE.exists():
        DB_FILE.unlink()
    con = sqlite3.connect(DB_FILE)
    con.executescript(SQL_FILE.read_text(encoding="utf-8"))

    # Tách hashtag từ cột tags -> bảng hashtags + knowledge_hashtags
    rows = con.execute("SELECT id, tags FROM knowledge").fetchall()
    for kid, tags in rows:
        for tag in tags.split():
            tag = tag.strip().lower()
            if not tag.startswith("#"):
                tag = "#" + tag
            con.execute("INSERT OR IGNORE INTO hashtags(name) VALUES (?)", (tag,))
            (hid,) = con.execute("SELECT id FROM hashtags WHERE name=?", (tag,)).fetchone()
            con.execute(
                "INSERT OR IGNORE INTO knowledge_hashtags(knowledge_id, hashtag_id) VALUES (?,?)",
                (kid, hid),
            )

    # FTS5 full-text search (standalone, kèm cột không dấu "unaccented")
    con.executescript(
        """
        DROP TABLE IF EXISTS knowledge_fts;
        CREATE VIRTUAL TABLE knowledge_fts USING fts5(
            title_en, title_vi, content_en, content_vi, tags, shortcut, unaccented
        );
        """
    )
    for r in con.execute(
        "SELECT id, title_en, title_vi, content_en, content_vi, tags, COALESCE(shortcut,'') FROM knowledge"
    ).fetchall():
        kid, t_en, t_vi, c_en, c_vi, tags, sc = r
        unaccented = strip_accents(f"{t_vi} {c_vi}")
        con.execute(
            "INSERT INTO knowledge_fts(rowid, title_en, title_vi, content_en, content_vi, tags, shortcut, unaccented) "
            "VALUES (?,?,?,?,?,?,?,?)",
            (kid, t_en, t_vi, c_en, c_vi, tags, sc, unaccented),
        )
    con.commit()

    n_k = con.execute("SELECT COUNT(*) FROM knowledge").fetchone()[0]
    n_h = con.execute("SELECT COUNT(*) FROM hashtags").fetchone()[0]
    n_c = con.execute("SELECT COUNT(*) FROM categories").fetchone()[0]
    con.close()
    print(f"OK: {DB_FILE.name} created - {n_c} categories, {n_k} entries, {n_h} hashtags")


if __name__ == "__main__":
    main()
