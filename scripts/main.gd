extends Node2D
## 에그 가챠 메인 게임: 알을 사서 쓰다듬고 온도를 유지하면 부화한다.
## 온도(포근 구간 60~85)와 알 등급으로 태어나는 동물의 희귀도가 달라진다.

const SAVE_PATH := "user://egg_gacha_save.json"
const EGG_CENTER := Vector2(640, 350)

var rarity_names: Array = ["일반", "레어", "에픽", "전설", "신화", "초월", "태초", "우주", "무한", "창세"]
var rarity_colors: Array = [
    Color(0.88, 0.88, 0.88), Color(0.45, 0.75, 1.00), Color(0.80, 0.55, 1.00),
    Color(1.00, 0.78, 0.25), Color(1.00, 0.45, 0.85), Color(0.35, 0.95, 1.00),
    Color(0.82, 0.38, 1.00), Color(0.45, 0.62, 1.00), Color(1.00, 0.95, 0.55),
    Color(1.00, 1.00, 1.00),
]
var rarity_bonus: Array = [5, 20, 60, 200, 500, 1200, 2500, 5000, 10000, 25000]

var creatures: Array = [
    {"id": "chick", "name": "삐약이", "rarity": 0, "sprite": "chick.png", "tint": [1, 1, 1], "flip": false, "scale_mul": 1.0, "desc": "삐약삐약. 햇살을 좋아하는 밝은 병아리."},
    {"id": "slime", "name": "물방울 슬라임", "rarity": 0, "sprite": "slime.png", "tint": [1, 1, 1], "flip": false, "scale_mul": 1.0, "desc": "시원한 물방울 슬라임. 건드리면 출렁인다."},
    {"id": "poison_slime", "name": "독 슬라임", "rarity": 1, "sprite": "slime.png", "tint": [0.72, 0.45, 1.15], "flip": false, "scale_mul": 0.95, "desc": "보랏빛 독을 머금은 슬라임. 조심해서 만지세요."},
    {"id": "fox", "name": "아기 여우", "rarity": 1, "sprite": "fox.png", "tint": [1, 1, 1], "flip": false, "scale_mul": 1.0, "desc": "커다란 꼬리를 자랑하는 아기 여우."},
    {"id": "fire_fox", "name": "불여우", "rarity": 2, "sprite": "fox.png", "tint": [1.25, 0.55, 0.45], "flip": false, "scale_mul": 1.06, "desc": "꼬리 끝에 불꽃을 품은 전설 속 불여우."},
    {"id": "unicorn", "name": "아기 유니콘", "rarity": 2, "sprite": "unicorn.png", "tint": [1, 1, 1], "flip": true, "scale_mul": 1.0, "desc": "소원을 이뤄준다는 나선 뿔의 아기 유니콘."},
    {"id": "phoenix", "name": "봉황 새끼", "rarity": 2, "sprite": "phoenix.png", "tint": [1, 1, 1], "flip": true, "scale_mul": 1.05, "desc": "재 속에 다시 태어난다는 봉황의 새끼."},
    {"id": "dragon", "name": "어린 드래곤", "rarity": 3, "sprite": "dragon.png", "tint": [1, 1, 1], "flip": false, "scale_mul": 1.05, "desc": "작은 날개로 하늘을 꿈꾸는 어린 드래곤."},
    {"id": "kirin", "name": "황금 기린", "rarity": 3, "sprite": "unicorn.png", "tint": [1.30, 1.08, 0.55], "flip": true, "scale_mul": 1.08, "desc": "황금 빛깔의 전설의 짐승, 기린."},
    {"id": "rainbow_dragon", "name": "무지개 드래곤", "rarity": 4, "sprite": "dragon.png", "tint": [1.25, 1.20, 1.35], "flip": false, "scale_mul": 1.18, "desc": "전설 중의 전설. 완벽한 부화에서만 태어난다!"},
    {"id": "star_unicorn", "name": "별빛 유니콘", "rarity": 5, "sprite": "unicorn.png", "tint": [0.85, 1.25, 1.35], "flip": true, "scale_mul": 1.12, "desc": "별빛을 두른 초월의 유니콘."},
    {"id": "primordial_dragon", "name": "태초의 드래곤", "rarity": 6, "sprite": "dragon.png", "tint": [1.25, 0.50, 1.20], "flip": false, "scale_mul": 1.22, "desc": "세상이 태어나기 전부터 존재했다는 태초의 드래곤."},
    {"id": "cosmic_kirin", "name": "우주 기린", "rarity": 7, "sprite": "unicorn.png", "tint": [0.65, 0.85, 1.50], "flip": true, "scale_mul": 1.18, "desc": "은하수를 거니는 우주의 기린."},
    {"id": "infinite_phoenix", "name": "무한 봉황", "rarity": 8, "sprite": "phoenix.png", "tint": [1.40, 1.30, 1.05], "flip": true, "scale_mul": 1.28, "desc": "끝없이 다시 태어나는 무한의 봉황."},
    {"id": "creation_dragon", "name": "창세 드래곤", "rarity": 9, "sprite": "dragon.png", "tint": [1.45, 1.40, 1.45], "flip": false, "scale_mul": 1.35, "desc": "세계를 새로 빚는 궁극의 존재, 창세 드래곤."},
    {"id": "star_panda", "name": "별빛 판다", "rarity": 4, "sprite": "panda.png", "tint": [1.20, 0.95, 1.15], "flip": false, "scale_mul": 1.10, "desc": "별빛을 머금은 신화의 판다."},
    {"id": "rainbow_elephant", "name": "무지개 코끼리", "rarity": 4, "sprite": "elephant.png", "tint": [1.15, 1.05, 1.30], "flip": false, "scale_mul": 1.10, "desc": "무지개빛 귀를 가진 신화의 코끼리."},
    {"id": "transcendent_owl", "name": "초월 눈올빼미", "rarity": 5, "sprite": "owl.png", "tint": [0.90, 1.20, 1.30], "flip": false, "scale_mul": 1.12, "desc": "겨울밤의 빛을 품은 초월의 올빼미."},
    {"id": "moon_rabbit", "name": "달토끼", "rarity": 5, "sprite": "rabbit.png", "tint": [0.90, 1.25, 1.10], "flip": false, "scale_mul": 1.12, "desc": "달에서 내려온 초월의 토끼."},
    {"id": "primordial_tiger", "name": "태초의 호랑이", "rarity": 6, "sprite": "tiger.png", "tint": [1.25, 0.55, 1.10], "flip": false, "scale_mul": 1.22, "desc": "태초의 땅을 호령하던 호랑이."},
    {"id": "primordial_turtle", "name": "태초의 거북이", "rarity": 6, "sprite": "turtle.png", "tint": [0.85, 0.60, 1.30], "flip": false, "scale_mul": 1.22, "desc": "세상의 무게를 지고 가는 태초의 거북이."},
    {"id": "cosmic_penguin", "name": "우주 펭귄", "rarity": 7, "sprite": "penguin_small.png", "tint": [0.75, 0.95, 1.45], "flip": true, "scale_mul": 1.18, "desc": "은하를 유영하는 우주 펭귄."},
    {"id": "galaxy_giraffe", "name": "은하 기린", "rarity": 7, "sprite": "giraffe.png", "tint": [0.80, 1.00, 1.40], "flip": false, "scale_mul": 1.18, "desc": "별자리를 먹고 자라는 은하의 기린."},
    {"id": "infinite_deer", "name": "무한 사슴", "rarity": 8, "sprite": "deer.png", "tint": [1.35, 1.25, 1.00], "flip": true, "scale_mul": 1.28, "desc": "끝없는 숲을 달리는 무한의 사슴."},
    {"id": "infinite_penguin", "name": "무한 펭귄", "rarity": 8, "sprite": "penguin.png", "tint": [1.30, 1.20, 1.00], "flip": false, "scale_mul": 1.28, "desc": "얼음 심해의 끝에서 온 무한의 펭귄."},
    {"id": "creation_bear", "name": "창세 곰", "rarity": 9, "sprite": "bear.png", "tint": [1.45, 1.40, 1.45], "flip": false, "scale_mul": 1.32, "desc": "대지를 빚는 창세의 곰."},
    {"id": "creation_hedgehog", "name": "창세 고슴도치", "rarity": 9, "sprite": "hedgehog.png", "tint": [1.40, 1.35, 1.40], "flip": false, "scale_mul": 1.32, "desc": "작은 가시에 세계의 씨앗을 품은 창세의 고슴도치."},
]

var egg_tiers: Array = [
    {"name": "일반 알", "cost": 10, "weights": [68.0, 20.0, 8.0, 2.5, 1.0, 0.35, 0.12, 0.02, 0.008, 0.002]},
    {"name": "빛나는 알", "cost": 60, "weights": [38.0, 32.0, 17.0, 8.0, 3.5, 1.1, 0.3, 0.08, 0.015, 0.005]},
    {"name": "전설 알", "cost": 250, "weights": [14.0, 26.0, 26.0, 18.0, 9.0, 4.0, 1.8, 0.7, 0.25, 0.07]},
]

# 상태
var gold := 60
var owned: Dictionary = {}
var total_hatched := 0
var muted := false
var is_new := true

var has_egg := false
var egg_grade := 0
var progress := 0.0
var warmth := 40.0
var announced_stage := 0

var started := false
var time := 0.0
var stars: Array = []
var dirty := false
var save_timer := 0.0
var announce_left := 0.0

# 사운드
var tap_stream: AudioStream = null
var hatch_stream: AudioStream = null
var legendary_stream: AudioStream = null
var sfx_players: Array = []
var sfx_index := 0

# UI 참조
var egg_view = null
var ui_layer: CanvasLayer
var gold_label: Label
var total_label: Label
var warmth_bar: ProgressBar
var warmth_styles: Array = []
var warmth_zone := -1
var progress_bar: ProgressBar
var progress_label: Label
var status_label: Label
var shop_buttons: Array = []
var pet_button: Button
var mute_button: Button
var title_layer: CanvasLayer
var collection_layer: CanvasLayer
var collect_count_label: Label
var card_textures: Array = []
var card_names: Array = []
var card_rarities: Array = []
var card_counts: Array = []
var reveal_layer: CanvasLayer
var reveal_panel: PanelContainer
var reveal_rarity_label: Label
var reveal_texture: TextureRect
var reveal_name_label: Label
var reveal_desc_label: Label
var reveal_bonus_label: Label
var reveal_particles: CPUParticles2D
var reveal_rarity := 0
var rng := RandomNumberGenerator.new()

# 확장 상태
var unlocked: Dictionary = {}
var best_rarity := -1
var offline_bonus := 0
var hatching := false
var pending_picked: Dictionary = {}
var pending_rarity := 0
var pending_bonus := 0
var pending_perfect := false
var pending_cold := false
var achievements_layer: CanvasLayer
var ach_panels: Array = []
var ach_status: Array = []
var toast_label: Label
var toast_left := 0.0
var toast_queue: Array = []
var hint_label: Label
var last_hint := ""
var odds_layer: CanvasLayer
var detail_layer: CanvasLayer
var detail_panel: PanelContainer
var detail_texture: TextureRect
var detail_name_label: Label
var detail_rarity_label: Label
var detail_desc_label: Label
var detail_count_label: Label
var reset_button: Button
var reset_armed := false
var reset_timer := 0.0
var flash_rect: ColorRect
var shake_left := 0.0
var shake_amp := 0.0
var clouds: Array = []
var grass_tufts: Array = []
var birds: Array = []
var bird_timer := 2.5
var companion: Sprite2D = null
var comp_entry: Dictionary = {}
var comp_scale := 0.3
var comp_from := Vector2(640, 555)
var comp_target := Vector2(640, 555)
var comp_wait := 1.0
var comp_hop_t := 1.0
var combo := 0
var combo_timer := 0.0
var gold_pulse := 0.0
var bgm_player: AudioStreamPlayer = null
var last_id := ""
var luck_boost := false
var event_left := 0.0
var event_cd := 35.0
var auto_pet := false
var auto_timer := 0.0
var luck_button: Button
var auto_button: Button
var skip_button: Button
var dark_rect: ColorRect
var pending_lucky := false
var pending_odds_p := 0.0

var achievements: Array = [
    {"id": "first", "name": "첫 부화", "desc": "처음 알을 깨워보세요", "reward": 30},
    {"id": "hatch10", "name": "부화 마스터", "desc": "알 10개 부화하기", "reward": 150},
    {"id": "rare1", "name": "빛나는 만남", "desc": "레어 이상 동물 부화", "reward": 80},
    {"id": "epic1", "name": "에픽 탄생", "desc": "에픽 이상 동물 부화", "reward": 200},
    {"id": "legendary1", "name": "전설의 순간", "desc": "전설 이상 동물 부화", "reward": 500},
    {"id": "mythic1", "name": "신화의 문", "desc": "신화 이상 동물 부화", "reward": 1500},
    {"id": "collection10", "name": "수집가", "desc": "서로 다른 동물 10종 모으기", "reward": 400},
    {"id": "collection_all", "name": "완전 도감", "desc": "모든 동물 모으기", "reward": 3000},
]

func _ready() -> void:
    randomize()
    rng.randomize()
    egg_view = $EggView
    egg_view.hatch_finished.connect(_on_hatch_animation_finished)
    is_new = load_save()
    _make_stars()
    _setup_audio()
    _build_ui()
    _build_title()
    _build_collection()
    _build_reveal()
    _build_achievements()
    _build_odds()
    _build_detail()
    _build_companion()
    if is_new:
        gold = 60
        has_egg = true
        egg_grade = 0
        progress = 0.0
        warmth = 40.0
    # 타이틀 뒤 데모 알
    egg_view.set_egg(2, 55.0, 70.0)
    refresh_gold()
    refresh_shop()

# ---------- 저장/로드 ----------
func load_save() -> bool:
    if not FileAccess.file_exists(SAVE_PATH):
        return true
    var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
    if f == null:
        return true
    var parsed = JSON.parse_string(f.get_as_text())
    if parsed is Dictionary:
        gold = int(parsed.get("gold", 60))
        total_hatched = int(parsed.get("total", 0))
        muted = bool(parsed.get("muted", false))
        var ow = parsed.get("owned", {})
        if ow is Dictionary:
            for k in ow.keys():
                owned[str(k)] = int(ow[k])
        has_egg = bool(parsed.get("has_egg", false))
        egg_grade = int(parsed.get("egg_grade", 0))
        progress = float(parsed.get("progress", 0.0))
        warmth = float(parsed.get("warmth", 40.0))
        var un = parsed.get("unlocked", {})
        if un is Dictionary:
            for k in un.keys():
                unlocked[str(k)] = bool(un[k])
        best_rarity = int(parsed.get("best_rarity", -1))
        last_id = str(parsed.get("last_id", ""))
        for e in creatures:
            if int(owned.get(str(e["id"]), 0)) > 0:
                best_rarity = maxi(best_rarity, int(e["rarity"]))
        var seen := int(parsed.get("seen", 0))
        if seen > 0:
            var elapsed := int(Time.get_unix_time_from_system()) - seen
            if elapsed > 120:
                offline_bonus = mini(int(elapsed / 60) * 2, 300)
        return owned.is_empty() and total_hatched == 0
    return true

func save_game() -> void:
    var data := {
        "gold": gold, "owned": owned, "total": total_hatched, "muted": muted,
        "has_egg": has_egg, "egg_grade": egg_grade, "progress": progress, "warmth": warmth,
        "unlocked": unlocked, "best_rarity": best_rarity, "last_id": last_id,
        "seen": int(Time.get_unix_time_from_system()),
    }
    var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
    if f != null:
        f.store_string(JSON.stringify(data))
    dirty = false

# ---------- 사운드 ----------
func _setup_audio() -> void:
    var base := "res://assets/audio/"
    if ResourceLoader.exists(base + "tap.wav"):
        tap_stream = load(base + "tap.wav")
    if ResourceLoader.exists(base + "hatch.wav"):
        hatch_stream = load(base + "hatch.wav")
    if ResourceLoader.exists(base + "legendary.wav"):
        legendary_stream = load(base + "legendary.wav")
    for i in range(8):
        var pl := AudioStreamPlayer.new()
        add_child(pl)
        sfx_players.append(pl)
    if ResourceLoader.exists(base + "bgm.wav"):
        var wstream := load(base + "bgm.wav") as AudioStreamWAV
        if wstream != null:
            wstream.loop_mode = AudioStreamWAV.LOOP_FORWARD
            wstream.loop_end = int(wstream.get_length() * float(wstream.mix_rate))
            bgm_player = AudioStreamPlayer.new()
            bgm_player.stream = wstream
            bgm_player.volume_db = -19.0
            bgm_player.stream_paused = muted
            add_child(bgm_player)
            bgm_player.play()

func play_sfx(stream: AudioStream, volume_db := -10.0, pitch := 1.0) -> void:
    if muted or stream == null or sfx_players.is_empty():
        return
    var pl: AudioStreamPlayer = sfx_players[sfx_index % sfx_players.size()]
    sfx_index += 1
    pl.stream = stream
    pl.volume_db = volume_db
    pl.pitch_scale = pitch
    pl.play()

# ---------- 배경 ----------
func _make_stars() -> void:
    var r := RandomNumberGenerator.new()
    r.seed = 4242
    for i in range(140):
        stars.append({"x": r.randf_range(0.0, 1280.0), "y": r.randf_range(0.0, 560.0), "r": r.randf_range(1.0, 2.6), "ph": r.randf_range(0.0, TAU), "sp": r.randf_range(0.6, 2.2)})
    for i in range(7):
        clouds.append({"x": r.randf_range(0.0, 1400.0), "y": r.randf_range(36.0, 210.0), "s": r.randf_range(0.7, 1.5), "sp": r.randf_range(6.0, 16.0)})
    var flower_cols: Array = [Color(1.0, 0.55, 0.70), Color(1.0, 0.85, 0.40), Color(0.75, 0.65, 1.0)]
    for i in range(48):
        grass_tufts.append({"x": r.randf_range(8.0, 1272.0), "h": r.randf_range(14.0, 30.0), "ph": r.randf_range(0.0, TAU), "flower": i % 4 == 0, "fcol": flower_cols[i % 3]})

func _draw() -> void:
    var top := Color(0.13, 0.09, 0.32)
    var mid := Color(0.45, 0.28, 0.55)
    var bot := Color(0.98, 0.72, 0.50)
    if event_left > 0.0:
        top = top.lerp(Color(0.85, 0.55, 0.20), 0.35)
        mid = mid.lerp(Color(1.0, 0.72, 0.30), 0.35)
        bot = bot.lerp(Color(1.0, 0.85, 0.45), 0.25)
    var bands := 16
    for i in range(bands):
        var t := float(i) / float(bands - 1)
        var c := top.lerp(mid, clamp(t * 1.6, 0.0, 1.0)).lerp(bot, clamp((t - 0.55) * 1.8, 0.0, 1.0))
        draw_rect(Rect2(0, t * 720.0, 1280, 720.0 / bands + 1.0), c)
    for c in clouds:
        var cx: float = fmod(float(c["x"]) + time * float(c["sp"]), 1500.0) - 110.0
        var cy2: float = float(c["y"])
        var sc2: float = float(c["s"])
        var ccol := Color(1, 1, 1, 0.14)
        draw_ellipse_bg(Vector2(cx, cy2), Vector2(70.0 * sc2, 24.0 * sc2), ccol)
        draw_ellipse_bg(Vector2(cx - 45.0 * sc2, cy2 + 6.0), Vector2(48.0 * sc2, 18.0 * sc2), ccol)
        draw_ellipse_bg(Vector2(cx + 48.0 * sc2, cy2 + 4.0), Vector2(54.0 * sc2, 20.0 * sc2), ccol)
        draw_ellipse_bg(Vector2(cx + 8.0 * sc2, cy2 - 14.0 * sc2), Vector2(46.0 * sc2, 20.0 * sc2), ccol)
    for s in stars:
        var a: float = 0.25 + 0.65 * absf(sin(time * float(s["sp"]) + float(s["ph"])))
        draw_circle(Vector2(s["x"], s["y"]), s["r"], Color(1, 1, 1, a * 0.85))
    # 달
    var moon_pos := Vector2(1135, 92)
    draw_ellipse_bg(moon_pos, Vector2(62, 62), Color(1.0, 0.95, 0.75, 0.10))
    draw_ellipse_bg(moon_pos, Vector2(44, 44), Color(1.0, 0.95, 0.75, 0.16))
    draw_ellipse_bg(moon_pos, Vector2(32, 32), Color(0.99, 0.95, 0.80))
    draw_ellipse_bg(moon_pos + Vector2(13, -9), Vector2(27, 27), Color(0.24, 0.17, 0.44))
    # 언덕 실루엣
    draw_ellipse_bg(Vector2(180, 760), Vector2(520, 150), Color(0.20, 0.13, 0.36))
    draw_ellipse_bg(Vector2(1080, 780), Vector2(560, 170), Color(0.26, 0.17, 0.42))
    draw_ellipse_bg(Vector2(620, 820), Vector2(700, 190), Color(0.30, 0.19, 0.40))
    for g in grass_tufts:
        var gx: float = float(g["x"])
        var gh: float = float(g["h"])
        var gph: float = float(g["ph"])
        var sway: float = sin(time * 2.0 + gph) * 4.0
        var gbase := Vector2(gx, 720)
        var gmid := Vector2(gx + sway * 0.4, 720.0 - gh * 0.6)
        var gtip := Vector2(gx + sway, 720.0 - gh)
        var gcol := Color(0.30, 0.62, 0.34, 0.9)
        draw_line(gbase, gmid, gcol, 3.0, true)
        draw_line(gmid, gtip, gcol, 2.5, true)
        draw_line(gbase + Vector2(-6, 0), gmid + Vector2(-7, 5), gcol.darkened(0.25), 2.5, true)
        if bool(g["flower"]):
            var fc: Color = g["fcol"]
            for fi in range(4):
                var fa: float = TAU * float(fi) / 4.0 + gph
                draw_circle(gtip + Vector2(cos(fa), sin(fa)) * 5.0, 3.2, fc)
            draw_circle(gtip, 2.6, Color(1.0, 0.9, 0.4))
    for b in birds:
        var bp: Vector2 = b["pos"]
        var flap: float = sin(time * 9.0 + float(b["ph"])) * 4.0
        draw_polyline(PackedVector2Array([Vector2(bp.x - 13, bp.y - 3 - flap), Vector2(bp.x, bp.y - 7), Vector2(bp.x + 13, bp.y - 3 - flap)]), Color(0.15, 0.12, 0.25, 0.8), 2.5, true)

func draw_ellipse_bg(center: Vector2, radii: Vector2, color: Color) -> void:
    var pts := PackedVector2Array()
    for i in range(37):
        var a := TAU * float(i) / 36.0
        pts.append(center + Vector2(cos(a) * radii.x, sin(a) * radii.y))
    draw_colored_polygon(pts, color)

# ---------- UI 제작 ----------
func _style(color: Color, radius: int = 10, border := Color(0, 0, 0, 0)) -> StyleBoxFlat:
    var s := StyleBoxFlat.new()
    s.bg_color = color
    s.corner_radius_top_left = radius
    s.corner_radius_top_right = radius
    s.corner_radius_bottom_left = radius
    s.corner_radius_bottom_right = radius
    if border.a > 0.0:
        s.border_color = border
        s.set_border_width_all(2)
    return s

func _font() -> Font:
    var f := SystemFont.new()
    f.font_names = PackedStringArray(["Malgun Gothic", "Noto Sans CJK KR", "Segoe UI", "Arial"])
    return f

func _label(text: String, pos: Vector2, size: int, color: Color, width := 0.0, align := HORIZONTAL_ALIGNMENT_LEFT) -> Label:
    var l := Label.new()
    l.text = text
    l.position = pos
    if width > 0.0:
        l.size = Vector2(width, size + 12)
    l.horizontal_alignment = align
    l.add_theme_font_override("font", _font())
    l.add_theme_font_size_override("font_size", size)
    l.add_theme_color_override("font_color", color)
    l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.55))
    l.add_theme_constant_override("outline_size", 5)
    ui_layer.add_child(l)
    return l

func _button(text: String, pos: Vector2, size_px: Vector2, font_size: int, parent: Node) -> Button:
    var b := Button.new()
    b.text = text
    b.position = pos
    b.size = size_px
    b.add_theme_font_override("font", _font())
    b.add_theme_font_size_override("font_size", font_size)
    b.add_theme_color_override("font_color", Color.WHITE)
    b.add_theme_color_override("font_hover_color", Color.WHITE)
    b.add_theme_color_override("font_disabled_color", Color(1, 1, 1, 0.45))
    b.add_theme_stylebox_override("normal", _style(Color(0.22, 0.18, 0.38, 0.95), 12, Color(0.65, 0.55, 0.95, 0.7)))
    b.add_theme_stylebox_override("hover", _style(Color(0.34, 0.26, 0.58, 0.98), 12, Color(0.85, 0.70, 1.0)))
    b.add_theme_stylebox_override("pressed", _style(Color(0.45, 0.32, 0.75), 12, Color(1.0, 0.85, 0.5)))
    b.add_theme_stylebox_override("disabled", _style(Color(0.16, 0.15, 0.24, 0.9), 12, Color(1, 1, 1, 0.12)))
    parent.add_child(b)
    return b

func _bar(pos: Vector2, size_px: Vector2, fill: Color) -> ProgressBar:
    var bar := ProgressBar.new()
    bar.position = pos
    bar.size = size_px
    bar.min_value = 0.0
    bar.max_value = 100.0
    bar.value = 0.0
    bar.show_percentage = false
    bar.add_theme_stylebox_override("background", _style(Color(0.10, 0.08, 0.20, 0.85), 9, Color(1, 1, 1, 0.18)))
    bar.add_theme_stylebox_override("fill", _style(fill, 9))
    ui_layer.add_child(bar)
    return bar

func _build_ui() -> void:
    ui_layer = CanvasLayer.new()
    ui_layer.layer = 5
    add_child(ui_layer)
    gold_label = _label("골드 0", Vector2(24, 14), 32, Color(1.0, 0.85, 0.35))
    gold_label.pivot_offset = Vector2(70, 18)
    total_label = _label("부화 0회", Vector2(24, 54), 19, Color(0.85, 0.88, 1.0))
    _label("온도", Vector2(24, 90), 20, Color(1.0, 0.75, 0.55))
    warmth_bar = _bar(Vector2(24, 120), Vector2(280, 22), Color(1.0, 0.62, 0.25))
    warmth_styles = [_style(Color(0.35, 0.62, 1.0), 9), _style(Color(1.0, 0.62, 0.25), 9), _style(Color(1.0, 0.32, 0.25), 9)]
    _label("시원함 ← 포근 구간 60~85 → 뜨거움", Vector2(24, 146), 14, Color(1, 1, 1, 0.75), 280.0, HORIZONTAL_ALIGNMENT_CENTER)
    status_label = _label("", Vector2(190, 58), 34, Color(1.0, 0.95, 0.80), 900.0, HORIZONTAL_ALIGNMENT_CENTER)
    status_label.modulate.a = 0.0
    progress_label = _label("부화 진행도 0%", Vector2(390, 530), 20, Color(1, 1, 1, 0.95), 500.0, HORIZONTAL_ALIGNMENT_CENTER)
    progress_bar = _bar(Vector2(390, 560), Vector2(500, 24), Color(0.55, 0.90, 0.55))
    mute_button = _button("소리 켬", Vector2(1156, 16), Vector2(100, 44), 17, ui_layer)
    mute_button.pressed.connect(_on_mute_pressed)
    var collect_btn := _button("도감 보기", Vector2(932, 16), Vector2(112, 44), 17, ui_layer)
    collect_btn.pressed.connect(func() -> void:
        refresh_collection()
        collection_layer.visible = true)
    var ach_btn := _button("업적", Vector2(820, 16), Vector2(100, 44), 17, ui_layer)
    ach_btn.pressed.connect(func() -> void:
        refresh_achievements()
        achievements_layer.visible = true)
    pet_button = _button("쓰다듬기 ♥", Vector2(1006, 640), Vector2(230, 58), 24, ui_layer)
    pet_button.pressed.connect(func() -> void:
        if has_egg:
            do_tap(Vector2(randf_range(-40.0, 40.0), randf_range(-90.0, -30.0))))
    auto_button = _button("오토 쓰다듬기 OFF", Vector2(1006, 584), Vector2(230, 44), 18, ui_layer)
    auto_button.pressed.connect(func() -> void:
        auto_pet = not auto_pet
        auto_button.text = "오토 쓰다듬기 ON" if auto_pet else "오토 쓰다듬기 OFF"
        play_sfx(tap_stream, -12.0, 1.3))
    _label("알 상점 — 클릭해서 골라보세요", Vector2(24, 512), 19, Color(1.0, 0.9, 0.7))
    for i in range(3):
        var t: Dictionary = egg_tiers[i]
        var b := _button("%s · %d골드" % [t["name"], int(t["cost"])], Vector2(24, 544 + i * 52), Vector2(320, 44), 20, ui_layer)
        var tier := i
        b.pressed.connect(func() -> void: buy_egg(tier))
        shop_buttons.append(b)
    var odds_btn := _button("확률 보기", Vector2(24, 466), Vector2(140, 36), 16, ui_layer)
    odds_btn.pressed.connect(func() -> void: odds_layer.visible = true)
    luck_button = _button("행운 포션 100골드", Vector2(176, 466), Vector2(170, 36), 16, ui_layer)
    luck_button.pressed.connect(_buy_luck)
    _label("팁: 알을 직접 눌러도 쓰다듬을 수 있어요", Vector2(906, 712 - 6), 14, Color(1, 1, 1, 0.65), 340.0, HORIZONTAL_ALIGNMENT_RIGHT)
    hint_label = _label("", Vector2(340, 694), 15, Color(1, 1, 1, 0.88), 600.0, HORIZONTAL_ALIGNMENT_CENTER)
    toast_label = _label("", Vector2(290, 112), 23, Color(1.0, 0.88, 0.45), 700.0, HORIZONTAL_ALIGNMENT_CENTER)
    toast_label.modulate.a = 0.0
    var flash_layer := CanvasLayer.new()
    flash_layer.layer = 40
    add_child(flash_layer)
    flash_rect = ColorRect.new()
    flash_rect.color = Color(1, 1, 1, 0)
    flash_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
    flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
    flash_layer.add_child(flash_rect)
    var dark_layer := CanvasLayer.new()
    dark_layer.layer = 35
    add_child(dark_layer)
    dark_rect = ColorRect.new()
    dark_rect.color = Color(0, 0, 0, 0)
    dark_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
    dark_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
    dark_layer.add_child(dark_rect)
    skip_button = _button("스킵 >>", Vector2(1106, 640), Vector2(150, 52), 20, ui_layer)
    skip_button.visible = false
    skip_button.pressed.connect(func() -> void: egg_view.skip_hatch())
    _sync_mute_button()

func _build_title() -> void:
    title_layer = CanvasLayer.new()
    title_layer.layer = 20
    add_child(title_layer)
    var dim := ColorRect.new()
    dim.color = Color(0.04, 0.02, 0.10, 0.45)
    dim.set_anchors_preset(Control.PRESET_FULL_RECT)
    title_layer.add_child(dim)
    var title := Label.new()
    title.text = "에그 가챠"
    title.position = Vector2(140, 96)
    title.size = Vector2(1000, 120)
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_override("font", _font())
    title.add_theme_font_size_override("font_size", 84)
    title.add_theme_color_override("font_color", Color(1.0, 0.88, 0.55))
    title.add_theme_color_override("font_outline_color", Color(0.25, 0.12, 0.35, 0.95))
    title.add_theme_constant_override("outline_size", 14)
    title_layer.add_child(title)
    var sub := Label.new()
    sub.text = "알을 쓰다듬고 온도를 맞춰주면\n전설의 동물이 태어날지도 몰라요!"
    sub.position = Vector2(290, 232)
    sub.size = Vector2(700, 80)
    sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    sub.add_theme_font_override("font", _font())
    sub.add_theme_font_size_override("font_size", 26)
    sub.add_theme_color_override("font_color", Color.WHITE)
    sub.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.6))
    sub.add_theme_constant_override("outline_size", 6)
    title_layer.add_child(sub)
    var start_btn := _button("게임 시작", Vector2(490, 596), Vector2(300, 72), 32, title_layer)
    start_btn.pressed.connect(_on_start_pressed)

func _on_start_pressed() -> void:
    title_layer.visible = false
    started = true
    var bonus_got := offline_bonus
    if offline_bonus > 0:
        gold += offline_bonus
        offline_bonus = 0
        dirty = true
        save_game()
        refresh_gold()
    if has_egg:
        egg_view.set_egg(egg_grade, progress, warmth)
    else:
        egg_view.clear_egg()
    refresh_shop()
    _check_achievements()
    if bonus_got > 0:
        announce("자리 비운 사이 보너스 +%d 골드!" % bonus_got, 3.0)
    elif is_new:
        announce("알을 사서 품어보세요! 직접 눌러도 돼요", 3.0)
    else:
        announce("어서와요! 부화를 이어가보세요", 2.5)

func _build_collection() -> void:
    collection_layer = CanvasLayer.new()
    collection_layer.layer = 25
    collection_layer.visible = false
    add_child(collection_layer)
    var dim := ColorRect.new()
    dim.color = Color(0, 0, 0, 0.78)
    dim.set_anchors_preset(Control.PRESET_FULL_RECT)
    collection_layer.add_child(dim)
    var panel := PanelContainer.new()
    panel.position = Vector2(110, 30)
    panel.size = Vector2(1060, 660)
    panel.add_theme_stylebox_override("panel", _style(Color(0.13, 0.11, 0.24, 0.98), 18, Color(0.85, 0.70, 0.35, 0.9)))
    collection_layer.add_child(panel)
    var inner := Control.new()
    panel.add_child(inner)
    var title := Label.new()
    title.text = "동물 도감"
    title.position = Vector2(30, 14)
    title.add_theme_font_override("font", _font())
    title.add_theme_font_size_override("font_size", 34)
    title.add_theme_color_override("font_color", Color(1.0, 0.9, 0.6))
    inner.add_child(title)
    collect_count_label = Label.new()
    collect_count_label.position = Vector2(30, 58)
    collect_count_label.add_theme_font_override("font", _font())
    collect_count_label.add_theme_font_size_override("font_size", 19)
    collect_count_label.add_theme_color_override("font_color", Color(1, 1, 1, 0.85))
    inner.add_child(collect_count_label)
    var close_btn := _button("닫기", Vector2(946, 14), Vector2(84, 42), 18, inner)
    close_btn.pressed.connect(func() -> void: collection_layer.visible = false)
    reset_button = _button("기록 초기화", Vector2(736, 14), Vector2(170, 42), 16, inner)
    reset_button.pressed.connect(_on_reset_pressed)
    var scroll := ScrollContainer.new()
    scroll.position = Vector2(30, 92)
    scroll.size = Vector2(1000, 552)
    scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
    inner.add_child(scroll)
    var grid := GridContainer.new()
    grid.columns = 5
    grid.add_theme_constant_override("h_separation", 16)
    grid.add_theme_constant_override("v_separation", 16)
    grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    scroll.add_child(grid)
    for e in creatures:
        card_textures.append(_make_card(grid, e))

func _make_card(grid: GridContainer, e: Dictionary) -> TextureRect:
    var card := PanelContainer.new()
    card.custom_minimum_size = Vector2(184, 176)
    var rc: Color = rarity_colors[int(e["rarity"])]
    card.add_theme_stylebox_override("panel", _style(Color(0.08, 0.07, 0.16, 0.95), 14, Color(rc.r, rc.g, rc.b, 0.85)))
    var vbox := VBoxContainer.new()
    vbox.alignment = BoxContainer.ALIGNMENT_CENTER
    card.add_child(vbox)
    var tex := TextureRect.new()
    tex.custom_minimum_size = Vector2(150, 92)
    tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    tex.texture = load("res://assets/creatures/" + str(e["sprite"]))
    tex.flip_h = bool(e["flip"])
    vbox.add_child(tex)
    var nm := Label.new()
    nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    nm.add_theme_font_override("font", _font())
    nm.add_theme_font_size_override("font_size", 19)
    nm.add_theme_color_override("font_color", Color.WHITE)
    vbox.add_child(nm)
    var rl := Label.new()
    rl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    rl.add_theme_font_override("font", _font())
    rl.add_theme_font_size_override("font_size", 16)
    rl.add_theme_color_override("font_color", rc)
    vbox.add_child(rl)
    var cl := Label.new()
    cl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    cl.add_theme_font_override("font", _font())
    cl.add_theme_font_size_override("font_size", 15)
    cl.add_theme_color_override("font_color", Color(1, 1, 1, 0.7))
    vbox.add_child(cl)
    grid.add_child(card)
    card.gui_input.connect(func(event: InputEvent) -> void:
        if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
            _show_creature_detail(e))
    card_names.append(nm)
    card_rarities.append(rl)
    card_counts.append(cl)
    return tex

func refresh_collection() -> void:
    var got := 0
    var leg_weights: Array = egg_tiers[2]["weights"]
    var leg_total := 0.0
    for wgt in leg_weights:
        leg_total += float(wgt)
    collect_count_label.text = "모은 동물 %d / %d · 총 부화 %d회" % [0, creatures.size(), total_hatched]
    for i in range(creatures.size()):
        var e: Dictionary = creatures[i]
        var cnt := int(owned.get(str(e["id"]), 0))
        if cnt > 0:
            got += 1
        var tex: TextureRect = card_textures[i]
        if cnt > 0:
            tex.modulate = _tint_of(e)
            card_names[i].text = str(e["name"])
            card_counts[i].text = "× %d" % cnt
            card_rarities[i].modulate.a = 1.0
        else:
            tex.modulate = Color(0.10, 0.10, 0.16)
            card_names[i].text = "???"
            card_counts[i].text = "아직 없어요"
            card_rarities[i].modulate.a = 0.45
        card_rarities[i].text = "%s · %s" % [str(rarity_names[int(e["rarity"])]), _format_odds(float(leg_weights[int(e["rarity"])]) / leg_total)]
    var best_text: String = str(rarity_names[best_rarity]) if best_rarity >= 0 else "없음"
    collect_count_label.text = "모은 동물 %d / %d · 총 부화 %d회 · 최고 등급 %s" % [got, creatures.size(), total_hatched, best_text]

func _build_reveal() -> void:
    reveal_layer = CanvasLayer.new()
    reveal_layer.layer = 30
    reveal_layer.visible = false
    add_child(reveal_layer)
    var dim := ColorRect.new()
    dim.color = Color(0, 0, 0, 0.72)
    dim.set_anchors_preset(Control.PRESET_FULL_RECT)
    reveal_layer.add_child(dim)
    reveal_panel = PanelContainer.new()
    reveal_panel.position = Vector2(340, 84)
    reveal_panel.size = Vector2(600, 552)
    reveal_panel.pivot_offset = Vector2(300, 276)
    reveal_panel.add_theme_stylebox_override("panel", _style(Color(0.14, 0.11, 0.26, 0.99), 20, Color(1.0, 0.85, 0.4, 0.95)))
    reveal_layer.add_child(reveal_panel)
    var inner := Control.new()
    reveal_panel.add_child(inner)
    reveal_rarity_label = _panel_label(inner, "", Vector2(50, 22), Vector2(500, 56), 40, Color.WHITE)
    reveal_texture = TextureRect.new()
    reveal_texture.position = Vector2(150, 86)
    reveal_texture.size = Vector2(300, 290)
    reveal_texture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    reveal_texture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    inner.add_child(reveal_texture)
    reveal_name_label = _panel_label(inner, "", Vector2(50, 388), Vector2(500, 48), 36, Color.WHITE)
    reveal_desc_label = _panel_label(inner, "", Vector2(70, 440), Vector2(460, 56), 20, Color(1, 1, 1, 0.9))
    reveal_desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    reveal_bonus_label = _panel_label(inner, "", Vector2(50, 492), Vector2(500, 34), 21, Color(1.0, 0.85, 0.35))
    var ok_btn := _button("확인", Vector2(195, 488), Vector2(210, 52), 24, inner)
    ok_btn.position = Vector2(195, 492)
    ok_btn.size = Vector2(210, 52)
    ok_btn.pressed.connect(func() -> void: reveal_layer.visible = false)
    reveal_particles = CPUParticles2D.new()
    reveal_particles.position = Vector2(640, 330)
    reveal_particles.amount = 60
    reveal_particles.lifetime = 1.2
    reveal_particles.one_shot = true
    reveal_particles.explosiveness = 0.9
    reveal_particles.direction = Vector2(0, -1)
    reveal_particles.spread = 180.0
    reveal_particles.gravity = Vector2(0, 160)
    reveal_particles.initial_velocity_min = 140.0
    reveal_particles.initial_velocity_max = 380.0
    reveal_particles.scale_amount_min = 3.0
    reveal_particles.scale_amount_max = 7.0
    reveal_particles.emitting = false
    reveal_layer.add_child(reveal_particles)

func _overlay_open() -> bool:
    return reveal_layer.visible or collection_layer.visible or achievements_layer.visible or odds_layer.visible or detail_layer.visible

func screen_flash(c: Color, alpha: float) -> void:
    if flash_rect == null:
        return
    flash_rect.color = Color(c.r, c.g, c.b, alpha)
    var tw := create_tween()
    tw.tween_property(flash_rect, "color:a", 0.0, 0.55)

func _build_achievements() -> void:
    achievements_layer = CanvasLayer.new()
    achievements_layer.layer = 25
    achievements_layer.visible = false
    add_child(achievements_layer)
    var dim := ColorRect.new()
    dim.color = Color(0, 0, 0, 0.78)
    dim.set_anchors_preset(Control.PRESET_FULL_RECT)
    achievements_layer.add_child(dim)
    var panel := PanelContainer.new()
    panel.position = Vector2(290, 80)
    panel.size = Vector2(700, 560)
    panel.add_theme_stylebox_override("panel", _style(Color(0.13, 0.11, 0.24, 0.98), 18, Color(0.85, 0.70, 0.35, 0.9)))
    achievements_layer.add_child(panel)
    var inner := Control.new()
    panel.add_child(inner)
    var title := _panel_label(inner, "업적", Vector2(30, 16), Vector2(300, 44), 32, Color(1.0, 0.9, 0.6))
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
    var close_btn := _button("닫기", Vector2(586, 14), Vector2(84, 42), 18, inner)
    close_btn.pressed.connect(func() -> void: achievements_layer.visible = false)
    var scroll := ScrollContainer.new()
    scroll.position = Vector2(30, 78)
    scroll.size = Vector2(640, 458)
    scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
    inner.add_child(scroll)
    var vbox := VBoxContainer.new()
    vbox.add_theme_constant_override("separation", 10)
    vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    scroll.add_child(vbox)
    for a in achievements:
        var row := PanelContainer.new()
        row.custom_minimum_size = Vector2(640, 66)
        row.add_theme_stylebox_override("panel", _style(Color(0.09, 0.08, 0.18, 0.95), 12, Color(1, 1, 1, 0.15)))
        var rc := Control.new()
        row.add_child(rc)
        var nm := _panel_label(rc, str(a["name"]), Vector2(16, 7), Vector2(430, 28), 20, Color.WHITE)
        nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
        var ds := _panel_label(rc, "%s · 보상 +%d골드" % [str(a["desc"]), int(a["reward"])], Vector2(16, 37), Vector2(430, 24), 15, Color(1, 1, 1, 0.65))
        ds.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
        var st := _panel_label(rc, "진행 중", Vector2(470, 19), Vector2(150, 30), 19, Color(1, 1, 1, 0.55))
        vbox.add_child(row)
        ach_panels.append(row)
        ach_status.append(st)

func refresh_achievements() -> void:
    for i in range(achievements.size()):
        var a: Dictionary = achievements[i]
        var done := bool(unlocked.get(str(a["id"]), false))
        var st: Label = ach_status[i]
        st.text = "완료!" if done else "진행 중"
        st.add_theme_color_override("font_color", Color(0.55, 1.0, 0.6) if done else Color(1, 1, 1, 0.55))
        var row: PanelContainer = ach_panels[i]
        var bg: Color = Color(0.16, 0.14, 0.10, 0.95) if done else Color(0.09, 0.08, 0.18, 0.95)
        var bd: Color = Color(1.0, 0.82, 0.35, 0.9) if done else Color(1, 1, 1, 0.15)
        row.add_theme_stylebox_override("panel", _style(bg, 12, bd))

func _check_achievements() -> void:
    var got_any := false
    for a in achievements:
        var aid := str(a["id"])
        if unlocked.has(aid):
            continue
        var done := false
        if aid == "first":
            done = total_hatched >= 1
        elif aid == "hatch10":
            done = total_hatched >= 10
        elif aid == "rare1":
            done = best_rarity >= 1
        elif aid == "epic1":
            done = best_rarity >= 2
        elif aid == "legendary1":
            done = best_rarity >= 3
        elif aid == "mythic1":
            done = best_rarity >= 4
        elif aid == "collection10":
            done = _owned_count() >= 10
        elif aid == "collection_all":
            done = _owned_count() >= creatures.size()
        if done:
            unlocked[aid] = true
            var rew := int(a["reward"])
            gold += rew
            dirty = true
            toast_queue.append("업적 달성! %s (+%d골드)" % [str(a["name"]), rew])
            got_any = true
    if got_any:
        refresh_gold()

func _build_odds() -> void:
    odds_layer = CanvasLayer.new()
    odds_layer.layer = 25
    odds_layer.visible = false
    add_child(odds_layer)
    var dim := ColorRect.new()
    dim.color = Color(0, 0, 0, 0.78)
    dim.set_anchors_preset(Control.PRESET_FULL_RECT)
    odds_layer.add_child(dim)
    var panel := PanelContainer.new()
    panel.position = Vector2(310, 110)
    panel.size = Vector2(660, 500)
    panel.add_theme_stylebox_override("panel", _style(Color(0.13, 0.11, 0.24, 0.98), 18, Color(0.85, 0.70, 0.35, 0.9)))
    odds_layer.add_child(panel)
    var inner := Control.new()
    panel.add_child(inner)
    var title := _panel_label(inner, "알 확률표", Vector2(30, 16), Vector2(300, 44), 32, Color(1.0, 0.9, 0.6))
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
    var close_btn := _button("닫기", Vector2(546, 14), Vector2(84, 42), 18, inner)
    close_btn.pressed.connect(func() -> void: odds_layer.visible = false)
    var y := 86.0
    for ti in range(egg_tiers.size()):
        var t: Dictionary = egg_tiers[ti]
        var weights: Array = t["weights"]
        var tot := 0.0
        for wgt in weights:
            tot += float(wgt)
        var parts: Array = []
        for r in range(rarity_names.size()):
            var pct: float = float(weights[r]) / tot * 100.0
            if pct >= 0.1:
                parts.append("%s %.1f%%" % [str(rarity_names[r]), pct])
            else:
                parts.append("%s %s" % [str(rarity_names[r]), _format_odds(pct / 100.0)])
        var nm := _panel_label(inner, "%s · %d골드" % [str(t["name"]), int(t["cost"])], Vector2(30, y), Vector2(600, 30), 22, Color.WHITE)
        nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
        var ln := _panel_label(inner, " · ".join(PackedStringArray(parts)), Vector2(30, y + 32), Vector2(600, 52), 16, Color(1, 1, 1, 0.85))
        ln.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
        ln.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        y += 104.0
    var foot := _panel_label(inner, "팁: 포근 구간(온도 60~85)에서 부화하면 등급이 연속으로 오를 수 있어요!", Vector2(30, 402), Vector2(600, 52), 17, Color(1.0, 0.85, 0.45))
    foot.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
    foot.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

func _build_detail() -> void:
    detail_layer = CanvasLayer.new()
    detail_layer.layer = 26
    detail_layer.visible = false
    add_child(detail_layer)
    var dim := ColorRect.new()
    dim.color = Color(0, 0, 0, 0.65)
    dim.set_anchors_preset(Control.PRESET_FULL_RECT)
    detail_layer.add_child(dim)
    detail_panel = PanelContainer.new()
    detail_panel.position = Vector2(390, 65)
    detail_panel.size = Vector2(500, 590)
    detail_panel.pivot_offset = Vector2(250, 295)
    detail_panel.add_theme_stylebox_override("panel", _style(Color(0.14, 0.11, 0.26, 0.99), 20, Color(1.0, 0.85, 0.4, 0.95)))
    detail_layer.add_child(detail_panel)
    var inner := Control.new()
    detail_panel.add_child(inner)
    detail_texture = TextureRect.new()
    detail_texture.position = Vector2(90, 26)
    detail_texture.size = Vector2(320, 300)
    detail_texture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    detail_texture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    inner.add_child(detail_texture)
    detail_name_label = _panel_label(inner, "", Vector2(40, 336), Vector2(420, 48), 34, Color.WHITE)
    detail_rarity_label = _panel_label(inner, "", Vector2(40, 388), Vector2(420, 34), 22, Color.WHITE)
    detail_desc_label = _panel_label(inner, "", Vector2(60, 426), Vector2(380, 56), 20, Color(1, 1, 1, 0.9))
    detail_desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    detail_count_label = _panel_label(inner, "", Vector2(40, 486), Vector2(420, 28), 18, Color(1, 1, 1, 0.75))
    var close_btn := _button("닫기", Vector2(145, 522), Vector2(210, 52), 22, inner)
    close_btn.pressed.connect(func() -> void: detail_layer.visible = false)

func _show_creature_detail(e: Dictionary) -> void:
    var cnt := int(owned.get(str(e["id"]), 0))
    detail_texture.texture = load("res://assets/creatures/" + str(e["sprite"]))
    detail_texture.flip_h = bool(e["flip"])
    detail_texture.modulate = _tint_of(e) if cnt > 0 else Color(0.10, 0.10, 0.16)
    detail_name_label.text = str(e["name"]) if cnt > 0 else "???"
    detail_rarity_label.text = str(rarity_names[int(e["rarity"])]) + " 등급"
    detail_rarity_label.add_theme_color_override("font_color", rarity_colors[int(e["rarity"])])
    detail_desc_label.text = str(e["desc"])
    detail_count_label.text = ("보유 × %d" % cnt) if cnt > 0 else "아직 만나지 못했어요"
    detail_layer.visible = true
    detail_panel.scale = Vector2(0.7, 0.7)
    var tw := create_tween()
    tw.tween_property(detail_panel, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _on_reset_pressed() -> void:
    if not reset_armed:
        reset_armed = true
        reset_timer = 3.0
        reset_button.text = "정말 지울까요?"
        return
    reset_armed = false
    reset_timer = 0.0
    reset_button.text = "기록 초기화"
    owned.clear()
    unlocked.clear()
    total_hatched = 0
    best_rarity = -1
    has_egg = false
    progress = 0.0
    warmth = 40.0
    gold = 60
    egg_view.clear_egg()
    dirty = true
    save_game()
    refresh_gold()
    refresh_shop()
    refresh_collection()
    refresh_achievements()
    announce("기록이 초기화됐어요", 2.0)

func _panel_label(parent: Control, text: String, pos: Vector2, size_px: Vector2, font_size: int, color: Color) -> Label:
    var l := Label.new()
    l.text = text
    l.position = pos
    l.size = size_px
    l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    l.add_theme_font_override("font", _font())
    l.add_theme_font_size_override("font_size", font_size)
    l.add_theme_color_override("font_color", color)
    parent.add_child(l)
    return l

func _tint_of(e: Dictionary) -> Color:
    var t: Array = e["tint"]
    return Color(float(t[0]), float(t[1]), float(t[2]))

# ---------- 게임 로직 ----------
func _build_companion() -> void:
    companion = Sprite2D.new()
    companion.z_index = 6
    companion.visible = false
    add_child(companion)
    _refresh_companion()

func _entry_by_id(eid: String) -> Dictionary:
    for e in creatures:
        if str(e["id"]) == eid:
            return e
    return {}

func _refresh_companion() -> void:
    if companion == null:
        return
    var e := _entry_by_id(last_id)
    if e.is_empty():
        for idx in range(creatures.size() - 1, -1, -1):
            var ce: Dictionary = creatures[idx]
            if int(owned.get(str(ce["id"]), 0)) > 0:
                e = ce
                break
    comp_entry = e
    if e.is_empty():
        companion.visible = false
        return
    var tex := load("res://assets/creatures/" + str(e["sprite"])) as Texture2D
    if tex == null:
        companion.visible = false
        return
    companion.texture = tex
    companion.modulate = _tint_of(e)
    companion.flip_h = bool(e.get("flip", false))
    comp_scale = (105.0 * float(e.get("scale_mul", 1.0))) / float(tex.get_height())
    companion.scale = Vector2(comp_scale, comp_scale)
    companion.position = Vector2(640, 555)
    comp_from = companion.position
    comp_target = companion.position
    comp_hop_t = 1.0
    comp_wait = 0.6
    companion.visible = true

func _update_companion(delta: float) -> void:
    if companion == null or not companion.visible or _overlay_open():
        return
    if comp_hop_t < 1.0:
        var dist: float = comp_from.distance_to(comp_target)
        comp_hop_t = minf(1.0, comp_hop_t + delta / maxf(dist / 170.0, 0.35))
        var tt := comp_hop_t
        companion.position = comp_from.lerp(comp_target, tt)
        companion.position.y -= sin(PI * tt) * 44.0
        companion.scale = Vector2(comp_scale, comp_scale * (1.0 + 0.10 * sin(PI * tt)))
        if comp_hop_t >= 1.0:
            companion.position = comp_target
            companion.scale = Vector2(comp_scale * 1.12, comp_scale * 0.86)
            comp_wait = randf_range(1.2, 3.2)
            if randf() < 0.3:
                egg_view.spawn_hearts(egg_view.to_local(companion.position + Vector2(0, -110)), 2)
    else:
        companion.scale = Vector2(comp_scale, comp_scale)
        comp_wait -= delta
        if comp_wait <= 0.0:
            comp_from = companion.position
            comp_target = Vector2(randf_range(330.0, 950.0), randf_range(548.0, 578.0))
            var native_face: float = 1.0 if bool(comp_entry.get("flip", false)) else -1.0
            var dir: float = signf(comp_target.x - comp_from.x)
            if dir != 0.0:
                companion.flip_h = dir != native_face
            comp_hop_t = 0.0

func _update_birds(delta: float) -> void:
    bird_timer -= delta
    if bird_timer <= 0.0:
        bird_timer = randf_range(5.0, 11.0)
        var from_left := randf() < 0.7
        var bp := Vector2(-60 if from_left else 1340, randf_range(70.0, 190.0))
        var bv := Vector2(randf_range(55.0, 85.0) if from_left else -randf_range(55.0, 85.0), randf_range(-8.0, 8.0))
        birds.append({"pos": bp, "vel": bv, "ph": randf() * TAU})
    for b in birds:
        b["pos"] += b["vel"] * delta
    birds = birds.filter(func(b): return b["pos"].x > -90.0 and b["pos"].x < 1370.0)

func _process(delta: float) -> void:
    time += delta
    queue_redraw()
    if shake_left > 0.0:
        shake_left -= delta
        var sh: float = clampf(shake_left / 0.45, 0.0, 1.0)
        position = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * shake_amp * sh
        if shake_left <= 0.0:
            position = Vector2.ZERO
            shake_amp = 0.0
    if announce_left > 0.0:
        announce_left -= delta
        if announce_left < 0.6:
            status_label.modulate.a = clamp(announce_left / 0.6, 0.0, 1.0)
        if announce_left <= 0.0:
            status_label.modulate.a = 0.0
    if toast_left > 0.0:
        toast_left -= delta
        if toast_left < 0.6:
            toast_label.modulate.a = clampf(toast_left / 0.6, 0.0, 1.0)
        if toast_left <= 0.0:
            toast_label.modulate.a = 0.0
    if toast_left <= 0.0 and not toast_queue.is_empty():
        toast_label.text = str(toast_queue.pop_front())
        toast_label.modulate.a = 1.0
        toast_left = 2.6
    if reset_armed:
        reset_timer -= delta
        if reset_timer <= 0.0:
            reset_armed = false
            if reset_button != null:
                reset_button.text = "기록 초기화"
    if reveal_layer.visible and reveal_rarity >= 9:
        reveal_texture.modulate = Color.from_hsv(fmod(time * 0.3, 1.0), 0.35, 1.25)
    if not started:
        return
    _update_companion(delta)
    _update_birds(delta)
    if event_left > 0.0:
        event_left -= delta
    else:
        event_cd -= delta
        if event_cd <= 0.0:
            event_left = 45.0
            event_cd = randf_range(90.0, 170.0)
            announce("황금빛 시간이 찾아왔어요! 행운 상승!", 3.0)
            screen_flash(Color(1.0, 0.8, 0.35), 0.25)
            play_sfx(hatch_stream, -8.0, 1.6)
    if egg_view != null:
        egg_view.event_active = event_left > 0.0
    if auto_pet and has_egg and not hatching and not _overlay_open():
        auto_timer -= delta
        if auto_timer <= 0.0:
            auto_timer = 0.28
            do_tap(Vector2(randf_range(-40.0, 40.0), randf_range(-90.0, -30.0)))
    if hatching and egg_view != null:
        var ht: float = float(egg_view.hatch_t)
        var max_a: float = 0.15 + float(pending_rarity) * 0.06
        var da: float = max_a * minf(ht / 0.35, 1.0) * clampf((1.0 - ht) / 0.45, 0.0, 1.0)
        dark_rect.color = Color(0, 0, 0, da)
        if skip_button != null:
            skip_button.visible = true
    else:
        if dark_rect != null:
            dark_rect.color = Color(0, 0, 0, 0)
        if skip_button != null:
            skip_button.visible = false
    if has_egg and not hatching and not _overlay_open():
        warmth = max(0.0, warmth - 2.0 * delta)
        if warmth >= 60.0 and warmth <= 85.0:
            progress += 0.35 * delta
        egg_view.set_egg(egg_grade, progress, warmth)
        _check_stage()
        if progress >= 100.0:
            hatch()
    warmth_bar.value = warmth if has_egg else 0.0
    var zone := 1
    if warmth < 60.0:
        zone = 0
    elif warmth > 85.0:
        zone = 2
    if zone != warmth_zone:
        warmth_zone = zone
        warmth_bar.add_theme_stylebox_override("fill", warmth_styles[zone])
    progress_bar.value = progress if has_egg else 0.0
    progress_label.text = "부화 진행도 %d%%" % int(progress) if has_egg else "알을 사서 부화를 시작하세요"
    if combo_timer > 0.0:
        combo_timer -= delta
        if combo_timer <= 0.0:
            combo = 0
    if gold_pulse > 0.0:
        gold_pulse = maxf(0.0, gold_pulse - delta * 3.0)
        if gold_label != null:
            var gs: float = 1.0 + 0.22 * gold_pulse
            gold_label.scale = Vector2(gs, gs)
    var hint := ""
    if not _overlay_open():
        if not has_egg:
            hint = "아래 상점에서 알을 골라보세요"
        elif warmth < 25.0:
            hint = "너무 추워요! 알을 눌러 데워주세요"
        elif warmth < 60.0:
            hint = "좋아요, 조금만 더 데워보세요 (포근 구간 60~85)"
        elif warmth <= 85.0:
            hint = "포근함! 이 온도를 유지하세요"
        else:
            hint = "너무 뜨거워요! 잠시 쉬게 해주세요"
    if hint != last_hint:
        last_hint = hint
        if hint_label != null:
            hint_label.text = hint
    save_timer += delta
    if dirty and save_timer > 4.0:
        save_timer = 0.0
        save_game()

func _unhandled_input(event: InputEvent) -> void:
    if not started or _overlay_open():
        return
    if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
        _try_tap(get_global_mouse_position())
    elif event is InputEventScreenTouch and event.pressed:
        _try_tap(event.position)

func _try_tap(pos: Vector2) -> void:
    if not has_egg:
        return
    if pos.distance_to(EGG_CENTER) < 210.0:
        do_tap(egg_view.to_local(pos))

func do_tap(local_pos: Vector2) -> void:
    if not has_egg or hatching:
        return
    warmth = minf(100.0, warmth + 5.0)
    combo += 1
    combo_timer = 1.2
    var mult := 1.0
    var optimal := warmth >= 60.0 and warmth <= 85.0
    if warmth < 25.0:
        mult = 0.6
    elif optimal:
        mult = 1.6
    elif warmth > 85.0:
        mult = 1.15
    var crit := randf() < 0.10
    progress += 1.15 * mult * (1.0 + minf(float(combo), 40.0) * 0.01) + (0.8 if crit else 0.0)
    var gained := 2 + (1 if optimal else 0) + mini(combo / 8, 6)
    if crit:
        gained *= 2
    gold += gained
    gold_pulse = 1.0
    dirty = true
    egg_view.pulse()
    egg_view.spawn_hearts(local_pos, 3)
    float_text("+%d" % gained, EGG_CENTER + Vector2(randf_range(-70.0, 70.0), -120.0), Color(1.0, 0.85, 0.35))
    if optimal and randf() < 0.35:
        float_text("포근함!", EGG_CENTER + Vector2(randf_range(-50.0, 50.0), -160.0), Color(1.0, 0.65, 0.75))
    egg_view.spawn_coins(8 if crit else 4)
    if crit:
        float_text("크리티컬!", EGG_CENTER + Vector2(0, -190), Color(1.0, 0.6, 0.25))
        play_sfx(tap_stream, -10.0, 1.5)
    elif combo >= 5 and combo % 5 == 0:
        float_text("%d 연속!" % combo, EGG_CENTER + Vector2(0, -190), Color(1.0, 0.7, 0.85))
        play_sfx(tap_stream, -12.0, 1.3)
    else:
        play_sfx(tap_stream, -14.0, randf_range(0.95, 1.12))
    egg_view.set_egg(egg_grade, progress, warmth)
    _check_stage()
    refresh_gold()
    if progress >= 100.0:
        hatch()

func _check_stage() -> void:
    if not has_egg:
        return
    var stage := 0
    var texts := ["", "금이 가기 시작했다!", "알이 흔들린다!", "곧 태어날 것 같다!", "빛이 새어나온다!"]
    if progress >= 90.0:
        stage = 4
    elif progress >= 75.0:
        stage = 3
    elif progress >= 50.0:
        stage = 2
    elif progress >= 25.0:
        stage = 1
    if stage > announced_stage:
        announced_stage = stage
        announce(texts[stage], 2.0)
        play_sfx(tap_stream, -10.0, 1.45)

func buy_egg(tier: int) -> void:
    if hatching:
        announce("알이 깨지고 있어요!", 1.4)
        return
    if has_egg:
        announce("알이 부화 중이에요!", 1.6)
        return
    var cost := int(egg_tiers[tier]["cost"])
    if gold < cost:
        announce("골드가 부족해요! 알을 쓰다듬어 모아요", 2.0)
        play_sfx(tap_stream, -10.0, 0.6)
        return
    gold -= cost
    has_egg = true
    egg_grade = tier
    progress = 0.0
    warmth = 35.0
    announced_stage = 0
    egg_view.set_egg(egg_grade, progress, warmth)
    egg_view.spawn_burst(Color(1.0, 0.9, 0.6), 18)
    play_sfx(hatch_stream, -10.0, 0.7)
    announce("%s을 품었어요! 쓰다듬어주세요" % str(egg_tiers[tier]["name"]), 2.4)
    dirty = true
    save_game()
    refresh_gold()
    refresh_shop()

func hatch() -> void:
    var base_weights: Array = egg_tiers[egg_grade]["weights"]
    pending_lucky = luck_boost
    var weights: Array = []
    for wi in range(base_weights.size()):
        var boost := 1.0
        if pending_lucky:
            boost *= 1.0 + float(wi) * 0.45
        if event_left > 0.0:
            boost *= 1.0 + float(wi) * 0.20
        weights.append(float(base_weights[wi]) * boost)
    luck_boost = false
    var total := 0.0
    for wgt in weights:
        total += float(wgt)
    var roll := randf() * total
    var rarity := 0
    var acc := 0.0
    for i in range(weights.size()):
        acc += float(weights[i])
        if roll <= acc:
            rarity = i
            break
    var perfect := false
    var cold := false
    var up_chance := 0.08
    var down_chance := 0.0
    if warmth >= 60.0 and warmth <= 85.0:
        up_chance = 0.35
    elif warmth > 85.0:
        up_chance = 0.18
    elif warmth < 25.0:
        down_chance = 0.25
    if pending_lucky:
        up_chance = minf(up_chance * 2.0, 0.8)
    if event_left > 0.0:
        up_chance = minf(up_chance * 1.5, 0.8)
    if down_chance > 0.0 and randf() < down_chance and rarity > 0:
        rarity -= 1
        cold = true
    var guard := 0
    while rarity < rarity_names.size() - 1 and guard < 12 and randf() < up_chance:
        rarity += 1
        perfect = true
        guard += 1
    pending_odds_p = float(weights[rarity]) / total
    var pool: Array = []
    for e in creatures:
        if int(e["rarity"]) == rarity:
            pool.append(e)
    var picked: Dictionary = pool[randi() % pool.size()]
    owned[str(picked["id"])] = int(owned.get(str(picked["id"]), 0)) + 1
    total_hatched += 1
    if rarity > best_rarity:
        best_rarity = rarity
    last_id = str(picked["id"])
    var bonus := int(rarity_bonus[rarity])
    gold += bonus
    has_egg = false
    progress = 0.0
    dirty = true
    save_game()
    refresh_gold()
    refresh_shop()
    _check_achievements()
    _refresh_companion()
    pending_picked = picked
    pending_rarity = rarity
    pending_bonus = bonus
    pending_perfect = perfect
    pending_cold = cold
    hatching = true
    var disp_h: float = clampf(250.0 * float(picked.get("scale_mul", 1.0)), 240.0, 340.0)
    egg_view.start_hatch(load("res://assets/creatures/" + str(picked["sprite"])), _tint_of(picked), disp_h, rarity_colors[rarity], rarity)
    play_sfx(tap_stream, -6.0, 0.65)
    refresh_shop()

func _fmt_num(n: int) -> String:
    var s := str(n)
    var out := ""
    var cnt := 0
    for i in range(s.length() - 1, -1, -1):
        out = s[i] + out
        cnt += 1
        if cnt == 3 and i > 0:
            out = "," + out
            cnt = 0
    return out

func _format_odds(p: float) -> String:
    if p <= 0.0:
        return "∞"
    var denom := int(round(1.0 / p))
    if denom <= 1:
        return "확정"
    return "1/" + _fmt_num(denom)

func _buy_luck() -> void:
    if luck_boost:
        return
    if gold < 100:
        announce("골드가 부족해요! (100골드 필요)", 1.8)
        play_sfx(tap_stream, -10.0, 0.6)
        return
    gold -= 100
    luck_boost = true
    dirty = true
    save_game()
    refresh_gold()
    announce("행운 포션이 충전됐어요! 다음 부화에 적용돼요", 2.2)
    play_sfx(hatch_stream, -9.0, 1.35)

func _on_hatch_animation_finished() -> void:
    hatching = false
    egg_view.clear_egg()
    if not pending_picked.is_empty():
        _show_reveal(pending_picked, pending_rarity, pending_bonus, pending_perfect, pending_cold)
        pending_picked = {}
    refresh_shop()

func _show_reveal(e: Dictionary, rarity: int, bonus: int, perfect: bool, cold: bool) -> void:
    reveal_rarity = rarity
    if rarity >= 3:
        screen_flash(rarity_colors[rarity], 0.22 + float(rarity) * 0.05)
        shake_left = 0.45
        shake_amp = 5.0 + float(rarity) * 2.0
    var rc: Color = rarity_colors[rarity]
    var banner: String = str(rarity_names[rarity]) + " 등장!!"
    if perfect:
        banner += " (완벽한 부화!)"
    elif cold:
        banner += " (추운 부화…)"
    if pending_lucky:
        banner += " (행운 적용!)"
    reveal_rarity_label.text = banner
    reveal_rarity_label.add_theme_color_override("font_color", rc)
    reveal_texture.texture = load("res://assets/creatures/" + str(e["sprite"]))
    reveal_texture.flip_h = bool(e["flip"])
    reveal_texture.modulate = _tint_of(e)
    reveal_texture.position = Vector2(150, 86)
    reveal_texture.size = Vector2(300, 290)
    reveal_name_label.text = str(e["name"])
    reveal_desc_label.text = str(e["desc"])
    reveal_bonus_label.text = "확률 %s · 부화 보너스 +%d 골드" % [_format_odds(pending_odds_p), bonus]
    reveal_panel.add_theme_stylebox_override("panel", _style(Color(0.14, 0.11, 0.26, 0.99), 20, Color(rc.r, rc.g, rc.b, 0.95)))
    reveal_layer.visible = true
    reveal_panel.scale = Vector2(0.6, 0.6)
    var tw := create_tween()
    tw.tween_property(reveal_panel, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
    reveal_particles.color = rc
    reveal_particles.amount = 40 + rarity * 45
    reveal_particles.restart()
    match rarity:
        0:
            play_sfx(hatch_stream, -8.0, 1.0)
        1:
            play_sfx(hatch_stream, -8.0, 1.25)
        2:
            play_sfx(hatch_stream, -7.0, 1.5)
        3:
            play_sfx(legendary_stream, -5.0, 0.75)
        4:
            play_sfx(legendary_stream, -4.0, 0.6)
            play_sfx(hatch_stream, -7.0, 1.7)
        5:
            play_sfx(legendary_stream, -5.0, 0.85)
        6:
            play_sfx(legendary_stream, -4.0, 0.7)
        7:
            play_sfx(legendary_stream, -4.0, 0.6)
        8:
            play_sfx(legendary_stream, -3.0, 0.55)
            play_sfx(hatch_stream, -7.0, 1.8)
        9:
            play_sfx(legendary_stream, -3.0, 0.5)
            play_sfx(hatch_stream, -6.0, 2.0)

func refresh_gold() -> void:
    gold_label.text = "골드 %d" % gold
    total_label.text = "부화 %d회 · 수집 %d/%d" % [total_hatched, _owned_count(), creatures.size()]
    refresh_shop()

func _owned_count() -> int:
    var n := 0
    for e in creatures:
        if int(owned.get(str(e["id"]), 0)) > 0:
            n += 1
    return n

func refresh_shop() -> void:
    for i in range(shop_buttons.size()):
        var b: Button = shop_buttons[i]
        b.disabled = has_egg or hatching or gold < int(egg_tiers[i]["cost"])
    if pet_button != null:
        pet_button.disabled = not has_egg or hatching
    if luck_button != null:
        luck_button.disabled = luck_boost or gold < 100
        luck_button.text = "행운 적용 중!" if luck_boost else "행운 포션 100골드"

func announce(text: String, dur := 2.0) -> void:
    status_label.text = text
    status_label.modulate.a = 1.0
    announce_left = dur

func float_text(text: String, pos: Vector2, color: Color) -> void:
    var l := Label.new()
    l.text = text
    l.position = pos - Vector2(60, 15)
    l.size = Vector2(120, 30)
    l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    l.add_theme_font_override("font", _font())
    l.add_theme_font_size_override("font_size", 24)
    l.add_theme_color_override("font_color", color)
    l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.6))
    l.add_theme_constant_override("outline_size", 6)
    ui_layer.add_child(l)
    var tw := create_tween()
    tw.set_parallel(true)
    tw.tween_property(l, "position:y", l.position.y - 58.0, 0.9)
    tw.tween_property(l, "modulate:a", 0.0, 0.9)
    tw.set_parallel(false)
    tw.tween_callback(l.queue_free)

func _on_mute_pressed() -> void:
    muted = not muted
    dirty = true
    save_game()
    if bgm_player != null:
        bgm_player.stream_paused = muted
    _sync_mute_button()

func _sync_mute_button() -> void:
    if mute_button != null:
        mute_button.text = "소리 끔" if muted else "소리 켬"

func _notification(what: int) -> void:
    if what == NOTIFICATION_WM_CLOSE_REQUEST:
        save_game()
