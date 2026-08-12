-- ============================================================
-- BLENDER KNOWLEDGE BASE
-- Tri thức sử dụng Blender (cập nhật đến Blender 5.2 LTS - 07/2026)
-- Song ngữ Anh - Việt, gắn hashtag để tìm kiếm
-- ============================================================

PRAGMA foreign_keys = ON;

DROP TABLE IF EXISTS knowledge_hashtags;
DROP TABLE IF EXISTS hashtags;
DROP TABLE IF EXISTS knowledge;
DROP TABLE IF EXISTS categories;
DROP TABLE IF EXISTS versions;
DROP TABLE IF EXISTS pending_updates;

CREATE TABLE categories (
    id      INTEGER PRIMARY KEY,
    name_en TEXT NOT NULL,
    name_vi TEXT NOT NULL,
    tag     TEXT NOT NULL
);

CREATE TABLE knowledge (
    id              INTEGER PRIMARY KEY,
    category_id     INTEGER NOT NULL REFERENCES categories(id),
    title_en        TEXT NOT NULL,
    title_vi        TEXT NOT NULL,
    content_en      TEXT NOT NULL,
    content_vi      TEXT NOT NULL,
    shortcut        TEXT,               -- phím tắt (nếu có)
    blender_version TEXT,               -- bản Blender áp dụng / giới thiệu
    tags            TEXT NOT NULL,      -- hashtag cách nhau bởi dấu cách
    source_url      TEXT
);

CREATE TABLE hashtags (
    id   INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL UNIQUE
);

CREATE TABLE knowledge_hashtags (
    knowledge_id INTEGER NOT NULL REFERENCES knowledge(id),
    hashtag_id   INTEGER NOT NULL REFERENCES hashtags(id),
    PRIMARY KEY (knowledge_id, hashtag_id)
);

-- Theo dõi phiên bản Blender để check update
CREATE TABLE versions (
    version      TEXT PRIMARY KEY,
    release_date TEXT,
    status       TEXT DEFAULT 'covered',   -- covered / pending
    checked_at   TEXT
);

-- Release notes mới tải về, chờ biên soạn
CREATE TABLE pending_updates (
    id          INTEGER PRIMARY KEY AUTOINCREMENT,
    version     TEXT NOT NULL,
    url         TEXT,
    raw_content TEXT,
    status      TEXT DEFAULT 'needs_review',
    created_at  TEXT DEFAULT (datetime('now'))
);

-- ============================================================
-- 7 MỤC CHÍNH
-- ============================================================
INSERT INTO categories (id, name_en, name_vi, tag) VALUES
(1, 'Interface & Navigation',   'Giao diện & Điều hướng',           '#interface'),
(2, 'Modeling',                 'Dựng hình (Modeling)',             '#modeling'),
(3, 'Geometry Nodes',           'Geometry Nodes (Node hình học)',   '#geonodes'),
(4, 'Sculpting & Texturing',    'Điêu khắc & Vẽ texture',           '#sculpt'),
(5, 'Shading & Materials',      'Shading & Vật liệu',               '#shading'),
(6, 'Animation & Rigging',      'Hoạt hình & Rigging',              '#animation'),
(7, 'Rendering & Compositing',  'Kết xuất & Compositing',           '#rendering');

-- Phiên bản đã bao phủ trong knowledge base
INSERT INTO versions (version, release_date, status) VALUES
('5.2', '2026-07-14', 'covered'),
('5.1', '2026-03-17', 'covered'),
('5.0', '2025-11-18', 'covered'),
('4.5', '2025-07-15', 'covered');

-- ============================================================
-- 1. INTERFACE & NAVIGATION
-- ============================================================
INSERT INTO knowledge (id, category_id, title_en, title_vi, content_en, content_vi, shortcut, blender_version, tags, source_url) VALUES
(101, 1, 'Viewport navigation', 'Điều hướng khung nhìn 3D',
 'Orbit with Middle Mouse Button (MMB), pan with Shift+MMB, zoom with scroll wheel or Ctrl+MMB drag.',
 'Xoay quanh đối tượng bằng chuột giữa (MMB), di chuyển ngang bằng Shift+MMB, phóng to/thu nhỏ bằng lăn chuột hoặc Ctrl+MMB kéo.',
 'MMB / Shift+MMB / Wheel', 'All', '#interface #navigation #viewport #basics', 'https://docs.blender.org/manual/en/latest/editors/3dview/navigate/index.html'),
(102, 1, 'Numpad views', 'Góc nhìn bằng phím số (Numpad)',
 'Numpad 1/3/7 = Front/Right/Top view. Ctrl+Numpad = opposite side. Numpad 5 toggles Orthographic/Perspective. Numpad 0 = camera view. Numpad . (period) frames selected object.',
 'Numpad 1/3/7 = nhìn Trước/Phải/Trên. Ctrl+Numpad = phía đối diện. Numpad 5 chuyển Orthographic/Perspective. Numpad 0 = góc nhìn camera. Numpad . (dấu chấm) zoom vào đối tượng đang chọn.',
 'Numpad 1/3/7/5/0/.', 'All', '#interface #navigation #viewport #shortcut', 'https://docs.blender.org/manual/en/latest/editors/3dview/navigate/viewpoint.html'),
(103, 1, 'Add objects & 3D Cursor', 'Thêm đối tượng & Con trỏ 3D',
 'Shift+A opens the Add menu. New objects spawn at the 3D Cursor. Move the cursor with Shift+RMB, reset it to origin with Shift+C.',
 'Shift+A mở menu Add để thêm đối tượng. Đối tượng mới xuất hiện tại Con trỏ 3D. Di chuyển con trỏ bằng Shift+chuột phải, đưa về gốc tọa độ bằng Shift+C.',
 'Shift+A / Shift+RMB / Shift+C', 'All', '#interface #basics #add-object #3d-cursor', 'https://docs.blender.org/manual/en/latest/editors/3dview/3d_cursor.html'),
(104, 1, 'Search menu', 'Menu tìm kiếm lệnh',
 'Press F3 to search any operator/command by name. The fastest way to find a tool when you forget its location.',
 'Nhấn F3 để tìm bất kỳ lệnh nào theo tên. Cách nhanh nhất để tìm một công cụ khi quên vị trí của nó.',
 'F3', 'All', '#interface #search #shortcut #basics', 'https://docs.blender.org/manual/en/latest/interface/controls/templates/operator_search.html'),
(105, 1, 'Workspaces', 'Không gian làm việc (Workspaces)',
 'Tabs at the top (Layout, Modeling, Sculpting, UV Editing, Shading, Animation, Rendering, Compositing, Geometry Nodes, Scripting) switch pre-configured layouts for each task.',
 'Các tab trên cùng (Layout, Modeling, Sculpting, UV Editing, Shading, Animation, Rendering, Compositing, Geometry Nodes, Scripting) chuyển đổi bố cục màn hình được cấu hình sẵn cho từng công việc.',
 'Ctrl+PageUp/PageDown', 'All', '#interface #workspace #basics', 'https://docs.blender.org/manual/en/latest/interface/window_system/workspaces.html'),
(106, 1, 'Splitting and joining editors', 'Chia và gộp các vùng làm việc',
 'Drag from any editor corner to split or join areas. Right-click on a border for Split/Join options. Each area can become any editor type via the top-left dropdown.',
 'Kéo từ góc của bất kỳ editor nào để chia hoặc gộp vùng. Chuột phải vào đường viền để chọn Split/Join. Mỗi vùng có thể đổi thành bất kỳ loại editor nào qua dropdown góc trái trên.',
 NULL, 'All', '#interface #editors #layout', 'https://docs.blender.org/manual/en/latest/interface/window_system/areas.html'),
(107, 1, 'Quick Favorites', 'Menu yêu thích nhanh (Quick Favorites)',
 'Press Q to open your Quick Favorites menu. Right-click any tool or menu item and choose "Add to Quick Favorites" to build your own custom menu.',
 'Nhấn Q để mở menu Quick Favorites. Chuột phải vào bất kỳ công cụ nào và chọn "Add to Quick Favorites" để tự xây menu riêng của mình.',
 'Q', 'All', '#interface #shortcut #workflow', 'https://docs.blender.org/manual/en/latest/interface/keymap/introduction.html'),
(108, 1, 'Collections & Outliner', 'Collections & Outliner',
 'Organize objects into Collections in the Outliner. M moves selection to a collection. Since 5.0, collection visibility shortcuts (1,2,3...) work in the Outliner instead of the 3D Viewport.',
 'Tổ chức đối tượng vào Collections trong Outliner. Phím M chuyển đối tượng đang chọn vào một collection. Từ bản 5.0, phím tắt ẩn/hiện collection (1,2,3...) hoạt động trong Outliner thay vì khung nhìn 3D.',
 'M', '5.0', '#interface #outliner #collections #organization', 'https://docs.blender.org/manual/en/latest/scene_layout/collections/collections.html'),
(109, 1, 'Extensions platform', 'Nền tảng Extensions (Add-ons)',
 'Since 4.2, add-ons and themes install directly from extensions.blender.org via Preferences > Get Extensions. Over 1100 free extensions available as of Blender 5.2.',
 'Từ bản 4.2, add-on và theme cài trực tiếp từ extensions.blender.org qua Preferences > Get Extensions. Hơn 1100 extension miễn phí tính đến Blender 5.2.',
 NULL, '4.2+', '#interface #addons #extensions #preferences', 'https://extensions.blender.org'),
(110, 1, 'Playback Controls region', 'Vùng điều khiển phát (Playback Controls)',
 'Blender 5.0 added a built-in Playback Controls region in animation editors and the Sequencer, with Jump by Delta operators to skip time by frames or seconds. No separate Timeline needed just for playback.',
 'Blender 5.0 thêm vùng Playback Controls tích hợp trong các editor hoạt hình và Sequencer, kèm lệnh Jump by Delta để nhảy theo frame hoặc giây. Không cần mở riêng Timeline chỉ để phát.',
 NULL, '5.0', '#interface #playback #animation #new-5-0', 'https://docs.blender.org/manual/en/5.0/animation/animation_editors.html#transport-controls'),
(111, 1, 'UI polish in 5.x', 'Cải tiến giao diện trong 5.x',
 'Blender 5.0 simplified Theme settings, added a Reduce Motion option, new icons, and node editor visuals. 5.1 added Preferences search and fuzzy asset search.',
 'Blender 5.0 đơn giản hóa cài đặt Theme, thêm tùy chọn Reduce Motion (giảm hiệu ứng chuyển động), icon mới và giao diện node editor đẹp hơn. Bản 5.1 thêm tìm kiếm trong Preferences và tìm asset kiểu fuzzy.',
 NULL, '5.0-5.1', '#interface #ui #theme #new-5-0 #new-5-1', 'https://developer.blender.org/docs/release_notes/5.0/user_interface/');

-- ============================================================
-- 2. MODELING
-- ============================================================
INSERT INTO knowledge (id, category_id, title_en, title_vi, content_en, content_vi, shortcut, blender_version, tags, source_url) VALUES
(201, 2, 'Edit Mode & selection modes', 'Chế độ Edit & kiểu chọn',
 'Tab toggles Object/Edit Mode. In Edit Mode press 1/2/3 to switch Vertex/Edge/Face select. Hold Shift to add modes together.',
 'Tab chuyển giữa Object/Edit Mode. Trong Edit Mode nhấn 1/2/3 để chuyển kiểu chọn Đỉnh/Cạnh/Mặt. Giữ Shift để bật nhiều kiểu cùng lúc.',
 'Tab / 1 / 2 / 3', 'All', '#modeling #edit-mode #selection #basics', 'https://docs.blender.org/manual/en/latest/modeling/meshes/selecting/index.html'),
(202, 2, 'Extrude, Inset, Bevel', 'Extrude, Inset, Bevel',
 'E extrudes selection, I insets faces, Ctrl+B bevels edges (Ctrl+Shift+B for vertices). Scroll wheel while beveling adds segments.',
 'E đẩy khối (extrude), I tạo mặt lõm vào trong (inset), Ctrl+B vát cạnh (bevel), Ctrl+Shift+B vát đỉnh. Lăn chuột khi bevel để thêm số đoạn (segments).',
 'E / I / Ctrl+B', 'All', '#modeling #extrude #inset #bevel #shortcut', 'https://docs.blender.org/manual/en/latest/modeling/meshes/editing/edge/bevel.html'),
(203, 2, 'Loop Cut & Knife', 'Cắt vòng (Loop Cut) & Dao cắt (Knife)',
 'Ctrl+R adds edge loops (scroll for count, click to place, Esc to center). K activates the Knife tool for freehand cuts; Z cuts through the mesh.',
 'Ctrl+R thêm vòng cạnh (lăn chuột để tăng số vòng, click đặt vị trí, Esc để đặt giữa). K bật công cụ Knife để cắt tự do; nhấn Z để cắt xuyên qua cả lưới.',
 'Ctrl+R / K', 'All', '#modeling #loop-cut #knife #topology', 'https://docs.blender.org/manual/en/latest/modeling/meshes/tools/loop.html'),
(204, 2, 'Modifiers & new node-based modifiers', 'Modifier & modifier mới dựa trên node',
 'Modifiers apply non-destructive operations. Blender 5.0 rebuilt the Array modifier with Geometry Nodes (circular distribution, randomization, gizmos) and added Scatter on Surface, Instance on Elements, Randomize Instances, Curve to Tube, Geometry Input.',
 'Modifier áp dụng biến đổi không phá hủy dữ liệu gốc. Blender 5.0 xây lại Array modifier bằng Geometry Nodes (phân bố tròn, ngẫu nhiên hóa, gizmo) và thêm các modifier mới: Scatter on Surface, Instance on Elements, Randomize Instances, Curve to Tube, Geometry Input.',
 'Ctrl+A (apply)', '5.0', '#modeling #modifiers #array #new-5-0', 'https://docs.blender.org/manual/en/5.0/modeling/modifiers/generate/array.html'),
(205, 2, 'Subdivision Surface & Adaptive Subdivision', 'Subdivision Surface & chia lưới thích ứng',
 'Ctrl+1..5 adds Subdivision Surface modifier at that level. In 5.0, Adaptive Subdivision (Cycles) is no longer experimental: it subdivides based on screen size or the new Object Space option.',
 'Ctrl+1..5 thêm modifier Subdivision Surface ở cấp tương ứng. Từ 5.0, Adaptive Subdivision (Cycles) không còn là tính năng thử nghiệm: chia lưới theo kích thước màn hình hoặc tùy chọn Object Space mới.',
 'Ctrl+1..5', '5.0', '#modeling #subdivision #modifiers #cycles #new-5-0', 'https://docs.blender.org/manual/en/5.0/modeling/modifiers/generate/subdivision_surface.html'),
(206, 2, 'Boolean operations', 'Phép toán Boolean',
 'The Boolean modifier combines meshes with Union/Difference/Intersect. Blender 5.1 made Exact Booleans over 35% faster. The old "Fast" solver was renamed "Float" in 5.0.',
 'Boolean modifier kết hợp các lưới bằng Union/Difference/Intersect (hợp/trừ/giao). Blender 5.1 tăng tốc Exact Boolean hơn 35%. Solver "Fast" cũ đổi tên thành "Float" từ 5.0.',
 NULL, '5.1', '#modeling #boolean #modifiers #performance #new-5-1', 'https://docs.blender.org/manual/en/latest/modeling/modifiers/generate/booleans.html'),
(207, 2, 'LoopTools now built-in', 'LoopTools tích hợp sẵn',
 'Blender 5.2 LTS ships three LoopTools operators natively, rewritten in C++: To Circle, Space Edge Loops Evenly, and Flatten. No add-on needed.',
 'Blender 5.2 LTS tích hợp sẵn 3 lệnh từ add-on LoopTools, viết lại bằng C++: To Circle (ép thành hình tròn), Space Edge Loops Evenly (dàn đều vòng cạnh), Flatten (làm phẳng). Không cần cài add-on.',
 NULL, '5.2', '#modeling #looptools #edit-mode #new-5-2', 'https://docs.blender.org/manual/en/5.2/modeling/meshes/editing/mesh/transform/to_circle.html'),
(208, 2, 'Merge & Auto Merge', 'Gộp đỉnh (Merge) & Auto Merge',
 'M in Edit Mode merges vertices (At Center, By Distance...). Blender 5.0 improved Merge by Distance and added Auto Merge support to Symmetrize and Bevel. 5.2 interpolates custom vertex data when merging.',
 'Phím M trong Edit Mode gộp đỉnh (At Center, By Distance...). Blender 5.0 cải thiện Merge by Distance và hỗ trợ Auto Merge cho Symmetrize và Bevel. Bản 5.2 nội suy dữ liệu đỉnh tùy chỉnh khi gộp.',
 'M', '5.0-5.2', '#modeling #merge #cleanup #new-5-0', 'https://docs.blender.org/manual/en/latest/modeling/meshes/editing/mesh/merge.html'),
(209, 2, 'Snapping', 'Bắt điểm (Snapping)',
 'Toggle snapping with Shift+Tab or the magnet icon. Blender 5.1 added Snap to Face Center; 5.2 added snapping to Lattice objects.',
 'Bật/tắt snap bằng Shift+Tab hoặc icon nam châm. Blender 5.1 thêm Snap to Face Center (bắt vào tâm mặt); 5.2 thêm snap vào đối tượng Lattice.',
 'Shift+Tab', '5.1-5.2', '#modeling #snapping #precision #new-5-1 #new-5-2', 'https://docs.blender.org/manual/en/latest/editors/3dview/controls/snapping.html'),
(210, 2, 'Loop & ring selection with delimiters', 'Chọn vòng cạnh với giới hạn (delimiters)',
 'Alt+Click selects an edge loop, Ctrl+Alt+Click an edge ring. Blender 5.1 added delimiters so loop selections can stop at seams, sharp edges, and material boundaries.',
 'Alt+Click chọn vòng cạnh (edge loop), Ctrl+Alt+Click chọn ring. Blender 5.1 thêm delimiter để chọn vòng dừng lại tại seam, cạnh sharp và ranh giới vật liệu.',
 'Alt+Click', '5.1', '#modeling #selection #edge-loop #new-5-1', 'https://docs.blender.org/manual/en/latest/modeling/meshes/selecting/loops.html'),
(211, 2, 'UV unwrapping & UV Sync overhaul', 'Trải UV & đại tu UV Sync',
 'U opens the Unwrap menu (mark seams first with Ctrl+E > Mark Seam). Blender 5.0 overhauled UV Sync (now default) with new align/arrange operators. 5.1 added Minimum Stretch (SLIM) unwrapping.',
 'Phím U mở menu Unwrap (đánh dấu seam trước bằng Ctrl+E > Mark Seam). Blender 5.0 đại tu UV Sync (bật mặc định) kèm lệnh căn chỉnh/sắp xếp đảo UV mới. Bản 5.1 thêm thuật toán trải Minimum Stretch (SLIM).',
 'U / Ctrl+E', '5.0-5.1', '#modeling #uv #unwrap #new-5-0 #new-5-1', 'https://docs.blender.org/manual/en/latest/modeling/meshes/uv/unwrapping/index.html'),
(212, 2, 'Proportional Editing', 'Chỉnh sửa tỷ lệ (Proportional Editing)',
 'Press O to toggle Proportional Editing: transforms affect nearby geometry with a falloff. Scroll wheel adjusts the influence radius while transforming.',
 'Nhấn O để bật Proportional Editing: biến đổi ảnh hưởng cả vùng xung quanh theo độ suy giảm. Lăn chuột để chỉnh bán kính ảnh hưởng khi đang kéo.',
 'O', 'All', '#modeling #proportional-editing #organic', 'https://docs.blender.org/manual/en/latest/editors/3dview/controls/proportional_editing.html');

-- ============================================================
-- 3. GEOMETRY NODES
-- ============================================================
INSERT INTO knowledge (id, category_id, title_en, title_vi, content_en, content_vi, shortcut, blender_version, tags, source_url) VALUES
(301, 3, 'Getting started with Geometry Nodes', 'Bắt đầu với Geometry Nodes',
 'Add a Geometry Nodes modifier (or use the Geometry Nodes workspace, click New). The node tree receives geometry via Group Input and returns it via Group Output. Everything in between is procedural.',
 'Thêm modifier Geometry Nodes (hoặc dùng workspace Geometry Nodes, bấm New). Cây node nhận hình học qua Group Input và trả về qua Group Output. Mọi thứ ở giữa đều là thủ tục (procedural), không phá hủy.',
 'Shift+A (in editor)', '3.0+', '#geonodes #basics #procedural', 'https://docs.blender.org/manual/en/latest/modeling/geometry_nodes/introduction.html'),
(302, 3, 'Fields concept', 'Khái niệm Fields (trường dữ liệu)',
 'Fields (diamond sockets) are functions evaluated per element (vertex, edge, face, point). E.g. Position, Index, Normal. They power per-element control like "move each point by its normal".',
 'Fields (socket hình thoi) là hàm được tính cho từng phần tử (đỉnh, cạnh, mặt, điểm). Ví dụ: Position, Index, Normal. Chúng cho phép điều khiển từng phần tử, như "đẩy mỗi điểm theo pháp tuyến của nó".',
 NULL, '3.0+', '#geonodes #fields #concept', 'https://docs.blender.org/manual/en/latest/modeling/geometry_nodes/fields.html'),
(303, 3, 'Simulation & Repeat zones', 'Vùng Simulation & Repeat',
 'Simulation Zones (4.0+) carry state between frames for procedural simulations. Repeat Zones loop a node group a number of times. Since 5.0, Repeat Zones also work in shader nodes.',
 'Simulation Zone (từ 4.0) giữ trạng thái giữa các frame để làm mô phỏng thủ tục. Repeat Zone lặp một cụm node nhiều lần. Từ 5.0, Repeat Zone dùng được cả trong shader node.',
 NULL, '4.0+', '#geonodes #simulation #repeat-zone #new-5-0', 'https://docs.blender.org/manual/en/latest/modeling/geometry_nodes/simulation/index.html'),
(304, 3, 'Bundles & Closures', 'Bundles & Closures',
 'Blender 5.0 introduced Bundles (pack multiple sockets into one wire) and Closures (pass node functions as data). 5.2 added Get/Set Geometry Bundle to attach bundles to geometry across modifier and object boundaries.',
 'Blender 5.0 giới thiệu Bundle (gom nhiều socket vào một dây) và Closure (truyền hàm node như dữ liệu). Bản 5.2 thêm Get/Set Geometry Bundle để gắn bundle vào hình học, mang dữ liệu xuyên qua ranh giới modifier và object.',
 NULL, '5.0-5.2', '#geonodes #bundles #closures #new-5-0 #new-5-2', 'https://code.blender.org/2025/08/bundles-and-closures/'),
(305, 3, 'Volume Grids & SDF nodes', 'Node Volume Grid & SDF',
 'Blender 5.0 added Volume Grid & SDF nodes for volumetric modeling. 5.1 expanded them: Clip Grid, Grid to Points, Grid Dilate/Erode, Grid Mean/Median and more.',
 'Blender 5.0 thêm các node Volume Grid & SDF để dựng hình theo thể tích. Bản 5.1 mở rộng: Clip Grid, Grid to Points, Grid Dilate/Erode, Grid Mean/Median và nhiều node khác.',
 NULL, '5.0-5.1', '#geonodes #volume #sdf #new-5-0 #new-5-1', 'https://code.blender.org/2025/10/volume-grids-in-geometry-nodes/'),
(306, 3, 'Node-based physics: Cloth & Hair Dynamics', 'Vật lý bằng node: Cloth & Hair Dynamics',
 'Blender 5.2 LTS introduced node-based physics via the XPBD Solver node. Cloth Dynamics and Hair Dynamics ship as ready-made node modifiers with pinning, tearing, stretch/bend controls, plus Collider/Force/Custom effectors and tag-based filtering.',
 'Blender 5.2 LTS giới thiệu vật lý dựa trên node qua node XPBD Solver. Cloth Dynamics và Hair Dynamics là modifier node làm sẵn với ghim (pin), xé rách (tear), điều khiển độ giãn/cong, kèm effector Collider/Force/Custom và lọc theo tag.',
 NULL, '5.2', '#geonodes #physics #cloth #hair #xpbd #new-5-2', 'https://docs.blender.org/manual/en/5.2/modeling/geometry_nodes/simulation/index.html'),
(307, 3, 'Mesh Bevel node', 'Node Mesh Bevel',
 'Blender 5.2 added the long-awaited Mesh Bevel node: procedural bevel control over edges or vertices inside Geometry Nodes.',
 'Blender 5.2 thêm node Mesh Bevel được mong đợi từ lâu: vát cạnh/đỉnh theo cách thủ tục ngay trong Geometry Nodes.',
 NULL, '5.2', '#geonodes #bevel #mesh #new-5-2', 'https://docs.blender.org/manual/en/5.2/modeling/geometry_nodes/mesh/operations/mesh_bevel.html'),
(308, 3, 'Audio-reactive nodes: Sample Sound Frequencies', 'Node phản ứng âm thanh: Sample Sound Frequencies',
 'Blender 5.2 added the Sample Sound Frequencies node and Sound socket: drive animations/simulations with audio files. Add the sound to the Sequencer and set Playback Sync to "Sync to Audio" to hear it.',
 'Blender 5.2 thêm node Sample Sound Frequencies và socket Sound: điều khiển hoạt hình/mô phỏng bằng file âm thanh. Thêm âm thanh vào Sequencer và đặt Playback Sync = "Sync to Audio" để nghe khi phát.',
 NULL, '5.2', '#geonodes #audio #sound #motion-graphics #new-5-2', 'https://docs.blender.org/manual/en/5.2/modeling/geometry_nodes/utilities/sound/sample_sound_frequencies.html'),
(309, 3, 'Lists data type', 'Kiểu dữ liệu List (danh sách)',
 'Blender 5.2 added Lists: sequences of arbitrary length (numbers, strings...). Create with Field to List / Closure to List; access with List Length / Get List Item; process with Filter List, Sort List and math nodes.',
 'Blender 5.2 thêm kiểu List: chuỗi phần tử độ dài tùy ý (số, chuỗi ký tự...). Tạo bằng Field to List / Closure to List; truy cập bằng List Length / Get List Item; xử lý bằng Filter List, Sort List và các node toán.',
 NULL, '5.2', '#geonodes #lists #data #new-5-2', 'https://developer.blender.org/docs/release_notes/5.2/'),
(310, 3, 'String fields & string nodes', 'String fields & node xử lý chuỗi',
 'Blender 5.2 brought String field support plus new nodes: Trim String, Reverse String, Set String Case, Split String (into a list). 5.1 overhauled String to Curves with a Font socket and Word output for motion graphics.',
 'Blender 5.2 hỗ trợ String dạng field kèm node mới: Trim String, Reverse String, Set String Case, Split String (thành list). Bản 5.1 đại tu String to Curves với socket Font và output Word cho motion graphics.',
 NULL, '5.1-5.2', '#geonodes #strings #text #motion-graphics #new-5-1 #new-5-2', 'https://developer.blender.org/docs/release_notes/5.2/'),
(311, 3, 'Bone Info & rig-driven setups', 'Bone Info & setup điều khiển bởi rig',
 'Blender 5.1 added the Bone Info node to read armature bone transforms inside Geometry Nodes, enabling rig-driven procedural effects. 5.2 added an "Exists" output.',
 'Blender 5.1 thêm node Bone Info để đọc transform của xương (bone) ngay trong Geometry Nodes, cho phép hiệu ứng thủ tục điều khiển bởi rig. Bản 5.2 thêm output "Exists".',
 NULL, '5.1-5.2', '#geonodes #rigging #bones #new-5-1', 'https://developer.blender.org/docs/release_notes/5.1/'),
(312, 3, 'Essentials & online asset libraries', 'Thư viện asset Essentials & online',
 'Geometry Nodes ships built-in Essentials assets (5.0+). Blender 5.2 hosts dozens more online: parametric materials, node setups, HDRIs, downloaded on demand. You can also add third-party remote asset libraries in Preferences.',
 'Geometry Nodes có sẵn bộ asset Essentials (từ 5.0). Blender 5.2 thêm hàng chục asset online: vật liệu tham số, node setup, HDRI, tải về khi cần. Cũng có thể thêm thư viện asset từ xa của bên thứ ba trong Preferences.',
 NULL, '5.0-5.2', '#geonodes #assets #library #new-5-2', 'https://docs.blender.org/manual/en/5.2/editors/preferences/asset_libraries.html');

-- ============================================================
-- 4. SCULPTING & TEXTURING
-- ============================================================
INSERT INTO knowledge (id, category_id, title_en, title_vi, content_en, content_vi, shortcut, blender_version, tags, source_url) VALUES
(401, 4, 'Sculpt mode basics', 'Cơ bản về Sculpt mode',
 'F resizes the brush, Shift+F changes strength, Ctrl inverts the stroke (add/subtract), Shift smooths. Draw, Clay Strips, Grab and Crease are the core brushes.',
 'F chỉnh kích thước cọ, Shift+F chỉnh lực, giữ Ctrl đảo chiều nét (đắp/khoét), giữ Shift để làm mịn. Draw, Clay Strips, Grab và Crease là các cọ cơ bản nhất.',
 'F / Shift+F / Ctrl / Shift', 'All', '#sculpt #brushes #basics', 'https://docs.blender.org/manual/en/latest/sculpt_paint/sculpting/introduction.html'),
(402, 4, 'Dyntopo (Dynamic Topology)', 'Dyntopo (Topology động)',
 'Dyntopo re-tessellates the mesh as you sculpt, adding detail where you work. Blender 5.2 removed the extra confirmation dialog when entering Dyntopo.',
 'Dyntopo tự chia lại lưới khi bạn điêu khắc, thêm chi tiết ngay chỗ đang làm. Blender 5.2 bỏ hộp thoại xác nhận khi bật Dyntopo.',
 'Ctrl+D', '5.2', '#sculpt #dyntopo #topology #new-5-2', 'https://docs.blender.org/manual/en/latest/sculpt_paint/sculpting/tool_settings/dyntopo.html'),
(403, 4, 'Voxel Remesh', 'Voxel Remesh (chia lại lưới voxel)',
 'Ctrl+R remeshes with voxels at the set size (Shift+R sets size interactively). Blender 5.2 now interpolates vertex/corner attributes during remeshing, preserving vertex colors much better.',
 'Ctrl+R chia lại lưới theo voxel với kích thước đã đặt (Shift+R chỉnh kích thước trực quan). Blender 5.2 nội suy thuộc tính đỉnh/góc khi remesh, giữ màu vertex paint tốt hơn nhiều.',
 'Ctrl+R / Shift+R', '5.2', '#sculpt #remesh #voxel #new-5-2', 'https://docs.blender.org/manual/en/latest/sculpt_paint/sculpting/tool_settings/remesh.html'),
(404, 4, 'Multiresolution & baking', 'Multiresolution & nướng texture (baking)',
 'The Multires modifier stores sculpt detail per subdivision level. Blender 5.0 greatly improved baking from Multires: vector displacement, n-gons, bake only selected images, plus a new Conform Base operator.',
 'Modifier Multires lưu chi tiết điêu khắc theo từng cấp chia. Blender 5.0 cải thiện mạnh việc bake từ Multires: vector displacement, n-gon, bake chỉ ảnh đang chọn, kèm lệnh Conform Base mới.',
 NULL, '5.0', '#sculpt #multires #baking #new-5-0', 'https://docs.blender.org/manual/en/5.0/modeling/modifiers/generate/multiresolution.html'),
(405, 4, 'Masking in sculpt', 'Mặt nạ (Mask) trong sculpt',
 'Paint masks with M brush; Ctrl+I inverts, Alt+M clears. Blender 5.1 added a temporary mask toggle (Alt+LMB), a Blur brush and mask erase.',
 'Vẽ mask bằng cọ M; Ctrl+I đảo ngược, Alt+M xóa. Blender 5.1 thêm bật/tắt mask tạm thời (Alt+LMB), cọ Blur và xóa mask.',
 'M / Ctrl+I / Alt+M', '5.1', '#sculpt #mask #new-5-1', 'https://docs.blender.org/manual/en/latest/sculpt_paint/sculpting/editing/mask.html'),
(406, 4, 'Add Primitive tool in Sculpt mode', 'Công cụ Add Primitive trong Sculpt',
 'Blender 5.2 lets you drop primitives (Cube, Cone, Cylinder, UV/Ico Sphere) directly into a sculpt without leaving Sculpt mode.',
 'Blender 5.2 cho phép thả khối cơ bản (Cube, Cone, Cylinder, UV/Ico Sphere) trực tiếp vào bản điêu khắc mà không cần rời Sculpt mode.',
 NULL, '5.2', '#sculpt #primitives #workflow #new-5-2', 'https://docs.blender.org/manual/en/5.2/sculpt_paint/sculpting/tools/add_object_tools.html'),
(407, 4, 'Scene Project brush', 'Cọ Scene Project',
 'The new Scene Project brush (5.2) wraps and projects surfaces onto nearby scene geometry - great for retopo-like conforming and hard-surface detailing.',
 'Cọ Scene Project mới (5.2) ép và chiếu bề mặt lên hình học lân cận trong scene - rất hợp để áp bề mặt kiểu retopo và làm chi tiết hard-surface.',
 NULL, '5.2', '#sculpt #brushes #project #new-5-2', 'https://docs.blender.org/manual/en/5.2/sculpt_paint/sculpting/brushes/scene_project.html'),
(408, 4, 'Texture Paint essentials', 'Cơ bản về Texture Paint',
 'Paint directly on the model in Texture Paint mode (needs UVs + an image texture). Blender 5.0 added Pixel Art paint/erase brushes; 5.2 extended autosave to Texture Paint.',
 'Vẽ trực tiếp lên model trong Texture Paint mode (cần UV + image texture). Blender 5.0 thêm cọ vẽ/xóa Pixel Art; 5.2 mở rộng autosave sang Texture Paint.',
 NULL, '5.0-5.2', '#sculpt #texture-paint #painting #new-5-0 #new-5-2', 'https://docs.blender.org/manual/en/latest/sculpt_paint/texture_paint/index.html'),
(409, 4, 'Custom pen pressure curves', 'Đường cong lực bút tùy chỉnh',
 'Since 5.0, brush size, strength and jitter each have a customizable pen pressure curve - tune how your tablet pressure maps to the brush.',
 'Từ 5.0, kích thước, lực và jitter của cọ đều có đường cong lực bút tùy chỉnh - tinh chỉnh cách lực nhấn bảng vẽ ánh xạ vào cọ.',
 NULL, '5.0', '#sculpt #tablet #pressure #brushes #new-5-0', 'https://developer.blender.org/docs/release_notes/5.0/sculpt/#brushes'),
(410, 4, 'Vertex & Weight Paint updates', 'Cập nhật Vertex & Weight Paint',
 'Blender 5.2 added a 3D brush cursor to Vertex and Weight Paint. In 5.0, weights under 0.0001 round to 0 while painting and the Zero Weights overlay defaults to Active.',
 'Blender 5.2 thêm con trỏ cọ 3D cho Vertex và Weight Paint. Từ 5.0, trọng số dưới 0.0001 được làm tròn về 0 khi vẽ và overlay Zero Weights mặc định là Active.',
 NULL, '5.0-5.2', '#sculpt #vertex-paint #weight-paint #new-5-2', 'https://docs.blender.org/manual/en/latest/sculpt_paint/weight_paint/index.html');

-- ============================================================
-- 5. SHADING & MATERIALS
-- ============================================================
INSERT INTO knowledge (id, category_id, title_en, title_vi, content_en, content_vi, shortcut, blender_version, tags, source_url) VALUES
(501, 5, 'Principled BSDF basics', 'Cơ bản về Principled BSDF',
 'The Principled BSDF is the all-in-one PBR shader: Base Color, Metallic, Roughness, IOR, Transmission, Emission, Coat, Sheen. Most materials only need this one node.',
 'Principled BSDF là shader PBR tất-cả-trong-một: Base Color, Metallic, Roughness, IOR, Transmission, Emission, Coat, Sheen. Hầu hết vật liệu chỉ cần một node này.',
 NULL, 'All', '#shading #principled-bsdf #pbr #basics', 'https://docs.blender.org/manual/en/latest/render/shader_nodes/shader/principled.html'),
(502, 5, 'Thin Wall mode', 'Chế độ Thin Wall (tường mỏng)',
 'Blender 5.2 added Thin Wall to the Principled BSDF: physically accurate thin materials (paper, leaves, thin glass) treated as a zero-thickness slab combining reflection+transmission or diffuse+translucent scattering.',
 'Blender 5.2 thêm chế độ Thin Wall vào Principled BSDF: vật liệu mỏng chính xác vật lý (giấy, lá cây, kính mỏng) được xử lý như tấm mỏng dày bằng 0, kết hợp phản xạ + truyền qua hoặc tán xạ diffuse + translucent.',
 NULL, '5.2', '#shading #thin-wall #principled-bsdf #new-5-2', 'https://docs.blender.org/manual/en/5.2/render/shader_nodes/shader/principled.html#thin-wall-mode'),
(503, 5, 'Metallic thin film iridescence', 'Màng mỏng óng ánh trên kim loại',
 'Since 5.0, the thin-film iridescence effect (introduced in 4.2 for dielectrics) also works on metals via the Metallic BSDF and Principled BSDF - soap-bubble/oil-slick looks on metal.',
 'Từ 5.0, hiệu ứng óng ánh màng mỏng (có từ 4.2 cho điện môi) áp dụng được cả trên kim loại qua Metallic BSDF và Principled BSDF - hiệu ứng bong bóng xà phòng/váng dầu trên kim loại.',
 NULL, '5.0', '#shading #thin-film #iridescence #metal #new-5-0', 'https://projects.blender.org/blender/blender/pulls/141131'),
(504, 5, 'Repeat Zones in shader nodes', 'Repeat Zone trong shader node',
 'Blender 5.0 brought Repeat Zones (from Geometry Nodes) into shading nodes - build fractals and iterative patterns. EEVEE supports dynamic iteration counts; Cycles uses a fixed count for now.',
 'Blender 5.0 đưa Repeat Zone (từ Geometry Nodes) vào shader node - dựng fractal và họa tiết lặp. EEVEE hỗ trợ số lần lặp động; Cycles hiện dùng số cố định.',
 NULL, '5.0', '#shading #repeat-zone #procedural #new-5-0', 'https://docs.blender.org/manual/en/5.0/render/shader_nodes/utilities/repeat.html'),
(505, 5, 'Sky Texture with multiple scattering', 'Sky Texture với tán xạ nhiều lần',
 'Blender 5.0 upgraded the Sky Texture node with multiple scattering: realistic skies and sunsets by animating one sun parameter, accurate indoor reflections. Old Nishita model remains as "Single Scattering".',
 'Blender 5.0 nâng cấp node Sky Texture với tán xạ nhiều lần: bầu trời và hoàng hôn chân thực chỉ bằng một tham số mặt trời, phản xạ trong nhà chính xác. Model Nishita cũ vẫn còn dưới tên "Single Scattering".',
 NULL, '5.0', '#shading #sky #world #lighting #new-5-0', 'https://docs.blender.org/manual/en/5.0/render/shader_nodes/textures/sky.html'),
(506, 5, 'Radial Tiling node', 'Node Radial Tiling',
 'New in 5.0: the Radial Tiling node is a building block for radial shapes and tilings with rounded corners - cobblestones, mandalas, star patterns.',
 'Mới trong 5.0: node Radial Tiling là khối cơ bản để tạo hình và họa tiết tỏa tròn với góc bo tròn - đá lát, mandala, hoa văn ngôi sao.',
 NULL, '5.0', '#shading #radial-tiling #texture #procedural #new-5-0', 'https://docs.blender.org/manual/en/5.0/render/shader_nodes/utilities/vector/radial_tiling.html'),
(507, 5, 'Raycast shader node', 'Node Raycast trong shader',
 'Blender 5.1 added a Raycast shader node for Cycles and EEVEE: cast rays against scene geometry from within materials - great for NPR, fake contact shadows and stylized effects.',
 'Blender 5.1 thêm node Raycast cho shader trong Cycles và EEVEE: bắn tia vào hình học scene ngay trong vật liệu - rất hợp cho NPR, bóng tiếp xúc giả và hiệu ứng cách điệu.',
 NULL, '5.1', '#shading #raycast #npr #new-5-1', 'https://developer.blender.org/docs/release_notes/5.1/'),
(508, 5, 'HDR & wide gamut color management', 'Quản lý màu HDR & gamut rộng',
 'Blender 5.0 overhauled color management: HDR display/export, ACES 1.3/2.0 views, Rec.2100-PQ/HLG displays, AgX HDR, and a per-file Working Color Space (Linear Rec.2020, ACEScg). 5.2 organized color spaces into menus and added camera vendor spaces.',
 'Blender 5.0 đại tu quản lý màu: hiển thị/xuất HDR, view ACES 1.3/2.0, màn hình Rec.2100-PQ/HLG, AgX HDR, và Working Color Space theo từng file (Linear Rec.2020, ACEScg). Bản 5.2 sắp xếp color space vào menu và thêm không gian màu của các hãng camera.',
 NULL, '5.0-5.2', '#shading #color-management #hdr #aces #new-5-0 #new-5-2', 'https://docs.blender.org/manual/en/5.0/render/color_management/color_spaces.html'),
(509, 5, 'EEVEE evolution in 5.x', 'EEVEE tiến hóa trong 5.x',
 'EEVEE materials compile much faster since 5.0 (up to 4x on NVIDIA+Vulkan). 5.2 is a major EEVEE release: 2x faster instance-heavy scenes, reduced banding, no 8-attribute limit, backface option for screen tracing, anisotropic filtering.',
 'Vật liệu EEVEE biên dịch nhanh hơn nhiều từ 5.0 (tới 4x trên NVIDIA+Vulkan). Bản 5.2 là bản lớn cho EEVEE: nhanh gấp 2 với scene nhiều instance, giảm banding, bỏ giới hạn 8 attribute, tùy chọn backface cho screen tracing, lọc anisotropic.',
 NULL, '5.0-5.2', '#shading #eevee #performance #new-5-0 #new-5-2', 'https://developer.blender.org/docs/release_notes/5.2/eevee/'),
(510, 5, 'Node editor workflow tips', 'Mẹo làm việc trong node editor',
 'Ctrl+Shift+Click a node to preview it (with Node Wrangler extension). Ctrl+J frames nodes, M mutes a node, Ctrl+G groups. F2 renames. Since 5.0 node groups expose custom properties UI.',
 'Ctrl+Shift+Click vào node để xem trước (với extension Node Wrangler). Ctrl+J gom vào khung, M tắt tạm node, Ctrl+G tạo group. F2 đổi tên. Từ 5.0 node group có UI cho custom properties.',
 'Ctrl+Shift+Click / M / Ctrl+G', 'All', '#shading #node-editor #workflow #tips', 'https://docs.blender.org/manual/en/latest/interface/controls/nodes/editing.html'),
(511, 5, 'Time node in shaders', 'Node Time trong shader',
 'Blender 5.2 added a Time node to shader nodes (like its Geometry Nodes counterpart) - animate materials directly with scene time, no drivers needed.',
 'Blender 5.2 thêm node Time vào shader node (giống bên Geometry Nodes) - làm hoạt hình vật liệu trực tiếp bằng thời gian scene, không cần driver.',
 NULL, '5.2', '#shading #time #animation #new-5-2', 'https://projects.blender.org/blender/blender/issues/156850');

-- ============================================================
-- 6. ANIMATION & RIGGING
-- ============================================================
INSERT INTO knowledge (id, category_id, title_en, title_vi, content_en, content_vi, shortcut, blender_version, tags, source_url) VALUES
(601, 6, 'Keyframes & auto-keying', 'Keyframe & tự động ghi khóa',
 'Press I to insert a keyframe on the property under the cursor or selected objects. Enable Auto Keying (record icon in the header) to key automatically on transform. Since 5.2 "Only Insert Available" is on by default.',
 'Nhấn I để chèn keyframe cho thuộc tính dưới con trỏ hoặc đối tượng đang chọn. Bật Auto Keying (icon ghi âm trên header) để tự động ghi khóa khi biến đổi. Từ 5.2 "Only Insert Available" bật mặc định.',
 'I', 'All', '#animation #keyframes #auto-key #basics', 'https://docs.blender.org/manual/en/latest/animation/keyframes/index.html'),
(602, 6, 'Animation editors overview', 'Tổng quan các editor hoạt hình',
 'Timeline for scrubbing, Dope Sheet for key timing, Graph Editor for interpolation curves, NLA for layering actions. In 5.0, down/up arrows jump to next/previous keyframe.',
 'Timeline để tua thời gian, Dope Sheet để chỉnh thời điểm key, Graph Editor để chỉnh đường nội suy, NLA để xếp lớp action. Từ 5.0, phím mũi tên xuống/lên nhảy đến keyframe kế tiếp/trước.',
 'Arrow Up/Down', '5.0', '#animation #editors #dope-sheet #graph-editor', 'https://docs.blender.org/manual/en/latest/editors/index.html'),
(603, 6, 'Slotted Actions', 'Slotted Actions (Action đa khe)',
 'Since 4.4, one Action can hold animation for multiple data-blocks via slots - a major data model change. Slot selectors show the slot type icon since 5.0. Legacy single-user actions were auto-converted.',
 'Từ 4.4, một Action có thể chứa hoạt hình cho nhiều data-block qua các slot - thay đổi lớn về mô hình dữ liệu. Bộ chọn slot hiện icon loại slot từ 5.0. Action kiểu cũ được tự động chuyển đổi.',
 NULL, '4.4+', '#animation #actions #slots #data-model', 'https://developer.blender.org/docs/release_notes/4.4/animation_rigging/'),
(604, 6, 'Playback Loop modes', 'Các chế độ lặp phát (Playback Loop)',
 'Blender 5.2 introduced Playback Loop modes: Infinite, Stop at End Frame, Stop at Start Frame, Restore Frame, and Bounce (ping-pong).',
 'Blender 5.2 giới thiệu các chế độ lặp khi phát: Infinite (vô hạn), Stop at End Frame (dừng ở frame cuối), Stop at Start Frame, Restore Frame (trả về frame cũ), Bounce (phát qua lại).',
 NULL, '5.2', '#animation #playback #loop #new-5-2', 'https://docs.blender.org/manual/en/5.2/animation/animation_editors.html'),
(605, 6, 'Armatures & Pose Mode', 'Bộ xương (Armature) & Pose Mode',
 'Add an armature (Shift+A > Armature), edit bones in Edit Mode (E extrudes a child bone), pose in Pose Mode. Parent mesh to armature with Ctrl+P > With Automatic Weights.',
 'Thêm bộ xương (Shift+A > Armature), sửa xương trong Edit Mode (E tạo xương con), tạo dáng trong Pose Mode. Gắn mesh vào xương bằng Ctrl+P > With Automatic Weights.',
 'Ctrl+P', 'All', '#animation #rigging #armature #bones #basics', 'https://docs.blender.org/manual/en/latest/animation/armatures/index.html'),
(606, 6, 'IK & rigging improvements in 5.2', 'IK & cải tiến rigging trong 5.2',
 'Blender 5.2: Auto IK reverse works with non-connected parents, In-Between tools work in Object mode and with X-mirror, new Head/Tail slider for bone parenting, Duplicate and Rename operator for bones.',
 'Blender 5.2: Auto IK đảo chiều hoạt động với xương cha không nối liền, công cụ In-Between dùng được ở Object mode và với X-mirror, thanh trượt Head/Tail mới cho bone parenting, lệnh Duplicate and Rename cho xương.',
 NULL, '5.2', '#animation #rigging #ik #new-5-2', 'https://developer.blender.org/docs/release_notes/5.2/animation_rigging/'),
(607, 6, 'Constraints', 'Ràng buộc (Constraints)',
 'Constraints control objects/bones procedurally (Copy Location, Track To, IK...). Blender 5.0 added the Geometry Attribute constraint; 5.2 added Copy Constraints to the Link/Transfer menu (Ctrl+L).',
 'Constraint điều khiển đối tượng/xương theo cách thủ tục (Copy Location, Track To, IK...). Blender 5.0 thêm constraint Geometry Attribute; 5.2 thêm Copy Constraints vào menu Link/Transfer (Ctrl+L).',
 'Ctrl+L', '5.0-5.2', '#animation #constraints #rigging #new-5-0 #new-5-2', 'https://docs.blender.org/manual/en/latest/animation/constraints/index.html'),
(608, 6, 'Shape Keys', 'Shape Keys (khóa hình dạng)',
 'Shape keys morph a mesh between stored shapes (facial expressions, correctives). Since 5.0 you can adjust multiple shape keys at once (Alt) and use Copy to Selected. 5.1 made shape key evaluation ~4x faster.',
 'Shape key biến đổi mesh giữa các hình dạng đã lưu (biểu cảm khuôn mặt, hiệu chỉnh). Từ 5.0 có thể chỉnh nhiều shape key cùng lúc (giữ Alt) và Copy to Selected. Bản 5.1 tăng tốc đánh giá shape key ~4 lần.',
 NULL, '5.0-5.1', '#animation #shape-keys #morph #performance #new-5-1', 'https://docs.blender.org/manual/en/latest/animation/shape_keys/index.html'),
(609, 6, 'Graph Editor & F-Curve modifiers', 'Graph Editor & F-Curve modifier',
 'F-Curve modifiers (Noise, Cycles, Smooth...) post-process animation curves. 5.1 added a Gaussian Smooth modifier; 5.2 added batch delete of modifiers, channel isolate (Ctrl+Click visibility) and Local View for curves.',
 'F-Curve modifier (Noise, Cycles, Smooth...) hậu xử lý đường cong hoạt hình. Bản 5.1 thêm modifier Gaussian Smooth; 5.2 thêm xóa hàng loạt modifier, cô lập kênh (Ctrl+Click vào icon hiển thị) và Local View cho curve.',
 NULL, '5.1-5.2', '#animation #graph-editor #fcurves #new-5-1 #new-5-2', 'https://docs.blender.org/manual/en/latest/editors/graph_editor/fcurves/modifiers.html'),
(610, 6, 'Copy Global Transform', 'Copy Global Transform',
 'The Copy Global Transform add-on is built into Blender since 5.0: copy/paste world-space transforms between objects and bones, even across frames - a favorite animator tool.',
 'Add-on Copy Global Transform được tích hợp sẵn từ 5.0: copy/paste transform theo không gian thế giới giữa các đối tượng và xương, kể cả giữa các frame - công cụ ưa thích của animator.',
 NULL, '5.0', '#animation #transform #workflow #new-5-0', 'https://projects.blender.org/blender/blender/commit/b4a8e8c5f8'),
(611, 6, 'Grease Pencil highlights', 'Điểm nổi bật của Grease Pencil',
 'Grease Pencil (2D in 3D): 5.0 added motion blur support, per-point corner types, a Pen tool and Join Strokes. 5.2 added the Delaunay fill algorithm (exact geometry, gap detection) and 19 new online brushes.',
 'Grease Pencil (vẽ 2D trong 3D): bản 5.0 thêm motion blur, kiểu góc theo từng điểm, công cụ Pen và Join Strokes. Bản 5.2 thêm thuật toán tô Delaunay (hình học chính xác, tự phát hiện khe hở) và 19 cọ vẽ online mới.',
 NULL, '5.0-5.2', '#animation #grease-pencil #2d #new-5-0 #new-5-2', 'https://docs.blender.org/manual/en/5.2/grease_pencil/modes/draw/tools/fill.html'),
(612, 6, 'Markers & timeline navigation', 'Marker & điều hướng timeline',
 'M adds a timeline marker at the playhead. Blender 5.2 added [ and ] hotkeys to select markers left/right of the playhead, and an Allow Preroll playback option.',
 'Phím M thêm marker tại vị trí playhead trên timeline. Blender 5.2 thêm phím [ và ] để chọn marker bên trái/phải playhead, và tùy chọn Allow Preroll khi phát.',
 'M / [ / ]', '5.2', '#animation #markers #timeline #new-5-2', 'https://docs.blender.org/manual/en/latest/animation/markers.html');

-- ============================================================
-- 7. RENDERING & COMPOSITING
-- ============================================================
INSERT INTO knowledge (id, category_id, title_en, title_vi, content_en, content_vi, shortcut, blender_version, tags, source_url) VALUES
(701, 7, 'Cycles vs EEVEE', 'Chọn Cycles hay EEVEE',
 'Cycles is a physically-based path tracer (accurate, slower, GPU/CPU). EEVEE is a real-time rasterizer (fast, great for lookdev, stylized and previews). F12 renders, Ctrl+F12 renders animation.',
 'Cycles là trình path tracing vật lý (chính xác, chậm hơn, GPU/CPU). EEVEE là trình raster thời gian thực (nhanh, hợp lookdev, phong cách hóa và xem trước). F12 để render, Ctrl+F12 render hoạt hình.',
 'F12 / Ctrl+F12', 'All', '#rendering #cycles #eevee #basics', 'https://docs.blender.org/manual/en/latest/render/introduction.html'),
(702, 7, 'Cycles unbiased volume rendering', 'Cycles: render thể tích không lệch (unbiased)',
 'Blender 5.0 made a new unbiased null-scattering volume algorithm the default: no more blocky artifacts in overlapping volumes, and no step size / max steps settings needed.',
 'Blender 5.0 đặt thuật toán thể tích null-scattering không lệch làm mặc định: hết lỗi khối vuông khi volume chồng nhau, không còn cần cài đặt step size / max steps.',
 NULL, '5.0', '#rendering #cycles #volumes #new-5-0', 'https://docs.blender.org/manual/en/5.0/render/cycles/render_settings/volumes.html'),
(703, 7, 'Multi-bounce subsurface scattering', 'Tán xạ dưới bề mặt nhiều lần (SSS)',
 'Cycles in 5.0 uses a more accurate multi-bounce random walk SSS, reducing darkening artifacts (at some render time cost). 5.2 added negative anisotropy support.',
 'Cycles trong 5.0 dùng SSS random walk nhiều lần nảy chính xác hơn, giảm hiện tượng tối cạnh (đổi lại thời gian render tăng chút). Bản 5.2 hỗ trợ anisotropy âm.',
 NULL, '5.0-5.2', '#rendering #cycles #sss #skin #new-5-0', 'https://projects.blender.org/blender/blender/pulls/140665'),
(704, 7, 'Cycles Texture Cache', 'Cycles Texture Cache (bộ đệm texture)',
 'Blender 5.2: enable Performance > Texture Cache (Auto Generate) to create .tx tile files per image. Loads only needed tiles/resolutions - massive memory savings on texture-heavy scenes.',
 'Blender 5.2: bật Performance > Texture Cache (Auto Generate) để tạo file .tx theo từng ảnh. Chỉ tải tile/độ phân giải cần thiết - tiết kiệm RAM rất lớn với scene nhiều texture.',
 NULL, '5.2', '#rendering #cycles #texture-cache #memory #new-5-2', 'https://code.blender.org/2026/05/cycles-texture-cache/'),
(705, 7, 'Cycles performance in 5.x', 'Hiệu năng Cycles trong 5.x',
 'Blender 5.1: up to 10% faster GPU rendering, 20% faster CPU on Windows, AMD HIP RT on by default. 5.0 improved OptiX denoiser quality and NanoVDB smoke/fire rendering.',
 'Blender 5.1: render GPU nhanh hơn tới 10%, CPU trên Windows nhanh hơn 20%, AMD HIP RT bật mặc định. Bản 5.0 cải thiện chất lượng denoiser OptiX và render khói/lửa bằng NanoVDB.',
 NULL, '5.0-5.1', '#rendering #cycles #performance #denoising #new-5-1', 'https://developer.blender.org/docs/release_notes/5.1/'),
(706, 7, 'Compositor asset shelf & instant looks', 'Compositor: kệ asset & hiệu ứng tức thì',
 'Blender 5.0 gave the Compositor an asset shelf with built-in effects (Chromatic Aberration, Split Toning, Tune Image). 5.2 added film/watercolor/oil-paint looks plus 3D-to-screen-space utility groups.',
 'Blender 5.0 thêm kệ asset cho Compositor với hiệu ứng có sẵn (Chromatic Aberration, Split Toning, Tune Image). Bản 5.2 thêm look filmic/màu nước/sơn dầu cùng nhóm tiện ích chuyển tọa độ 3D sang màn hình.',
 NULL, '5.0-5.2', '#rendering #compositing #assets #effects #new-5-0 #new-5-2', 'https://docs.blender.org/manual/en/latest/compositing/index.html'),
(707, 7, 'Compositor: new sockets & 35 nodes', 'Compositor: socket mới & 35 node mới',
 'Blender 5.2 added six socket types to the Compositor (Matrix, Rotation, String, Object, Font, Integer Vector) and 35 new nodes, many familiar from Geometry Nodes. Gizmos support auto-keying.',
 'Blender 5.2 thêm 6 loại socket cho Compositor (Matrix, Rotation, String, Object, Font, Integer Vector) và 35 node mới, nhiều node quen thuộc từ Geometry Nodes. Gizmo hỗ trợ auto-keying.',
 NULL, '5.2', '#rendering #compositing #nodes #new-5-2', 'https://docs.blender.org/manual/en/5.2/compositing/types/index.html'),
(708, 7, 'Video Sequencer overhaul (5.0)', 'Đại tu Video Sequencer (5.0)',
 'Blender 5.0 moved strip properties into the Properties Editor (Strip + Strip Modifiers tabs), allowed editing a different scene than the active one (Sync Scene Time), clamped slip editing, and added the Compositor strip modifier.',
 'Blender 5.0 chuyển thuộc tính strip vào Properties Editor (tab Strip + Strip Modifiers), cho phép dựng sequencer với scene khác scene đang mở (Sync Scene Time), giới hạn slip theo nội dung, và thêm modifier Compositor cho strip.',
 NULL, '5.0', '#rendering #vse #video-editing #new-5-0', 'https://docs.blender.org/manual/en/5.0/video_editing/index.html'),
(709, 7, 'Video Sequencer in 5.2', 'Video Sequencer trong 5.2',
 'Blender 5.2 VSE: Compositor effect strips run node trees on the timeline, text style presets (Subtitle, Main Title, Corner Title), per-preview modifier visibility, GPU-accelerated modifiers, HDR scopes.',
 'VSE trong Blender 5.2: strip hiệu ứng Compositor chạy cây node ngay trên timeline, preset kiểu chữ (Subtitle, Main Title, Corner Title), bật/tắt modifier riêng cho preview, modifier chạy GPU, scope HDR.',
 NULL, '5.2', '#rendering #vse #video-editing #text #new-5-2', 'https://developer.blender.org/docs/release_notes/5.2/sequencer/'),
(710, 7, 'HDR video & modern image formats', 'Video HDR & định dạng ảnh mới',
 'Blender 5.0 can read/write HDR and wide-gamut video, saves wide gamut images in P3/Rec.2020, and defaults multilayer OpenEXR to multi-part files. 5.1 added AVIF image support.',
 'Blender 5.0 đọc/ghi được video HDR và gamut rộng, lưu ảnh gamut rộng dạng P3/Rec.2020, và OpenEXR nhiều lớp mặc định là multi-part. Bản 5.1 thêm hỗ trợ ảnh AVIF.',
 NULL, '5.0-5.1', '#rendering #hdr #video #formats #new-5-0 #new-5-1', 'https://developer.blender.org/docs/release_notes/5.0/pipeline_io/#images-movies'),
(711, 7, 'Render passes & File Output', 'Render pass & File Output',
 'Blender 5.0 renamed render passes to remove abbreviations, added Render Time and Portal Depth passes, redesigned the File Output node, and renamed Z Combine to Depth Combine. 5.2 added an option to disable render output saving.',
 'Blender 5.0 đổi tên các render pass để bỏ viết tắt, thêm pass Render Time và Portal Depth, thiết kế lại node File Output, đổi Z Combine thành Depth Combine. Bản 5.2 thêm tùy chọn tắt lưu output khi render.',
 NULL, '5.0-5.2', '#rendering #passes #output #compositing #new-5-0', 'https://developer.blender.org/docs/release_notes/5.0/rendering/'),
(712, 7, 'Light Linking & world shadow control', 'Light Linking & điều khiển bóng world',
 'Light Linking limits which objects a light affects. In 5.0 it can be overridden per view layer; 5.2 added easy copy-to-selection for light/shadow linking and Cast Shadows options for the World.',
 'Light Linking giới hạn đối tượng mà đèn chiếu sáng. Từ 5.0 có thể override theo view layer; 5.2 thêm copy nhanh light/shadow linking sang đối tượng chọn và tùy chọn Cast Shadows cho World.',
 NULL, '5.0-5.2', '#rendering #lighting #light-linking #new-5-2', 'https://docs.blender.org/manual/en/latest/render/cycles/light_settings.html');

-- ============================================================
-- INDEXES
-- ============================================================
CREATE INDEX idx_knowledge_category ON knowledge(category_id);
CREATE INDEX idx_knowledge_version  ON knowledge(blender_version);
