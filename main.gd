extends Node2D
# Tu Tiên - Bước 2 (Godot 4): sprite thật, hệ cảnh giới, menu chỉ số.
const TS := 32
const W := 480
const H := 100
const VW := 960.0
const VH := 540.0
const DAY := 240.0
const PW := 22.0
const PH := 48.0
const WW := 38.0   # sói
const WH := 24.0
const MAXPTS := 10000000
const ITEMS := {"sword":"Kiếm","csword":"Kiếm Đồng Xu","pick":"Cuốc","seed":"Hạt giống","pill":"Hồi Khí Đan","dirt":"Đất","stone":"Đá","herb":"Linh Thảo","wood":"Gỗ","ore":"Linh Thạch Hạ Phẩm","ore2":"Linh Thạch Trung Phẩm","ore3":"Linh Thạch Thượng Phẩm","kd_dan":"Kết Đan Đan","na_dan":"Nguyên Anh Đan"}
const ITEM_DESC := {"ore":"Hấp thu: +20 tu vi. Dùng luyện đan.","ore2":"Hấp thu: +200 tu vi, +20 MP tối đa vĩnh viễn.","ore3":"Hấp thu: +5.000 tu vi.","kd_dan":"Dùng để đột phá lên Kết Đan (dùng 1 lần).","na_dan":"Dùng để đột phá lên Nguyên Anh (dùng 1 lần).","pill":"Hồi 40 HP, 30 MP, +40 tu vi.","csword":"Vũ khí: 34 sát thương (gấp 2,4 lần Kiếm). Mở khóa chiêu Z / X / Y.","sword":"Vũ khí: 14 sát thương. Mở khóa chiêu R / T / G khi đủ cảnh giới."}
const ITEM_ORDER := ["sword","csword","pick","seed","pill","dirt","stone","herb","wood","ore","ore2","ore3","kd_dan","na_dan"]
const HOT_IDS := ["sword","csword","pick","seed","pill","dirt","stone"]
const ORE_KEYS := ["ore","ore2","ore3"]
const ORE_COLS := [Color(0.55, 0.8, 1.0), Color(0.5, 1.0, 0.5), Color(0.8, 0.55, 1.0)]
const DEN_X := [120, 240, 360]
const RECIPES := [{"id":"pill","name":"Hồi Khí Đan","need":{"herb":2,"ore":1},"desc":"Hồi 40 HP, 30 MP, +40 tu vi"},{"id":"kd_dan","name":"Kết Đan Đan","need":{"ore2":1,"ore":1},"desc":"Cần để đột phá lên Kết Đan"},{"id":"na_dan","name":"Nguyên Anh Đan","need":{"ore3":1,"herb":5},"desc":"Cần để đột phá lên Nguyên Anh"}]
const REALMS := ["Luyện Khí","Trúc Cơ","Kết Đan","Nguyên Anh"]
const STAT_NAMES := ["Melee","Sword","Magic","Agility","Dura"]
const STAT_DESC := ["+5% tốc độ đào / sát thương cận chiến","+5% sát thương kiếm","+5% sát thương phép, +2% MP, +1 tu vi/s (phím U) mỗi 20 điểm","+2% tốc độ di chuyển","+5% HP tối đa"]
const NA_ENDS := [532200,752200,1032200,1382200,1812200,2352200,3032200,3882200,4942200,6272200,7932200,10000000]
const ANIM := {"player": {"idle":4,"walk":6,"dig":2,"sidle":4,"slash":3,"up":1,"down":1,"punch":3,"kick":3,"dash":3,"pickhold":1,"pickdig":4}, "wolf": {"idle":4,"run":6,"bite":4}, "dd": {"idle":1,"run":5,"jump":2,"slash":3,"thrust":4,"tent":3,"fly":4}, "rw": {"idle":2,"run":4,"jump":2,"bite":3,"claw":4}}
const ROCK_IDS := [1,2,3,4,5,6,7,9,10,11,12,13,14,15,16,17,18,19,20]
var map := PackedByteArray()   # 0 khí, 1 đất, 2 đất cỏ, 3 đá, 4 quặng linh thạch
var surf := PackedInt32Array()
var plants := {}
var T := {}
var F := {}
var trees: Array = []
var rocks: Array = []
var decos: Array = []
var tiers: Array = []          # {realm,tier,start,end}
var font: Font
var bold: FontVariation
var glow: GradientTexture2D
var px := 40.0 * TS
var py := 0.0
var vx := 0.0
var vy := 0.0
var on := false
var face := 1
var mdir := 0
var digging := false
var hp := 100.0
var mhp := 100.0
var qi := 100.0
var mqi := 100.0
var pts := 0
var cur_idx := 0
var free_pts := 0
var stats := {"Melee": 0, "Sword": 0, "Magic": 0, "Agility": 0, "Dura": 0}
var sl := 0
var cd := 0.0
var swing := 0.0
var hurt := 0.0
var pc := 0.0
var kb := 0.0
var inv := {"seed": 0, "herb": 0, "ore": 0, "ore2": 0, "ore3": 0, "pill": 0, "csword": 0, "dirt": 0, "stone": 0, "wood": 0, "sword": 0, "pick": 0, "kd_dan": 0, "na_dan": 0}
var mobs := []
var fx := []
var tm := DAY * 0.3
var cam := Vector2.ZERO
var spawn_t := 2.0
var dig_x := -1
var dig_y := -1
var dig_p := 0.0
var alc := false
var menu := false
var cmd_open := false
var cmd_text := ""
var cslash_t := 0.0
var ld := false
var hot: Array = []
var store := {}
var drops: Array = []
var dens: Array = []
var ICON := {}
var dash_t := 0.0
var dash_cd := 0.0
var atk_kind := 0
var meditating := false
var med_acc := 0.0
var med_xp_acc := 0.0
var mtab := 0
var alc_sel := 0
var craft_t := 0.0
var craft_id := ""
var gate_kd := false
var gate_na := false
var bonus_mp := 0
var gate_msg_t := -99.0
var ham := Rect2(14, 108, 34, 30)
var coins := 0
var boss := {}
var boss_dead_t := 0.0
var boss_bar_a := 0.0
var tents: Array = []
var projs: Array = []
var effs: Array = []
var parts: Array = []
var shake := 0.0
var rw_timer := 8.0
var next_mid := 1
var shield_t := 0.0
var shield_hp := 0.0
var skill_lv: Array = [1, 1, 1, 1, 1, 1, 1, 1, 1]
var skill_cd: Array = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
var sk_sel := 0
var sk_tab := 0
var bag_cat := 0
var bag_store := false
var atab := 0
var set_music := 0.7
var set_sfx := 0.8
# ================= BOSS MUSIC SYSTEM =================

const DAN_DUONG_TU_MUSIC := "res://assets/music/Battleboss_music.mp3"

var boss_music_player: AudioStreamPlayer
var boss_music_tween: Tween
var active_boss_music_id := ""
var set_bright := 0.5
var set_fps := false
var set_dmg := true
var set_tab := 0
var qtab := 0
var sdrag := -1
var quest_prog := {"wolf": 0, "wolf_d": 0, "rwolf": 0, "boss": 0, "herb": 0}
var quest_done := {}
var craft_dur := 3.0
var head_tex: Texture2D

const COIN_COL := Color(1.0, 0.82, 0.25)
const BOSS_RANGE_X := 560.0       # trong tầm này boss mới "thấy" người chơi và hiện thanh máu lớn
const BOSS_RANGE_Y := 420.0
const BOSS_X := 300                # ô (tile) xuất hiện của Đan Dương Tử
const BOSS_MHP := 5000.0
const BOSS_RESPAWN := 600.0        # giây hồi sinh sau khi bị hạ
const BOSS_CSWORD_CHANCE := 0.35   # tỉ lệ rơi Kiếm Đồng Xu
const LASER_LEN := 320.0           # 10 ô
const LASER_THICK := 96.0          # 3 ô
const LASER_TIME := 10.0           # giây
const LASER_DESTROYS_TERRAIN := true
const RW_HP := 520
const RW_W := 36.0
const RW_H := 60.0
const RW_CHANCE_SURFACE := 0.18    # mỗi 12 giây, trên mặt đất
const RW_CHANCE_CAVE := 0.30       # mỗi 12 giây, trong hang
const RW_MAX := 2
const LB_DELAY := 0.55             # giây tụ điện trước khi sét đánh
const LB_UNDER_RADIUS := 5.0       # đánh trong lòng đất: bán kính 5 ô = đường kính 10 ô
const LB_CRATER_HALF := 5.5        # đánh trên mặt đất: nửa chiều rộng vệt lõm (ô)
const LB_CRATER_DEPTH := 4.0       # độ sâu giữa vệt lõm (ô)
const MENU_TABS := ["Nhân Vật", "Túi", "Kỹ Năng", "Nhiệm Vụ", "Bản Đồ", "Cài Đặt", "Thoát"]
const BAG_CATS := ["Tất Cả", "Trang Bị", "Vật Phẩm", "Nguyên Liệu", "Khác"]
const CAT_OF := {"sword": 1, "csword": 1, "pick": 1, "pill": 2, "kd_dan": 2, "na_dan": 2, "seed": 2, "herb": 3, "wood": 3, "dirt": 3, "stone": 3, "ore": 3, "ore2": 3, "ore3": 3}
const ALC_TABS := ["Luyện Đan", "Chế Tạo", "Cửa Hàng"]
const FORGE_LIST := [{"id": "csword", "name": "Kiếm Đồng Xu", "need": {"coin": 300, "wood": 6, "ore": 10, "ore2": 2}, "desc": "Vũ khí: 34 sát thương, mở khóa chiêu Z/X/Y"}]
const SHOP_LIST := [{"id": "csword", "name": "Kiếm Đồng Xu", "price": 3000, "desc": "Vũ khí: 34 sát thương, mở khóa chiêu Z/X/Y"}, {"id": "pill", "name": "Hồi Khí Đan", "price": 120, "desc": "Hồi 40 HP, 30 MP, +40 tu vi"}, {"id": "seed", "name": "Hạt giống", "price": 15, "desc": "Trồng Linh Thảo trên đất cỏ"}]
const SKILL_TABS := ["Kiếm Pháp", "Linh Thuật", "Thần Thông"]
const SKILLS := [
    {"id": "kiemkhi", "name": "Kiếm Khí Trảm", "tab": 0, "key": KEY_R, "mp": 8.0, "cd": 1.0, "req": 0, "w": 1, "col": Color(0.55, 0.85, 1.0), "desc": "Chém ra luồng kiếm khí bay xa, xuyên thấu mọi kẻ địch. Sát thương 160% đòn kiếm."},
    {"id": "phongluan", "name": "Phong Luân Trảm", "tab": 0, "key": KEY_T, "mp": 18.0, "cd": 4.0, "req": 2, "w": 1, "col": Color(0.7, 1.0, 0.9), "desc": "Xoay kiếm tạo lốc xoáy quanh thân trong 0,6 giây, chém và đẩy lùi kẻ địch xung quanh."},
    {"id": "thienkiem", "name": "Thiên Kiếm Giáng", "tab": 0, "key": KEY_G, "mp": 40.0, "cd": 12.0, "req": 12, "w": 1, "col": Color(1.0, 0.95, 0.6), "desc": "Gọi cự kiếm từ trời giáng xuống chỗ con trỏ chuột sau 0,7 giây. Sát thương diện rộng cực lớn."},
    {"id": "phitien", "name": "Phi Tiền Trảm", "tab": 0, "key": KEY_Z, "mp": 10.0, "cd": 1.2, "req": 0, "w": 2, "col": Color(1.0, 0.82, 0.25), "desc": "Kiếm Đồng Xu: bắn 5 đồng xu xoay hình quạt về phía con trỏ chuột."},
    {"id": "tienluan", "name": "Tiền Luân Hộ Thể", "tab": 0, "key": KEY_X, "mp": 25.0, "cd": 10.0, "req": 2, "w": 2, "col": Color(1.0, 0.7, 0.2), "desc": "Kiếm Đồng Xu: 8 đồng xu xoay quanh thân trong 5 giây, chém mọi kẻ địch chạm vào."},
    {"id": "vantien", "name": "Vạn Tiền Quy Tông", "tab": 0, "key": KEY_Y, "mp": 45.0, "cd": 14.0, "req": 12, "w": 2, "col": Color(1.0, 0.9, 0.4), "desc": "Kiếm Đồng Xu: tiêu 20 xu, trút mưa đồng xu xuống khu vực phía trước 10 ô."},
    {"id": "linhcau", "name": "Linh Cầu", "tab": 1, "key": KEY_C, "mp": 10.0, "cd": 0.8, "req": 0, "w": 0, "col": Color(0.45, 0.8, 1.0), "desc": "Phóng quả cầu linh khí tự dẫn nhẹ tới kẻ địch gần nhất. Sát thương theo chỉ số Magic."},
    {"id": "loidien", "name": "Lôi Điện Thuật", "tab": 1, "key": KEY_V, "mp": 30.0, "cd": 6.0, "req": 12, "w": 0, "col": Color(0.8, 0.9, 1.0), "desc": "Triệu hồi lôi đình đánh xuống chỗ con trỏ chuột, lan sang 2 kẻ địch gần đó."},
    {"id": "kimthan", "name": "Kim Thân Hộ Thể", "tab": 2, "key": KEY_B, "mp": 35.0, "cd": 20.0, "req": 22, "w": 0, "col": Color(1.0, 0.85, 0.35), "desc": "Tạo lá chắn vàng trong 8 giây, hấp thụ sát thương nhận vào."},
]
const QUESTS := [
    {"id": "q1", "tab": 0, "name": "Bắt đầu tu tiên", "desc": "Đánh bại Sói", "key": "wolf", "goal": 5, "xp": 500, "coin": 200, "item": "ore", "n": 1},
    {"id": "q2", "tab": 0, "name": "Thử thách Sói Đỏ", "desc": "Hạ Sói Đỏ", "key": "rwolf", "goal": 1, "xp": 1500, "coin": 500, "item": "ore2", "n": 2},
    {"id": "q3", "tab": 0, "name": "Trảm Đan Dương Tử", "desc": "Đánh bại Đan Dương Tử", "key": "boss", "goal": 1, "xp": 20000, "coin": 3000, "item": "", "n": 0},
    {"id": "q4", "tab": 1, "name": "Thu thập Linh Thảo", "desc": "Hái Linh Thảo", "key": "herb", "goal": 10, "xp": 300, "coin": 100, "item": "seed", "n": 3},
    {"id": "q5", "tab": 2, "name": "Diệt Sói hằng ngày", "desc": "Đánh bại Sói", "key": "wolf_d", "goal": 15, "xp": 400, "coin": 150, "item": "", "n": 0},
]


func hh(x: int, y: int) -> float:
    var n: int = (x * 374761393 + y * 668265263 + 1337 * 1442695041) & 0xFFFFFFFF
    n = ((n ^ (n >> 13)) * 1274126177) & 0xFFFFFFFF
    return float((n ^ (n >> 16)) & 0xFFFFFFFF) / 4294967296.0

func vn(x: float, y: float) -> float:
    var xi := floori(x)
    var yi := floori(y)
    var xf := x - xi
    var yf := y - yi
    var u := xf * xf * (3.0 - 2.0 * xf)
    var v := yf * yf * (3.0 - 2.0 * yf)
    var a := hh(xi, yi)
    var b := hh(xi + 1, yi)
    var c := hh(xi, yi + 1)
    var d := hh(xi + 1, yi + 1)
    return a + (b - a) * u + (c - a) * v + (a - b - c + d) * u * v

func add_realm(realm: int, start: int, ends: Array) -> void:
    var prev := start
    for k in ends.size():
        tiers.append({"realm": realm, "tier": k + 1, "start": prev, "end": ends[k]})
        prev = ends[k]

func build_tiers() -> void:
    var e: Array = []
    for k in 12:
        e.append(100 + 50 * k)                     # Luyện Khí: 100,150,...,650
    add_realm(0, 0, e)
    e = []
    var s := 650
    for k in 10:
        s += 600 + 450 * k                         # Trúc Cơ: tầng đầu 600, mỗi tầng +75% tầng đầu
        e.append(s)
    add_realm(1, 650, e)                           # kết thúc 26.900
    e = []
    s = 26900
    for k in 12:
        s += roundi(6000.0 * pow(1.25, k))         # Kết Đan: mỗi tầng +25% tầng trước
        e.append(s)
    e[11] = 352200
    add_realm(2, 26900, e)
    add_realm(3, 352200, NA_ENDS)

func tier_index(p: int) -> int:
    for i in tiers.size():
        if p < int(tiers[i].end):
            return i
    return tiers.size() - 1

func stage_of(t: Dictionary) -> String:
    if t.realm == 1:
        return ""
    return "SK" if t.tier <= 4 else ("TK" if t.tier <= 8 else "HK")

func fmt(n: int) -> String:
    var s := str(n)
    var out := ""
    var c := 0
    for i in range(s.length() - 1, -1, -1):
        out = s[i] + out
        c += 1
        if c % 3 == 0 and i > 0:
            out = "." + out
    return out

func mul(name: String, per: float) -> float:
    return 1.0 + per * float(stats[name])

func recalc() -> void:
    mhp = 100.0 * mul("Dura", 0.05)
    mqi = 100.0 * mul("Magic", 0.02) + bonus_mp
    hp = minf(hp, mhp)
    qi = minf(qi, mqi)

func _ready() -> void:
# Khởi tạo trình phát nhạc Boss
    boss_music_player = AudioStreamPlayer.new()
    boss_music_player.name = "BossMusicPlayer"
    add_child(boss_music_player)

    boss_music_player.volume_db = -30.0
    font = ThemeDB.fallback_font
    var da := DirAccess.open("res://assets/fonts")
    if da:
        for f in da.get_files():
            if f.ends_with(".ttf") or f.ends_with(".otf"):
                font = load("res://assets/fonts/" + f)
                break
    bold = FontVariation.new()
    bold.base_font = font
    bold.variation_embolden = 0.9
    for k in ["dirt", "grass", "stone"]:
        T[k] = load("res://assets/%s.png" % k)
    T["day"] = load("res://assets/morningbg.png")
    T["night"] = load("res://assets/Nightbg.png")
    T["cave"] = load("res://assets/bg_cave.jpg")
    T["ore4"] = load("res://assets/ore_ha.png")
    T["ore5"] = load("res://assets/ore_trung.png")
    T["ore6"] = load("res://assets/ore_thuong.png")
    ICON["ore"] = load("res://assets/item_ha.png")
    ICON["ore2"] = load("res://assets/item_trung.png")
    ICON["ore3"] = load("res://assets/item_thuong.png")
    if FileAccess.file_exists("res://assets/lo_dan.png"):
        T["lo"] = load("res://assets/lo_dan.png")
    for ch in ANIM:
        for an in ANIM[ch]:
            var arr: Array = []
            for i in int(ANIM[ch][an]):
                arr.append(load("res://assets/spr/%s_%s_%d.png" % [ch, an, i]))
            F[ch + "_" + an] = arr
    var lo_frames: Array = []
    for i in 22:
        lo_frames.append(load("res://assets/spr/lo_%d.png" % i))
    F["lo"] = lo_frames
    ICON["pick"] = load("res://assets/spr/item_pick.png")
    ICON["sword"] = load("res://assets/spr/icon_sword.png")
    ICON["csword"] = load("res://assets/spr/icon_coinsword.png")
    T["slot"] = load("res://assets/ui_slot.png")
    T["drop_csword"] = load("res://assets/spr/drop_coinsword.png")
    var cslash_frames: Array = []
    for i in 4:
        var tex_c = load("res://assets/player/csword_slash_%d.png" % i)
        cslash_frames.append(tex_c if tex_c != null else F["player_slash"][i % 3])
    F["player_cslash"] = cslash_frames
    for i in 11:
        trees.append(load("res://assets/spr/tree_%02d.png" % i))
    for i in ROCK_IDS:
        rocks.append(load("res://assets/spr/rock_%02d.png" % i))
    var g := Gradient.new()
    g.colors = PackedColorArray([Color(0.016, 0.03, 0.09, 0.0), Color(0.016, 0.03, 0.09, 1.0)])
    glow = GradientTexture2D.new()
    glow.gradient = g
    glow.fill = GradientTexture2D.FILL_RADIAL
    glow.fill_from = Vector2(0.5, 0.5)
    glow.fill_to = Vector2(1.0, 0.5)
    glow.width = 256
    glow.height = 256
    build_tiers()
    map.resize(W * H)
    surf.resize(W)
    for x in W:
        var h := 30 + roundi((vn(x * 0.05, 0.0) - 0.5) * 10.0 + (vn(x * 0.15, 9.0) - 0.5) * 4.0)
        var d := absi(x - 44)
        if d < 14:
            h = 30
        elif d < 24:
            h = roundi(30.0 + (h - 30) * (d - 14) / 10.0)
        surf[x] = h
        var dd := 5 + int(hh(x, 3) * 3.0)
        for y in range(h, H):
            var t := 2 if y == h else (1 if y <= h + dd else 3)
            if y > h + 7 and y < H - 1:
                var n := vn(x / 8.0, y / 8.0) * 0.65 + vn(x / 3.5, y / 3.5) * 0.35
                if n > 0.66:
                    t = 0
                elif t == 3:
                    var r := hh(x, y)
                    if y > 72 and r > 0.985:
                        t = 6
                    elif y > 52 and r > 0.97:
                        t = 5
                    elif r > 0.955:
                        t = 4
            map[y * W + x] = t
    for x in range(6, W - 6):
        if absi(x - 44) > 3 and hh(x, 77) > 0.9:
            add_plant(x, surf[x] - 1, 25.0)
    for x in [36, 38, 50, 52]:
        add_plant(x, surf[x] - 1, 25.0)
    var last_tree := -99
    for x in range(4, W - 4):
        if absi(x - 44) < 6:
            continue
        var in_den := false
        for cx in DEN_X:
            if absi(x - cx) <= 14:
                in_den = true
        if x - last_tree >= (3 if in_den else 7) and hh(x, 11) > (0.3 if in_den else 0.55):
            decos.append({"kind": "tree", "hp": 2.5, "tex": trees[int(hh(x, 12) * trees.size())], "x": x * TS + 16.0, "y": surf[x] * TS + 6.0})
            last_tree = x
        elif hh(x, 13) > 0.9:
            decos.append({"kind": "rock", "tex": rocks[int(hh(x, 14) * rocks.size())], "x": x * TS + 16.0, "y": surf[x] * TS + 4.0})
    py = (surf[40] - 3) * TS
    recalc()
    hp = mhp
    qi = mqi
    spawn_drop("sword", 41 * TS + 16.0, (surf[41] - 3) * TS * 1.0)
    spawn_drop("pick", 42 * TS + 16.0, (surf[42] - 3) * TS * 1.0)
    make_dens()
    init_extras()

func add_plant(x: int, y: int, t: float) -> void:
    plants[y * W + x] = {"t": t, "k": int(hh(x, y) * 3.0)}

func solid(x: int, y: int) -> bool:
    if x < 0 or x >= W or y >= H:
        return true
    if y < 0:
        return false
    return map[y * W + x] > 0

func box_hit(bx: float, by: float, bw: float, bh: float) -> bool:
    for y in range(floori(by / TS), floori((by + bh - 0.01) / TS) + 1):
        for x in range(floori(bx / TS), floori((bx + bw - 0.01) / TS) + 1):
            if solid(x, y):
                return true
    return false

func step(dt: float) -> void:
    px += vx * dt
    if box_hit(px, py, PW, PH):
        if vx > 0:
            px = floorf((px + PW) / TS) * TS - PW - 0.01
        else:
            px = (floorf(px / TS) + 1.0) * TS + 0.01
        vx = 0.0
    py += vy * dt
    on = false
    if box_hit(px, py, PW, PH):
        if vy > 0:
            py = floorf((py + PH) / TS) * TS - PH - 0.01
            on = true
        else:
            py = (floorf(py / TS) + 1.0) * TS + 0.01
        vy = 0.0

func ft(s: String, x: float, y: float, c: Color = Color.WHITE) -> void:
    fx.append({"s": s, "x": x, "y": y, "c": c, "t": 1.4})

func gain_xp(a: float) -> void:
    var cap := pts_cap()
    pts = mini(pts + int(a), cap)
    if pts >= cap and cap < MAXPTS and tm - gate_msg_t > 6.0:
        gate_msg_t = tm
        ft("Cần đan dược để đột phá!", px - 40, py - 40, Color(1, 0.6, 0.4))
    var ni := tier_index(pts)
    while cur_idx < ni:
        cur_idx += 1
        var t: Dictionary = tiers[cur_idx]
        free_pts += 1
        var msg := "Đột phá! %s Tầng %d" % [REALMS[t.realm], t.tier]
        if t.tier == 1:
            for k in stats:
                stats[k] += 10
            free_pts += 10
            msg = "Đại cảnh giới: %s! +10 mọi chỉ số, +10 điểm cộng" % REALMS[t.realm]
        recalc()
        hp = mhp
        qi = mqi
        ft(msg, px - 60, py - 40, Color(1, 0.83, 0.35))

func use_pill() -> void:
    if inv.pill < 1:
        return
    inv.pill -= 1
    hp = minf(mhp, hp + 40.0)
    qi = minf(mqi, qi + 30.0)
    gain_xp(400.0)
    ft("+40 HP +30 MP +400 tu vi", px, py - 20, Color(0.5, 1, 1))

func near_pot() -> bool:
    return absf(px + PW / 2 - (44 * TS + 16)) < 3.5 * TS

func txt(s: String, p: Vector2, size: int = 14, c: Color = Color.WHITE, al: int = HORIZONTAL_ALIGNMENT_LEFT, outline: bool = false, f: Font = null) -> void:
    var fo: Font = f if f != null else font
    if al == HORIZONTAL_ALIGNMENT_CENTER:
        p.x -= fo.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x / 2.0
    elif al == HORIZONTAL_ALIGNMENT_RIGHT:
        p.x -= fo.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
    if outline:
        draw_string_outline(fo, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 4, Color(0, 0, 0, 0.9))
    draw_string(fo, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, c)

func bar(x: float, y: float, w: float, h: float, f: float, c: Color, label: String = "") -> void:
    draw_rect(Rect2(x - 2, y - 2, w + 4, h + 4), Color(0, 0, 0, 0.7))
    draw_rect(Rect2(x, y, w * clampf(f, 0.0, 1.0), h), c)
    if label != "":
        txt(label, Vector2(x + w / 2, y + h - 3), 11, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, true)

func realm_label(x: float, y: float) -> void:
    var t: Dictionary = tiers[cur_idx]
    var base := "%s - Tầng %d" % [REALMS[t.realm], t.tier]
    txt(base, Vector2(x, y), 14, Color.WHITE, HORIZONTAL_ALIGNMENT_LEFT, true)
    var st := stage_of(t)
    if st != "":
        var w := font.get_string_size(base, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
        txt(" - ", Vector2(x + w, y), 14, Color.WHITE, HORIZONTAL_ALIGNMENT_LEFT, true)
        w += font.get_string_size(" - ", HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
        if st == "SK":
            txt(st, Vector2(x + w, y), 14, Color.WHITE, HORIZONTAL_ALIGNMENT_LEFT, true)
        elif st == "TK":
            txt(st, Vector2(x + w, y), 14, Color("4dff2a"), HORIZONTAL_ALIGNMENT_LEFT, true, bold)
        else:
            txt(st, Vector2(x + w, y), 14, Color("8a2fd6"), HORIZONTAL_ALIGNMENT_LEFT, true, bold)

func bg_draw(img: Texture2D, par: float, a: float) -> void:
    if img == null or a <= 0.0:
        return
    var h := VH * 1.12
    var w := h * img.get_width() / img.get_height()
    var oy := -(cam.y / (H * TS - VH)) * (h - VH)
    var o := cam.x * par
    var b := floori(o / w)
    var f := o - b * w
    for i in 3:
        var x := -f + i * w
        if posmod(b + i, 2) == 1:
            draw_set_transform(Vector2(x + w, oy), 0.0, Vector2(-1, 1))
            draw_texture_rect(img, Rect2(0, 0, w, h), false, Color(1, 1, 1, a))
        else:
            draw_set_transform(Vector2(x, oy), 0.0, Vector2.ONE)
            draw_texture_rect(img, Rect2(0, 0, w, h), false, Color(1, 1, 1, a))
    draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func spr(tex: Texture2D, cx: float, bottom: float, flip: int, mod: Color = Color.WHITE) -> void:
    var sz := tex.get_size()
    draw_set_transform(Vector2(cx, bottom - sz.y), 0.0, Vector2(flip, 1.0))
    draw_texture_rect(tex, Rect2(-sz.x / 2.0, 0, sz.x, sz.y), false, mod)
    draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func pick(key: String, i: int) -> Texture2D:
    var a: Array = F[key]
    return a[i % a.size()]

func draw_plant(x: int, y: int, pl: Dictionary) -> void:
    var s := Vector2(x * TS, y * TS) - cam
    var g := Color(0.24, 0.6, 0.24)
    if pl.t < 8:
        draw_rect(Rect2(s.x + 14, s.y + 24, 4, 8), g)
    elif pl.t < 20:
        draw_rect(Rect2(s.x + 14, s.y + 16, 4, 16), g)
        draw_rect(Rect2(s.x + 9, s.y + 18, 6, 4), g)
        draw_rect(Rect2(s.x + 17, s.y + 14, 6, 4), g)
    elif pl.k == 0:
        draw_rect(Rect2(s.x + 13, s.y + 22, 6, 10), Color("e8d8b8"))
        draw_rect(Rect2(s.x + 7, s.y + 14, 18, 9), Color("c0502a"))
    elif pl.k == 1:
        draw_rect(Rect2(s.x + 14, s.y + 12, 4, 20), g)
        draw_rect(Rect2(s.x + 6, s.y + 16, 9, 5), g)
        draw_rect(Rect2(s.x + 17, s.y + 10, 9, 5), g)
        draw_rect(Rect2(s.x + 13, s.y + 6, 6, 6), Color("ff9a3c"))
    else:
        draw_rect(Rect2(s.x + 10, s.y + 14, 5, 10), g)
        draw_rect(Rect2(s.x + 17, s.y + 12, 5, 12), g)
        draw_rect(Rect2(s.x + 13, s.y + 24, 6, 8), Color("d8a050"))
        draw_rect(Rect2(s.x + 13, s.y + 8, 6, 6), Color("ff7a5a"))

func draw_pot() -> void:
    var s := Vector2(44 * TS, (surf[44] - 1) * TS) - cam
    if F.has("lo"):
        draw_rect(Rect2(s.x - 30, s.y - 64, 6, 96), Color("5a3b22"))
        draw_rect(Rect2(s.x + 60, s.y - 64, 6, 96), Color("5a3b22"))
        draw_rect(Rect2(s.x - 40, s.y - 76, 116, 16), Color("3a2a20"))
        draw_rect(Rect2(s.x - 40, s.y - 80, 116, 6), Color("4a9a4a"))
        draw_lo(s.x + 16, s.y + 34, 0.8)
        if near_pot():
            txt("[E] Luyện Đan", Vector2(s.x - 22, s.y - 89), 13, Color.WHITE, HORIZONTAL_ALIGNMENT_LEFT, true)
        return
    draw_rect(Rect2(s.x - 30, s.y - 64, 6, 96), Color("5a3b22"))
    draw_rect(Rect2(s.x + 60, s.y - 64, 6, 96), Color("5a3b22"))
    draw_rect(Rect2(s.x - 40, s.y - 76, 116, 16), Color("3a2a20"))
    draw_rect(Rect2(s.x - 40, s.y - 80, 116, 6), Color("4a9a4a"))
    draw_rect(Rect2(s.x + 4, s.y + 22, 24, 10), Color("ff8a2a"))
    draw_rect(Rect2(s.x - 4, s.y + 2, 40, 24), Color("22222c"))
    draw_rect(Rect2(s.x - 8, s.y, 48, 6), Color("22222c"))
    draw_rect(Rect2(s.x, s.y, 32, 3), Color("b070ff"))
    for i in 4:
        draw_rect(Rect2(s.x + 10 + sin(tm * 2.0 + i) * 6.0, s.y - 8 - i * 9, 8 - i, 6), Color(0.75, 0.5, 1, 0.5 - i * 0.1))
    if near_pot():
        draw_rect(Rect2(s.x - 30, s.y - 104, 100, 20), Color(0, 0, 0, 0.65))
        txt("[E] Luyện Đan", Vector2(s.x - 22, s.y - 89), 13)

func draw_player() -> void:
    var sel := cur_sel()
    var c := Vector2(px - cam.x + PW / 2, py - cam.y + PH / 2)
    if meditating:
        for i in 3:
            draw_circle(c, 24.0 + i * 8.0 + sin(tm * 3.0 + i) * 3.0, Color(0.4, 0.8, 1.0, 0.14 - i * 0.035))
        for i in 8:
            var ang := tm * 1.2 + i * 0.785
            var rise := fposmod(tm * 22.0 + i * 7.0, 56.0)
            draw_rect(Rect2(c.x + cos(ang) * 22.0, c.y + 28.0 - rise, 3, 3), Color(0.7, 0.95, 1.0, 1.0 - rise / 56.0))
    var tex: Texture2D
    var ai := clampi(int((0.3 - swing) / 0.3 * 3.0), 0, 2)
    if swing <= 0:
        cslash_t = 0.0
    if dash_t > 0:
        tex = pick("player_dash", clampi(int((0.16 - dash_t) / 0.16 * 3.0), 0, 2))
    elif swing > 0 and sel == "csword":
        cslash_t += get_process_delta_time()
        var ci := clampi(int(cslash_t * 14.0), 0, 3)
        tex = pick("player_cslash", ci)
    elif swing > 0 and sel == "sword":
        tex = pick("player_slash", ai)
    elif swing > 0:
        tex = pick("player_kick" if atk_kind == 1 else "player_punch", ai)
    elif not on:
        tex = pick("player_up" if vy < 0 else "player_down", 0)
    elif digging:
        tex = pick("player_pickdig", int(tm * 8.0))
    elif mdir != 0:
        tex = pick("player_walk", int(tm * 12.0))
    elif sel == "sword":
        tex = pick("player_sidle", int(tm * 5.0))
    elif sel == "csword":
        tex = pick("player_cslash", 0)
    elif sel == "pick":
        tex = pick("player_pickhold", 0)
    else:
        tex = pick("player_idle", int(tm * 5.0))
    var a := 0.4 if hurt > 0.0 and int(tm * 20.0) % 2 == 1 else 1.0
    if sel == "csword" and tex != null and (swing > 0 or (on and mdir == 0 and not digging and dash_t <= 0)):
        var img := tex.get_image()
        var used := img.get_used_rect() if img != null else Rect2i()
        if used.size.x <= 0 or used.size.y <= 0:
            used = Rect2i(Vector2i.ZERO, Vector2i(tex.get_size()))
        var base_h: float = F["player_idle"][0].get_size().y
        var sc: float = base_h / maxf(float(used.size.y), 1.0)
        var sz := Vector2(used.size) * sc
        draw_set_transform(Vector2(px - cam.x + PW / 2, py - cam.y + PH), 0.0, Vector2(face, 1.0))
        draw_texture_rect_region(tex, Rect2(-sz.x / 2.0, -sz.y, sz.x, sz.y), Rect2(used), Color(1, 1, 1, a))
        draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
    else:
        spr(tex, px - cam.x + PW / 2, py - cam.y + PH, face, Color(1, 1, 1, a))   

func draw_wolf(m: Dictionary) -> void:
    var tex: Texture2D
    if m.atk > 0:
        tex = pick("wolf_bite", clampi(int((0.45 - m.atk) / 0.45 * 4.0), 0, 3))
    elif absf(m.vx) > 10:
        tex = pick("wolf_run", int(tm * 12.0))
    else:
        tex = pick("wolf_idle", int(tm * 5.0))
    spr(tex, m.x - cam.x + WW / 2, m.y - cam.y + WH + 1, m.face)
    bar(m.x - cam.x + 4, m.y - cam.y - 10, 30, 3, m.hp / 40.0, Color("d83a3a"))

# ===================== Bước 3: vật phẩm, kho, sói, luyện đan =====================
func rebuild_hot() -> void:
    hot = []
    for id in HOT_IDS:
        if inv[id] > 0:
            hot.append(id)
    sl = clampi(sl, 0, maxi(hot.size() - 1, 0))

func cur_sel() -> String:
    return hot[sl] if sl < hot.size() else ""

func pts_cap() -> int:
    if not gate_kd:
        return 26899
    if not gate_na:
        return 352199
    return MAXPTS

func spawn_drop(id: String, x: float, y: float) -> void:
    drops.append({"id": id, "x": x, "y": y, "vx": randf_range(-60.0, 60.0), "vy": -180.0, "t": 0.0})

func update_drops(dt: float, pcx: float, pcy: float) -> void:
    for d in drops:
        d.t += dt
        d.vy = minf(d.vy + 900.0 * dt, 600.0)
        var nx: float = d.x + d.vx * dt
        if solid(floori(nx / TS), floori(d.y / TS)):
            d.vx = 0.0
        else:
            d.x = nx
        var ny: float = d.y + d.vy * dt
        if solid(floori(d.x / TS), floori((ny + 8.0) / TS)):
            d.vy = 0.0
            d.vx *= 0.8
        else:
            d.y = ny
        if d.t > 0.4 and absf(d.x - pcx) < 22.0 and absf(d.y - pcy) < 32.0:
            d.got = true
            inv[d.id] += 1
            ft("+1 " + ITEMS[d.id], d.x, d.y - 10, Color(1, 1, 0.7))
    drops = drops.filter(func(d): return not d.get("got", false))

func make_dens() -> void:
    for i in DEN_X.size():
        dens.append({"cx": DEN_X[i], "r": 12, "alive": 0, "timer": 0.0})
        spawn_den(i)

func spawn_den(i: int) -> void:
    var d: Dictionary = dens[i]
    for n in 5:
        var x := clampi(int(d.cx) + randi_range(-int(d.r), int(d.r)), 2, W - 3)
        mobs.append({"x": x * TS * 1.0, "y": surf[x] * TS - WH - 0.5, "vx": 0.0, "vy": 0.0, "hp": 40, "kb": 0.0, "face": 1, "on": false, "blocked": false, "atk": 0.0, "cool": 0.0, "den": i, "kind": "wolf", "w": WW, "h": WH, "id": next_mid})
        next_mid += 1
    d.alive = 5

func update_dens(dt: float) -> void:
    for i in dens.size():
        var d: Dictionary = dens[i]
        if d.timer > 0:
            d.timer -= dt
            if d.timer <= 0:
                spawn_den(i)

func chop_tree(mw: Vector2, dt: float) -> bool:
    for d in decos:
        if d.kind != "tree" or d.get("cut", false):
            continue
        var tex: Texture2D = d.tex
        var sz := tex.get_size()
        if Rect2(d.x - sz.x / 2, d.y - sz.y, sz.x, sz.y).has_point(mw) and absf(d.x - (px + PW / 2)) < 6.0 * TS:
            d.hp -= dt
            d.sh = tm
            if d.hp <= 0:
                d.cut = true
                for i in 3:
                    spawn_drop("wood", d.x, d.y - 40.0)
                if randf() < 0.5:
                    spawn_drop("ore", d.x, d.y - 40.0)
                ft("Cây đổ!", d.x, d.y - 60.0, Color(0.7, 1, 0.6))
            return true
    return false

func dash() -> void:
    if dash_cd > 0:
        return
    dash_t = 0.16
    dash_cd = 0.9
    meditating = false
    hurt = maxf(hurt, 0.2)

func med_rate() -> int:
    return maxi(1, floori(float(stats.Magic) / 10.0))

func toggle_meditate() -> void:
    if meditating:
        meditating = false
        return
    if not on or mdir != 0:
        ft("Cần đứng yên trên mặt đất", px - 30, py - 20, Color(1, 0.6, 0.4))
        return
    for m in mobs:
        if Vector2(m.x - px, m.y - py).length() < 10 * TS:
            ft("Có quái gần, không thể tu luyện", px - 50, py - 20, Color(1, 0.4, 0.4))
            return
    meditating = true
    med_acc = 0.0
    med_xp_acc = 0.0

func update_med(dt: float, dir: int) -> void:
    if not meditating:
        return
    if dir != 0 or not on or Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_SPACE) or Input.is_key_pressed(KEY_UP):
        meditating = false
        med_acc = 0.0
        med_xp_acc = 0.0
        return
    var rate := float(med_rate())
    if rate <= 0.0:
        return
    # Cộng dồn đủ 1 điểm nguyên mới gọi gain_xp() vì hàm này dùng int(a)
    med_xp_acc += rate * dt
    if med_xp_acc >= 1.0:
        var whole_xp := floori(med_xp_acc)
        med_xp_acc -= float(whole_xp)
        gain_xp(float(whole_xp))

    # Đủ 1 giây thì hiển thị đúng tốc độ hiện tại (+2 tu vi, +3 tu vi...)
    med_acc += dt
    if med_acc >= 1.0:
        med_acc -= 1.0
        var show_xp := roundi(rate)
        if show_xp > 0:
            ft("+%d tu vi" % show_xp, px + 2, py - 14, Color(0.5, 0.9, 1))


func absorb(id: String) -> void:
    if inv[id] < 1:
        return
    inv[id] -= 1
    if id == "ore":
        gain_xp(20.0)
        ft("+20 tu vi", px, py - 20, Color(0.55, 0.8, 1))
    elif id == "ore2":
        gain_xp(200.0)
        bonus_mp += 20
        recalc()
        ft("+200 tu vi, +20 MP tối đa", px - 30, py - 20, Color(0.5, 1, 0.5))
    else:
        gain_xp(5000.0)
        ft("+5.000 tu vi", px, py - 20, Color(0.8, 0.55, 1))

func use_item(id: String) -> void:
    if inv[id] < 1:
        return
    if id == "pill":
        use_pill()
    elif id == "ore" or id == "ore2" or id == "ore3":
        absorb(id)
    elif id == "kd_dan":
        if gate_kd:
            ft("Đã dùng Kết Đan Đan", px, py - 20, Color(1, 0.6, 0.4))
        else:
            inv[id] -= 1
            gate_kd = true
            gain_xp(1.0000)
            ft("Có thể đột phá Kết Đan!", px - 30, py - 20, Color(1, 0.83, 0.35))
    elif id == "na_dan":
        if not gate_kd:
            ft("Cần Kết Đan trước", px, py - 20, Color(1, 0.6, 0.4))
        elif gate_na:
            ft("Đã dùng Nguyên Anh Đan", px, py - 20, Color(1, 0.6, 0.4))
        else:
            inv[id] -= 1
            gate_na = true
            gain_xp(2.0000)
            ft("Có thể đột phá Nguyên Anh!", px - 30, py - 20, Color(1, 0.83, 0.35))

func draw_big_pot(c: Vector2) -> void:
    draw_rect(Rect2(c.x - 30, c.y + 52, 60, 14 + 3.0 * sin(tm * 9.0)), Color("ff8a2a"))
    draw_rect(Rect2(c.x - 20, c.y + 44, 40, 12), Color("ffd45a"))
    draw_rect(Rect2(c.x - 62, c.y - 20, 124, 70), Color("22222c"))
    draw_rect(Rect2(c.x - 70, c.y - 28, 140, 14), Color("2e2e3a"))
    draw_rect(Rect2(c.x - 56, c.y - 28, 112, 6), Color("b070ff") if craft_t > 0 else Color("6a4a9a"))
    draw_rect(Rect2(c.x - 70, c.y + 40, 14, 22), Color("22222c"))
    draw_rect(Rect2(c.x + 56, c.y + 40, 14, 22), Color("22222c"))
    var n := 8 if craft_t > 0 else 3
    for i in n:
        var t := fposmod(tm * 0.8 + i * 0.37, 1.0)
        draw_circle(Vector2(c.x - 40 + i * (80.0 / n) + sin(tm * 2.0 + i) * 6.0, c.y - 34 - t * 90.0), 4.0 * (1.0 - t) + 1.0, Color(0.75, 0.5, 1.0, 0.7 * (1.0 - t)))

func lo_tex() -> Texture2D:
    var a: Array = F["lo"]
    if craft_t <= 0:
        return a[int(tm * 6.0) % 5]
    var p := 1.0 - craft_t / 3.0
    var i := 0
    if p < 0.7:
        i = 5 + int(p / 0.7 * 12.0)
    elif p < 0.87:
        i = 17 + int((p - 0.7) / 0.17 * 3.0)
    else:
        i = 20 + int((p - 0.87) / 0.13 * 2.0)
    return a[clampi(i, 0, 21)]

func draw_lo(cx: float, bottom: float, sc: float) -> void:
    var tex := lo_tex()
    var sz := tex.get_size() * sc
    draw_texture_rect(tex, Rect2(cx - sz.x / 2.0, bottom - sz.y, sz.x, sz.y), false)

# ===================== v3: chiến đấu, kỹ năng, hiệu ứng =====================
func ft_dmg(s: String, x: float, y: float, c: Color = Color.WHITE) -> void:
    if set_dmg:
        ft(s, x, y, c)

func blade_dmg(sel: String) -> float:
    var base := 34.0 if sel == "csword" else 14.0
    return base * mul("Sword", 0.05)

func magic_dmg() -> float:
    return 18.0 * mul("Magic", 0.05)

func defense() -> float:
    return 10.0 + 2.0 * float(stats.Dura)

func qev(key: String) -> void:
    quest_prog[key] = int(quest_prog.get(key, 0)) + 1
    if key == "wolf":
        quest_prog["wolf_d"] = int(quest_prog.get("wolf_d", 0)) + 1

func claim_quest(q: Dictionary) -> void:
    if quest_done.has(q.id):
        return
    if int(quest_prog.get(q.key, 0)) < int(q.goal):
        return
    quest_done[q.id] = true
    gain_xp(float(q.xp))
    coins += int(q.coin)
    if str(q.item) != "":
        inv[q.item] += int(q.n)
    ft("Hoàn thành: %s" % q.name, px - 40, py - 40, Color(1, 0.9, 0.4))

func hurt_player(dmg: float, kbx: float, iframes: float = 0.7) -> void:
    if hurt > 0.0:
        return
    var d: float = dmg * 100.0 / (100.0 + defense())
    if shield_t > 0.0 and shield_hp > 0.0:
        var ab: float = minf(shield_hp, d)
        shield_hp -= ab
        d -= ab
        ft("Hộ thể -%d" % roundi(ab), px, py - 24, COIN_COL)
        if shield_hp <= 0.0:
            shield_t = 0.0
    if d >= 1.0:
        hp -= d
        ft("-%d" % roundi(d), px, py - 10, Color(1, 0.33, 0.33))
    meditating = false
    hurt = iframes
    kb = kbx
    vy = -200.0

func boss_rect() -> Rect2:
    return Rect2(boss.x - 17.0, boss.y - 74.0, 34.0, 74.0)

func circ_hits_rect(c: Vector2, rad: float, r: Rect2) -> bool:
    var cx: float = clampf(c.x, r.position.x, r.position.x + r.size.x)
    var cy: float = clampf(c.y, r.position.y, r.position.y + r.size.y)
    return Vector2(cx - c.x, cy - c.y).length() <= rad

func dmg_mob(m: Dictionary, dmg: float, kbx: float) -> void:
    if m.get("dead", false):
        return
    m.hp -= dmg
    m.kb = kbx
    m.flash = 0.12
    ft_dmg("-%d" % roundi(dmg), m.x, m.y - 10, Color(1, 1, 0.5))
    add_burst(Vector2(m.x + m.w / 2.0, m.y + m.h / 2.0), 3, Color(1, 0.3, 0.25), 90.0, 0.35, 3.0)
    if m.hp <= 0:
        kill_mob(m)

func dmg_boss(dmg: float, kbx: float) -> void:
    if boss.is_empty() or not boss.alive:
        return
    if boss.inv > 0.0:
        ft_dmg("Miễn nhiễm", boss.x, boss.y - 100, Color(0.8, 0.8, 1))
        return
    boss.hp -= dmg
    boss.flash = 0.1
    boss.aggro = true
    boss.afk = 0.0
    ft_dmg("-%d" % roundi(dmg), boss.x + randf_range(-14.0, 14.0), boss.y - 90, Color(1, 0.9, 0.4))
    add_burst(Vector2(boss.x, boss.y - 40.0), 3, Color(1, 0.85, 0.5), 110.0, 0.35, 3.0)
    if boss.hp <= 0.0:
        boss_die()
    elif boss.phase == 1 and boss.hp <= BOSS_MHP * 0.5:
        boss.hp = BOSS_MHP * 0.5
        boss.phase = 2
        start_boss_state("transform")

func hit_rect(r: Rect2, dmg: float, kbx: float) -> int:
    var n := 0
    for m in mobs:
        if m.get("dead", false):
            continue
        if r.intersects(Rect2(m.x, m.y, m.w, m.h)):
            dmg_mob(m, dmg, kbx)
            n += 1
    if not boss.is_empty() and boss.alive and r.intersects(boss_rect()):
        dmg_boss(dmg, kbx)
        n += 1
    return n

func hit_circle(c: Vector2, rad: float, dmg: float, kbx: float) -> int:
    var n := 0
    for m in mobs:
        if m.get("dead", false):
            continue
        if circ_hits_rect(c, rad, Rect2(m.x, m.y, m.w, m.h)):
            dmg_mob(m, dmg, kbx)
            n += 1
    if not boss.is_empty() and boss.alive and circ_hits_rect(c, rad, boss_rect()):
        dmg_boss(dmg, kbx)
        n += 1
    return n

func nearest_enemy(c: Vector2, maxd: float) -> Vector2:
    var best := Vector2.INF
    var bd := maxd
    for m in mobs:
        if m.get("dead", false):
            continue
        var p := Vector2(m.x + m.w / 2.0, m.y + m.h / 2.0)
        var d := p.distance_to(c)
        if d < bd:
            bd = d
            best = p
    if not boss.is_empty() and boss.alive:
        var bp := Vector2(boss.x, boss.y - 36.0)
        if bp.distance_to(c) < bd:
            best = bp
    return best

# ---------- hạt / hiệu ứng ----------
func add_part(pos: Vector2, vel: Vector2, life: float, col: Color, size: float, grav: float) -> void:
    if parts.size() > 900:
        return
    parts.append({"x": pos.x, "y": pos.y, "vx": vel.x, "vy": vel.y, "t": life, "life": life, "c": col, "s": size, "g": grav})

func add_burst(pos: Vector2, n: int, col: Color, spd: float, life: float, size: float) -> void:
    for i in n:
        var a := randf() * TAU
        var v := Vector2(cos(a), sin(a)) * spd * randf_range(0.3, 1.0)
        add_part(pos, v, life * randf_range(0.6, 1.0), col, size, 260.0)

func add_ring(pos: Vector2, rad: float, dur: float, col: Color) -> void:
    effs.append({"kind": "ring", "x": pos.x, "y": pos.y, "t": 0.0, "dur": dur, "r": rad, "c": col})

func update_parts(dt: float) -> void:
    for p in parts:
        p.t -= dt
        p.vy += p.g * dt
        p.x += p.vx * dt
        p.y += p.vy * dt
    parts = parts.filter(func(p): return p.t > 0.0)

func add_proj(kind: String, pos: Vector2, vel: Vector2, dmg: float, life: float, rad: float, pierce: bool, hostile: bool, col: Color) -> void:
    projs.append({"kind": kind, "x": pos.x, "y": pos.y, "vx": vel.x, "vy": vel.y, "dmg": dmg, "life": life, "r": rad, "pierce": pierce, "host": hostile, "col": col, "hit": [], "age": 0.0, "spin": randf() * TAU})

func update_projs(dt: float) -> void:
    var pr := Rect2(px, py, PW, PH)
    var pcn := Vector2(px + PW / 2.0, py + PH / 2.0)
    for p in projs:
        p.age += dt
        p.life -= dt
        var pos := Vector2(p.x, p.y)
        if p.kind == "orb" and not p.host:
            var tg := nearest_enemy(pos, 280.0)
            if tg != Vector2.INF:
                var v := Vector2(p.vx, p.vy)
                var want := (tg - pos).normalized() * v.length()
                v = v.lerp(want, minf(1.0, 5.0 * dt))
                p.vx = v.x
                p.vy = v.y
        elif p.kind == "borb":
            var v2 := Vector2(p.vx, p.vy)
            var want2 := (pcn - pos).normalized() * 175.0
            v2 = v2.lerp(want2, minf(1.0, 1.7 * dt))
            p.vx = v2.x
            p.vy = v2.y
        p.x += p.vx * dt
        p.y += p.vy * dt
        pos = Vector2(p.x, p.y)
        if randf() < 0.7:
            add_part(pos + Vector2(randf_range(-4, 4), randf_range(-4, 4)), Vector2(randf_range(-20, 20), randf_range(-20, 20)), 0.3, p.col, 3.0, 0.0)
        if solid(floori(p.x / TS), floori(p.y / TS)):
            p.life = 0.0
        if p.host:
            if circ_hits_rect(pos, p.r, pr):
                hurt_player(p.dmg, signf(p.vx) * 300.0, 0.6)
                p.life = 0.0
        else:
            for m in mobs:
                if m.get("dead", false) or p.hit.has(m.id):
                    continue
                if circ_hits_rect(pos, p.r, Rect2(m.x, m.y, m.w, m.h)):
                    p.hit.append(m.id)
                    dmg_mob(m, p.dmg, signf(p.vx) * 220.0)
                    if not p.pierce:
                        p.life = 0.0
                        break
            if p.life > 0.0 and not boss.is_empty() and boss.alive and not p.hit.has(-1):
                if circ_hits_rect(pos, p.r, boss_rect()):
                    p.hit.append(-1)
                    dmg_boss(p.dmg, signf(p.vx) * 120.0)
                    if not p.pierce:
                        p.life = 0.0
        if p.life <= 0.0:
            add_burst(pos, 6, p.col, 120.0, 0.4, 3.0)
    projs = projs.filter(func(p): return p.life > 0.0)

func skill_ok(i: int) -> String:
    var s: Dictionary = SKILLS[i]
    if cur_idx < int(s.req):
        return "Chưa đủ cảnh giới"
    var sel := cur_sel()
    if int(s.w) == 1 and sel != "sword" and sel != "csword":
        return "Cần cầm kiếm"
    if int(s.w) == 2 and sel != "csword":
        return "Cần Kiếm Đồng Xu"
    if float(skill_cd[i]) > 0.0:
        return "Đang hồi chiêu"
    if qi < float(s.mp):
        return "Hết MP"
    return ""

func cast_skill(i: int) -> void:
    var why := skill_ok(i)
    if why != "":
        if why != "Đang hồi chiêu":
            ft(why, px - 20, py - 24, Color(1, 0.6, 0.4))
        return
    var s: Dictionary = SKILLS[i]
    var sid: String = s.id
    if sid == "vantien" and coins < 20:
        ft("Cần 20 xu", px - 10, py - 24, Color(1, 0.6, 0.4))
        return
    var lvm: float = 1.0 + 0.15 * float(int(skill_lv[i]) - 1)
    var sel := cur_sel()
    var pcn := Vector2(px + PW / 2.0, py + PH / 2.0)
    var mw := get_viewport().get_mouse_position() + cam
    var dirv := (mw - pcn).normalized()
    if dirv == Vector2.ZERO:
        dirv = Vector2(face, 0)
    face = 1 if mw.x > pcn.x else -1
    var bd: float = blade_dmg(sel)
    var col: Color = s.col
    match sid:
        "kiemkhi":
            add_proj("wave", pcn + dirv * 22.0, dirv * 480.0, 1.6 * bd * lvm, 0.95, 24.0, true, false, col)
        "phongluan":
            effs.append({"kind": "spin", "t": 0.0, "dur": 0.6, "x": pcn.x, "y": pcn.y, "tick": 0.0, "dmg": 0.9 * bd * lvm, "col": col})
        "thienkiem":
            var tgt := mw
            var off := tgt - pcn
            if off.length() > 320.0:
                tgt = pcn + off.normalized() * 320.0
            effs.append({"kind": "sfall", "t": 0.0, "delay": 0.7, "dur": 1.3, "x": tgt.x, "y": tgt.y, "dmg": 4.0 * bd * lvm, "done": false})
        "phitien":
            for k in 5:
                var dd := dirv.rotated((k - 2) * 0.17)
                add_proj("coin", pcn + dd * 18.0, dd * 540.0, 0.8 * bd * lvm, 0.8, 11.0, false, false, COIN_COL)
        "tienluan":
            effs.append({"kind": "orbit", "t": 0.0, "dur": 5.0, "x": pcn.x, "y": pcn.y, "tick": 0.0, "dmg": 0.6 * bd * lvm})
        "vantien":
            coins -= 20
            var cl: Array = []
            for k in 30:
                cl.append({"x": pcn.x + face * (40.0 + randf() * 320.0), "d": randf() * 1.1, "fy": 0.0, "done": false})
            effs.append({"kind": "rain", "t": 0.0, "dur": 2.6, "gy": py + PH - 10.0, "coins": cl, "dmg": 0.9 * bd * lvm})
        "linhcau":
            add_proj("orb", pcn + dirv * 20.0, dirv * 400.0, magic_dmg() * 1.5 * lvm, 1.6, 12.0, false, false, col)
        "loidien":
            var tg2 := mw
            if (tg2 - pcn).length() > 420.0:
                tg2 = pcn + (tg2 - pcn).normalized() * 420.0
            var tn := nearest_enemy(tg2, 80.0)
            if tn != Vector2.INF:
                tg2 = tn
            var colx := clampi(floori(tg2.x / TS), 1, W - 2)
            var sy: float = float(surf[colx]) * TS
            var under: bool = tg2.y > sy + TS
            var air_hit: bool = tn != Vector2.INF and not under
            var hit_y: float = tg2.y if (under or air_hit) else sy
            var gy2: float = tg2.y if under else sy
            effs.append({"kind": "lbolt", "t": 0.0, "dur": 2.4, "delay": LB_DELAY, "x": tg2.x, "y": hit_y, "gy": gy2, "under": under, "seed": randi() % 1000, "dmg": magic_dmg() * 5.0 * lvm, "struck": false})
        "kimthan":
            shield_t = 8.0
            shield_hp = 80.0 * lvm
            add_ring(pcn, 50.0, 0.4, COIN_COL)
    qi -= float(s.mp)
    skill_cd[i] = float(s.cd)
    swing = 0.3
    cd = maxf(cd, 0.25)
    ft(str(s.name), px - 30, py - 36, col)

func update_effs(dt: float) -> void:
    var pcx := px + PW / 2.0
    var pcy := py + PH / 2.0
    for e in effs:
        e.t += dt
        match e.kind:
            "spin":
                e.x = pcx
                e.y = pcy
                e.tick -= dt
                if e.tick <= 0.0:
                    e.tick = 0.15
                    hit_circle(Vector2(pcx, pcy), 80.0, e.dmg, face * 260.0)
            "orbit":
                e.x = pcx
                e.y = pcy
                e.tick -= dt
                if e.tick <= 0.0:
                    e.tick = 0.22
                    for k in 8:
                        var ang: float = e.t * 5.0 + k * TAU / 8.0
                        hit_circle(Vector2(pcx, pcy) + Vector2(cos(ang), sin(ang)) * 58.0, 16.0, e.dmg, cos(ang) * 200.0)
            "sfall":
                if not e.done and e.t >= e.delay:
                    e.done = true
                    hit_circle(Vector2(e.x, e.y), 76.0, e.dmg, 0.0)
                    add_ring(Vector2(e.x, e.y), 90.0, 0.45, Color(1.0, 0.95, 0.6))
                    add_burst(Vector2(e.x, e.y), 26, Color(1.0, 0.95, 0.6), 280.0, 0.6, 4.0)
                    shake = maxf(shake, 0.4)
            "rain":
                for c in e.coins:
                    c.d -= dt
                    if c.d <= 0.0 and not c.done:
                        c.fy += 700.0 * dt
                        if c.fy >= 280.0:
                            c.done = true
                            var ip := Vector2(c.x, e.gy)
                            hit_circle(ip, 28.0, e.dmg, 0.0)
                            add_burst(ip, 5, COIN_COL, 140.0, 0.4, 3.0)
    effs = effs.filter(func(e): return e.t < e.dur)
    update_lbolts()

# ---------- vẽ hiệu ứng (pixel) ----------
func update_lbolts() -> void:
    for e in effs.duplicate():
        if e.kind == "lbolt" and not e.struck and e.t >= e.delay:
            e.struck = true
            lightning_strike(e)

func draw_lbolts() -> void:
    for e in effs:
        if e.kind == "lbolt":
            draw_lbolt(e)

func pxq(p: Vector2, s: float, c: Color) -> void:
    var q := (p - cam).round()
    draw_rect(Rect2(q.x - s / 2.0, q.y - s / 2.0, s, s), c)

func draw_crescent(pos: Vector2, dirv: Vector2, rad: float, col: Color) -> void:
    var a0 := dirv.angle()
    var cen := pos - dirv * rad * 0.55
    for i in range(-7, 8):
        var a := a0 + i * 0.12
        var tp := Vector2(cos(a), sin(a)) * rad + cen
        var w := 7.0 - absf(i) * 0.75
        pxq(tp, maxf(w, 2.0) + 3.0, Color(col, 0.35))
        pxq(tp, maxf(w, 2.0), col)
        if absi(i) < 5:
            pxq(tp, maxf(w - 3.0, 2.0), Color.WHITE)

func draw_coin_px(pos: Vector2, spin: float, sz: float) -> void:
    var wd: float = maxf(absf(cos(spin)) * sz, 2.0)
    var q := (pos - cam).round()
    draw_rect(Rect2(q.x - wd / 2.0 - 1.0, q.y - sz / 2.0 - 1.0, wd + 2.0, sz + 2.0), Color(0.45, 0.28, 0.05))
    draw_rect(Rect2(q.x - wd / 2.0, q.y - sz / 2.0, wd, sz), Color(1.0, 0.82, 0.25))
    draw_rect(Rect2(q.x - wd / 2.0, q.y - sz / 2.0, wd, 2.0), Color(1.0, 0.96, 0.7))
    if wd > 6.0:
        draw_rect(Rect2(q.x - 1.5, q.y - 1.5, 3.0, 3.0), Color(0.45, 0.28, 0.05))

func draw_lightning(a: Vector2, b: Vector2, sd: int, alpha: float) -> void:
    var pts := PackedVector2Array()
    var n := 12
    var dv := b - a
    var nrm := Vector2(-dv.y, dv.x).normalized()
    for i in n + 1:
        var f := float(i) / float(n)
        var jit := 0.0 if i == 0 or i == n else (hh(i, sd) - 0.5) * 46.0
        pts.append(a + dv * f + nrm * jit - cam)
    draw_polyline(pts, Color(0.35, 0.55, 1.0, 0.5 * alpha), 9.0)
    draw_polyline(pts, Color(0.6, 0.85, 1.0, 0.9 * alpha), 5.0)
    draw_polyline(pts, Color(1, 1, 1, alpha), 2.0)

func draw_proj(p: Dictionary) -> void:
    var pos := Vector2(p.x, p.y)
    var dirv := Vector2(p.vx, p.vy).normalized()
    match p.kind:
        "wave":
            draw_crescent(pos, dirv, 26.0, p.col)
        "bwave":
            draw_crescent(pos, dirv, 30.0, Color(0.62, 0.3, 1.0))
        "coin":
            draw_coin_px(pos, p.spin + p.age * 22.0, 14.0)
        "orb", "borb":
            var dark: bool = p.kind == "borb"
            var c1 := Color(0.5, 0.15, 0.85, 0.35) if dark else Color(0.3, 0.7, 1.0, 0.35)
            var c2 := Color(0.7, 0.3, 1.0) if dark else Color(0.5, 0.9, 1.0)
            var q := (pos - cam).round()
            draw_circle(q, 17.0 + sin(tm * 14.0) * 1.5, c1)
            draw_circle(q, 11.0, c2)
            draw_circle(q, 6.0, Color(0.9, 0.7, 1.0) if dark else Color.WHITE)
            for k in 4:
                var a: float = p.age * 9.0 + k * TAU / 4.0
                pxq(pos + Vector2(cos(a), sin(a)) * 15.0, 3.0, c2)

func draw_effs() -> void:
    for e in effs:
        var f: float = clampf(e.t / e.dur, 0.0, 1.0)
        match e.kind:
            "ring":
                var q := Vector2(e.x, e.y) - cam
                var r: float = e.r * (1.0 - pow(1.0 - f, 3.0))
                draw_arc(q, r, 0.0, TAU, 36, Color(e.c, 1.0 - f), 5.0 * (1.0 - f) + 1.0)
                draw_arc(q, r * 0.8, 0.0, TAU, 36, Color(1, 1, 1, (1.0 - f) * 0.6), 2.0)
            "spin":
                var c := Vector2(px + PW / 2.0, py + PH / 2.0)
                for k in 3:
                    var a0: float = tm * 20.0 + k * TAU / 3.0
                    for j in 12:
                        var a: float = a0 - j * 0.1
                        var rr := 52.0 + float(k) * 4.0
                        var al := (1.0 - float(j) / 12.0) * (1.0 - f * 0.6)
                        pxq(c + Vector2(cos(a), sin(a)) * rr, 5.0 - j * 0.25, Color(e.col, al))
                        if j < 4:
                            pxq(c + Vector2(cos(a), sin(a)) * rr, 2.0, Color(1, 1, 1, al))
            "orbit":
                var c2 := Vector2(px + PW / 2.0, py + PH / 2.0)
                var fade := clampf((e.dur - e.t) / 0.5, 0.0, 1.0)
                for k in 8:
                    var a: float = e.t * 5.0 + k * TAU / 8.0
                    var cp := c2 + Vector2(cos(a), sin(a)) * 58.0
                    pxq(cp - Vector2(sin(a), -cos(a)) * 9.0, 4.0, Color(COIN_COL, 0.35 * fade))
                    pxq(cp - Vector2(sin(a), -cos(a)) * 18.0, 3.0, Color(COIN_COL, 0.2 * fade))
                    draw_coin_px(cp, e.t * 14.0 + k, 14.0)
            "sfall":
                var tp := Vector2(e.x, e.y)
                if e.t < e.delay:
                    var pf: float = e.t / e.delay
                    var q2 := tp - cam
                    draw_arc(q2, 76.0 * (1.0 - pf * 0.25), 0.0, TAU, 40, Color(1, 0.9, 0.4, 0.35 + 0.4 * pf), 2.0)
                    draw_rect(Rect2(q2.x - 8.0, q2.y - 420.0, 16.0, 420.0), Color(1, 0.95, 0.6, 0.12 * pf))
                    var sy: float = -330.0 + 300.0 * pow(pf, 3.0)
                    draw_sword_big(Vector2(q2.x, q2.y + sy), 1.0)
                elif e.t < e.delay + 0.25:
                    var q3 := tp - cam
                    draw_sword_big(Vector2(q3.x, q3.y - 36.0), 1.0 - (e.t - e.delay) * 4.0)
            "rain":
                for c in e.coins:
                    if c.d <= 0.0 and not c.done:
                        draw_coin_px(Vector2(c.x, e.gy - 280.0 + c.fy), tm * 14.0 + c.x, 14.0)
                        pxq(Vector2(c.x, e.gy - 280.0 + c.fy - 16.0), 3.0, Color(COIN_COL, 0.4))
            "bolt":
                var a2: float = 1.0 - f
                draw_lightning(Vector2(e.fx, e.fy), Vector2(e.x, e.y), int(e.seed) + int(e.t * 30.0), a2)
                if e.t < 0.06:
                    draw_rect(Rect2(0, 0, VW, VH), Color(0.85, 0.92, 1.0, 0.22))

func draw_sword_big(tip: Vector2, a: float) -> void:
    # thanh cự kiếm cắm xuống (mũi kiếm ở dưới)
    var pts := PackedVector2Array([tip + Vector2(0, 0), tip + Vector2(-13, -64), tip + Vector2(-9, -150), tip + Vector2(9, -150), tip + Vector2(13, -64)])
    draw_colored_polygon(pts, Color(0.75, 0.88, 1.0, a))
    var pts2 := PackedVector2Array([tip + Vector2(0, -4), tip + Vector2(-5, -64), tip + Vector2(-3, -148), tip + Vector2(3, -148), tip + Vector2(5, -64)])
    draw_colored_polygon(pts2, Color(1, 1, 1, a))
    draw_rect(Rect2(tip.x - 26, tip.y - 158, 52, 9), Color(1.0, 0.8, 0.3, a))
    draw_rect(Rect2(tip.x - 6, tip.y - 190, 12, 32), Color(0.55, 0.3, 0.15, a))
    draw_rect(Rect2(tip.x - 9, tip.y - 196, 18, 8), Color(1.0, 0.8, 0.3, a))
    draw_circle(tip + Vector2(0, -90), 34.0, Color(1, 0.95, 0.6, 0.15 * a))

func draw_parts() -> void:
    for p in parts:
        var al: float = clampf(p.t / p.life, 0.0, 1.0)
        pxq(Vector2(p.x, p.y), maxf(p.s * (0.4 + 0.6 * al), 2.0), Color(p.c, al))

func draw_swing_arc() -> void:
    if swing <= 0.0:
        return
    var sel := cur_sel()
    if sel != "sword" and sel != "csword":
        return
    var f := clampf(1.0 - swing / 0.3, 0.0, 1.0)
    var c := Vector2(px + PW / 2.0, py + PH / 2.0 - 4.0)
    var reach := 62.0 if sel == "csword" else 50.0
    for j in 10:
        var base: float = -1.1 + f * 2.2 - j * 0.09
        var aa: float = base if face > 0 else PI - base
        var pos := c + Vector2(cos(aa), sin(aa)) * reach
        var al := 1.0 - float(j) / 10.0
        if sel == "csword":
            pxq(pos, 6.0 - j * 0.4, Color(COIN_COL, al))
            if j % 3 == 0:
                draw_coin_px(pos + Vector2(0, -6), tm * 20.0 + j, 8.0)
        else:
            pxq(pos, 6.0 - j * 0.4, Color(0.85, 0.95, 1.0, al * 0.9))

func draw_shield() -> void:
    if shield_t <= 0.0:
        return
    var c := Vector2(px + PW / 2.0, py + PH / 2.0) - cam
    var fade := clampf(shield_t / 1.0, 0.0, 1.0)
    draw_circle(c, 40.0, Color(1, 0.85, 0.3, 0.14 * fade))
    draw_arc(c, 40.0, 0.0, TAU, 32, Color(1, 0.9, 0.5, 0.6 * fade), 2.0)
    for k in 12:
        var a: float = tm * 2.0 + k * TAU / 12.0
        var q := (c + Vector2(cos(a), sin(a)) * 40.0).round()
        draw_rect(Rect2(q.x - 2, q.y - 2, 4, 4), Color(1, 0.9, 0.5, fade))

# ===================== v3: Đan Dương Tử (boss) =====================
func ground_y(x: float) -> float:
    return float(surf[clampi(floori(x / TS), 0, W - 1)]) * TS

func boss_spawn() -> void:
    var bx: float = BOSS_X * TS + 16.0
    boss = {"alive": true, "x": bx, "y": ground_y(bx) - 70.0, "home": bx, "vx": 0.0, "vy": 0.0, "hp": BOSS_MHP, "phase": 1, "st": "chase", "t": 0.0, "face": -1, "cd": 2.0, "inv": 0.0, "flash": 0.0, "aggro": false, "afk": 0.0, "laser_cd": 7.0, "hit_done": false, "set": false, "ax": 0.0, "ay": 0.0, "ang": 0.0}
    boss_dead_t = 0.0

func start_boss_state(s: String) -> void:
    boss.st = s
    boss.t = 0.0
    boss.hit_done = false
    boss.set = false

func end_boss_state(cdv: float) -> void:
    boss.st = "chase"
    boss.t = 0.0
    boss.cd = cdv
    boss.hit_done = false

func spawn_tent(x: float, delay: float, tele: float) -> void:
    tents.append({"x": x, "gy": ground_y(x), "d": delay, "tele": tele, "t": 0.0, "hit": false, "burst": false})

func boss_pick(adx: float) -> void:
    var r := randf()
    var p2: bool = boss.phase == 2
    if p2 and boss.laser_cd <= 0.0 and adx < 520.0:
        start_boss_state("laser_charge")
        return
    if adx < 100.0:
        if p2 and r < 0.2:
            start_boss_state("cast_tent")
        elif r < 0.6:
            start_boss_state("slash")
        else:
            start_boss_state("thrust")
    elif adx < 240.0:
        if p2 and r < 0.25:
            start_boss_state("cast_wave")
        elif r < 0.55:
            start_boss_state("thrust")
        elif r < 0.8:
            start_boss_state("dive")
        else:
            start_boss_state("slash")
    else:
        if p2 and r < 0.3:
            start_boss_state("cast_wave")
        elif p2 and r < 0.5:
            start_boss_state("cast_orb")
        elif p2 and r < 0.65:
            start_boss_state("cast_tent")
        else:
            start_boss_state("dive")

func beam_apply(eye: Vector2, dirv: Vector2, strength: float) -> void:
    if strength < 0.3:
        return
    var pcn := Vector2(px + PW / 2.0, py + PH / 2.0)
    var rel := pcn - eye
    var along := rel.dot(dirv)
    var perp := absf(rel.cross(dirv))
    if along > -10.0 and along < LASER_LEN and perp < LASER_THICK / 2.0 + 14.0:
        hurt_player(24.0, dirv.x * 260.0, 0.3)
    if LASER_DESTROYS_TERRAIN:
        var nrm := Vector2(-dirv.y, dirv.x)
        var s := 0.0
        while s <= LASER_LEN:
            var o := -LASER_THICK / 2.0
            while o <= LASER_THICK / 2.0:
                var wp := eye + dirv * s + nrm * o
                var cx := floori(wp.x / TS)
                var cy := floori(wp.y / TS)
                if cx >= 1 and cx < W - 1 and cy >= 0 and cy < H - 1:
                    var k := cy * W + cx
                    if map[k] > 0:
                        if randf() < 0.3:
                            add_part(Vector2(cx * TS + 16.0, cy * TS + 16.0), Vector2(randf_range(-80, 80), randf_range(-160, -40)), 0.7, Color(0.55, 0.4, 0.3), 4.0, 500.0)
                        map[k] = 0
                        plants.erase(k - W)
                o += 16.0
            s += 16.0

func boss_eye() -> Vector2:
    return Vector2(boss.x + boss.face * 10.0, boss.y - 62.0)

func update_boss(dt: float) -> void:
    if boss.is_empty():
        update_boss_music("", "", false)
        return
    if not boss.alive:
        update_boss_music("", "", false)
        
        boss_dead_t -= dt

        if boss_dead_t <= 0.0:
            boss_spawn()
        return
    var b: Dictionary = boss
    b.t += dt
    b.cd -= dt
    b.inv -= dt
    b.flash -= dt
    b.laser_cd -= dt
    var pcx := px + PW / 2.0
    var pcy := py + PH / 2.0
    var pr := Rect2(px, py, PW, PH)
    var dx: float = pcx - b.x
    var dy: float = pcy - (b.y - 36.0)
    var adx := absf(dx)
    var near: bool = adx < BOSS_RANGE_X and absf(dy) < BOSS_RANGE_Y
    # Nhạc chiến đấu Đan Dương Tử
    update_boss_music(
        "dan_duong_tu",
        DAN_DUONG_TU_MUSIC,
        near
)
    if near:
        b.aggro = true
        b.afk = 0.0
    elif b.aggro:
        b.afk += dt
        if b.afk > 6.0:
            b.aggro = false
    var gy := ground_y(b.x)
    var spd: float = 135.0 if b.phase == 1 else 175.0
    var st: String = b.st
    match st:
        "chase":
            if not b.aggro:
                var cap: float = BOSS_MHP if b.phase == 1 else BOSS_MHP * 0.5
                b.hp = minf(cap, b.hp + 120.0 * dt)
                b.vx = clampf((b.home - b.x) * 1.5, -60.0, 60.0)
                b.vy = clampf((gy - 70.0 + sin(tm * 1.5) * 6.0 - b.y) * 2.0, -60.0, 60.0)
                if adx < 900.0:
                    b.face = 1 if dx > 0.0 else -1
            else:
                b.face = 1 if dx > 0.0 else -1
                var tx: float = pcx - (1.0 if dx > 0.0 else -1.0) * 80.0
                var ty: float = minf(gy, py + PH - 18.0 + sin(tm * 2.0) * 10.0)
                b.vx = clampf((tx - b.x) * 2.5, -spd, spd)
                b.vy = clampf((ty - b.y) * 3.0, -150.0, 150.0)
                if b.cd <= 0.0 and adx < 600.0:
                    boss_pick(adx)
        "slash":
            b.vy = 0.0
            b.vx = 0.0
            if b.t < 0.4:
                b.face = 1 if dx > 0.0 else -1
            if b.t >= 0.5 and not b.hit_done:
                b.hit_done = true
                var rx: float = b.x if b.face > 0 else b.x - 120.0
                if Rect2(rx, b.y - 96.0, 120.0, 110.0).intersects(pr):
                    hurt_player(30.0, b.face * 360.0, 0.7)
                shake = maxf(shake, 0.2)
                add_ring(Vector2(b.x + b.face * 50.0, b.y - 40.0), 60.0, 0.3, Color(0.85, 0.92, 1.0))
                if b.phase == 2:
                    add_proj("bwave", Vector2(b.x + b.face * 40.0, b.y - 40.0), Vector2(b.face * 340.0, 0.0), 22.0, 1.6, 26.0, false, true, Color(0.62, 0.3, 1.0))
            if b.t >= 1.1:
                end_boss_state(0.9 if b.phase == 1 else 0.6)
        "thrust":
            if b.t < 0.4:
                b.vx = 0.0
                b.vy = clampf((py + PH - 30.0 - b.y) * 4.0, -120.0, 120.0)
                b.face = 1 if dx > 0.0 else -1
            elif b.t < 0.55:
                b.vx = 0.0
                b.vy = 0.0
            elif b.t < 0.9:
                b.vx = b.face * 520.0
                b.vy = 0.0
                if not b.hit_done:
                    var rx2: float = b.x if b.face > 0 else b.x - 150.0
                    if Rect2(rx2, b.y - 84.0, 150.0, 90.0).intersects(pr):
                        b.hit_done = true
                        hurt_player(36.0, b.face * 420.0, 0.7)
            else:
                b.vx *= 0.8
                b.vy = 0.0
            if b.t >= 1.25:
                end_boss_state(1.0 if b.phase == 1 else 0.7)
        "dive":
            if b.t < 0.5:
                b.vx = 0.0
                b.vy = -40.0
                b.face = 1 if dx > 0.0 else -1
                b.ax = pcx
                b.ay = pcy
            elif b.t < 1.05:
                if not b.set:
                    b.set = true
                    var dv := (Vector2(b.ax, b.ay) - Vector2(b.x, b.y - 36.0)).normalized() * 520.0
                    b.vx = dv.x
                    b.vy = dv.y
                    b.face = 1 if dv.x > 0.0 else -1
                if not b.hit_done and boss_rect().intersects(pr):
                    b.hit_done = true
                    hurt_player(30.0, b.face * 380.0, 0.7)
            else:
                b.vx *= 0.85
                b.vy *= 0.85
            if b.t >= 1.4:
                end_boss_state(0.9 if b.phase == 1 else 0.6)
        "transform":
            b.inv = maxf(b.inv, 0.2)
            b.vx = 0.0
            b.vy = clampf((gy - 90.0 - b.y) * 1.5, -80.0, 80.0)
            if b.t >= 0.7 and not b.hit_done:
                b.hit_done = true
                shake = 0.7
                add_ring(Vector2(b.x, b.y - 30.0), 170.0, 0.6, Color(0.6, 0.25, 1.0))
                add_burst(Vector2(b.x, b.y - 30.0), 40, Color(0.5, 0.2, 0.9), 320.0, 0.8, 4.0)
                for i in 7:
                    spawn_tent(b.x + (i - 3) * 90.0, 0.08 * i, 0.35)
                if absf(dx) < 170.0 and absf(dy) < 140.0:
                    hurt_player(26.0, (1.0 if dx > 0.0 else -1.0) * 420.0, 0.7)
                ft("Đan Dương Tử - Giai Đoạn 2!", b.x - 90.0, b.y - 130.0, Color(1, 0.3, 0.3))
            if b.t >= 2.2:
                b.laser_cd = 5.0
                end_boss_state(0.8)
        "cast_tent":
            b.vx = 0.0
            b.vy = clampf((gy - b.y) * 4.0, -200.0, 300.0)
            if b.t >= 0.5 and not b.hit_done:
                b.hit_done = true
                var dirn := 1.0 if dx > 0.0 else -1.0
                for i in 8:
                    spawn_tent(b.x + dirn * (60.0 + i * 64.0), 0.12 * i, 0.5)
                for k in 3:
                    spawn_tent(pcx + (k - 1) * 56.0, 0.7 + 0.12 * k, 0.7)
                shake = maxf(shake, 0.25)
            if b.t >= 2.2:
                end_boss_state(1.1)
        "cast_wave":
            b.vx = 0.0
            b.vy *= 0.9
            if b.t < 0.5:
                b.face = 1 if dx > 0.0 else -1
            if b.t >= 0.55 and not b.hit_done:
                b.hit_done = true
                var o := Vector2(b.x + b.face * 30.0, b.y - 40.0)
                var dir0 := (Vector2(pcx, pcy) - o).normalized()
                for k in 3:
                    var d2 := dir0.rotated((k - 1) * 0.22)
                    add_proj("bwave", o, d2 * 330.0, 22.0, 2.4, 26.0, false, true, Color(0.62, 0.3, 1.0))
            if b.t >= 0.95:
                end_boss_state(0.9)
        "cast_orb":
            b.vx = 0.0
            b.vy *= 0.9
            if b.t >= 0.6 and not b.hit_done:
                b.hit_done = true
                for k in 4:
                    var ang: float = -PI / 2.0 + (k - 1.5) * 0.7
                    add_proj("borb", Vector2(b.x, b.y - 60.0), Vector2(cos(ang), sin(ang)) * 150.0, 20.0, 5.0, 13.0, false, true, Color(0.55, 0.2, 0.9))
            if b.t >= 1.1:
                end_boss_state(1.0)
        "laser_charge":
            b.vx = 0.0
            b.vy = clampf((gy - 40.0 - b.y) * 2.0, -100.0, 100.0)
            if b.t < 0.3:
                b.face = 1 if dx > 0.0 else -1
            if b.t < 0.2:
                shake = maxf(shake, 0.1)
            var eye0 := boss_eye()
            for k in 2:
                var a: float = randf() * TAU
                add_part(eye0 + Vector2(cos(a), sin(a)) * 60.0, -Vector2(cos(a), sin(a)) * 60.0 / 0.45, 0.45, Color(1.0, 0.5, 0.3), 3.0, 0.0)
            if b.t >= 1.6:
                b.ang = clampf(atan2(pcy - eye0.y, maxf(absf(pcx - eye0.x), 40.0)), -0.6, 0.6)
                start_boss_state("laser")
        "laser":
            b.vx = b.face * 55.0
            b.vy = clampf((gy - 40.0 - b.y) * 2.0, -60.0, 60.0)
            var eye := boss_eye()
            var want: float = clampf(atan2(pcy - eye.y, maxf(absf(pcx - eye.x), 40.0)), -0.6, 0.6)
            b.ang = move_toward(b.ang, want, 0.4 * dt)
            var dirv := Vector2(b.face * cos(b.ang), sin(b.ang))
            var strength: float = clampf(minf(b.t / 0.25, (LASER_TIME - b.t) / 0.35), 0.0, 1.0)
            beam_apply(eye, dirv, strength)
            shake = maxf(shake, 0.18)
            if b.t >= LASER_TIME:
                b.laser_cd = 18.0
                end_boss_state(1.4)
    b.x = clampf(b.x + b.vx * dt, 64.0, W * TS - 64.0)
    b.y = b.y + b.vy * dt
    gy = ground_y(b.x)
    if b.y > gy:
        b.y = gy
        if b.vy > 0.0:
            b.vy = 0.0
    if b.y < 100.0:
        b.y = 100.0
    if st != "transform" and b.inv <= 0.0 and boss_rect().intersects(pr):
        hurt_player(12.0, (1.0 if dx > 0.0 else -1.0) * 300.0, 0.7)

func update_tents(dt: float) -> void:
    var pr := Rect2(px, py, PW, PH)
    var pcx := px + PW / 2.0
    for e in tents:
        e.t += dt
        var a0: float = e.d + e.tele
        if e.t >= a0 and not e.burst:
            e.burst = true
            add_burst(Vector2(e.x, e.gy), 8, Color(0.35, 0.2, 0.5), 150.0, 0.5, 4.0)
            shake = maxf(shake, 0.12)
        if e.t >= a0 and e.t <= a0 + 0.65 and not e.hit:
            if pr.intersects(Rect2(e.x - 18.0, e.gy - 130.0, 36.0, 130.0)):
                e.hit = true
                hurt_player(32.0, (1.0 if pcx > e.x else -1.0) * 360.0, 0.7)
    tents = tents.filter(func(e): return e.t < e.d + e.tele + 0.95)

func boss_die() -> void:
    boss.alive = false
    boss_dead_t = BOSS_RESPAWN
    projs = projs.filter(func(p): return not p.host)
    tents.clear()
    var bp := Vector2(boss.x, boss.y - 40.0)
    gain_xp(100000.0)
    coins += 100000
    inv.ore += 500
    inv.ore2 += 100
    inv.ore3 += 50
    ft("Đan Dương Tử đã bị hạ!", boss.x - 80.0, boss.y - 130.0, Color(1, 0.4, 0.4))
    ft("+10.000 tu vi   +1.00000 xu", boss.x - 80.0, boss.y - 110.0, Color(1, 0.9, 0.4))
    ft("+500 Hạ Phẩm  +100 Trung Phẩm  +50 Thượng Phẩm", boss.x - 130.0, boss.y - 90.0, Color(0.7, 0.9, 1.0))
    if randf() < BOSS_CSWORD_CHANCE:
        spawn_drop("csword", boss.x, boss.y - 40.0)
        ft("Kiếm Đồng Xu rơi ra!", boss.x - 60.0, boss.y - 150.0, COIN_COL)
    for i in 12:
        spawn_drop(ORE_KEYS[i % 3], boss.x + randf_range(-30.0, 30.0), boss.y - 40.0)
    add_burst(bp, 70, COIN_COL, 340.0, 1.1, 4.0)
    add_burst(bp, 40, Color(0.6, 0.3, 1.0), 260.0, 1.0, 4.0)
    add_ring(bp, 220.0, 0.8, Color(1.0, 0.8, 0.5))
    shake = 1.0
    qev("boss")

func boss_tex() -> Texture2D:
    var b: Dictionary = boss
    var st: String = b.st
    var t: float = b.t
    var gy := ground_y(b.x)
    match st:
        "slash":
            if t < 0.5:
                return pick("dd_slash", 0)
            elif t < 0.75:
                return pick("dd_slash", 1)
            return pick("dd_slash", 2)
        "thrust":
            if t < 0.4:
                return pick("dd_thrust", 0)
            elif t < 0.55:
                return pick("dd_thrust", 1)
            elif t < 0.9:
                return pick("dd_thrust", 2)
            return pick("dd_thrust", 3)
        "dive":
            return pick("dd_fly", int(tm * 14.0))
        "transform":
            return pick("dd_tent", 0 if t < 0.7 else 2)
        "cast_tent":
            return pick("dd_tent", 0 if t < 0.5 else 1 + int(tm * 6.0) % 2)
        "cast_wave", "cast_orb", "laser_charge":
            return pick("dd_tent", 0)
        "laser":
            return pick("dd_idle", 0)
    var sp := Vector2(b.vx, b.vy).length()
    if sp > 70.0:
        return pick("dd_fly", int(tm * 10.0))
    if b.y >= gy - 4.0 and absf(b.vx) > 20.0:
        return pick("dd_run", int(tm * 10.0))
    return pick("dd_idle", 0)

func draw_boss() -> void:
    var b: Dictionary = boss
    if b.is_empty() or not b.alive:
        return
    var sx: float = b.x - cam.x
    if sx < -220.0 or sx > VW + 220.0:
        return
    var by: float = b.y - cam.y
    var gy := ground_y(b.x)
    var hover: bool = b.y < gy - 8.0
    var bob: float = sin(tm * 2.5) * 3.0 if hover else 0.0
    var tex := boss_tex()
    var tint := Color.WHITE
    if b.phase == 2:
        tint = Color(0.82, 0.7, 1.0)
        for i in 3:
            draw_circle(Vector2(sx, by - 40.0), 44.0 + i * 12.0 + sin(tm * 3.0 + i) * 3.0, Color(0.4, 0.1, 0.7, 0.13 - i * 0.03))
        for i in 6:
            var rise := fposmod(tm * 40.0 + i * 13.0, 80.0)
            draw_rect(Rect2(sx - 30.0 + i * 11.0, by - rise, 3, 3), Color(0.7, 0.4, 1.0, 1.0 - rise / 80.0))
    elif b.aggro:
        draw_circle(Vector2(sx, by - 40.0), 46.0, Color(1.0, 0.95, 0.7, 0.07))
    if b.flash > 0.0:
        tint = Color(1.0, 0.55, 0.55)
    if b.inv > 0.0:
        tint = Color(tint, 0.6 + 0.3 * sin(tm * 30.0))
    if b.st == "dive":
        for k in 3:
            spr(tex, sx - Vector2(b.vx, b.vy).normalized().x * 18.0 * (k + 1), by + bob - Vector2(b.vx, b.vy).normalized().y * 18.0 * (k + 1), b.face, Color(0.7, 0.8, 1.0, 0.28 - k * 0.08))
    spr(tex, sx, by + bob, b.face, tint)
    # mắt phát sáng khi tụ lực / bắn laser
    if b.st == "laser_charge" or b.st == "laser":
        var eye := boss_eye() - cam
        var gl: float = 0.5 + 0.5 * sin(tm * 30.0)
        draw_circle(eye, 9.0 + gl * 3.0, Color(1.0, 0.2, 0.1, 0.35))
        draw_rect(Rect2(eye.x - 2, eye.y - 2, 5, 5), Color(1, 1, 1))
        draw_rect(Rect2(eye.x - 3 + b.face * 5, eye.y - 1, 3, 3), Color(1, 0.3, 0.2))
    # tên màu đỏ trên đầu
    txt("Đan Dương Tử", Vector2(sx, by - 100.0 + bob), 15, Color(1.0, 0.18, 0.18), HORIZONTAL_ALIGNMENT_CENTER, true, bold)

func draw_boss_fx() -> void:
    var b: Dictionary = boss
    if b.is_empty() or not b.alive:
        return
    if b.st == "laser_charge":
        var eye := boss_eye()
        var ang: float = clampf(atan2(py + PH / 2.0 - eye.y, maxf(absf(px - eye.x), 40.0)), -0.6, 0.6)
        var dirv := Vector2(b.face * cos(ang), sin(ang))
        var a: float = clampf(b.t / 1.6, 0.0, 1.0)
        draw_line(eye - cam, eye + dirv * LASER_LEN - cam, Color(1.0, 0.2, 0.15, 0.15 + 0.35 * a), 2.0 + 6.0 * a)
        draw_arc(eye - cam, 70.0 * (1.0 - a) + 8.0, 0.0, TAU, 24, Color(1.0, 0.6, 0.3, 0.8), 2.0)
    elif b.st == "laser":
        var eye2 := boss_eye()
        var dirv2 := Vector2(b.face * cos(b.ang), sin(b.ang))
        var strength: float = clampf(minf(b.t / 0.25, (LASER_TIME - b.t) / 0.35), 0.0, 1.0)
        draw_beam(eye2, dirv2, strength)

func draw_beam(eye: Vector2, dirv: Vector2, strength: float) -> void:
    var o := eye - cam
    var th: float = LASER_THICK * strength
    var jit: float = 1.0 + sin(tm * 40.0) * 0.04
    draw_set_transform(o, dirv.angle(), Vector2.ONE)
    draw_rect(Rect2(0, -th * 0.5 * jit, LASER_LEN, th * jit), Color(1.0, 0.15, 0.1, 0.28))
    draw_rect(Rect2(0, -th * 0.34, LASER_LEN, th * 0.68), Color(1.0, 0.45, 0.1, 0.45))
    draw_rect(Rect2(0, -th * 0.18, LASER_LEN, th * 0.36), Color(1.0, 0.85, 0.4, 0.85))
    draw_rect(Rect2(0, -th * 0.07, LASER_LEN, th * 0.14), Color(1, 1, 1, 1))
    for i in 20:
        var hv: float = hh(i, int(tm * 20.0))
        var yy: float = (hv - 0.5) * th * 0.9
        var xx: float = fposmod(i * 16.0 + tm * 520.0, LASER_LEN)
        draw_rect(Rect2(xx, yy, 14, 3), Color(1, 0.92, 0.75, 0.65))
    draw_circle(Vector2(0, 0), th * 0.3, Color(1, 0.9, 0.7, 0.75))
    draw_circle(Vector2(LASER_LEN, 0), th * 0.34, Color(1, 0.4, 0.2, 0.45))
    draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func draw_tents() -> void:
    for e in tents:
        var sx: float = e.x - cam.x
        var gyy: float = e.gy - cam.y
        if sx < -60.0 or sx > VW + 60.0:
            continue
        var a0: float = e.d + e.tele
        if e.t < e.d:
            continue
        if e.t < a0:
            var f: float = (e.t - e.d) / e.tele
            draw_arc(Vector2(sx, gyy), 26.0 * (1.0 - f) + 8.0, 0.0, TAU, 20, Color(0.7, 0.3, 1.0, 0.4 + 0.5 * f), 3.0)
            draw_circle(Vector2(sx, gyy - 2.0), 16.0, Color(0.25, 0.1, 0.35, 0.5))
            continue
        var u: float = e.t - a0
        var h: float = 130.0
        var grow: float = clampf(u / 0.15, 0.0, 1.0)
        if u > 0.65:
            grow = clampf(1.0 - (u - 0.65) / 0.3, 0.0, 1.0)
        draw_tentacle(Vector2(sx, gyy), h * grow, float(e.x))

func draw_tentacle(base: Vector2, h: float, sd: float) -> void:
    if h < 4.0:
        return
    var n := 14
    var pts: Array = []
    for i in n + 1:
        var f := float(i) / float(n)
        var sway: float = sin(tm * 6.0 + f * 5.0 + sd) * 14.0 * f + sin(sd) * 10.0 * f * f
        pts.append(base + Vector2(sway, -h * f))
    for i in n:
        var f2 := float(i) / float(n)
        var w: float = 15.0 * (1.0 - f2) + 3.0
        draw_line(pts[i], pts[i + 1], Color(0.07, 0.03, 0.12), w + 4.0)
    for i in n:
        var f3 := float(i) / float(n)
        var w2: float = 15.0 * (1.0 - f3) + 3.0
        draw_line(pts[i], pts[i + 1], Color(0.22, 0.12, 0.34), w2)
        draw_line(pts[i] + Vector2(-w2 * 0.2, 0), pts[i + 1] + Vector2(-w2 * 0.2, 0), Color(0.42, 0.25, 0.6), maxf(w2 * 0.25, 1.0))
        if i % 3 == 1 and f3 < 0.8:
            draw_circle(pts[i] + Vector2(w2 * 0.25, 0), 2.0, Color(0.8, 0.5, 1.0))

func draw_boss_bar() -> void:
    var b: Dictionary = boss
    var on_b: bool = not b.is_empty() and b.alive and b.aggro
    boss_bar_a = move_toward(boss_bar_a, 1.0 if on_b else 0.0, get_process_delta_time() * 3.0)
    if boss_bar_a <= 0.01 or b.is_empty():
        return
    var a := boss_bar_a
    var bw := 520.0
    var x0 := (VW - bw) / 2.0
    var y0 := 64.0
    draw_rect(Rect2(x0 - 6, y0 - 4, bw + 12, 34), Color(0.03, 0.02, 0.05, 0.85 * a))
    draw_rect(Rect2(x0 - 6, y0 - 4, bw + 12, 34), Color(0.65, 0.12, 0.12, a), false, 2.0)
    var f: float = clampf(b.hp / BOSS_MHP, 0.0, 1.0)
    draw_rect(Rect2(x0, y0 + 10, bw, 14), Color(0.16, 0.05, 0.06, a))
    draw_rect(Rect2(x0, y0 + 10, bw * f, 14), Color(0.85, 0.12, 0.12, a))
    draw_rect(Rect2(x0, y0 + 10, bw * f, 5), Color(1.0, 0.42, 0.35, a))
    draw_rect(Rect2(x0 + bw * 0.5 - 1, y0 + 8, 2, 18), Color(1, 1, 1, 0.8 * a))
    txt("Đan Dương Tử", Vector2(x0, y0 + 7), 15, Color(1.0, 0.2, 0.2, a), HORIZONTAL_ALIGNMENT_LEFT, true, bold)
    txt("Giai đoạn %d/2" % b.phase, Vector2(x0 + bw, y0 + 7), 12, Color(1, 0.8, 0.8, a), HORIZONTAL_ALIGNMENT_RIGHT, true)
    txt("%d / %d" % [ceili(b.hp), roundi(BOSS_MHP)], Vector2(x0 + bw / 2.0, y0 + 22), 11, Color(1, 1, 1, a), HORIZONTAL_ALIGNMENT_CENTER, true)

# ===================== v3: Sói Đỏ (mini-boss) =====================
func spawn_rwolf(x: float, y: float) -> void:
    mobs.append({"kind": "rw", "id": next_mid, "x": x, "y": y, "w": RW_W, "h": RW_H, "vx": 0.0, "vy": 0.0, "hp": float(RW_HP), "mhp": float(RW_HP), "kb": 0.0, "face": -1, "on": false, "blocked": false, "atk": 0.0, "cool": 1.0, "st": "walk", "t": 0.0, "aggro": false, "dash_cd": 3.0, "hit": false, "den": -1, "flash": 0.0})
    next_mid += 1

func update_rw_spawn(dt: float) -> void:
    rw_timer -= dt
    var cnt := 0
    for m in mobs:
        if m.kind == "rw" and not m.get("dead", false):
            cnt += 1
            if absf(m.x - px) > 70.0 * TS:
                m.dead = true
    if rw_timer > 0.0:
        return
    rw_timer = 12.0
    if cnt >= RW_MAX:
        return
    var ptx := floori((px + PW / 2.0) / TS)
    var pty := floori(py / TS)
    var underground: bool = pty > surf[clampi(ptx, 0, W - 1)] + 5
    var chance: float = RW_CHANCE_CAVE if underground else RW_CHANCE_SURFACE
    if randf() > chance:
        return
    for attempt in 40:
        var side := 1 if randf() < 0.5 else -1
        var tx := clampi(ptx + side * randi_range(14, 24), 3, W - 4)
        var ty: int = pty + randi_range(-8, 8) if underground else surf[tx] - 4
        var fy := -1
        for yy in range(maxi(ty, 1), mini(ty + 16, H - 2)):
            if not solid(tx, yy) and solid(tx, yy + 1):
                fy = yy + 1
                break
        if fy < 0:
            continue
        var mx: float = tx * TS * 1.0
        var my: float = fy * TS - RW_H - 0.5
        if box_hit(mx, my, RW_W, RW_H):
            continue
        if absf(mx - px) < 12.0 * TS:
            continue
        spawn_rwolf(mx, my)
        return

func ai_rwolf(m: Dictionary, dt: float, pcx: float, pcy: float) -> void:
    var cx: float = m.x + m.w / 2.0
    var cyb: float = m.y + m.h / 2.0
    var dx: float = pcx - cx
    var dy: float = pcy - cyb
    var adx := absf(dx)
    m.vy = minf(m.vy + 1300.0 * dt, 900.0)
    m.cool -= dt
    m.dash_cd -= dt
    m.t += dt
    m.flash = maxf(0.0, float(m.get("flash", 0.0)) - dt)
    m.kb *= maxf(0.0, 1.0 - 6.0 * dt)
    var vxw := 0.0
    var st: String = m.st
    var pr := Rect2(px, py, PW, PH)
    var fr: float = float(m.face)
    if st == "walk":
        if adx < 18.0 * TS and absf(dy) < 12.0 * TS:
            m.aggro = true
        if m.aggro:
            if adx > 8.0:
                m.face = 1 if dx > 0.0 else -1
            if adx > 46.0:
                vxw = float(m.face) * 120.0
            if m.cool <= 0.0 and absf(dy) < 60.0:
                if adx < 56.0:
                    m.st = "claw" if randf() < 0.6 else "bite"
                    m.t = 0.0
                    m.hit = false
                elif adx < 6.0 * TS and m.dash_cd <= 0.0 and m.on:
                    m.st = "lunge"
                    m.t = 0.0
                    m.hit = false
                    m.dash_cd = 5.0
    elif st == "claw":
        if m.t >= 0.3 and not m.hit:
            m.hit = true
            var rx: float = (cx if m.face > 0 else cx - 64.0)
            if Rect2(rx, m.y - 4.0, 64.0, m.h + 8.0).intersects(pr):
                hurt_player(22.0, m.face * 320.0, 0.7)
        if m.t >= 0.6:
            m.st = "walk"
            m.cool = 1.3
    elif st == "bite":
        if m.t >= 0.3 and not m.hit:
            m.hit = true
            var rx2: float = (cx if m.face > 0 else cx - 56.0)
            if Rect2(rx2, m.y, 56.0, m.h).intersects(pr):
                hurt_player(28.0, m.face * 300.0, 0.7)
        if m.t >= 0.55:
            m.st = "walk"
            m.cool = 1.4
    elif st == "lunge":
        if m.t < 0.4:
            vxw = 0.0
        else:
            if m.t - dt < 0.4 and m.on:
                m.vy = -260.0
            vxw = float(m.face) * 430.0
            if not m.hit and Rect2(m.x, m.y, m.w, m.h).intersects(pr):
                m.hit = true
                hurt_player(26.0, m.face * 380.0, 0.7)
        if m.t >= 0.8:
            m.st = "walk"
            m.cool = 1.2
    m.vx = vxw + m.kb
    step_mob(m, dt)
    if m.blocked and m.on and vxw != 0.0 and st == "walk":
        m.vy = -420.0

func draw_rwolf(m: Dictionary) -> void:
    var st: String = m.st
    var t: float = m.t
    var tex: Texture2D
    if st == "claw":
        tex = pick("rw_claw", clampi(int(t / 0.15), 0, 3))
    elif st == "bite":
        tex = pick("rw_bite", clampi(int(t / 0.18), 0, 2))
    elif st == "lunge":
        tex = pick("rw_jump", 0 if t < 0.4 else 1)
    elif not m.on:
        tex = pick("rw_jump", 1)
    elif absf(m.vx) > 20.0:
        tex = pick("rw_run", int(tm * 10.0))
    else:
        tex = pick("rw_idle", int(tm * 3.0))
    var tint := Color(1, 0.6, 0.6) if m.get("flash", 0.0) > 0.0 else Color.WHITE
    var sx: float = m.x - cam.x + m.w / 2.0
    spr(tex, sx, m.y - cam.y + m.h + 1.0, m.face, tint)
    txt("Sói Đỏ", Vector2(sx, m.y - cam.y - 20.0), 13, Color(1.0, 0.42, 0.2), HORIZONTAL_ALIGNMENT_CENTER, true, bold)
    bar(sx - 28.0, m.y - cam.y - 12.0, 56, 4, m.hp / m.mhp, Color("d83a3a"))

# ===================== v3: giao diện mới =====================
const UI_NAVY := Color(0.05, 0.08, 0.15, 0.97)
const UI_STEEL := Color(0.45, 0.58, 0.78)
const UI_GOLD := Color(0.82, 0.66, 0.3)
const UI_CYAN := Color(0.35, 0.85, 1.0)

func panel_rect() -> Rect2:
    return Rect2(120, 62, 720, 420)

func tab_btn(i: int) -> Rect2:
    return Rect2(292 + i * 68, 8, 66, 46)

func close_rect() -> Rect2:
    var p := panel_rect()
    return Rect2(p.position.x + p.size.x - 38, p.position.y + 8, 28, 28)

func hot_rect(i: int) -> Rect2:
    return Rect2((VW - 8.0 * 50.0) / 2.0 + i * 50.0, VH - 64.0, 46, 48)

func ui_hit(pos: Vector2) -> bool:
    if Rect2(10, 8, 290, 74).has_point(pos):
        return true
    if Rect2(288, 4, 484, 54).has_point(pos):
        return true
    if Rect2(hot_rect(0).position.x - 6, hot_rect(0).position.y - 6, 8 * 50.0 + 10, 58).has_point(pos):
        return true
    return false

func fancy_box(r: Rect2) -> void:
    draw_rect(r, Color(0.03, 0.05, 0.1, 0.85))
    draw_rect(r, Color(0.3, 0.4, 0.58, 0.9), false, 2.0)

func cloud(p: Vector2, s: float) -> void:
    var c := Color(0.62, 0.8, 0.98, 0.9)
    draw_arc(p + Vector2(0, 0) * s, 7.0 * s, PI, TAU, 10, c, 2.0)
    draw_arc(p + Vector2(10, -3) * s, 9.0 * s, PI, TAU, 10, c, 2.0)
    draw_arc(p + Vector2(21, 0) * s, 7.0 * s, PI, TAU, 10, c, 2.0)

func draw_panel_frame(r: Rect2, title: String) -> void:
    draw_rect(Rect2(0, 0, VW, VH), Color(0, 0, 0, 0.5))
    draw_rect(r.grow(4), Color(0.02, 0.03, 0.06))
    draw_rect(r, UI_NAVY)
    draw_rect(r, UI_STEEL, false, 3.0)
    draw_rect(r.grow(-5), Color(UI_GOLD, 0.55), false, 1.0)
    for k in 4:
        var cp := r.position + Vector2(0.0 if k % 2 == 0 else r.size.x, 0.0 if k < 2 else r.size.y)
        draw_circle(cp, 6.0, UI_GOLD)
        draw_circle(cp, 3.0, Color(0.12, 0.1, 0.05))
    cloud(r.position + Vector2(14, 0), 1.0)
    cloud(r.position + Vector2(r.size.x - 50, 0), 1.0)
    var tr := Rect2(r.position.x + r.size.x / 2.0 - 90.0, r.position.y - 10.0, 180, 36)
    draw_rect(tr, Color(0.06, 0.1, 0.2))
    draw_rect(tr, UI_STEEL, false, 2.0)
    txt(title, Vector2(tr.position.x + 90, tr.position.y + 25), 18, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, false, bold)
    var cr := close_rect()
    draw_rect(cr, Color(0.35, 0.1, 0.12))
    draw_rect(cr, Color(0.9, 0.5, 0.5), false, 2.0)
    draw_line(cr.position + Vector2(7, 7), cr.position + Vector2(21, 21), Color.WHITE, 3.0)
    draw_line(cr.position + Vector2(21, 7), cr.position + Vector2(7, 21), Color.WHITE, 3.0)

func button(r: Rect2, label: String, active: bool, size: int = 13, enabled: bool = true) -> void:
    var hov := r.has_point(get_viewport().get_mouse_position()) and enabled
    var fill := Color(0.12, 0.2, 0.36) if active else Color(0.07, 0.1, 0.18)
    if hov:
        fill = fill.lightened(0.15)
    if not enabled:
        fill = Color(0.12, 0.12, 0.15)
    draw_rect(r, fill)
    draw_rect(r, UI_CYAN if active else Color(0.4, 0.5, 0.65), false, 2.0 if active else 1.0)
    txt(label, Vector2(r.position.x + r.size.x / 2.0, r.position.y + r.size.y / 2.0 + size * 0.35), size, Color.WHITE if enabled else Color(0.5, 0.5, 0.55), HORIZONTAL_ALIGNMENT_CENTER)

func bar2(x: float, y: float, w: float, h: float, f: float, c1: Color, c2: Color, label: String = "") -> void:
    draw_rect(Rect2(x - 2, y - 2, w + 4, h + 4), Color(0.02, 0.03, 0.06, 0.95))
    draw_rect(Rect2(x, y, w, h), Color(0.1, 0.12, 0.18))
    var fw: float = w * clampf(f, 0.0, 1.0)
    draw_rect(Rect2(x, y, fw, h), c1)
    draw_rect(Rect2(x, y, fw, h * 0.4), c2)
    if label != "":
        txt(label, Vector2(x + w / 2.0, y + h - 3.0), 11, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, true)

func wrap_text(s: String, width: float, size: int) -> Array:
    var words := s.split(" ")
    var lines: Array = []
    var cur := ""
    for w in words:
        var test: String = w if cur == "" else cur + " " + w
        if font.get_string_size(test, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > width and cur != "":
            lines.append(cur)
            cur = w
        else:
            cur = test
    if cur != "":
        lines.append(cur)
    return lines

func draw_tab_icon(i: int, c: Vector2, col: Color) -> void:
    match i:
        0:
            draw_circle(c + Vector2(0, -7), 5.0, col)
            draw_colored_polygon(PackedVector2Array([c + Vector2(-9, 9), c + Vector2(-6, -1), c + Vector2(6, -1), c + Vector2(9, 9)]), col)
        1:
            draw_circle(c + Vector2(0, 3), 9.0, col)
            draw_rect(Rect2(c.x - 5, c.y - 9, 10, 5), col)
            draw_rect(Rect2(c.x - 6, c.y - 5, 12, 2), Color(0.1, 0.1, 0.15))
        2:
            draw_circle(c, 10.0, col)
            draw_arc(c, 10.0, -PI / 2.0, PI / 2.0, 12, Color(0.08, 0.1, 0.2), 10.0)
            draw_circle(c + Vector2(0, -5), 3.0, col)
            draw_circle(c + Vector2(0, 5), 3.0, Color(0.08, 0.1, 0.2))
        3:
            draw_rect(Rect2(c.x - 8, c.y - 9, 16, 18), col)
            for k in 3:
                draw_rect(Rect2(c.x - 5, c.y - 5 + k * 5, 10, 2), Color(0.08, 0.1, 0.2))
        4:
            draw_colored_polygon(PackedVector2Array([c + Vector2(-10, -6), c + Vector2(-3, -9), c + Vector2(3, -6), c + Vector2(10, -9), c + Vector2(10, 7), c + Vector2(3, 10), c + Vector2(-3, 7), c + Vector2(-10, 10)]), col)
        5:
            draw_circle(c, 7.0, col)
            for k in 8:
                var a: float = k * TAU / 8.0
                draw_rect(Rect2(c.x + cos(a) * 9.0 - 2, c.y + sin(a) * 9.0 - 2, 4, 4), col)
            draw_circle(c, 3.0, Color(0.08, 0.1, 0.2))
        6:
            draw_rect(Rect2(c.x - 7, c.y - 10, 14, 20), col)
            draw_rect(Rect2(c.x - 4, c.y - 7, 8, 17), Color(0.08, 0.1, 0.2))
            draw_circle(c + Vector2(3, 1), 1.5, col)

func draw_icon_fit(tex: Texture2D, r: Rect2) -> void:
    var sz := tex.get_size()
    var k: float = minf(r.size.x / sz.x, r.size.y / sz.y)
    var d := sz * k
    draw_texture_rect(tex, Rect2(r.position + (r.size - d) / 2.0, d), false)

func draw_icon(id: String, r: Rect2) -> void:
    if ICON.has(id):
        draw_icon_fit(ICON[id], r)
        return
    var p0 := r.position
    var s := r.size.x
    match id:
        "coin":
            draw_circle(p0 + r.size / 2.0, s * 0.42, Color(0.45, 0.28, 0.05))
            draw_circle(p0 + r.size / 2.0, s * 0.36, COIN_COL)
            draw_rect(Rect2(p0.x + s * 0.43, p0.y + s * 0.43, s * 0.14, s * 0.14), Color(0.45, 0.28, 0.05))
        "seed":
            draw_circle(p0 + r.size / 2.0, s * 0.2, Color("cfe36a"))
        "herb":
            draw_rect(Rect2(p0.x + s * 0.45, p0.y + s * 0.3, s * 0.1, s * 0.55), Color("3c9a3c"))
            draw_rect(Rect2(p0.x + s * 0.2, p0.y + s * 0.35, s * 0.28, s * 0.15), Color("5cc05c"))
            draw_rect(Rect2(p0.x + s * 0.55, p0.y + s * 0.2, s * 0.28, s * 0.15), Color("5cc05c"))
        "pill":
            draw_circle(p0 + r.size / 2.0, s * 0.28, Color("c070ff"))
        "kd_dan":
            draw_circle(p0 + r.size / 2.0, s * 0.28, Color("ffd45a"))
        "na_dan":
            draw_circle(p0 + r.size / 2.0, s * 0.28, Color("ff6a5a"))
        "dirt":
            draw_texture_rect(T.dirt, r, false)
        "stone":
            draw_texture_rect(T.stone, r, false)
        "wood":
            draw_rect(Rect2(p0.x + s * 0.15, p0.y + s * 0.35, s * 0.7, s * 0.3), Color("8a5a2a"))
        _:
            draw_rect(r.grow(-4), Color.GRAY)

func draw_skill_icon(i: int, r: Rect2, dim: bool) -> void:
    var s: Dictionary = SKILLS[i]
    var col: Color = s.col
    if dim:
        col = col.darkened(0.6)
    draw_rect(r, Color(0.04, 0.08, 0.17))
    draw_rect(r.grow(-3), Color(col, 0.18))
    draw_rect(r, col.darkened(0.3), false, 2.0)
    var c := r.get_center()
    var k: float = r.size.x / 90.0
    match str(s.id):
        "kiemkhi", "phongluan":
            draw_arc(c + Vector2(-16, 0) * k, 34.0 * k, -1.0, 1.0, 14, col, 7.0 * k)
            draw_arc(c + Vector2(-16, 0) * k, 34.0 * k, -0.8, 0.8, 14, Color.WHITE, 2.5 * k)
            if str(s.id) == "phongluan":
                draw_arc(c, 26.0 * k, 0.5, 5.2, 18, col, 4.0 * k)
        "thienkiem":
            draw_colored_polygon(PackedVector2Array([c + Vector2(0, 34) * k, c + Vector2(-9, 4) * k, c + Vector2(-6, -30) * k, c + Vector2(6, -30) * k, c + Vector2(9, 4) * k]), col)
            draw_rect(Rect2(c.x - 18 * k, c.y - 34 * k, 36 * k, 6 * k), Color(1, 0.8, 0.3))
        "phitien", "tienluan", "vantien":
            for n in (1 if str(s.id) == "phitien" else 3):
                var cc := c + Vector2((n - 1) * 20.0, (n % 2) * 12.0 - 6.0) * k
                draw_circle(cc, 14.0 * k, Color(0.45, 0.28, 0.05))
                draw_circle(cc, 11.0 * k, col)
                draw_rect(Rect2(cc.x - 3 * k, cc.y - 3 * k, 6 * k, 6 * k), Color(0.45, 0.28, 0.05))
        "linhcau":
            draw_circle(c, 26.0 * k, Color(col, 0.4))
            draw_circle(c, 18.0 * k, col)
            draw_circle(c, 9.0 * k, Color.WHITE)
        "loidien":
            draw_polyline(PackedVector2Array([c + Vector2(8, -34) * k, c + Vector2(-8, -6) * k, c + Vector2(8, 2) * k, c + Vector2(-8, 34) * k]), col, 7.0 * k)
            draw_polyline(PackedVector2Array([c + Vector2(8, -34) * k, c + Vector2(-8, -6) * k, c + Vector2(8, 2) * k, c + Vector2(-8, 34) * k]), Color.WHITE, 2.5 * k)
        "kimthan":
            draw_circle(c, 28.0 * k, Color(col, 0.3))
            draw_arc(c, 28.0 * k, 0.0, TAU, 24, col, 5.0 * k)
            draw_arc(c, 18.0 * k, 0.0, TAU, 20, Color.WHITE, 2.0 * k)
    if dim:
        var lc := c
        draw_rect(Rect2(lc.x - 11 * k, lc.y - 2 * k, 22 * k, 18 * k), Color(0.75, 0.75, 0.8))
        draw_arc(lc + Vector2(0, -2 * k), 8.0 * k, PI, TAU, 10, Color(0.75, 0.75, 0.8), 3.0 * k)

func draw_minimap(o: Vector2, cols: int, rows: int, cs: float) -> void:
    var ptx := floori((px + 11) / TS)
    var pty := floori((py + 24) / TS)
    var hc := floori(cols / 2.0)
    var hr := floori(rows / 2.0)
    for j in rows:
        for i in cols:
            var x := ptx - hc + i
            var y := pty - hr + j
            var c := Color.BLACK
            if x >= 0 and x < W and y >= 0 and y < H:
                match map[y * W + x]:
                    0:
                        c = Color("507fb4") if y < surf[x] else Color("161620")
                    1:
                        c = Color("82552d")
                    2:
                        c = Color("46b43c")
                    3:
                        c = Color("696e7d")
                    4:
                        c = Color("6ed2ff")
                    5:
                        c = Color("5cff6a")
                    _:
                        c = Color("b46aff")
            if i == hc and j == hr:
                c = Color.WHITE
            draw_rect(Rect2(o.x + i * cs, o.y + j * cs, cs, cs), c)
    for m in mobs:
        if m.kind == "rw" and not m.get("dead", false):
            var mi: int = floori(m.x / TS) - (ptx - hc)
            var mj: int = floori(m.y / TS) - (pty - hr)
            if mi >= 0 and mi < cols and mj >= 0 and mj < rows:
                draw_rect(Rect2(o.x + mi * cs - 1, o.y + mj * cs - 1, cs + 2, cs + 2), Color(1.0, 0.5, 0.2))
    if not boss.is_empty() and boss.alive:
        var bi: int = floori(boss.x / TS) - (ptx - hc)
        var bj: int = floori((boss.y - 30.0) / TS) - (pty - hr)
        if bi >= 0 and bi < cols and bj >= 0 and bj < rows:
            var bl: float = 0.6 + 0.4 * sin(tm * 6.0)
            draw_rect(Rect2(o.x + bi * cs - 2, o.y + bj * cs - 2, cs + 4, cs + 4), Color(1.0, 0.1, 0.1, bl))

func draw_hud() -> void:
    var ct: Dictionary = tiers[cur_idx]
    var mpos := get_viewport().get_mouse_position()
    # ---- khung nhân vật ----
    draw_rect(Rect2(60, 12, 236, 62), Color(0.04, 0.07, 0.13, 0.85))
    draw_rect(Rect2(60, 12, 236, 62), UI_STEEL, false, 2.0)
    draw_rect(Rect2(62, 14, 232, 58), Color(UI_GOLD, 0.45), false, 1.0)
    bar2(118, 20, 168, 16, hp / mhp, Color("c83232"), Color("ff6a5a"), "%d/%d" % [ceili(hp), roundi(mhp)])
    bar2(118, 42, 168, 14, qi / mqi, Color("2f6fd0"), Color("6fb0ff"), "%d/%d" % [ceili(qi), roundi(mqi)])
    draw_rect(Rect2(70, 18, 42, 22), Color(0.07, 0.1, 0.2))
    draw_rect(Rect2(70, 18, 42, 22), UI_GOLD, false, 1.0)
    txt("Lv.%d" % (cur_idx + 1), Vector2(91, 34), 13, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, false, bold)
    draw_circle(Vector2(40, 44), 36.0, Color(0.03, 0.05, 0.1))
    draw_circle(Vector2(40, 44), 30.0, Color(0.1, 0.15, 0.25))
    var ht: Texture2D = pick("player_idle", 0)
    draw_texture_rect_region(ht, Rect2(16, 20, 48, 48), Rect2(22, 0, 34, 34))
    draw_arc(Vector2(40, 44), 32.0, 0.0, TAU, 40, Color(0.55, 0.72, 0.98), 4.0)
    draw_arc(Vector2(40, 44), 36.0, 0.0, TAU, 40, UI_GOLD, 2.0)
    cloud(Vector2(14, 76), 0.9)
    realm_label(14, 98)
    txt("Tu vi: %s/%s" % [fmt(pts), fmt(ct.end)], Vector2(14, 114), 12, Color(0.75, 0.9, 1.0), HORIZONTAL_ALIGNMENT_LEFT, true)
    var span := float(ct.end - ct.start)
    bar2(14, 120, 282, 6, 1.0 if pts >= MAXPTS else float(pts - ct.start) / span, Color("3aa83a"), Color("7aea7a"))
    draw_icon("coin", Rect2(12, 134, 18, 18))
    txt(fmt(coins), Vector2(36, 148), 14, COIN_COL, HORIZONTAL_ALIGNMENT_LEFT, true)
    # ---- thanh menu trên cùng ----
    draw_rect(Rect2(288, 4, 484, 54), Color(0.04, 0.07, 0.14, 0.88))
    draw_rect(Rect2(288, 4, 484, 54), UI_STEEL, false, 2.0)
    for i in 7:
        var tr := tab_btn(i)
        var sel := menu and mtab == i
        if sel:
            draw_rect(tr, Color(0.1, 0.22, 0.4, 0.9))
            draw_rect(tr, UI_CYAN, false, 2.0)
        elif tr.has_point(mpos):
            draw_rect(tr, Color(0.12, 0.18, 0.3, 0.8))
        draw_tab_icon(i, tr.position + Vector2(33, 18), Color(0.95, 0.85, 0.55) if sel else Color(0.75, 0.82, 0.95))
        txt(MENU_TABS[i], tr.position + Vector2(33, 41), 11, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
    if free_pts > 0:
        draw_circle(tab_btn(0).position + Vector2(58, 8), 8.0, Color("ffd45a"))
        txt(str(free_pts), tab_btn(0).position + Vector2(58, 12), 11, Color.BLACK, HORIZONTAL_ALIGNMENT_CENTER)
    # ---- minimap (giữ nguyên) ----
    draw_minimap(Vector2(VW - 174, 12), 80, 50, 2.0)
    draw_rect(Rect2(VW - 174, 12, 160, 100), Color("c8a050"), false, 3.0)
    txt("Đêm - Trăng Tròn" if 0.5 + 0.5 * cos(tm / DAY * TAU) < 0.5 else "Ngày - Nắng đẹp", Vector2(VW - 174, 130), 13, Color.WHITE, HORIZONTAL_ALIGNMENT_LEFT, true)
    # ---- thanh kỹ năng + hotbar ----
    draw_skillbar()
    for i in 8:
        var r := hot_rect(i)
        draw_texture_rect(T.slot, r, false)
        if i < hot.size():
            draw_icon(hot[i], Rect2(r.position.x + 8, r.position.y + 7, 30, 30))
            if hot[i] != "sword" and hot[i] != "pick" and hot[i] != "csword":
                txt(str(inv[hot[i]]), Vector2(r.position.x + 41, r.position.y + 44), 11, Color.WHITE, HORIZONTAL_ALIGNMENT_RIGHT, true)
        if i == sl and i < hot.size():
            draw_rect(r.grow(2), Color(UI_CYAN, 0.35), false, 4.0)
            draw_rect(r, UI_CYAN, false, 2.0)
        txt(str(i + 1), Vector2(r.position.x + 23, r.position.y + 45), 10, Color(0.85, 0.9, 1.0), HORIZONTAL_ALIGNMENT_CENTER, true)
    if hot.is_empty():
        txt("Hotbar trống: nhặt vũ khí / dụng cụ để dùng", Vector2(VW / 2.0, VH - 74), 12, Color(1, 1, 1, 0.6), HORIZONTAL_ALIGNMENT_CENTER, true)
    txt("A/D đi | W nhảy | Chuột trái đánh/đào | Chuột phải đặt/trồng | Q lướt | U tu luyện | R/T/G/Z/X/Y/C/V/B chiêu | Tab/I/K/J menu | E Luyện Đan", Vector2(VW / 2.0, VH - 3), 11, Color(1, 1, 1, 0.55), HORIZONTAL_ALIGNMENT_CENTER)
    if meditating:
        txt("Đang hấp thu linh khí  +%d/s   [U] dừng" % med_rate(), Vector2(VW / 2.0, 90), 16, Color(0.5, 0.9, 1), HORIZONTAL_ALIGNMENT_CENTER, true)
    draw_boss_bar()
    if set_fps:
        txt("FPS: %d" % Engine.get_frames_per_second(), Vector2(VW - 90, VH - 20), 12, Color(0.6, 1, 0.6), HORIZONTAL_ALIGNMENT_LEFT, true)

func draw_skillbar() -> void:
    var sel := cur_sel()
    var x := hot_rect(0).position.x
    var y := hot_rect(0).position.y - 40.0
    var n := 0
    for i in SKILLS.size():
        var s: Dictionary = SKILLS[i]
        if cur_idx < int(s.req):
            continue
        if int(s.w) == 1 and sel != "sword" and sel != "csword":
            continue
        if int(s.w) == 2 and sel != "csword":
            continue
        var r := Rect2(x + n * 36.0, y, 32, 32)
        draw_skill_icon(i, r, false)
        var cdv: float = float(skill_cd[i])
        if cdv > 0.0:
            var fr: float = clampf(cdv / float(s.cd), 0.0, 1.0)
            draw_rect(Rect2(r.position.x, r.position.y, 32, 32 * fr), Color(0, 0, 0, 0.65))
        elif qi < float(s.mp):
            draw_rect(r, Color(0.1, 0.2, 0.6, 0.45))
        var kn: String = OS.get_keycode_string(int(s.key))
        txt(kn, Vector2(r.position.x + 16, r.position.y + 30), 11, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, true)
        n += 1

# ---------- menu ----------
func bag_ids() -> Array:
    var src: Dictionary = store if bag_store else inv
    var out: Array = []
    for id in ITEM_ORDER:
        if int(src.get(id, 0)) > 0:
            var cat: int = int(CAT_OF.get(id, 4))
            if bag_cat == 0 or bag_cat == cat:
                out.append(id)
    return out

func slot_rect(i: int) -> Rect2:
    var p := panel_rect()
    return Rect2(p.position.x + 24 + (i % 12) * 56, p.position.y + 104 + floori(i / 12.0) * 56, 52, 52)

func plus_rect(i: int) -> Rect2:
    var p := panel_rect()
    return Rect2(p.position.x + 270 + 432 - 62, p.position.y + 52 + 46 + i * 52 + 6, 44, 32)

func bag_cat_rect(j: int) -> Rect2:
    var p := panel_rect()
    return Rect2(p.position.x + 24 + j * 104, p.position.y + 54, 98, 28)

func bag_switch_rect() -> Rect2:
    var p := panel_rect()
    return Rect2(p.position.x + p.size.x - 190, p.position.y + 54, 166, 28)

func skill_tab_rect(j: int) -> Rect2:
    var p := panel_rect()
    return Rect2(p.position.x + 20, p.position.y + 60 + j * 52, 130, 42)

func skill_slot_rect(n: int) -> Rect2:
    var p := panel_rect()
    return Rect2(p.position.x + 190 + (n % 3) * 120, p.position.y + 60 + floori(n / 3.0) * 120, 100, 100)

func skill_up_rect() -> Rect2:
    var p := panel_rect()
    return Rect2(p.position.x + p.size.x - 210, p.position.y + p.size.y - 60, 180, 40)

func skills_in_tab(t: int) -> Array:
    var out: Array = []
    for i in SKILLS.size():
        if int(SKILLS[i].tab) == t:
            out.append(i)
    return out

func skill_unlocked(i: int) -> bool:
    var s: Dictionary = SKILLS[i]
    if cur_idx < int(s.req):
        return false
    if int(s.w) == 2 and inv.csword < 1 and int(store.get("csword", 0)) < 1:
        return false
    return true

func quest_tab_rect(j: int) -> Rect2:
    var p := panel_rect()
    return Rect2(p.position.x + 24 + j * 150, p.position.y + 54, 142, 30)

func quest_list() -> Array:
    var out: Array = []
    for q in QUESTS:
        if int(q.tab) == qtab:
            out.append(q)
    return out

func quest_btn_rect(n: int) -> Rect2:
    var p := panel_rect()
    return Rect2(p.position.x + p.size.x - 170, p.position.y + 110 + n * 96, 140, 34)

func set_tab_rect(j: int) -> Rect2:
    var p := panel_rect()
    return Rect2(p.position.x + 20, p.position.y + 60 + j * 50, 130, 40)

func slider_rect(n: int) -> Rect2:
    var p := panel_rect()
    return Rect2(p.position.x + 340, p.position.y + 90 + n * 52, 240, 14)

func check_rect(n: int) -> Rect2:
    var p := panel_rect()
    return Rect2(p.position.x + 190, p.position.y + 250 + n * 40, 26, 26)

func exit_ok_rect() -> Rect2:
    return Rect2(VW / 2.0 - 110, 292, 220, 40)

func exit_no_rect() -> Rect2:
    return Rect2(VW / 2.0 - 110, 340, 220, 36)

func set_sliders_for_tab() -> Array:
    if set_tab == 0:
        return [0, 1, 2]
    if set_tab == 1:
        return [0, 1]
    if set_tab == 2:
        return [2]
    return []

func slider_val(n: int) -> float:
    if n == 0:
        return set_music
    if n == 1:
        return set_sfx
    return set_bright

func slider_set(n: int, v: float) -> void:
    v = clampf(v, 0.0, 1.0)
    if n == 0:
        set_music = v
    elif n == 1:
        set_sfx = v
    else:
        set_bright = v

func open_tab(i: int) -> void:
    if menu and mtab == i:
        menu = false
        return
    menu = true
    mtab = i
    alc = false

func menu_click(pos: Vector2, btn: int) -> void:
    var p := panel_rect()
    if btn == MOUSE_BUTTON_LEFT:
        for ti in 7:
            if tab_btn(ti).has_point(pos):
                open_tab(ti)
                return
    if mtab == 6:
        if btn == MOUSE_BUTTON_LEFT:
            if exit_ok_rect().has_point(pos):
                get_tree().quit()
            elif exit_no_rect().has_point(pos) or close_rect().has_point(pos):
                menu = false
        return
    if not p.grow(8).has_point(pos):
        menu = false
        return
    if btn != MOUSE_BUTTON_LEFT and not (mtab == 1 and btn == MOUSE_BUTTON_RIGHT):
        return
    if close_rect().has_point(pos):
        menu = false
        return
    if mtab == 0:
        for i in 5:
            if plus_rect(i).has_point(pos) and free_pts > 0:
                stats[STAT_NAMES[i]] += 1
                free_pts -= 1
                recalc()
    elif mtab == 1:
        if btn == MOUSE_BUTTON_LEFT:
            for j in 5:
                if bag_cat_rect(j).has_point(pos):
                    bag_cat = j
            if bag_switch_rect().has_point(pos):
                bag_store = not bag_store
        var ids := bag_ids()
        for i in ids.size():
            if slot_rect(i).has_point(pos):
                var id: String = ids[i]
                if btn == MOUSE_BUTTON_LEFT:
                    if bag_store:
                        store[id] -= 1
                        inv[id] += 1
                    else:
                        inv[id] -= 1
                        store[id] = int(store.get(id, 0)) + 1
                elif btn == MOUSE_BUTTON_RIGHT and not bag_store:
                    use_item(id)
    elif mtab == 2:
        for j in 3:
            if skill_tab_rect(j).has_point(pos):
                sk_tab = j
                var l := skills_in_tab(j)
                if l.size() > 0:
                    sk_sel = l[0]
        var lst := skills_in_tab(sk_tab)
        for n in lst.size():
            if skill_slot_rect(n).has_point(pos):
                sk_sel = lst[n]
        if skill_up_rect().has_point(pos):
            var lv: int = int(skill_lv[sk_sel])
            var cost: int = 100 * lv
            if lv >= 10:
                ft("Đã đạt cấp tối đa", px - 30, py - 24, Color(1, 0.8, 0.4))
            elif not skill_unlocked(sk_sel):
                ft("Chiêu chưa mở khóa", px - 30, py - 24, Color(1, 0.6, 0.4))
            elif coins < cost:
                ft("Không đủ xu", px - 20, py - 24, Color(1, 0.6, 0.4))
            else:
                coins -= cost
                skill_lv[sk_sel] = lv + 1
                ft("%s lên cấp %d" % [SKILLS[sk_sel].name, lv + 1], px - 40, py - 24, Color(0.6, 1, 0.8))
    elif mtab == 3:
        for j in 3:
            if quest_tab_rect(j).has_point(pos):
                qtab = j
        var ql := quest_list()
        for n in ql.size():
            if quest_btn_rect(n).has_point(pos):
                claim_quest(ql[n])
    elif mtab == 5:
        for j in 4:
            if set_tab_rect(j).has_point(pos):
                set_tab = j
        var sl_list := set_sliders_for_tab()
        for n in sl_list.size():
            var sr := slider_rect(n).grow_individual(10, 12, 10, 12)
            if sr.has_point(pos):
                sdrag = n
                slider_set(sl_list[n], (pos.x - slider_rect(n).position.x) / slider_rect(n).size.x)
        if set_tab == 0 or set_tab == 2:
            if check_rect(0).has_point(pos):
                set_fps = not set_fps
            if check_rect(1).has_point(pos):
                set_dmg = not set_dmg
        var dr := Rect2(p.position.x + p.size.x - 330, p.position.y + p.size.y - 56, 140, 36)
        var sr2 := Rect2(p.position.x + p.size.x - 170, p.position.y + p.size.y - 56, 140, 36)
        if dr.has_point(pos):
            set_music = 0.7
            set_sfx = 0.8
            set_bright = 0.5
            set_fps = false
            set_dmg = true
        if sr2.has_point(pos):
            menu = false

func draw_menu() -> void:
    var p := panel_rect()
    var mpos := get_viewport().get_mouse_position()
    if mtab == 6:
        draw_rect(Rect2(0, 0, VW, VH), Color(0, 0, 0, 0.55))
        var er := Rect2(VW / 2.0 - 170, 190, 340, 210)
        draw_rect(er.grow(4), Color(0.02, 0.03, 0.06))
        draw_rect(er, UI_NAVY)
        draw_rect(er, UI_STEEL, false, 3.0)
        cloud(er.position + Vector2(12, 0), 1.0)
        txt("Thoát", Vector2(VW / 2.0, 222), 20, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, false, bold)
        txt("Bạn có chắc muốn thoát game?", Vector2(VW / 2.0, 262), 15, Color(0.9, 0.95, 1.0), HORIZONTAL_ALIGNMENT_CENTER)
        button(exit_ok_rect(), "Xác Nhận", true, 15)
        button(exit_no_rect(), "Hủy", false, 15)
        return
    draw_panel_frame(p, MENU_TABS[mtab])
    var ct: Dictionary = tiers[cur_idx]
    if mtab == 0:
        var L := Rect2(p.position.x + 18, p.position.y + 52, 236, 352)
        var R := Rect2(p.position.x + 270, p.position.y + 52, 432, 352)
        fancy_box(L)
        fancy_box(R)
        var pc := Vector2(L.position.x + 118, L.position.y + 190)
        draw_rect(Rect2(pc.x - 56, pc.y + 2, 112, 10), Color(0.2, 0.32, 0.5, 0.9))
        draw_rect(Rect2(pc.x - 44, pc.y - 2, 88, 6), Color(0.3, 0.45, 0.65, 0.9))
        var tex: Texture2D = pick("player_idle", int(tm * 5.0))
        var sz := tex.get_size() * 2.6
        draw_texture_rect(tex, Rect2(pc.x - sz.x / 2.0, pc.y + 4 - sz.y, sz.x, sz.y), false)
        var ty := L.position.y + 232
        txt("Tên: Tu Sĩ", Vector2(L.position.x + 16, ty), 14, Color.WHITE)
        txt("Cấp: Lv. %d" % (cur_idx + 1), Vector2(L.position.x + 16, ty + 20), 14, Color.WHITE)
        realm_label(L.position.x + 16, ty + 40)
        txt("Tu vi: %s / %s" % [fmt(pts), fmt(ct.end)], Vector2(L.position.x + 16, ty + 60), 13, Color(0.8, 0.9, 1))
        txt("Điểm cộng còn lại: %d" % free_pts, Vector2(R.position.x + 14, R.position.y + 30), 16, Color("ffd45a"))
        for i in 5:
            var ry := R.position.y + 46 + i * 52
            txt("%s: %d" % [STAT_NAMES[i], stats[STAT_NAMES[i]]], Vector2(R.position.x + 14, ry + 22), 16)
            txt(STAT_DESC[i], Vector2(R.position.x + 14, ry + 40), 11, Color(0.7, 0.75, 0.85))
            var rr := plus_rect(i)
            draw_rect(rr, Color("3a8a3a") if free_pts > 0 else Color(0.25, 0.25, 0.3))
            draw_rect(rr, Color.WHITE, false, 1.0)
            txt("+", rr.position + Vector2(22, 24), 20, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
        var sw: String = "sword" if cur_sel() != "csword" else "csword"
        txt("Sinh Lực %d    Linh Lực %d    Tấn Công %d" % [roundi(mhp), roundi(mqi), roundi(blade_dmg(sw))], Vector2(R.position.x + 14, R.position.y + 326), 13, Color(1, 0.85, 0.85))
        txt("Phòng Thủ %d    Tốc Độ %d" % [roundi(defense()), roundi(100.0 * mul("Agility", 0.02))], Vector2(R.position.x + 14, R.position.y + 344), 13, Color(0.85, 0.95, 1))
    elif mtab == 1:
        for j in 5:
            button(bag_cat_rect(j), BAG_CATS[j], bag_cat == j)
        button(bag_switch_rect(), "Pháp Bảo Không Gian" if not bag_store else "Về Túi Chứa Đồ", bag_store)
        var ids := bag_ids()
        var cap := 60
        txt("%s  (%d/%d ô)" % ["Pháp bảo không gian" if bag_store else "Túi chứa đồ", ids.size(), cap], Vector2(p.position.x + 24, p.position.y + 98), 14, Color("ffd45a"))
        var src: Dictionary = store if bag_store else inv
        for i in cap:
            var sr := slot_rect(i)
            draw_texture_rect(T.slot, sr, false)
            if i < ids.size():
                draw_icon(ids[i], Rect2(sr.position.x + 8, sr.position.y + 7, 36, 36))
                txt(str(src[ids[i]]), sr.position + Vector2(48, 47), 11, Color.WHITE, HORIZONTAL_ALIGNMENT_RIGHT, true)
                if sr.has_point(mpos):
                    draw_rect(sr, UI_CYAN, false, 2.0)
                    txt(ITEMS[ids[i]], Vector2(p.position.x + 24, p.position.y + p.size.y - 40), 15, Color.WHITE)
                    txt(ITEM_DESC.get(ids[i], ""), Vector2(p.position.x + 24, p.position.y + p.size.y - 20), 12, Color(0.8, 0.9, 1))
        draw_icon("coin", Rect2(p.position.x + p.size.x - 210, p.position.y + p.size.y - 46, 22, 22))
        txt(fmt(coins), Vector2(p.position.x + p.size.x - 182, p.position.y + p.size.y - 28), 16, COIN_COL, HORIZONTAL_ALIGNMENT_LEFT, true)
        txt("Chuột trái: chuyển 1 món | Chuột phải: dùng / hấp thu", Vector2(p.position.x + p.size.x - 20, p.position.y + p.size.y - 6), 10, Color(1, 1, 1, 0.5), HORIZONTAL_ALIGNMENT_RIGHT)
    elif mtab == 2:
        for j in 3:
            button(skill_tab_rect(j), SKILL_TABS[j], sk_tab == j, 14)
        var lst := skills_in_tab(sk_tab)
        for n in 6:
            var r := skill_slot_rect(n)
            if n < lst.size():
                var si: int = lst[n]
                draw_skill_icon(si, r, not skill_unlocked(si))
                if si == sk_sel:
                    draw_rect(r.grow(3), UI_CYAN, false, 3.0)
                txt("Lv.%d" % int(skill_lv[si]), Vector2(r.position.x + 50, r.position.y + 94), 12, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, true)
            else:
                draw_rect(r, Color(0.05, 0.08, 0.14))
                draw_rect(r, Color(0.3, 0.38, 0.5), false, 1.0)
                draw_rect(Rect2(r.position.x + 38, r.position.y + 46, 24, 20), Color(0.5, 0.52, 0.58))
                draw_arc(r.position + Vector2(50, 46), 9.0, PI, TAU, 10, Color(0.5, 0.52, 0.58), 3.0)
        if not lst.has(sk_sel) and lst.size() > 0:
            sk_sel = lst[0]
        if lst.has(sk_sel):
            var s: Dictionary = SKILLS[sk_sel]
            var dx0 := p.position.x + 190
            var dy0 := p.position.y + 300
            txt(str(s.name), Vector2(dx0, dy0), 18, Color(s.col), HORIZONTAL_ALIGNMENT_LEFT, false, bold)
            var kn: String = OS.get_keycode_string(int(s.key))
            txt("Cấp: %d/10   Phím: [%s]   MP: %d   Hồi chiêu: %.1fs" % [int(skill_lv[sk_sel]), kn, roundi(float(s.mp)), float(s.cd)], Vector2(dx0, dy0 + 22), 12, Color(0.8, 0.9, 1))
            var yy := dy0 + 42.0
            for ln in wrap_text(str(s.desc), 330.0, 12):
                txt(str(ln), Vector2(dx0, yy), 12, Color(0.85, 0.88, 0.95))
                yy += 16.0
            if cur_idx < int(s.req):
                txt("Mở khóa khi đạt cảnh giới cao hơn", Vector2(dx0, yy + 2), 12, Color(1, 0.6, 0.4))
            elif int(s.w) == 2 and not skill_unlocked(sk_sel):
                txt("Cần sở hữu Kiếm Đồng Xu", Vector2(dx0, yy + 2), 12, Color(1, 0.6, 0.4))
            var lv: int = int(skill_lv[sk_sel])
            button(skill_up_rect(), "Tăng Cấp  %d xu" % (100 * lv) if lv < 10 else "Cấp tối đa", true, 14, lv < 10)
        draw_icon("coin", Rect2(p.position.x + 24, p.position.y + p.size.y - 40, 20, 20))
        txt(fmt(coins), Vector2(p.position.x + 50, p.position.y + p.size.y - 24), 15, COIN_COL, HORIZONTAL_ALIGNMENT_LEFT, true)
    elif mtab == 3:
        for j in 3:
            button(quest_tab_rect(j), ["Chính Tuyến", "Phụ Tuyến", "Hằng Ngày"][j], qtab == j)
        var ql := quest_list()
        for n in ql.size():
            var q: Dictionary = ql[n]
            var qy := p.position.y + 104 + n * 96
            fancy_box(Rect2(p.position.x + 20, qy, p.size.x - 40, 86))
            draw_colored_polygon(PackedVector2Array([Vector2(p.position.x + 34, qy + 22), Vector2(p.position.x + 42, qy + 14), Vector2(p.position.x + 50, qy + 22), Vector2(p.position.x + 42, qy + 30)]), Color("ffb02a"))
            txt(str(q.name), Vector2(p.position.x + 60, qy + 28), 16, Color("ffd45a"))
            var prog: int = mini(int(quest_prog.get(q.key, 0)), int(q.goal))
            txt("- %s (%d/%d)" % [q.desc, prog, int(q.goal)], Vector2(p.position.x + 60, qy + 48), 13, Color.WHITE)
            var rx := p.position.x + 60
            txt("Thưởng:", Vector2(rx, qy + 72), 12, Color(0.8, 0.85, 0.95))
            rx += 62
            txt("%s tu vi" % fmt(int(q.xp)), Vector2(rx, qy + 72), 12, Color(0.55, 0.8, 1.0))
            rx += 90
            draw_icon("coin", Rect2(rx, qy + 60, 16, 16))
            txt("%s" % fmt(int(q.coin)), Vector2(rx + 20, qy + 72), 12, COIN_COL)
            rx += 80
            if str(q.item) != "":
                draw_icon(str(q.item), Rect2(rx, qy + 58, 18, 18))
                txt("x%d" % int(q.n), Vector2(rx + 22, qy + 72), 12, Color.WHITE)
            var done: bool = quest_done.has(q.id)
            var ready: bool = prog >= int(q.goal) and not done
            button(quest_btn_rect(n), "Đã nhận" if done else ("Nhận Thưởng" if ready else "Chưa hoàn thành"), ready, 13, ready)
        if ql.is_empty():
            txt("Chưa có nhiệm vụ", Vector2(p.position.x + p.size.x / 2.0, p.position.y + 200), 16, Color(1, 1, 1, 0.6), HORIZONTAL_ALIGNMENT_CENTER)
    elif mtab == 4:
        var mo := Vector2(p.position.x + 60, p.position.y + 62)
        draw_minimap(mo, 200, 112, 3.0)
        draw_rect(Rect2(mo.x, mo.y, 600, 336), Color("c8a050"), false, 3.0)
        txt("Thôn Thanh Vân", Vector2(p.position.x + p.size.x / 2.0, p.position.y + 82), 14, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, true)
        txt("Trắng: Bạn    Cam: Sói Đỏ    Đỏ nhấp nháy: Đan Dương Tử", Vector2(p.position.x + p.size.x / 2.0, p.position.y + p.size.y - 10), 12, Color(0.85, 0.9, 1), HORIZONTAL_ALIGNMENT_CENTER)
    elif mtab == 5:
        var names := ["Hệ Thống", "Âm Thanh", "Hình Ảnh", "Điều Khiển"]
        for j in 4:
            button(set_tab_rect(j), names[j], set_tab == j, 14)
        var labels := ["Nhạc Nền", "Hiệu Ứng", "Độ Sáng"]
        var sl_list := set_sliders_for_tab()
        for n in sl_list.size():
            var sr := slider_rect(n)
            txt(labels[sl_list[n]], Vector2(p.position.x + 190, sr.position.y + 13), 15)
            draw_rect(sr, Color(0.1, 0.14, 0.22))
            draw_rect(sr, Color(0.4, 0.5, 0.65), false, 1.0)
            draw_rect(Rect2(sr.position.x, sr.position.y, sr.size.x * slider_val(sl_list[n]), sr.size.y), Color(0.3, 0.6, 0.95))
            draw_circle(Vector2(sr.position.x + sr.size.x * slider_val(sl_list[n]), sr.position.y + 7), 9.0, Color.WHITE)
        if set_tab == 0 or set_tab == 2:
            var cl := ["Hiển Thị FPS", "Hiển Thị Damage"]
            var cv := [set_fps, set_dmg]
            for n in 2:
                var cr := check_rect(n)
                draw_rect(cr, Color(0.1, 0.14, 0.22))
                draw_rect(cr, Color(0.5, 0.6, 0.75), false, 2.0)
                if cv[n]:
                    draw_line(cr.position + Vector2(5, 13), cr.position + Vector2(11, 20), UI_CYAN, 3.0)
                    draw_line(cr.position + Vector2(11, 20), cr.position + Vector2(21, 6), UI_CYAN, 3.0)
                txt(cl[n], Vector2(cr.position.x + 38, cr.position.y + 19), 15)
        if set_tab == 3:
            var help := ["A/D hoặc ←/→: di chuyển", "W / Space / ↑: nhảy", "Chuột trái: đánh / đào / hái", "Chuột phải: đặt khối / trồng / dùng", "Q: lướt   U: tu luyện   F: uống đan   E: lò luyện đan", "R T G: chiêu kiếm   Z X Y: chiêu Kiếm Đồng Xu", "C V: Linh Thuật   B: Kim Thân Hộ Thể", "Tab/M: menu   I: túi   K: kỹ năng   J: nhiệm vụ"]
            for n in help.size():
                txt(help[n], Vector2(p.position.x + 190, p.position.y + 100 + n * 30), 14, Color(0.9, 0.95, 1))
        button(Rect2(p.position.x + p.size.x - 330, p.position.y + p.size.y - 56, 140, 36), "Mặc Định", false)
        button(Rect2(p.position.x + p.size.x - 170, p.position.y + p.size.y - 56, 140, 36), "Lưu", true)

# ---------- lò luyện đan / chế tạo / cửa hàng ----------
func alc_rect() -> Rect2:
    return Rect2(140, 60, 680, 420)

func alc_tab_rect(j: int) -> Rect2:
    var a := alc_rect()
    return Rect2(a.position.x + 250 + j * 134, a.position.y + 46, 128, 28)

func alc_list() -> Array:
    if atab == 0:
        return RECIPES
    if atab == 1:
        return FORGE_LIST
    return SHOP_LIST

func recipe_rect(i: int) -> Rect2:
    var a := alc_rect()
    return Rect2(a.position.x + 250, a.position.y + 84 + i * 66, 400, 58)

func craft_rect() -> Rect2:
    var a := alc_rect()
    return Rect2(a.position.x + 470, a.position.y + a.size.y - 64, 180, 42)

func have_of(k: String) -> int:
    if k == "coin":
        return coins
    return int(inv[k])

func start_craft() -> void:
    var lst := alc_list()
    if alc_sel >= lst.size():
        alc_sel = 0
    var r: Dictionary = lst[alc_sel]
    if atab == 2:
        var price: int = int(r.price)
        if coins < price:
            ft("Không đủ xu", px, py - 30, Color(1, 0.4, 0.4))
            return
        coins -= price
        inv[r.id] += 1
        ft("Đã mua %s" % ITEMS[r.id], px, py - 30, COIN_COL)
        return
    if craft_t > 0:
        return
    for k in r.need:
        if have_of(k) < int(r.need[k]):
            ft("Thiếu nguyên liệu", px, py - 30, Color(1, 0.4, 0.4))
            return
    for k in r.need:
        if k == "coin":
            coins -= int(r.need[k])
        else:
            inv[k] -= int(r.need[k])
    craft_dur = 3.0 if atab == 0 else 5.0
    craft_t = craft_dur
    craft_id = r.id

func draw_alchemy() -> void:
    var a := alc_rect()
    draw_rect(Rect2(0, 0, VW, VH), Color(0, 0, 0, 0.5))
    draw_rect(a.grow(4), Color(0.02, 0.02, 0.05))
    draw_rect(a, Color(0.09, 0.06, 0.13, 0.97))
    draw_rect(a, Color("b58cff"), false, 2.0)
    cloud(a.position + Vector2(14, 0), 1.0)
    txt("Lò Luyện Đan", Vector2(a.position.x + a.size.x / 2.0, a.position.y + 34), 22, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
    for j in 3:
        button(alc_tab_rect(j), ALC_TABS[j], atab == j)
    var pc3 := a.position + Vector2(125, 230)
    draw_lo(pc3.x, pc3.y + 80, 1.9)
    var lst := alc_list()
    if alc_sel >= lst.size():
        alc_sel = 0
    for i in lst.size():
        var rr := recipe_rect(i)
        var r: Dictionary = lst[i]
        draw_rect(rr, Color(0.22, 0.14, 0.34) if i == alc_sel else Color(0.14, 0.11, 0.2))
        draw_rect(rr, Color("b58cff") if i == alc_sel else Color("555566"), false, 1.5)
        draw_icon(r.id, Rect2(rr.position.x + 8, rr.position.y + 8, 42, 42))
        txt(str(r.name), rr.position + Vector2(62, 24), 16)
        txt(str(r.desc), rr.position + Vector2(62, 44), 12, Color(0.75, 0.8, 0.9))
    var sr: Dictionary = lst[alc_sel]
    if atab == 2:
        txt("Giá:", Vector2(a.position.x + 250, a.position.y + 300), 14, Color("ffd45a"))
        draw_icon("coin", Rect2(a.position.x + 290, a.position.y + 284, 24, 24))
        txt("%s xu" % fmt(int(sr.price)), Vector2(a.position.x + 320, a.position.y + 302), 16, Color("7cff7c") if coins >= int(sr.price) else Color("ff7070"), HORIZONTAL_ALIGNMENT_LEFT, true)
        txt("Bạn có: %s xu" % fmt(coins), Vector2(a.position.x + 250, a.position.y + 330), 13, COIN_COL)
    else:
        txt("Nguyên liệu:", Vector2(a.position.x + 250, a.position.y + 290), 14, Color("ffd45a"))
        var ox := a.position.x + 250
        for k in sr.need:
            draw_icon(k, Rect2(ox, a.position.y + 300, 32, 32))
            var have: int = have_of(k)
            var nd: int = sr.need[k]
            txt("%d/%d" % [have, nd], Vector2(ox + 36, a.position.y + 322), 14, Color("7cff7c") if have >= nd else Color("ff7070"), HORIZONTAL_ALIGNMENT_LEFT, true)
            ox += 100.0
    if craft_t > 0:
        bar(a.position.x + 250, a.position.y + a.size.y - 54, 200, 16, 1.0 - craft_t / craft_dur, Color("b070ff"), "Đang luyện...")
    var cr := craft_rect()
    draw_rect(cr, Color("6a3fc0") if craft_t <= 0 else Color(0.25, 0.2, 0.3))
    draw_rect(cr, Color.WHITE, false, 1.5)
    var lab: Array[String] = ["Luyện Đan [Enter]", "Chế Tạo [Enter]", "Mua [Enter]"]
    txt(lab[atab], cr.position + Vector2(cr.size.x / 2.0, 27), 16, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
    txt("[E/Esc] Đóng  |  Lên/Xuống: chọn  |  Trái/Phải: đổi tab", Vector2(a.position.x + a.size.x / 2.0, a.position.y + a.size.y - 10), 11, Color(1, 1, 1, 0.55), HORIZONTAL_ALIGNMENT_CENTER)

# ===================== v3: vòng lặp chính =====================
func init_extras() -> void:
    boss_spawn()
    rw_timer = 8.0

func step_mob(m: Dictionary, dt: float) -> void:
    var ox: float = m.x
    m.x += m.vx * dt
    m.blocked = false
    if box_hit(m.x, m.y, m.w, m.h):
        m.x = ox
        m.blocked = true
    var oy: float = m.y
    m.y += m.vy * dt
    m.on = false
    if box_hit(m.x, m.y, m.w, m.h):
        m.y = oy
        if m.vy > 0:
            m.on = true
        m.vy = 0.0

func kill_mob(m: Dictionary) -> void:
    if m.get("dead", false):
        return
    m.dead = true
    var cx: float = m.x + m.w / 2.0
    if m.kind == "rw":
        gain_xp(1000.0)
        var c1: int = randi_range(30, 80)
        coins += c1
        ft("+1000 tu vi  +%d xu" % c1, cx - 40.0, m.y - 30.0, Color(0.5, 0.9, 1))
        if randf() < 0.7:
            spawn_drop("ore2", cx, m.y)
        add_burst(Vector2(cx, m.y + m.h / 2.0), 24, Color(0.9, 0.25, 0.2), 220.0, 0.7, 4.0)
        qev("rwolf")
        return
    gain_xp(25.0)
    if randf() < 0.5:
        spawn_drop("ore", cx, m.y)
    if randf() < 0.6:
        var c2: int = randi_range(3, 12)
        coins += c2
        ft("+%d xu" % c2, cx - 10.0, m.y - 20.0, COIN_COL)
    qev("wolf")
    var d: Dictionary = dens[int(m.den)]
    d.alive -= 1
    if d.alive <= 0:
        d.timer = 60.0

func unarmed(pcx: float, pcy: float, mw: Vector2) -> void:
    cd = 0.4
    swing = 0.3
    atk_kind = 1 - atk_kind
    face = 1 if mw.x > pcx else -1
    var bx: float = pcx if face > 0 else pcx - 40.0
    hit_rect(Rect2(bx, pcy - 36.0, 40.0, 72.0), 6.0 * mul("Melee", 0.05), face * 200.0)

func _input(e: InputEvent) -> void:
    if e is InputEventMouseButton:
        if not e.pressed:
            if e.button_index == MOUSE_BUTTON_LEFT:
                sdrag = -1
            return
        var pos := get_viewport().get_mouse_position()
        if alc:
            if e.button_index == MOUSE_BUTTON_LEFT:
                var lst := alc_list()
                for i in lst.size():
                    if recipe_rect(i).has_point(pos):
                        alc_sel = i
                for j in 3:
                    if alc_tab_rect(j).has_point(pos):
                        atab = j
                        alc_sel = 0
                if craft_rect().has_point(pos):
                    start_craft()
                if not alc_rect().has_point(pos):
                    alc = false
            return
        if menu:
            menu_click(pos, e.button_index)
            return
        if e.button_index == MOUSE_BUTTON_LEFT:
            var handled := false
            for i in 7:
                if tab_btn(i).has_point(pos):
                    open_tab(i)
                    handled = true
            for i in 8:
                if hot_rect(i).has_point(pos):
                    handled = true
                    if i < hot.size():
                        sl = i
            if not handled and not ui_hit(pos):
                ld = true
        elif e.button_index == MOUSE_BUTTON_WHEEL_DOWN:
            sl = (sl + 1) % maxi(hot.size(), 1)
        elif e.button_index == MOUSE_BUTTON_WHEEL_UP:
            sl = (sl + maxi(hot.size(), 1) - 1) % maxi(hot.size(), 1)
    elif e is InputEventKey and e.pressed :
        var kc: int = e.keycode
        if cmd_open:
            if kc == KEY_ESCAPE:
                cmd_open = false
                cmd_text = ""
            elif kc == KEY_ENTER or kc == KEY_KP_ENTER:
                run_cmd(cmd_text)
                cmd_open = false
                cmd_text = ""
            elif kc == KEY_BACKSPACE:
                if cmd_text.length() > 0:
                    cmd_text = cmd_text.substr(0, cmd_text.length() - 1)
            elif e.unicode >= 32:
                cmd_text += char(e.unicode)
            return
        if e.echo:
            return
        if kc == KEY_SLASH and not menu and not alc:
            cmd_open = true
            cmd_text = "/"
            return
        if not menu and not alc:
            for i in SKILLS.size():
                if kc == int(SKILLS[i].key):
                    cast_skill(i)
                    return
        if kc >= KEY_1 and kc <= KEY_9:
            if kc - KEY_1 < hot.size():
                sl = kc - KEY_1
        elif kc == KEY_TAB or kc == KEY_M:
            if menu:
                menu = false
            else:
                menu = true
            alc = false
        elif kc == KEY_I:
            open_tab(1)
        elif kc == KEY_K:
            open_tab(2)
        elif kc == KEY_J:
            open_tab(3)
        elif kc == KEY_E:
            alc = near_pot() and not alc
            menu = false
        elif kc == KEY_F:
            use_pill()
        elif kc == KEY_Q:
            dash()
        elif kc == KEY_U:
            toggle_meditate()
        elif kc == KEY_ESCAPE:
            alc = false
            menu = false
        elif alc and (kc == KEY_ENTER or kc == KEY_KP_ENTER):
            start_craft()
        elif alc and kc == KEY_UP:
            var n1 := alc_list().size()
            alc_sel = (alc_sel + n1 - 1) % n1
        elif alc and kc == KEY_DOWN:
            var n2 := alc_list().size()
            alc_sel = (alc_sel + 1) % n2
        elif alc and kc == KEY_LEFT:
            atab = (atab + 2) % 3
            alc_sel = 0
        elif alc and kc == KEY_RIGHT:
            atab = (atab + 1) % 3
            alc_sel = 0

func _process(dt: float) -> void:
    dt = minf(dt, 0.033)
    tm += dt
    mobs = mobs.filter(func(m): return not m.get("dead", false))
    rebuild_hot()
    dash_cd -= dt
    shake = maxf(0.0, shake - dt * 1.5)
    shield_t = maxf(0.0, shield_t - dt)
    for i in skill_cd.size():
        skill_cd[i] = maxf(0.0, float(skill_cd[i]) - dt)
    if craft_t > 0:
        craft_t -= dt
        if craft_t <= 0:
            inv[craft_id] += 1
            ft("+1 " + ITEMS[craft_id], px, py - 30, Color(0.85, 0.66, 1))
    var mpos := get_viewport().get_mouse_position()
    var mw := mpos + cam
    var ui_over := menu or alc or cmd_open or ui_hit(mpos)
    var left := Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and not ui_over
    var right := Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) and not ui_over
    if sdrag >= 0:
        if menu and mtab == 5 and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
            var sl_list := set_sliders_for_tab()
            if sdrag < sl_list.size():
                var sr := slider_rect(sdrag)
                slider_set(sl_list[sdrag], (mpos.x - sr.position.x) / sr.size.x)
        else:
            sdrag = -1
    var dir := 0 if cmd_open else (int(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)) - int(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)))
    mdir = dir
    if dir != 0:
        face = dir
    kb *= maxf(0.0, 1.0 - 8.0 * dt)
    vx = dir * 165.0 * mul("Agility", 0.02) + kb
    if not cmd_open and (Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_SPACE) or Input.is_key_pressed(KEY_UP)) and on:
        vy = -430.0
    vy = minf(vy + 1300.0 * dt, 900.0)
    if dash_t > 0:
        dash_t -= dt
        vx = face * 600.0
        vy = 0.0
    step(dt)
    update_med(dt, dir)
    cd -= dt
    swing -= dt
    pc -= dt
    hurt -= dt
    qi = minf(mqi, qi + 4.0 * dt)
    if hurt < 0:
        hp = minf(mhp, hp + dt)
    var tx := floori(mw.x / TS)
    var ty := floori(mw.y / TS)
    var pcx := px + PW / 2
    var pcy := py + PH / 2
    var k := ty * W + tx
    var sel := cur_sel()
    var armed: bool = sel == "sword" or sel == "csword"
    var in_r := Vector2(tx * TS + 16 - pcx, ty * TS + 16 - pcy).length() <= 5.5 * TS and tx >= 0 and tx < W and ty >= 0 and ty < H
    if ld:
        ld = false
        meditating = false
        if plants.has(k) and plants[k].t >= 20 and in_r:
            var pl: Dictionary = plants[k]
            plants.erase(k)
            var gn := 2 if pl.k == 2 else 1
            inv.herb += gn
            qev("herb")
            gain_xp(3.0)
            ft("+%d Linh Thảo" % gn, tx * TS, ty * TS - 10, Color(0.6, 1, 0.6))
            if hh(tx, ty + pts) < 0.4:
                inv.seed += 1
                ft("+1 Hạt giống", tx * TS, ty * TS - 26, Color(0.8, 1, 0.6))
        elif armed and cd <= 0:
            if qi < 3:
                ft("Hết MP", px, py - 20, Color(0.4, 0.7, 1))
            else:
                qi -= 3
                cd = 0.35
                swing = 0.3
                face = 1 if mw.x > pcx else -1
                var reach := 64.0 if sel == "csword" else 52.0
                var bx: float = pcx if face > 0 else pcx - reach
                var nh := hit_rect(Rect2(bx, pcy - 36.0, reach, 72.0), blade_dmg(sel), face * 260.0)
                if sel == "csword" and nh > 0 and randf() < 0.12:
                    var cc := randi_range(1, 3)
                    coins += cc
                    ft("+%d xu" % cc, px, py - 30, COIN_COL)
        elif not armed and cd <= 0 and not (sel == "pick" and in_r and map[k] > 0):
            unarmed(pcx, pcy, mw)
    digging = false
    if left and sel == "pick" and in_r and map[k] > 0 and ty < H - 1:
        digging = true
        if dig_x != tx or dig_y != ty:
            dig_x = tx
            dig_y = ty
            dig_p = 0.0
        dig_p += dt
        var t: int = map[k]
        var nd: float = (0.3 if t < 3 else (0.55 if t <= 4 else (0.8 if t == 5 else 1.1))) / mul("Melee", 0.05)
        if dig_p >= nd:
            map[k] = 0
            dig_p = 0.0
            if t < 3:
                inv.dirt += 1
            elif t == 3:
                inv.stone += 1
            else:
                spawn_drop(ORE_KEYS[t - 4], tx * TS + 16.0, ty * TS + 16.0)
                ft("Quặng vỡ!", tx * TS, ty * TS - 10, ORE_COLS[t - 4])
            plants.erase(k - W)
    else:
        dig_p = 0.0
        if left and sel == "pick":
            digging = chop_tree(mw, dt)
    if right and pc <= 0:
        pc = 0.18
        if sel == "pill":
            use_pill()
            pc = 0.5
        elif sel == "pot":
            if near_pot():
                alc = true
            pc = 0.5
        elif in_r and map[k] == 0 and not plants.has(k):
            if sel == "seed" and inv.seed > 0 and k + W < W * H and map[k + W] == 2:
                plants[k] = {"t": 0.0, "k": int(hh(tx, ty) * 3.0)}
                inv.seed -= 1
            elif (sel == "dirt" or sel == "stone") and inv[sel] > 0:
                var ov := px < tx * TS + TS and px + PW > tx * TS and py < ty * TS + TS and py + PH > ty * TS
                if not ov and (solid(tx - 1, ty) or solid(tx + 1, ty) or solid(tx, ty - 1) or solid(tx, ty + 1)):
                    map[k] = 1 if sel == "dirt" else 3
                    inv[sel] -= 1
    for pl in plants.values():
        if pl.t < 30.0:
            pl.t += dt
    update_dens(dt)
    update_drops(dt, pcx, pcy)
    for m in mobs:
        if m.get("dead", false):
            continue
        if m.kind == "rw":
            ai_rwolf(m, dt, pcx, pcy)
            continue
        var dx: float = pcx - (m.x + m.w / 2)
        var dy: float = pcy - (m.y + m.h / 2)
        m.vy = minf(m.vy + 1300.0 * dt, 900.0)
        var dm := 0
        if absf(dx) < 16 * TS and absf(dy) < 10 * TS and absf(dx) > 14.0:
            dm = 1 if dx > 0 else -1
            m.face = dm
        m.kb *= maxf(0.0, 1.0 - 6.0 * dt)
        m.vx = dm * 75.0 + m.kb
        step_mob(m, dt)
        if m.blocked and m.on and dm != 0:
            m.vy = -380.0
        m.atk = maxf(0.0, m.atk - dt)
        m.cool -= dt
        if absf(dx) < 46 and absf(dy) < 30 and m.atk <= 0 and m.cool <= 0:
            m.atk = 0.45
            m.cool = 1.3
        if hurt <= 0 and px < m.x + m.w and px + PW > m.x and py < m.y + m.h and py + PH > m.y:
            hurt_player(10.0, (1.0 if pcx > m.x + m.w / 2 else -1.0) * 300.0, 1.0)
    update_boss(dt)
    update_tents(dt)
    update_projs(dt)
    update_effs(dt)
    update_parts(dt)
    update_rw_spawn(dt)
    if hp <= 0:
        hp = mhp
        px = 40.0 * TS
        py = (surf[40] - 3) * TS
        vy = 0.0
        shield_t = 0.0
        projs = projs.filter(func(p): return not p.host)
        tents.clear()
        ft("Hồi sinh", px, py - 20)
    for i in range(fx.size() - 1, -1, -1):
        fx[i].t -= dt
        fx[i].y -= 25.0 * dt
        if fx[i].t <= 0:
            fx.remove_at(i)
    if alc and not near_pot():
        alc = false
    queue_redraw()

func _draw() -> void:
    cam = Vector2(clampf(px + PW / 2 - VW / 2, 0.0, W * TS - VW), clampf(py + PH / 2 - VH / 2, 0.0, H * TS - VH))
    if shake > 0.0:
        cam += Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * minf(shake, 1.0) * 8.0
    var d := clampf((cam.y + VH / 2 - 30 * TS) / (12 * TS), 0.0, 1.0)
    var light := 0.5 + 0.5 * cos(tm / DAY * TAU)
    draw_rect(Rect2(0, 0, VW, VH), Color("05080c"))
    # Background ngày và đêm
    var day_alpha := (1.0 - d) * light
    var night_alpha := (1.0 - d) * (1.0 - light)
    bg_draw(T.day, 0.15, day_alpha)
    bg_draw(T.night, 0.15, night_alpha)
    # Background hang động khi xuống sâu
    bg_draw(T.cave, 0.2, d)
    var x0 := floori(cam.x / TS)
    var y0 := floori(cam.y / TS)
    for y in range(y0, mini(y0 + 18, H)):
        for x in range(x0, mini(x0 + 31, W)):
            var t: int = map[y * W + x]
            var s := Vector2(x * TS, y * TS) - cam
            if t > 0:
                var im: Texture2D = T.grass if t == 2 else (T.dirt if t == 1 else (T.stone if t == 3 else T["ore%d" % t]))
                draw_texture_rect(im, Rect2(s.round(), Vector2(TS, TS)), false)
    for dc in decos:
        var sx: float = dc.x - cam.x
        if sx > -160.0 and sx < VW + 160.0 and not dc.get("cut", false):
            if dc.has("sh") and tm - dc.sh < 0.15:
                sx += sin(tm * 70.0) * 2.0
            spr(dc.tex, sx, dc.y - cam.y, 1)
    for dn in dens:
        var dsx: float = dn.cx * TS - cam.x
        if dsx > -100.0 and dsx < VW + 100.0:
            var lab := "Lãnh địa Sói %d/5" % dn.alive
            if dn.timer > 0:
                lab = "Sói hồi sinh sau %d:%02d" % [floori(dn.timer / 60.0), floori(dn.timer) % 60]
            txt(lab, Vector2(dsx, surf[int(dn.cx)] * TS - 150 - cam.y), 14, Color(1, 0.6, 0.5), HORIZONTAL_ALIGNMENT_CENTER, true)
    for dp in drops:
        var bob: float = sin(tm * 4.0 + dp.x) * 2.0
        if dp.id == "csword":
            draw_icon_fit(T["drop_csword"], Rect2(dp.x - cam.x - 26, dp.y - cam.y - 32 + bob, 52, 32))
        else:
            draw_icon(dp.id, Rect2(dp.x - cam.x - 9, dp.y - cam.y - 18 + bob, 18, 18))
    for y in range(y0, mini(y0 + 18, H)):
        for x in range(x0, mini(x0 + 31, W)):
            var k := y * W + x
            if plants.has(k):
                draw_plant(x, y, plants[k])
    draw_pot()
    for m in mobs:
        if m.get("dead", false):
            continue
        if m.kind == "rw":
            draw_rwolf(m)
        else:
            draw_wolf(m)
    draw_tents()
    draw_boss()
    draw_player()
    draw_swing_arc()
    draw_shield()
    var mt := get_viewport().get_mouse_position() + cam
    var tx := floori(mt.x / TS)
    var ty := floori(mt.y / TS)
    if not menu and Vector2(tx * TS + 16 - px - PW / 2, ty * TS + 16 - py - PH / 2).length() <= 5.5 * TS:
        draw_rect(Rect2(tx * TS - cam.x + 1, ty * TS - cam.y + 1, TS - 2, TS - 2), Color(1, 1, 1, 0.6), false, 2.0)
        if dig_p > 0 and dig_x == tx and dig_y == ty:
            draw_rect(Rect2(tx * TS - cam.x, ty * TS - cam.y, TS, TS), Color(0, 0, 0, clampf(dig_p / 0.5, 0.0, 0.6)))
    var dark := maxf((1.0 - light) * 0.6, d * 0.6)
    dark = clampf(dark * (1.0 + (0.5 - set_bright) * 1.2), 0.0, 0.9)
    var pc2 := Vector2(px - cam.x + PW / 2, py - cam.y + PH / 2)
    var R := 190.0
    var dcol := Color(0.016, 0.03, 0.09, dark)
    draw_texture_rect(glow, Rect2(pc2 - Vector2(R, R), Vector2(R, R) * 2.0), false, Color(1, 1, 1, dark))
    draw_rect(Rect2(0, 0, VW, pc2.y - R), dcol)
    draw_rect(Rect2(0, pc2.y + R, VW, VH - pc2.y - R), dcol)
    draw_rect(Rect2(0, pc2.y - R, pc2.x - R, R * 2.0), dcol)
    draw_rect(Rect2(pc2.x + R, pc2.y - R, VW - pc2.x - R, R * 2.0), dcol)
    draw_parts()
    draw_effs()
    for p in projs:
        draw_proj(p)
    draw_boss_fx()
    draw_lbolts()
    for f in fx:
        txt(f.s, Vector2(f.x, f.y) - cam, 15, Color(f.c, clampf(f.t, 0.0, 1.0)), HORIZONTAL_ALIGNMENT_LEFT, true)
    draw_hud()
    if alc:
        draw_alchemy()
    if menu:
        draw_menu()
    if cmd_open:
        draw_cmd()
func run_cmd(raw: String) -> void:
    var parts_cmd := raw.strip_edges().split(" ", false)
    if parts_cmd.is_empty():
        return
    var cmd := parts_cmd[0].to_lower()
    match cmd:
        "/give":
            if parts_cmd.size() >= 2:
                var id := parts_cmd[1]
                var n := int(parts_cmd[2]) if parts_cmd.size() >= 3 else 1
                if inv.has(id):
                    inv[id] += maxi(n, 1)
                    ft("+%d %s" % [maxi(n, 1), ITEMS[id]], px, py - 30, COIN_COL)
                else:
                    ft("Sai mã vật phẩm!", px, py - 30, Color(1, 0.4, 0.4))
        "/coin":
            var c := int(parts_cmd[1]) if parts_cmd.size() >= 2 else 10000
            coins += c
            ft("+%s xu" % fmt(c), px, py - 30, COIN_COL)
        "/tuvi":
            var xp := float(parts_cmd[1]) if parts_cmd.size() >= 2 else 50000.0
            gain_xp(xp)
        "/heal":
            hp = mhp
            qi = mqi
            ft("Đã hồi đầy HP & MP", px, py - 30, Color(0.5, 1, 0.7))
        "/all":
            for id in inv:
                inv[id] = maxi(int(inv[id]), 10)
            coins += 99999
            ft("Đã mở khóa toàn bộ vật phẩm!", px, py - 30, COIN_COL)
        _:
            ft("Lệnh không hợp lệ", px, py - 30, Color(1, 0.4, 0.4))

func draw_cmd() -> void:
    var r := Rect2(14, VH - 108, 420, 32)
    draw_rect(r, Color(0.03, 0.05, 0.1, 0.88))
    draw_rect(r, UI_CYAN, false, 2.0)
    var cursor := "|" if int(tm * 3.0) % 2 == 0 else ""
    txt(cmd_text + cursor, Vector2(r.position.x + 10, r.position.y + 22), 15, Color.WHITE, HORIZONTAL_ALIGNMENT_LEFT, true)
    txt("Enter: gửi | Esc: đóng | VD: /give csword, /coin 9999, /tuvi 50000", Vector2(r.position.x, r.position.y - 6), 11, Color(0.8, 0.9, 1.0), HORIZONTAL_ALIGNMENT_LEFT, true)


# ===================== Lôi Điện Thuật (sét đánh + phá địa hình) =====================
func carve_cell(x: int, y: int) -> void:
    if x < 1 or x >= W - 1 or y < 0 or y >= H - 1:
        return
    var k := y * W + x
    plants.erase(k)
    plants.erase(k - W)
    var t: int = map[k]
    if t <= 0:
        return
    if t >= 4:
        spawn_drop(ORE_KEYS[t - 4], x * TS + 16.0, y * TS + 16.0)
    map[k] = 0
    if randf() < 0.35:
        var c := Color(0.55, 0.4, 0.3) if t < 3 else Color(0.5, 0.52, 0.58)
        add_part(Vector2(x * TS + 16.0, y * TS + 16.0), Vector2(randf_range(-120.0, 120.0), randf_range(-260.0, -60.0)), randf_range(0.6, 1.2), c, 4.0, 600.0)

func lightning_terrain(ip: Vector2, under: bool) -> void:
    var c := ip / TS
    var cx := floori(c.x)
    var cy := floori(c.y)
    if under:
        # trong lòng đất: hình tròn đường kính 10 ô
        for yy in range(cy - 6, cy + 7):
            for xx in range(cx - 6, cx + 7):
                if Vector2(xx + 0.5, yy + 0.5).distance_to(c) <= LB_UNDER_RADIUS:
                    carve_cell(xx, yy)
    else:
        # trên mặt đất: vệt lõm hình lòng chảo (phá cả đá, cỏ, đất, quặng ở mặt)
        for xx in range(cx - 7, cx + 8):
            if xx < 1 or xx >= W - 1:
                continue
            var u: float = (xx + 0.5 - c.x) / LB_CRATER_HALF
            if absf(u) >= 1.0:
                continue
            var dep := roundi(LB_CRATER_DEPTH * (1.0 - u * u))
            var top: int = surf[xx]
            for yy in range(top - 1, top + dep):
                carve_cell(xx, yy)
            surf[xx] = mini(top + dep, H - 2)
    # phá cây và đá (decos) trong vùng nổ
    for d in decos:
        if d.get("cut", false):
            continue
        var inside := false
        if under:
            inside = Vector2(d.x, d.y).distance_to(ip) <= (LB_UNDER_RADIUS + 0.5) * TS
        else:
            inside = absf(d.x - ip.x) <= (LB_CRATER_HALF + 1.0) * TS
        if not inside:
            continue
        d.cut = true
        if d.kind == "tree":
            for i in 2:
                spawn_drop("wood", d.x, d.y - 40.0)
            add_burst(Vector2(d.x, d.y - 40.0), 14, Color(0.9, 0.5, 0.15), 200.0, 0.9, 4.0)
        else:
            spawn_drop("stone", d.x, d.y - 10.0)
            add_burst(Vector2(d.x, d.y - 10.0), 8, Color(0.6, 0.62, 0.68), 160.0, 0.7, 4.0)

func lightning_strike(e: Dictionary) -> void:
    var ip := Vector2(e.x, e.y)
    var gp := Vector2(e.x, e.gy)
    # 1) sát thương: lõi + vùng nổ rộng + 2 tia lan
    var wide: float = (LB_UNDER_RADIUS if e.under else LB_CRATER_HALF) * TS
    hit_circle(ip, 58.0, e.dmg, 0.0)
    hit_circle(gp, wide, e.dmg * 0.35, 0.0)
    var chain: Array = []
    for m in mobs:
        if m.get("dead", false):
            continue
        var mp := Vector2(m.x + m.w / 2.0, m.y + m.h / 2.0)
        var dd := mp.distance_to(ip)
        if dd > 58.0 and dd < 200.0 and chain.size() < 2:
            chain.append(mp)
    for cp in chain:
        hit_circle(cp, 30.0, e.dmg * 0.6, 0.0)
        effs.append({"kind": "bolt", "t": 0.0, "dur": 0.4, "x": cp.x, "y": cp.y, "seed": randi() % 1000, "fx": ip.x, "fy": ip.y})
    # 2) địa hình, cây, đá
    lightning_terrain(gp, e.under)
    # 3) hiệu ứng: rung màn hình, vòng sóng, tia lửa điện, than hồng
    shake = maxf(shake, 0.6)
    add_ring(gp, 150.0, 0.5, Color(0.75, 0.9, 1.0))
    var pal := [Color(0.8, 0.95, 1.0), Color(0.4, 0.8, 1.0), Color.WHITE]
    for i in 46:
        var a: float = randf() * TAU if e.under else randf_range(-PI * 0.95, -PI * 0.05)
        var sc: Color = pal[randi() % 3]
        add_part(gp + Vector2(randf_range(-10.0, 10.0), -4.0), Vector2(cos(a), sin(a)) * randf_range(80.0, 330.0), randf_range(0.4, 1.0), sc, randf_range(2.0, 4.0), 520.0)
    for i in 26:
        add_part(gp + Vector2(randf_range(-40.0, 40.0), -2.0), Vector2(randf_range(-60.0, 60.0), randf_range(-120.0, -20.0)), randf_range(0.8, 1.8), Color(1.0, 0.45 + randf() * 0.3, 0.1), 3.0, 380.0)

func lb_pts(a: Vector2, b: Vector2, sd: int, amp: float, n: int) -> Array:
    var pts: Array = []
    var dv := b - a
    var nrm := Vector2(-dv.y, dv.x).normalized()
    for i in n + 1:
        var f := float(i) / float(n)
        var jit := 0.0
        if i > 0 and i < n:
            jit = (hh(i, sd) - 0.5) * 2.0 * amp * (0.3 + 0.7 * sin(f * PI))
        pts.append(a + dv * f + nrm * jit)
    return pts

func lb_scr(pts: Array) -> PackedVector2Array:
    var out := PackedVector2Array()
    for p in pts:
        out.append(((p - cam) / 2.0).round() * 2.0)
    return out

func draw_lbolt(e: Dictionary) -> void:
    var ip := Vector2(e.x, e.y)
    var q := ip - cam
    var sg := 1.0 if int(e.seed) % 2 == 0 else -1.0
    var top := Vector2(ip.x + sg * 50.0, cam.y - 30.0)
    var t: float = e.t
    if t < e.delay:
        # giai đoạn tụ điện: trời tối dần, tia tím mảnh nhấp nháy, vòng điện thu nhỏ
        var f: float = t / e.delay
        draw_rect(Rect2(0, 0, VW, VH), Color(0.02, 0.0, 0.08, 0.4 * f))
        var flick: float = 0.3 + 0.4 * hh(int(t * 30.0), int(e.seed))
        var pre := lb_scr(lb_pts(top, ip, int(e.seed) + int(t * 24.0), 36.0, 18))
        draw_polyline(pre, Color(0.5, 0.4, 1.0, flick * f), 2.0)
        draw_arc(q, 60.0 * (1.0 - f) + 10.0, 0.0, TAU, 28, Color(0.6, 0.85, 1.0, 0.25 + 0.6 * f), 2.0)
        draw_set_transform(q, 0.0, Vector2(1.0, 0.3))
        draw_arc(Vector2.ZERO, 34.0, 0.0, TAU, 24, Color(0.7, 0.8, 1.0, 0.3 + 0.4 * f), 2.0)
        draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
        return
    # giai đoạn sét đánh
    var s: float = t - e.delay
    var k: float = clampf(1.0 - s / 1.2, 0.0, 1.0)
    var fade: float = clampf((e.dur - t) / 0.6, 0.0, 1.0)
    var sdv: int = int(e.seed) + (int(s * 30.0) if s < 0.3 else 40 + int(s * 10.0))
    if s < 0.08:
        draw_rect(Rect2(0, 0, VW, VH), Color(0.9, 0.95, 1.0, 0.5 * (1.0 - s / 0.08)))
    var main_pts := lb_pts(top, ip, sdv, 44.0, 20)
    var sc := lb_scr(main_pts)
    draw_circle(q, 80.0 * (0.5 + 0.5 * k), Color(0.35, 0.65, 1.0, 0.10 * k))
    draw_circle(q, 44.0 * (0.5 + 0.5 * k), Color(0.6, 0.85, 1.0, 0.16 * k))
    draw_polyline(sc, Color(0.3, 0.5, 1.0, 0.30 * k * fade), 14.0 * k + 3.0)
    draw_polyline(sc, Color(0.55, 0.8, 1.0, (0.75 * k + 0.1) * fade), 7.0 * k + 1.0)
    draw_polyline(sc, Color(1, 1, 1, minf(1.0, k * 1.5 + 0.15) * fade), 2.5 * k + 1.0)
    for b in 2:
        var si := 4 + b * 5
        var st: Vector2 = main_pts[si]
        var en := st + Vector2(sg * (120.0 - b * 40.0) * (1.0 if b == 0 else -1.0), 55.0 + b * 15.0)
        var bs := lb_scr(lb_pts(st, en, sdv + 7 * (b + 1), 16.0, 7))
        draw_polyline(bs, Color(0.55, 0.8, 1.0, 0.6 * k * fade), 3.0 * k + 1.0)
        draw_polyline(bs, Color(1, 1, 1, 0.9 * k * fade), 1.0)
    draw_circle(q, 20.0 * k + 4.0, Color(1, 1, 1, 0.55 * k * fade))
    draw_set_transform(q, 0.0, Vector2(1.0, 0.28))
    draw_arc(Vector2.ZERO, 16.0 + s * 120.0, 0.0, TAU, 32, Color(0.7, 0.9, 1.0, clampf(1.0 - s / 0.9, 0.0, 1.0)), 3.0)
    draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
    if e.under and s < 0.45:
        var rr: float = LB_UNDER_RADIUS * TS * clampf(s * 7.0, 0.0, 1.0)
        draw_circle(q, rr, Color(0.8, 0.95, 1.0, 0.45 * (1.0 - s / 0.45)))
        draw_arc(q, rr, 0.0, TAU, 40, Color(1, 1, 1, 0.9 * (1.0 - s / 0.45)), 3.0)

func update_boss_music(
    boss_id: String,
    music_path: String,
    should_play: bool
) -> void:

    var target_id := boss_id if should_play else ""

    if target_id == active_boss_music_id:
        return

    # Hủy hiệu ứng âm lượng cũ
    if boss_music_tween and boss_music_tween.is_running():
        boss_music_tween.kill()

    if should_play:

        var stream := load(music_path) as AudioStreamMP3

        if stream == null:
            push_error("Không tìm thấy nhạc Boss: " + music_path)
            return

        stream.loop = true

        boss_music_player.stop()
        boss_music_player.stream = stream
        boss_music_player.volume_db = -30.0
        boss_music_player.play()

        active_boss_music_id = boss_id

        # Tăng âm lượng từ từ
        boss_music_tween = create_tween()
        boss_music_tween.tween_property(
            boss_music_player,
            "volume_db",
            -8.0,
            1.5
        )

    else:

        active_boss_music_id = ""

        if boss_music_player.playing:

            boss_music_tween = create_tween()

            boss_music_tween.tween_property(
                boss_music_player,
                "volume_db",
                -40.0,
                0.8
            )

            boss_music_tween.finished.connect(
                func():
                    if active_boss_music_id == "":
                        boss_music_player.stop()
            )
