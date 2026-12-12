extends Node2D

signal hatch_finished
## 알과 둥지를 그리고, 쓰다듬기 하트/반짝이 파티클을 담당한다.

var has_egg := false
var grade := 0
var progress := 0.0
var warmth := 40.0

var time := 0.0
var tap_kick := 0.0
var spot_pos: Array = []
var spot_rad: Array = []
var particles: Array = []

# 부화 애니메이션 상태
var hatch_active := false
var hatch_t := 0.0
var creature_tex: Texture2D = null
var creature_tint := Color.WHITE
var creature_h := 250.0
var burst_color := Color.WHITE
var split_spawned := false
var pop_spawned := false
var wobble_timer := 4.0
var event_active := false
var hatch_rarity := 0

const EGG_RX := 105.0
const EGG_RY := 135.0

var grade_base: Array = [
    Color(0.97, 0.92, 0.80),
    Color(0.62, 0.84, 1.00),
    Color(0.58, 0.44, 0.90),
]
var grade_spot: Array = [
    Color(0.78, 0.57, 0.36),
    Color(1.00, 0.82, 0.30),
    Color(1.00, 0.88, 0.45),
]
var grade_glow: Array = [
    Color(1.00, 0.90, 0.60),
    Color(0.55, 0.85, 1.00),
    Color(0.95, 0.60, 1.00),
]

func _ready() -> void:
    _regen_speckles()

func set_egg(p_grade: int, p_progress: float, p_warmth: float) -> void:
    if p_grade != grade:
        grade = p_grade
        _regen_speckles()
    progress = p_progress
    warmth = p_warmth
    has_egg = true
    queue_redraw()

func clear_egg() -> void:
    has_egg = false
    queue_redraw()

func pulse() -> void:
    tap_kick = 1.0

func spawn_hearts(at_local: Vector2, count: int = 3) -> void:
    for i in range(count):
        particles.append({
            "pos": at_local + Vector2(randf_range(-24.0, 24.0), randf_range(-10.0, 14.0)),
            "vel": Vector2(randf_range(-26.0, 26.0), randf_range(-95.0, -55.0)),
            "life": 0.0,
            "max_life": randf_range(0.7, 1.15),
            "kind": "heart",
            "size": randf_range(7.0, 11.0),
            "color": Color(1.0, 0.45, 0.65),
        })

func spawn_burst(color: Color, count: int) -> void:
    for i in range(count):
        var a := randf() * TAU
        var spd := randf_range(90.0, 340.0)
        particles.append({
            "pos": Vector2(randf_range(-30.0, 30.0), randf_range(-30.0, 20.0)),
            "vel": Vector2(cos(a), sin(a)) * spd,
            "life": 0.0,
            "max_life": randf_range(0.6, 1.4),
            "kind": "spark",
            "size": randf_range(5.0, 12.0),
            "color": color,
        })

func spawn_coins(count: int) -> void:
    for i in range(count):
        particles.append({
            "pos": Vector2(randf_range(-50.0, 50.0), randf_range(-60.0, 10.0)),
            "vel": Vector2(randf_range(-120.0, 120.0), randf_range(-190.0, -90.0)),
            "life": 0.0,
            "max_life": randf_range(0.55, 0.85),
            "kind": "coin",
            "size": randf_range(7.0, 10.0),
            "color": Color(1.0, 0.82, 0.30),
        })

func _regen_speckles() -> void:
    spot_pos.clear()
    spot_rad.clear()
    var rng := RandomNumberGenerator.new()
    rng.seed = 1000 + grade * 777
    for i in range(16):
        var a := rng.randf() * TAU
        var d := rng.randf_range(0.18, 0.82)
        var p := Vector2(cos(a) * EGG_RX, sin(a) * EGG_RY) * d
        if p.y < 0.0:
            p.x *= 0.82
        spot_pos.append(p)
        spot_rad.append(rng.randf_range(5.0, 12.0))

func _process(delta: float) -> void:
    time += delta
    var amp := 0.008 + (progress / 100.0) * 0.045
    var speed := 2.2 + (progress / 100.0) * 3.2
    if hatch_active:
        rotation = sin(time * 30.0) * 0.10 * (1.0 - hatch_t * 0.55)
        scale = Vector2.ONE
    elif has_egg:
        rotation = sin(time * speed) * amp + sin(time * 23.0) * 0.02 * tap_kick
        var sc := 1.0 + 0.05 * tap_kick + 0.012 * sin(time * 1.8)
        scale = Vector2(sc, 2.0 - sc)
    else:
        rotation = 0.0
        scale = Vector2.ONE
    tap_kick = max(0.0, tap_kick - delta * 3.2)
    if hatch_active:
        var prev_t := hatch_t
        hatch_t = minf(1.0, hatch_t + delta / 1.7)
        if prev_t < 0.35 and hatch_t >= 0.35 and not split_spawned:
            split_spawned = true
            spawn_burst(burst_color, 42)
        if prev_t < 0.55 and hatch_t >= 0.55 and not pop_spawned:
            pop_spawned = true
            spawn_burst(Color.WHITE, 22)
        if hatch_t >= 1.0:
            hatch_active = false
            hatch_finished.emit()
    if has_egg and not hatch_active:
        wobble_timer -= delta
        if wobble_timer <= 0.0:
            wobble_timer = randf_range(3.5, 8.0)
            tap_kick = maxf(tap_kick, 0.55)
    if has_egg and not hatch_active and progress > 70.0 and randf() < delta * 2.5:
        var gl2: Color = grade_glow[grade]
        particles.append({
            "pos": Vector2(randf_range(-70.0, 70.0), randf_range(-110.0, 30.0)),
            "vel": Vector2(randf_range(-12.0, 12.0), randf_range(-45.0, -18.0)),
            "life": 0.0,
            "max_life": randf_range(0.8, 1.5),
            "kind": "spark",
            "size": randf_range(4.0, 8.0),
            "color": gl2,
        })
    # particles
    for p in particles:
        p["life"] += delta
        p["pos"] += p["vel"] * delta
        if p["kind"] == "heart":
            p["vel"].x += sin(time * 9.0 + p["life"] * 7.0) * 30.0 * delta
            p["vel"] *= 1.0 - delta * 0.6
        elif p["kind"] == "coin":
            p["vel"].y += 300.0 * delta
            p["vel"].x *= 1.0 - delta * 0.8
        else:
            p["vel"] *= 1.0 - delta * 1.8
    particles = particles.filter(func(p): return p["life"] < p["max_life"])
    queue_redraw()

func _egg_points() -> PackedVector2Array:
    var pts := PackedVector2Array()
    var steps := 44
    for i in range(steps + 1):
        var a := TAU * float(i) / float(steps)
        var p := Vector2(cos(a) * EGG_RX, sin(a) * EGG_RY)
        if p.y < 0.0:
            p.x *= 1.0 + (p.y / EGG_RY) * 0.24
        pts.append(p)
    return pts

func start_hatch(tex: Texture2D, tint: Color, disp_h: float, col: Color, p_rarity: int = -1) -> void:
    creature_tex = tex
    creature_tint = tint
    creature_h = disp_h
    burst_color = col
    hatch_rarity = p_rarity
    hatch_active = true
    hatch_t = 0.0
    split_spawned = false
    pop_spawned = false
    progress = 100.0
    has_egg = true
    queue_redraw()

func skip_hatch() -> void:
    if not hatch_active:
        return
    hatch_active = false
    hatch_t = 1.0
    hatch_finished.emit()

func _ease_out_back(x: float) -> float:
    var c1 := 1.70158
    var c3: float = c1 + 1.0
    var x1: float = x - 1.0
    return 1.0 + c3 * pow(x1, 3.0) + c1 * pow(x1, 2.0)

func _inside(p: Vector2, split_y: float, keep_top: bool) -> bool:
    return p.y <= split_y if keep_top else p.y >= split_y

func _clip_halfplane(poly: PackedVector2Array, split_y: float, keep_top: bool) -> PackedVector2Array:
    var out := PackedVector2Array()
    var n := poly.size()
    if n == 0:
        return out
    for i in range(n):
        var cur: Vector2 = poly[i]
        var nxt: Vector2 = poly[(i + 1) % n]
        var cur_in := _inside(cur, split_y, keep_top)
        var nxt_in := _inside(nxt, split_y, keep_top)
        if cur_in:
            out.append(cur)
        if cur_in != nxt_in:
            var t: float = (split_y - cur.y) / (nxt.y - cur.y)
            out.append(cur.lerp(nxt, t))
    return out

func _xform_pt(p: Vector2, pivot: Vector2, angle: float, offset: Vector2) -> Vector2:
    var v := p - pivot
    var c := cos(angle)
    var s := sin(angle)
    return pivot + Vector2(v.x * c - v.y * s, v.x * s + v.y * c) + offset

func _xform_pts(pts: PackedVector2Array, pivot: Vector2, angle: float, offset: Vector2) -> PackedVector2Array:
    var out := PackedVector2Array()
    for p in pts:
        out.append(_xform_pt(p, pivot, angle, offset))
    return out

func _draw() -> void:
    _draw_nest_back()
    if has_egg:
        _draw_egg()
    _draw_nest_front()
    _draw_particles()

func _draw_nest_back() -> void:
    var cy := 92.0
    # 그림자
    _ellipse(Vector2(0, cy + 34), Vector2(190, 30), Color(0, 0, 0, 0.25))
    # 둥지 본체
    _ellipse(Vector2(0, cy), Vector2(180, 52), Color(0.42, 0.28, 0.14))
    _ellipse(Vector2(0, cy - 6), Vector2(168, 46), Color(0.55, 0.38, 0.20))
    # 나뭇가지 선
    for i in range(9):
        var fx := -1.0 + float(i) / 4.0
        var col := Color(0.62, 0.44, 0.24).lerp(Color(0.35, 0.22, 0.10), fmod(float(i) * 0.37, 1.0))
        draw_line(Vector2(fx * 150.0, cy + 26.0 + fmod(float(i) * 13.7, 14.0)), Vector2(fx * 168.0, cy - 8.0 - fmod(float(i) * 7.3, 16.0)), col, 5.0)

func _draw_nest_front() -> void:
    var cy := 92.0
    # 둥지 앞쪽 테두리 (알을 살짝 가려 안긴 느낌)
    var arc := PackedVector2Array()
    for i in range(25):
        var a := PI * float(i) / 24.0
        arc.append(Vector2(cos(a) * 176.0, cy + 6.0 + sin(a) * 46.0))
    draw_polyline(arc, Color(0.66, 0.47, 0.26), 9.0, true)
    var arc2 := PackedVector2Array()
    for i in range(25):
        var a := PI * float(i) / 24.0
        arc2.append(Vector2(cos(a) * 150.0, cy + 16.0 + sin(a) * 38.0))
    draw_polyline(arc2, Color(0.50, 0.34, 0.18), 7.0, true)

func _draw_egg() -> void:
    var base: Color = grade_base[grade]
    var spot: Color = grade_spot[grade]
    var glow: Color = grade_glow[grade]
    var prog := progress / 100.0
    var pulse_a := 0.10 + 0.05 * sin(time * 3.0) + prog * 0.12
    if warmth > 85.0:
        glow = glow.lerp(Color(1.0, 0.45, 0.25), 0.45)
    if event_active:
        glow = glow.lerp(Color(1.0, 0.85, 0.35), 0.5)
    if hatch_active and hatch_t < 0.35:
        pulse_a += (0.35 - hatch_t) * 0.9
    if hatch_active and hatch_t >= 0.35:
        _draw_split_egg(base, spot)
        return
    # 후광
    for i in range(3):
        var r := 165.0 + float(i) * 26.0 + prog * 22.0 + sin(time * 2.0 + float(i)) * 4.0
        _ellipse(Vector2.ZERO, Vector2(r, r * 1.18), Color(glow.r, glow.g, glow.b, pulse_a * (1.0 - float(i) * 0.28)))
    if hatch_active and hatch_t < 0.35 and hatch_rarity >= 3:
        var beam_a: float = (0.10 + float(hatch_rarity) * 0.02) * (0.7 + 0.3 * sin(time * 9.0))
        draw_colored_polygon(PackedVector2Array([Vector2(-38, -110), Vector2(38, -110), Vector2(120, -430), Vector2(-120, -430)]), Color(burst_color.r, burst_color.g, burst_color.b, beam_a))
        _ellipse(Vector2(0, 0), Vector2(150.0 + 30.0 * sin(time * 7.0), 180.0 + 36.0 * sin(time * 7.0)), Color(burst_color.r, burst_color.g, burst_color.b, 0.10))
    # 몸통
    var pts := _egg_points()
    draw_colored_polygon(pts, base)
    # 아래쪽 음영
    var shade_pts := PackedVector2Array()
    for i in range(23):
        var a := PI * float(i) / 22.0
        shade_pts.append(Vector2(cos(a) * EGG_RX * 0.97, sin(a) * EGG_RY * 0.97 + 4.0))
    draw_polyline(shade_pts, Color(base.r * 0.72, base.g * 0.72, base.b * 0.78, 0.55), 10.0, true)
    # 반점
    for i in range(spot_pos.size()):
        var alpha := 0.55 if grade == 0 else 0.8
        if grade == 2:
            alpha = 0.65 + 0.3 * sin(time * 2.4 + float(i) * 1.7)
        draw_circle(spot_pos[i], spot_rad[i], Color(spot.r, spot.g, spot.b, alpha))
    # 하이라이트
    _ellipse(Vector2(-38, -52), Vector2(26, 44), Color(1, 1, 1, 0.28))
    _draw_face()
    # 균열 단계
    if progress >= 25.0:
        _draw_crack(PackedVector2Array([Vector2(-8, -128), Vector2(4, -104), Vector2(-6, -84), Vector2(10, -62), Vector2(2, -44)]))
    if progress >= 50.0:
        _draw_crack(PackedVector2Array([Vector2(-30, -118), Vector2(-44, -96), Vector2(-34, -74), Vector2(-52, -54)]))
        _draw_crack(PackedVector2Array([Vector2(26, -110), Vector2(40, -90), Vector2(30, -70)]))
    if progress >= 75.0:
        _draw_crack(PackedVector2Array([Vector2(-52, -54), Vector2(-34, -36), Vector2(-44, -16), Vector2(-28, 4)]))
        _draw_crack(PackedVector2Array([Vector2(30, -70), Vector2(48, -52), Vector2(40, -30), Vector2(54, -12)]))
        _draw_crack(PackedVector2Array([Vector2(2, -44), Vector2(-8, -24), Vector2(6, -6)]))
    if progress >= 90.0:
        # 빛이 새어나오는 틈
        draw_circle(Vector2(2, -52), 12.0 + 3.0 * sin(time * 6.0), Color(1, 1, 1, 0.35))
    if hatch_active and hatch_t < 0.35:
        # 갈라지는 균열이 빛난다
        draw_polyline(PackedVector2Array([Vector2(-8, -128), Vector2(4, -104), Vector2(-6, -84), Vector2(10, -62), Vector2(2, -44)]), Color(1, 1, 1, 0.85), 5.0, true)
        draw_circle(Vector2(0, -30), 30.0 + 8.0 * sin(time * 34.0), Color(1, 1, 1, 0.16))

func _draw_split_egg(base: Color, spot: Color) -> void:
    var split_y := -12.0
    var pivot := Vector2(0, split_y)
    var ease_t: float = clampf((hatch_t - 0.35) / 0.65, 0.0, 1.0)
    var pop_raw: float = clampf((hatch_t - 0.5) / 0.5, 0.0, 1.0)
    var pop := _ease_out_back(pop_raw)
    var pts := _egg_points()
    # 아래 껍데기
    var bot_off := Vector2(0, 18.0 * ease_t)
    var bot_angle := 0.20 * ease_t
    draw_colored_polygon(_xform_pts(_clip_halfplane(pts, split_y, false), pivot, bot_angle, bot_off), base.darkened(0.12))
    for i in range(spot_pos.size()):
        var sp: Vector2 = spot_pos[i]
        if sp.y >= split_y:
            draw_circle(_xform_pt(sp, pivot, bot_angle, bot_off), spot_rad[i], Color(spot.r, spot.g, spot.b, 0.7))
    # 튀어나오는 동물
    if creature_tex != null and pop > 0.02:
        var th: float = creature_h * pop
        var tw: float = th * float(creature_tex.get_width()) / float(creature_tex.get_height())
        var cy := 26.0 - th * 0.32
        var tc := creature_tint
        tc.a = clampf(pop, 0.0, 1.0)
        draw_texture_rect(creature_tex, Rect2(Vector2(-tw * 0.5, cy - th * 0.5), Vector2(tw, th)), false, tc)
        if hatch_rarity >= 3 and pop > 0.3:
            var ac: Color = burst_color
            ac.a = 0.55 * clampf(pop, 0.0, 1.0)
            var ring_pts := PackedVector2Array()
            for i in range(25):
                var aa: float = TAU * float(i) / 24.0 + time * 1.5
                ring_pts.append(Vector2(cos(aa) * tw * 0.62, cy + sin(aa) * th * 0.62))
            draw_polyline(ring_pts, ac, 3.0, true)
            for i in range(8):
                var ab: float = time * 2.5 + TAU * float(i) / 8.0
                draw_circle(Vector2(cos(ab) * tw * 0.62, cy + sin(ab) * th * 0.62), 5.0, ac)
    # 위 껍데기 (날아가듯 분리)
    var top_off := Vector2(-26.0 * ease_t, -105.0 * ease_t)
    var top_angle := -0.55 * ease_t
    draw_colored_polygon(_xform_pts(_clip_halfplane(pts, split_y, true), pivot, top_angle, top_off), base.lightened(0.06))
    for i in range(spot_pos.size()):
        var sp2: Vector2 = spot_pos[i]
        if sp2.y < split_y:
            draw_circle(_xform_pt(sp2, pivot, top_angle, top_off), spot_rad[i], Color(spot.r, spot.g, spot.b, 0.7))

func _draw_face() -> void:
    if hatch_active and hatch_t >= 0.35:
        return
    var dark := Color(0.22, 0.16, 0.12, 0.9)
    var eye_y := -30.0
    _ellipse(Vector2(-50, -10), Vector2(13, 8), Color(1.0, 0.55, 0.65, 0.45))
    _ellipse(Vector2(50, -10), Vector2(13, 8), Color(1.0, 0.55, 0.65, 0.45))
    if warmth > 85.0:
        for sx in [-34.0, 34.0]:
            draw_line(Vector2(sx - 8, eye_y - 7), Vector2(sx + 8, eye_y + 7), dark, 2.6, true)
            draw_line(Vector2(sx - 8, eye_y + 7), Vector2(sx + 8, eye_y - 7), dark, 2.6, true)
        draw_polyline(PackedVector2Array([Vector2(-10, -8), Vector2(-5, -13), Vector2(0, -8), Vector2(5, -13), Vector2(10, -8)]), dark, 2.5, true)
    elif warmth < 25.0:
        for sx in [-34.0, 34.0]:
            draw_line(Vector2(sx - 8, eye_y), Vector2(sx + 8, eye_y), dark, 2.6, true)
        draw_arc(Vector2(0, -4), 4.0, 0.0, TAU, 12, dark, 2.5, true)
    else:
        var blink: bool = fmod(time, 3.7) < 0.12
        for sx in [-34.0, 34.0]:
            if blink:
                draw_line(Vector2(sx - 8, eye_y), Vector2(sx + 8, eye_y), dark, 2.8, true)
            else:
                draw_arc(Vector2(sx, eye_y + 2), 9.0, PI, TAU, 12, dark, 3.0, true)
        draw_arc(Vector2(0, -14), 8.0, PI * 0.15, PI * 0.85, 12, dark, 2.5, true)

func _draw_crack(line: PackedVector2Array) -> void:
    draw_polyline(line, Color(0.16, 0.12, 0.10, 0.9), 3.5, true)

func _ellipse(center: Vector2, radii: Vector2, color: Color) -> void:
    var pts := PackedVector2Array()
    var steps := 36
    for i in range(steps + 1):
        var a := TAU * float(i) / float(steps)
        pts.append(center + Vector2(cos(a) * radii.x, sin(a) * radii.y))
    draw_colored_polygon(pts, color)

func _draw_particles() -> void:
    for p in particles:
        var t: float = clampf(float(p["life"]) / float(p["max_life"]), 0.0, 1.0)
        var a: float = 1.0 - t
        var col: Color = p["color"]
        col.a = a
        if p["kind"] == "heart":
            _draw_heart(p["pos"], p["size"], col)
        elif p["kind"] == "coin":
            _draw_coin(p["pos"], p["size"], col, p["life"])
        else:
            _draw_spark(p["pos"], p["size"] * (0.5 + t * 0.5), col)

func _draw_heart(center: Vector2, s: float, color: Color) -> void:
    draw_circle(center + Vector2(-s * 0.45, -s * 0.3), s * 0.55, color)
    draw_circle(center + Vector2(s * 0.45, -s * 0.3), s * 0.55, color)
    var tri := PackedVector2Array([center + Vector2(-s * 0.95, -s * 0.1), center + Vector2(s * 0.95, -s * 0.1), center + Vector2(0, s * 1.05)])
    draw_colored_polygon(tri, color)

func _draw_coin(center: Vector2, s: float, color: Color, life: float) -> void:
    var sq: float = absf(cos(life * 11.0)) * 0.65 + 0.35
    _ellipse(center, Vector2(s * sq, s), color)
    _ellipse(center, Vector2(s * sq * 0.62, s * 0.62), Color(1.0, 0.95, 0.62, color.a))

func _draw_spark(center: Vector2, s: float, color: Color) -> void:
    var pts := PackedVector2Array()
    for i in range(8):
        var a := TAU * float(i) / 8.0 + PI / 8.0
        var r := s if i % 2 == 0 else s * 0.38
        pts.append(center + Vector2(cos(a), sin(a)) * r)
    draw_colored_polygon(pts, color)
