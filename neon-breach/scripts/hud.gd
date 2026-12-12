extends CanvasLayer

var wave_label: Label
var score_label: Label
var status_label: Label
var effect_label: Label
var announce_label: Label
var result_title: Label
var result_sub: Label
var font: Font
var announce_left := 0.0

func _ready() -> void:
    layer = 5
    font = SystemFont.new()
    font.font_names = PackedStringArray(["Malgun Gothic", "Noto Sans CJK KR", "Segoe UI", "Arial"])
    wave_label = _make_label(Vector2(24, 16), 22, Color(0.60, 0.95, 1.00))
    score_label = _make_label(Vector2(24, 46), 20, Color(1.00, 0.90, 0.50))
    status_label = _make_label(Vector2(24, 76), 18, Color(0.82, 0.92, 1.00))
    effect_label = _make_label(Vector2(24, 104), 17, Color(1.00, 0.72, 0.95))
    announce_label = _make_centered(Vector2(0, 150), 1280, 60, 36, Color(1.00, 0.95, 0.70))
    var hint := _make_centered(Vector2(0, 686), 1280, 26, 16, Color(0.55, 0.72, 0.88))
    hint.text = "이동: WASD / 방향키   ·   자동 사격   ·   R: 재시작"
    result_title = _make_centered(Vector2(0, 270), 1280, 90, 56, Color(1.00, 0.42, 0.52))
    result_sub = _make_centered(Vector2(0, 370), 1280, 50, 24, Color(0.92, 0.96, 1.00))
    result_title.visible = false
    result_sub.visible = false
    announce_label.visible = false

func _make_label(pos: Vector2, size: int, col: Color) -> Label:
    var l := Label.new()
    l.position = pos
    l.add_theme_font_override("font", font)
    l.add_theme_font_size_override("font_size", size)
    l.add_theme_color_override("font_color", col)
    l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
    l.add_theme_constant_override("outline_size", 5)
    add_child(l)
    return l

func _make_centered(pos: Vector2, w: float, h: float, size: int, col: Color) -> Label:
    var l := _make_label(pos, size, col)
    l.size = Vector2(w, h)
    l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    return l

func update(info: Dictionary) -> void:
    wave_label.text = "WAVE %d / %d" % [info.get("wave", 0), info.get("max_waves", 40)]
    score_label.text = "SCORE  %d" % int(info.get("score", 0))
    var s := "HP %d/%d   SHOT Lv.%d" % [info.get("hp", 0), info.get("max_hp", 5), info.get("shot", 1)]
    var sh := int(info.get("shield", 0))
    if sh > 0:
        s += "   SHIELD x%d" % sh
    var laser := float(info.get("laser", 0.0))
    if laser > 0.0:
        s += "   LASER %.1fs" % laser
    var slow := float(info.get("slow", 0.0))
    if slow > 0.0:
        s += "   SLOW %.1fs" % slow
    status_label.text = s
    effect_label.text = str(info.get("effects", ""))

func announce(text: String, duration: float = 2.0) -> void:
    announce_label.text = text
    announce_label.visible = true
    announce_left = duration
    announce_label.modulate.a = 1.0

func _process(delta: float) -> void:
    if announce_left > 0.0:
        announce_left -= delta
        if announce_left < 0.6:
            announce_label.modulate.a = clamp(announce_left / 0.6, 0.0, 1.0)
        if announce_left <= 0.0:
            announce_label.visible = false

func show_result(title: String, sub: String) -> void:
    result_title.text = title
    result_sub.text = sub
    result_title.visible = title != ""
    result_sub.visible = title != ""
