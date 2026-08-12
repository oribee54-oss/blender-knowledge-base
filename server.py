# -*- coding: utf-8 -*-
"""Blender Knowledge Base - local web server.
Chạy: python server.py  ->  http://localhost:8000
Tìm kiếm theo từ khóa hoặc hashtag (có dấu hay không dấu đều được),
hiển thị song ngữ Anh - Việt.
Nút "Check updates" gọi update_check.py để kiểm tra bản Blender mới.
"""
import html
import json
import sqlite3
import threading
import unicodedata
import urllib.parse
import webbrowser
from http.server import ThreadingHTTPServer, BaseHTTPRequestHandler
from pathlib import Path

import update_check

DB_FILE = Path(__file__).parent / "blender_knowledge.db"
PORT = 8000

PAGE = """<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="utf-8">
<title>Blender Knowledge Base</title>
<meta name="viewport" content="width=device-width, initial-scale=1">
<style>
:root {{ --bg:#1b1b1f; --card:#26262b; --accent:#e87d0d; --text:#e8e8ea; --muted:#9a9aa2; --tag:#3b3b44; }}
* {{ box-sizing:border-box; }}
body {{ font-family:'Segoe UI',system-ui,sans-serif; background:var(--bg); color:var(--text); margin:0; padding:0 0 60px; }}
header {{ background:linear-gradient(135deg,#232328,#2c2c33); padding:24px 20px 16px; border-bottom:2px solid var(--accent); }}
h1 {{ margin:0 0 4px; font-size:1.5em; }} h1 span {{ color:var(--accent); }}
.sub {{ color:var(--muted); font-size:.9em; }}
.container {{ max-width:960px; margin:0 auto; padding:0 20px; }}
.searchbar {{ display:flex; gap:8px; margin:18px 0 10px; }}
.searchbar input {{ flex:1; padding:11px 14px; border-radius:8px; border:1px solid #444; background:var(--card); color:var(--text); font-size:1em; }}
.searchbar button, .btn {{ padding:11px 18px; border-radius:8px; border:none; background:var(--accent); color:#fff; font-size:1em; cursor:pointer; }}
.btn-ghost {{ background:var(--tag); color:var(--text); }}
.cats {{ display:flex; flex-wrap:wrap; gap:6px; margin:8px 0; }}
.cat {{ padding:6px 12px; border-radius:20px; background:var(--tag); color:var(--text); text-decoration:none; font-size:.85em; }}
.cat.active {{ background:var(--accent); }}
.tags {{ display:flex; flex-wrap:wrap; gap:5px; margin:10px 0; }}
.tag {{ padding:3px 10px; border-radius:14px; background:var(--tag); color:#cfcfd6; text-decoration:none; font-size:.78em; }}
.tag:hover {{ background:var(--accent); color:#fff; }}
.card {{ background:var(--card); border-radius:10px; padding:16px 18px; margin:12px 0; border-left:3px solid var(--accent); }}
.card h3 {{ margin:0 0 2px; font-size:1.05em; }}
.card .vi-title {{ color:var(--accent); font-size:.92em; margin-bottom:8px; }}
.card p {{ margin:6px 0; line-height:1.5; font-size:.92em; }}
.card .vi {{ color:#ffc46b; font-weight:500; }}
.meta {{ display:flex; flex-wrap:wrap; gap:10px; margin-top:8px; font-size:.8em; color:var(--muted); align-items:center; }}
.kbd {{ background:#111; border:1px solid #555; border-radius:4px; padding:1px 7px; font-family:Consolas,monospace; color:#ffd48a; }}
.badge {{ background:#31506b; color:#bcd9f5; border-radius:4px; padding:1px 7px; }}
.meta a {{ color:var(--muted); }}
.status {{ margin:10px 0; padding:10px 14px; border-radius:8px; background:var(--tag); font-size:.9em; display:none; }}
.count {{ color:var(--muted); font-size:.85em; margin:6px 0; }}
footer {{ position:fixed; bottom:0; left:0; right:0; background:#161619; padding:8px 20px; font-size:.78em; color:var(--muted); border-top:1px solid #333; }}
</style>
</head>
<body>
<header><div class="container">
  <h1>Blender <span>Knowledge Base</span></h1>
  <div class="sub">Tri thức Blender đến bản 5.2 LTS &middot; song ngữ EN/VI &middot; tìm theo hashtag hoặc từ khóa</div>
</div></header>
<div class="container">
  <form class="searchbar" method="get" action="/">
    <input name="q" value="{q}" placeholder="Tìm kiếm... (vd: bevel, #geonodes, cloth, phím tắt)" autofocus>
    <button type="submit">Tìm</button>
    <button type="button" class="btn btn-ghost" onclick="checkUpdates(this)">Check updates</button>
    <button type="button" class="btn btn-ghost" title="Tắt server chạy ngầm" onclick="shutdownServer(this)">Tắt</button>
  </form>
  <div id="status" class="status"></div>
  <div class="cats">{cats}</div>
  <div class="tags">{top_tags}</div>
  <div class="count">{count_text}</div>
  {results}
</div>
<footer>Blender Knowledge Base &middot; SQLite local &middot; cập nhật: bấm "Check updates" rồi nhờ Claude Code biên soạn mục mới</footer>
<script>
async function checkUpdates(btn) {{
  const s = document.getElementById('status');
  btn.disabled = true; btn.textContent = 'Đang kiểm tra...';
  s.style.display = 'block'; s.textContent = 'Đang kiểm tra blender.org...';
  try {{
    const r = await fetch('/api/check-updates', {{method:'POST'}});
    const d = await r.json();
    if (d.error) {{ s.textContent = 'Lỗi: ' + d.error; }}
    else if (d.new.length) {{
      s.textContent = 'Có bản mới: ' + d.new.join(', ') + ' - release notes đã lưu, chờ biên soạn (' + d.pending_review + ' mục). Mở Claude Code và nói "cập nhật knowledge base".';
    }} else {{
      s.textContent = 'Không có bản Blender mới. Knowledge base đã cập nhật. (' + d.pending_review + ' mục đang chờ biên soạn)';
    }}
  }} catch(e) {{ s.textContent = 'Lỗi kết nối: ' + e; }}
  btn.disabled = false; btn.textContent = 'Check updates';
}}
async function shutdownServer(btn) {{
  if (!confirm('Tắt server chạy ngầm? Trang này sẽ ngừng hoạt động.')) return;
  try {{ await fetch('/api/shutdown', {{method:'POST'}}); }} catch(e) {{}}
  document.body.innerHTML = '<div style="padding:40px;text-align:center;font-family:sans-serif;color:#e8e8ea;background:#1b1b1f;min-height:100vh"><h2>Server đã tắt.</h2><p>Mở lại bằng cách nhấp đúp file <b>Blender Knowledge Base.vbs</b></p></div>';
}}
</script>
</body>
</html>"""


def db():
    con = sqlite3.connect(DB_FILE)
    con.row_factory = sqlite3.Row
    return con


def strip_accents(text):
    """Bỏ dấu tiếng Việt: 'phím tắt' -> 'phim tat'."""
    text = text.replace("đ", "d").replace("Đ", "D")
    nfkd = unicodedata.normalize("NFKD", text)
    return "".join(c for c in nfkd if not unicodedata.combining(c))


def render_card(r):
    shortcut = (
        f'<span class="kbd">{html.escape(r["shortcut"])}</span>' if r["shortcut"] else ""
    )
    version = (
        f'<span class="badge">Blender {html.escape(r["blender_version"])}</span>'
        if r["blender_version"]
        else ""
    )
    tags = " ".join(
        f'<a class="tag" href="/?q={urllib.parse.quote(t)}">{html.escape(t)}</a>'
        for t in r["tags"].split()
    )
    src = (
        f'<a href="{html.escape(r["source_url"])}" target="_blank">docs &nearr;</a>'
        if r["source_url"]
        else ""
    )
    return f"""<div class="card">
  <h3>{html.escape(r["title_en"])}</h3>
  <div class="vi-title">{html.escape(r["title_vi"])}</div>
  <p>{html.escape(r["content_en"])}</p>
  <p class="vi">{html.escape(r["content_vi"])}</p>
  <div class="tags">{tags}</div>
  <div class="meta">{shortcut}{version}<span>{html.escape(r["cat_en"])} / {html.escape(r["cat_vi"])}</span>{src}</div>
</div>"""


def search(q, cat):
    con = db()
    base = """SELECT k.*, c.name_en cat_en, c.name_vi cat_vi
              FROM knowledge k JOIN categories c ON c.id=k.category_id"""
    params, where = [], []
    if cat:
        where.append("k.category_id=?")
        params.append(cat)
    if q:
        if q.startswith("#"):
            where.append("(' '||k.tags||' ') LIKE ?")
            params.append(f"% {q.lower()} %")
        else:
            # FTS search (thử cả bản gốc lẫn bản bỏ dấu); fallback LIKE nếu không khớp
            q_plain = strip_accents(q)
            ids = []
            for term in dict.fromkeys([q, q_plain]):  # bỏ trùng, giữ thứ tự
                try:
                    ids += [
                        r[0]
                        for r in con.execute(
                            "SELECT rowid FROM knowledge_fts WHERE knowledge_fts MATCH ? ORDER BY rank",
                            (f'"{term}"*',),
                        )
                    ]
                except sqlite3.OperationalError:
                    pass
            ids = list(dict.fromkeys(ids))
            if not ids:
                like = f"%{q}%"
                where.append(
                    "(k.title_en LIKE ? OR k.title_vi LIKE ? OR k.content_en LIKE ? OR k.content_vi LIKE ? OR k.tags LIKE ? OR COALESCE(k.shortcut,'') LIKE ?)"
                )
                params += [like] * 6
            else:
                where.append(f"k.id IN ({','.join('?' * len(ids))})")
                params += ids
    sql = base + (" WHERE " + " AND ".join(where) if where else "") + " ORDER BY k.id"
    rows = con.execute(sql, params).fetchall()
    con.close()
    return rows


def top_tags(limit=18):
    con = db()
    rows = con.execute(
        """SELECT h.name, COUNT(*) n FROM hashtags h
           JOIN knowledge_hashtags kh ON kh.hashtag_id=h.id
           GROUP BY h.id ORDER BY n DESC, h.name LIMIT ?""",
        (limit,),
    ).fetchall()
    con.close()
    return rows


class Handler(BaseHTTPRequestHandler):
    def log_message(self, fmt, *args):
        pass

    def _send(self, body, ctype="text/html; charset=utf-8", code=200):
        data = body.encode("utf-8")
        self.send_response(code)
        self.send_header("Content-Type", ctype)
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)

    def do_GET(self):
        parsed = urllib.parse.urlparse(self.path)
        if parsed.path != "/":
            self._send("Not found", code=404)
            return
        qs = urllib.parse.parse_qs(parsed.query)
        q = qs.get("q", [""])[0].strip()
        try:
            cat = int(qs.get("cat", ["0"])[0])
        except ValueError:
            cat = 0

        rows = search(q, cat)
        con = db()
        cats = con.execute("SELECT * FROM categories ORDER BY id").fetchall()
        con.close()

        cat_links = [
            f'<a class="cat{" active" if cat == 0 else ""}" href="/?q={urllib.parse.quote(q)}">Tat ca</a>'
        ]
        for c in cats:
            active = " active" if cat == c["id"] else ""
            cat_links.append(
                f'<a class="cat{active}" href="/?cat={c["id"]}&q={urllib.parse.quote(q)}">'
                f'{html.escape(c["name_en"])}</a>'
            )
        tags_html = " ".join(
            f'<a class="tag" href="/?q={urllib.parse.quote(t["name"])}">{html.escape(t["name"])} ({t["n"]})</a>'
            for t in top_tags()
        )
        results = "".join(render_card(r) for r in rows) or '<p class="count">Khong tim thay ket qua nao.</p>'
        count_text = f"{len(rows)} ket qua" + (f' cho "{html.escape(q)}"' if q else "")

        self._send(
            PAGE.format(
                q=html.escape(q, quote=True),
                cats=" ".join(cat_links),
                top_tags=tags_html,
                count_text=count_text,
                results=results,
            )
        )

    def do_POST(self):
        if self.path == "/api/shutdown":
            self._send(json.dumps({"ok": True}), ctype="application/json; charset=utf-8")
            threading.Thread(target=self.server.shutdown, daemon=True).start()
            return
        if self.path != "/api/check-updates":
            self._send("Not found", code=404)
            return
        try:
            result = update_check.check_updates()
        except Exception as e:
            result = {"error": str(e)}
        self._send(json.dumps(result), ctype="application/json; charset=utf-8")


def already_running():
    """Server đã chạy sẵn ở cổng PORT chưa?"""
    import urllib.request

    try:
        with urllib.request.urlopen(f"http://127.0.0.1:{PORT}/", timeout=2) as r:
            return r.status == 200
    except Exception:
        return False


def main(open_browser=False):
    if not DB_FILE.exists():
        # Tự tạo database lần đầu
        import init_db

        init_db.main()

    if already_running():
        if open_browser:
            webbrowser.open(f"http://localhost:{PORT}")
        print(f"Server đã chạy sẵn: http://localhost:{PORT}")
        return

    server = ThreadingHTTPServer(("127.0.0.1", PORT), Handler)
    if open_browser:
        threading.Timer(0.5, webbrowser.open, args=(f"http://localhost:{PORT}",)).start()
    print(f"Blender Knowledge Base: http://localhost:{PORT}  (Ctrl+C để dừng)")
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        print("\nStopped.")


if __name__ == "__main__":
    import sys

    main(open_browser="--open" in sys.argv)
