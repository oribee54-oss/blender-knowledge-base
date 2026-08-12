# -*- coding: utf-8 -*-
"""Build site tĩnh cho GitHub Pages từ blender_knowledge.sql.
Sinh ra: docs/data.json + docs/index.html
Chạy: python build_site.py
"""
import json
import sqlite3
import unicodedata
from pathlib import Path

BASE = Path(__file__).parent
SQL_FILE = BASE / "blender_knowledge.sql"
DOCS = BASE / "docs"


def strip_accents(text):
    """Bỏ dấu tiếng Việt: 'phím tắt' -> 'phim tat'."""
    text = text.replace("đ", "d").replace("Đ", "D")
    nfkd = unicodedata.normalize("NFKD", text)
    return "".join(c for c in nfkd if not unicodedata.combining(c))


def build_data():
    con = sqlite3.connect(":memory:")
    con.row_factory = sqlite3.Row
    con.executescript(SQL_FILE.read_text(encoding="utf-8"))

    categories = [
        {"id": r["id"], "name_en": r["name_en"], "name_vi": r["name_vi"], "tag": r["tag"]}
        for r in con.execute("SELECT * FROM categories ORDER BY id")
    ]
    entries = []
    for r in con.execute(
        """SELECT k.*, c.name_en cat_en, c.name_vi cat_vi
           FROM knowledge k JOIN categories c ON c.id=k.category_id ORDER BY k.id"""
    ):
        entries.append(
            {
                "id": r["id"],
                "cat": r["category_id"],
                "cat_en": r["cat_en"],
                "cat_vi": r["cat_vi"],
                "title_en": r["title_en"],
                "title_vi": r["title_vi"],
                "content_en": r["content_en"],
                "content_vi": r["content_vi"],
                "shortcut": r["shortcut"],
                "version": r["blender_version"],
                "tags": r["tags"].split(),
                "url": r["source_url"],
                # trường tìm kiếm không dấu, chữ thường
                "search": strip_accents(
                    f"{r['title_en']} {r['title_vi']} {r['content_en']} {r['content_vi']} "
                    f"{r['tags']} {r['shortcut'] or ''}"
                ).lower(),
            }
        )
    versions = [
        {"version": r["version"], "release_date": r["release_date"]}
        for r in con.execute("SELECT * FROM versions WHERE status='covered' ORDER BY version DESC")
    ]
    con.close()

    # đếm hashtag
    tag_count = {}
    for e in entries:
        for t in e["tags"]:
            tag_count[t] = tag_count.get(t, 0) + 1
    top_tags = sorted(tag_count.items(), key=lambda x: (-x[1], x[0]))[:18]

    return {
        "categories": categories,
        "entries": entries,
        "versions": versions,
        "top_tags": top_tags,
    }


INDEX_HTML = """<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="utf-8">
<title>Blender Knowledge Base</title>
<meta name="viewport" content="width=device-width, initial-scale=1">
<style>
:root { --bg:#1b1b1f; --card:#26262b; --accent:#e87d0d; --text:#e8e8ea; --muted:#9a9aa2; --tag:#3b3b44; }
* { box-sizing:border-box; }
body { font-family:'Segoe UI',system-ui,sans-serif; background:var(--bg); color:var(--text); margin:0; padding:0 0 60px; }
header { background:linear-gradient(135deg,#232328,#2c2c33); padding:24px 20px 16px; border-bottom:2px solid var(--accent); }
h1 { margin:0 0 4px; font-size:1.5em; } h1 span { color:var(--accent); }
.sub { color:var(--muted); font-size:.9em; }
.container { max-width:960px; margin:0 auto; padding:0 20px; }
.searchbar { display:flex; gap:8px; margin:18px 0 10px; }
.searchbar input { flex:1; padding:11px 14px; border-radius:8px; border:1px solid #444; background:var(--card); color:var(--text); font-size:1em; }
.searchbar a.btn { padding:11px 18px; border-radius:8px; border:none; background:var(--tag); color:var(--text); font-size:.9em; cursor:pointer; text-decoration:none; white-space:nowrap; }
.cats { display:flex; flex-wrap:wrap; gap:6px; margin:8px 0; }
.cat { padding:6px 12px; border-radius:20px; background:var(--tag); color:var(--text); text-decoration:none; font-size:.85em; cursor:pointer; border:none; }
.cat.active { background:var(--accent); }
.tags { display:flex; flex-wrap:wrap; gap:5px; margin:10px 0; }
.tag { padding:3px 10px; border-radius:14px; background:var(--tag); color:#cfcfd6; text-decoration:none; font-size:.78em; cursor:pointer; border:none; }
.tag:hover { background:var(--accent); color:#fff; }
.card { background:var(--card); border-radius:10px; padding:16px 18px; margin:12px 0; border-left:3px solid var(--accent); }
.card h3 { margin:0 0 2px; font-size:1.05em; }
.card .vi-title { color:var(--accent); font-size:.92em; margin-bottom:8px; }
.card p { margin:6px 0; line-height:1.5; font-size:.92em; }
.card .vi { color:#ffc46b; font-weight:500; }
.meta { display:flex; flex-wrap:wrap; gap:10px; margin-top:8px; font-size:.8em; color:var(--muted); align-items:center; }
.kbd { background:#111; border:1px solid #555; border-radius:4px; padding:1px 7px; font-family:Consolas,monospace; color:#ffd48a; }
.badge { background:#31506b; color:#bcd9f5; border-radius:4px; padding:1px 7px; }
.meta a { color:var(--muted); }
.count { color:var(--muted); font-size:.85em; margin:6px 0; }
footer { position:fixed; bottom:0; left:0; right:0; background:#161619; padding:8px 20px; font-size:.78em; color:var(--muted); border-top:1px solid #333; }
footer a { color:var(--muted); }
</style>
</head>
<body>
<header><div class="container">
  <h1>Blender <span>Knowledge Base</span></h1>
  <div class="sub" id="subtitle">Tri thức Blender &middot; song ngữ EN/VI &middot; tìm theo hashtag hoặc từ khóa</div>
</div></header>
<div class="container">
  <div class="searchbar">
    <input id="q" placeholder="Tìm kiếm... (vd: bevel, #geonodes, cloth, phím tắt / phim tat)" autofocus>
    <a class="btn" href="https://www.blender.org/download/releases/" target="_blank" title="Xem release notes Blender mới nhất">Blender releases &nearr;</a>
  </div>
  <div class="cats" id="cats"></div>
  <div class="tags" id="toptags"></div>
  <div class="count" id="count"></div>
  <div id="results"></div>
</div>
<footer>Blender Knowledge Base &middot; GitHub Pages &middot; nguồn: <a href="https://docs.blender.org/manual/en/latest/" target="_blank">Blender Manual</a> &amp; release notes chính thức</footer>
<script>
let DATA = null, curCat = 0, curQ = '';

function stripAccents(s) {
  return s.replace(/đ/g,'d').replace(/Đ/g,'D').normalize('NFKD').replace(/[\\u0300-\\u036f]/g,'');
}
function esc(s) {
  return s ? s.replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;') : '';
}

function render() {
  const results = document.getElementById('results');
  let rows = DATA.entries;
  if (curCat) rows = rows.filter(e => e.cat === curCat);
  const q = curQ.trim();
  if (q) {
    if (q.startsWith('#')) {
      const tag = q.toLowerCase();
      rows = rows.filter(e => e.tags.some(t => t === tag));
    } else {
      const needle = stripAccents(q).toLowerCase();
      rows = rows.filter(e => e.search.includes(needle));
    }
  }
  document.getElementById('count').textContent =
    rows.length + ' kết quả' + (q ? ' cho "' + q + '"' : '');
  results.innerHTML = rows.map(e => {
    const tags = e.tags.map(t =>
      '<button class="tag" onclick="setQuery(\\'' + t + '\\')">' + esc(t) + '</button>').join(' ');
    const sc = e.shortcut ? '<span class="kbd">' + esc(e.shortcut) + '</span>' : '';
    const ver = e.version ? '<span class="badge">Blender ' + esc(e.version) + '</span>' : '';
    const src = e.url ? '<a href="' + esc(e.url) + '" target="_blank">docs &nearr;</a>' : '';
    return '<div class="card"><h3>' + esc(e.title_en) + '</h3>' +
      '<div class="vi-title">' + esc(e.title_vi) + '</div>' +
      '<p>' + esc(e.content_en) + '</p>' +
      '<p class="vi">' + esc(e.content_vi) + '</p>' +
      '<div class="tags">' + tags + '</div>' +
      '<div class="meta">' + sc + ver + '<span>' + esc(e.cat_en) + ' / ' + esc(e.cat_vi) + '</span>' + src + '</div></div>';
  }).join('') || '<p class="count">Không tìm thấy kết quả nào.</p>';
}

function setQuery(q) {
  curQ = q;
  document.getElementById('q').value = q;
  render();
  window.scrollTo({top:0});
}
function setCat(id, btn) {
  curCat = id;
  document.querySelectorAll('.cat').forEach(b => b.classList.remove('active'));
  btn.classList.add('active');
  render();
}

fetch('data.json').then(r => r.json()).then(d => {
  DATA = d;
  const latest = d.versions.length ? d.versions[0].version : '';
  if (latest) document.getElementById('subtitle').textContent =
    'Tri thức Blender đến bản ' + latest + ' \\u00b7 song ngữ EN/VI \\u00b7 tìm theo hashtag hoặc từ khóa';
  const cats = document.getElementById('cats');
  cats.innerHTML = '<button class="cat active" onclick="setCat(0,this)">Tất cả</button>' +
    d.categories.map(c =>
      '<button class="cat" onclick="setCat(' + c.id + ',this)">' + esc(c.name_en) + '</button>').join('');
  document.getElementById('toptags').innerHTML = d.top_tags.map(([t,n]) =>
    '<button class="tag" onclick="setQuery(\\'' + t + '\\')">' + esc(t) + ' (' + n + ')</button>').join(' ');
  document.getElementById('q').addEventListener('input', ev => {
    curQ = ev.target.value; render();
  });
  render();
});
</script>
</body>
</html>
"""


def main():
    DOCS.mkdir(exist_ok=True)
    data = build_data()
    (DOCS / "data.json").write_text(
        json.dumps(data, ensure_ascii=False, separators=(",", ":")), encoding="utf-8"
    )
    (DOCS / "index.html").write_text(INDEX_HTML, encoding="utf-8")
    size = (DOCS / "data.json").stat().st_size
    print(f"OK: docs/index.html + docs/data.json ({size//1024} KB, {len(data['entries'])} entries)")


if __name__ == "__main__":
    main()
