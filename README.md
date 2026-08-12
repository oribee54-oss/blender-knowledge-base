# Blender Knowledge Base

Tri thức sử dụng Blender (đến bản **5.2 LTS**), song ngữ **Anh - Việt**, gắn hashtag để tìm kiếm.
Bilingual (EN/VI) Blender knowledge base covering up to **Blender 5.2 LTS**, tagged for quick search.

## 🌐 Tra cứu online / Browse online

GitHub Pages: xem tab **Settings → Pages** của repo này để lấy link.

- Tìm theo từ khóa (có dấu hoặc không dấu: `phím tắt` / `phim tat` đều được)
- Tìm theo hashtag: `#geonodes`, `#new-5-2`, `#shortcut`...
- Lọc theo 7 mục: Interface, Modeling, Geometry Nodes, Sculpting, Shading, Animation, Rendering

## 💻 Chạy local / Run locally

Yêu cầu: Python 3.10+ (không cần cài thêm thư viện).

| Cách | Lệnh |
|---|---|
| Nhấp đúp (Windows) | `Blender Knowledge Base.vbs` — server chạy ngầm + tự mở trình duyệt |
| Dòng lệnh | `python server.py` rồi mở http://localhost:8000 |

## 📁 Cấu trúc / Structure

| File | Vai trò |
|---|---|
| `blender_knowledge.sql` | **Nguồn dữ liệu gốc** — 7 mục, 80 entry song ngữ |
| `init_db.py` | Import SQL → SQLite (`blender_knowledge.db`) cho server local |
| `server.py` | Web server local (tìm kiếm FTS, có/không dấu) |
| `update_check.py` | Kiểm tra bản Blender mới từ blender.org |
| `build_site.py` | Build site tĩnh → `docs/` cho GitHub Pages |
| `docs/` | Site tĩnh (tự sinh, đừng sửa tay) |

## 🔄 Cập nhật khi Blender ra bản mới / Updating

GitHub Actions kiểm tra blender.org **hàng tuần** và tự mở Issue khi có bản mới. Sau đó:

1. Mở Claude Code trong repo này
2. Nói: *"cập nhật knowledge base theo Blender X.X"*
3. Claude đọc release notes, thêm entry song ngữ vào `blender_knowledge.sql`
4. Commit + push — site tự build lại qua Actions

## 📚 Nguồn / Sources

Nội dung biên soạn từ [Blender Manual](https://docs.blender.org/manual/en/latest/) và [release notes chính thức](https://www.blender.org/download/releases/). Blender là phần mềm tự do nguồn mở của [Blender Foundation](https://www.blender.org).
