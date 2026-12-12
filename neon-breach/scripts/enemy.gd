extends Area2D

var hp := 1.0
var max_hp := 1.0
var speed := 90.0
var wave_num := 1
var tier := 0
var kind := "asteroid"
var visual := "asteroid"
var is_boss := false
var is_elite := false
var dead := false
var t := 0.0
var fire_timer := 1.0
var spin := 0.0
var flash := 0.0
var score_value := 10
var home_x := 0.0
var phase := 0
var phase_timer := 0.0
var rock_points: PackedVector2Array
var sprite: Sprite2D = null

func setup(p_wave: int, p_tier: int, p_kind: String, p_boss: bool, p_elite: bool, pos: Vector2) -> void:
    wave_num = p_wave
    tier = p_tier
    kind = p_kind
    is_boss = p_boss
    is_elite = p_elite
    global_position = pos
    home_x = pos.x
    fire_timer = randf_range(0.8, 1.8)
    _setup_visual()
    hp = 3.0 + wave_num * 0.8
    speed = min(78.0 + wave_num * 1.5, 150.0)
    score_value = 10 + wave_num * 2
    match kind:
        "asteroid":
            speed = 70.0 + wave_num
        "meteor":
            hp = 2.0 + wave_num * 0.4
            speed = 140.0 + wave_num
        "swarm":
            hp = 2.0 + wave_num * 0.2
            speed = 120.0 + wave_num
        "jelly":
            hp += 1.0
            speed = 55.0 + wave_num
        "bat":
            hp += 1.0
            speed = 85.0 + wave_num
        "saucer":
            hp += 3.0
            speed = 68.0 + wave_num
        "alien":
            hp += 2.0
            speed = 62.0 + wave_num
    if is_elite:
        hp = 24.0 + wave_num * 1.5
        speed = 70.0
        score_value = 160 + wave_num * 5
    if is_boss:
        hp = 70.0 + wave_num * 5.0
        speed = 60.0
        score_value = 1000 + wave_num * 20
    max_hp = hp

func _setup_visual() -> void:
    if is_boss:
        visual = "boss"
    elif is_elite:
        visual = "demon"
    else:
        match kind:
            "meteor":
                visual = "meteor"
            "swarm":
                visual = "swarm"
            "jelly":
                visual = "jelly"
            "bat":
                visual = "bat"
            "saucer":
                visual = "saucer"
            "alien":
                visual = "alien"
            _:
                visual = "asteroid"
    var rng := RandomNumberGenerator.new()
    var seed_val: int = int(home_x * 13.0) + wave_num * 101 + kind.length()
    rng.seed = seed_val
    rock_points = PackedVector2Array()
    for i in range(9):
        var a := TAU * float(i) / 9.0
        var r := rng.randf_range(11.0, 18.0)
        rock_points.append(Vector2(cos(a), sin(a)) * r)

func _ready() -> void:
    collision_layer = 4
    collision_mask = 1 | 2
    add_to_group("enemies")
    if is_boss:
        add_to_group("boss")
    var shape := CircleShape2D.new()
    shape.radius = 26.0 if is_boss else (18.0 if is_elite else (9.0 if kind == "swarm" else 14.0))
    var col := CollisionShape2D.new()
    col.shape = shape
    add_child(col)
    area_entered.connect(_on_area_entered)
    z_index = 3
    _setup_sprite()

func _sprite_path() -> String:
    if is_boss:
        return "res://assets/sprites/higgsfield/boss_ship.png"
    if is_elite:
        return "res://assets/sprites/higgsfield/enemy_ship.png"
    match kind:
        "meteor":
            return "res://assets/sprites/clean/enemy_09.png"
        "asteroid":
            return "res://assets/sprites/higgsfield/asteroid.png"
        "swarm":
            return "res://assets/sprites/clean/enemy_10.png"
        "jelly":
            return "res://assets/sprites/clean/enemy_02.png"
        "bat":
            return "res://assets/sprites/clean/enemy_03.png"
        "alien":
            return "res://assets/sprites/higgsfield/enemy_ship.png"
        "saucer":
            return "res://assets/sprites/higgsfield/enemy_saucer.png"
        _:
            pass
    var pool := [
        "res://assets/sprites/clean/enemy_01.png", "res://assets/sprites/clean/enemy_02.png",
        "res://assets/sprites/clean/enemy_03.png", "res://assets/sprites/clean/enemy_04.png",
        "res://assets/sprites/clean/enemy_05.png", "res://assets/sprites/clean/enemy_06.png",
        "res://assets/sprites/clean/enemy_07.png", "res://assets/sprites/clean/enemy_08.png",
        "res://assets/sprites/clean/enemy_09.png", "res://assets/sprites/clean/enemy_10.png",
        "res://assets/sprites/clean/enemy_11.png", "res://assets/sprites/clean/enemy_12.png",
    ]
    return pool[tier % pool.size()]

func _setup_sprite() -> void:
    var path := _sprite_path()
    if not ResourceLoader.exists(path):
        return
    var tex := load(path) as Texture2D
    if tex == null:
        return
    sprite = Sprite2D.new()
    sprite.texture = tex
    var s := 0.24
    if is_boss:
        s = 0.29
    elif is_elite:
        s = 0.105
    elif kind == "alien":
        s = 0.08
    elif kind == "saucer":
        s = 0.10
    elif kind == "asteroid":
        s = 46.0 / float(tex.get_width())
    sprite.scale = Vector2(s, s)
    if is_boss:
        sprite.position = Vector2(0, 6)
    add_child(sprite)

func _game() -> Node:
    return get_tree().get_first_node_in_group("game")

func _physics_process(delta: float) -> void:
    if dead:
        return
    var g := _game()
    if g == null:
        return
    var d: float = delta * float(g.get_enemy_time_scale())
    t += d
    spin += d * (2.0 if visual == "asteroid" or visual == "meteor" else 0.8)
    flash = max(0.0, flash - d)
    if sprite != null:
        sprite.modulate = Color(2.0, 2.0, 2.0, 1.0) if flash > 0.0 else Color(1, 1, 1, 1)
    if is_boss:
        _boss_move(d, g)
    elif is_elite:
        _elite_move(d, g)
    else:
        match kind:
            "jelly":
                global_position.y += speed * d
                global_position.x = home_x + sin(t * 1.2) * 70.0
            "bat":
                global_position.y += speed * d
                global_position.x = home_x + sin(t * 1.5) * 45.0
            "saucer", "alien":
                if global_position.y < 130.0:
                    global_position.y += speed * d
                else:
                    global_position.x = home_x + sin(t * 1.0) * 60.0
                    fire_timer -= d
                    if fire_timer <= 0.0:
                        fire_timer = 1.6
                        _straight(g, 1, 165.0)
            _:
                global_position.y += speed * d
    if global_position.y > get_viewport_rect().size.y + 60.0:
        global_position.y = -60.0
    queue_redraw()

func _boss_move(d: float, g: Node) -> void:
    if global_position.y < 148.0:
        global_position.y += 70.0 * d
        return
    global_position.x = 640.0 + sin(t * 0.4) * 220.0
    phase_timer += d
    if phase_timer > 6.0:
        phase_timer = 0.0
        phase = (phase + 1) % 2
    fire_timer -= d
    if fire_timer <= 0.0:
        if phase == 0:
            _ring(g, 12, 160.0)
            fire_timer = 1.5
        else:
            _straight(g, 3, 185.0)
            fire_timer = 1.2

func _elite_move(d: float, g: Node) -> void:
    if global_position.y < 150.0:
        global_position.y += 65.0 * d
        return
    global_position.x = home_x + sin(t * 1.0) * 120.0
    fire_timer -= d
    if fire_timer <= 0.0:
        fire_timer = 1.4
        _straight(g, 3, 185.0)

func _straight(g: Node, count: int, spd: float) -> void:
    for i in range(count):
        var offset := (float(i) - float(count - 1) / 2.0) * 14.0
        g.spawn_bullet(global_position + Vector2(offset, 12.0), Vector2(0.0, spd), false, 1.0, false, Color(1.0, 0.45, 0.60), 4.5)

func _ring(g: Node, count: int, spd: float) -> void:
    for i in range(count):
        var a := TAU * float(i) / float(count) + spin
        g.spawn_bullet(global_position, Vector2(cos(a), sin(a)) * spd, false, 1.0, false, Color(1.0, 0.45, 0.75), 4.5)

func take_damage(amount: float, _source: Object = null) -> void:
    if dead:
        return
    hp -= amount
    flash = 0.09
    if hp <= 0.0:
        die()

func die() -> void:
    if dead:
        return
    dead = true
    var g := _game()
    if g != null:
        g.on_enemy_died(self)
        g.spawn_explosion(global_position, _color(), is_boss or is_elite)
    queue_free()

func _on_area_entered(area: Area2D) -> void:
    if dead:
        return
    if area.is_in_group("player") and area.has_method("hit"):
        area.hit(1)

func _color() -> Color:
    if is_boss:
        return Color(1.00, 0.22, 0.50)
    if is_elite:
        return Color(1.00, 0.76, 0.18)
    var pal := [
        Color(1.00, 0.35, 0.40), Color(1.00, 0.55, 0.25), Color(1.00, 0.85, 0.25),
        Color(0.50, 1.00, 0.45), Color(0.25, 0.95, 0.95), Color(0.35, 0.55, 1.00),
        Color(0.70, 0.40, 1.00), Color(1.00, 0.42, 0.88),
    ]
    var idx: int = clamp(tier, 0, 7)
    return pal[idx]

func _tint(base: Color) -> Color:
    var c := _color()
    return base.lerp(c, 0.24)

func _draw() -> void:
    var col := _color()
    if flash > 0.0:
        col = Color(1, 1, 1)
    if sprite != null and sprite.texture != null:
        if is_elite or is_boss:
            var bar_w := 58.0
            var ratio: float = clamp(hp / max_hp, 0.0, 1.0)
            var y := -46.0 if is_boss else -34.0
            draw_rect(Rect2(Vector2(-bar_w * 0.5, y), Vector2(bar_w, 5.0)), Color(0.06, 0.06, 0.10, 0.9))
            draw_rect(Rect2(Vector2(-bar_w * 0.5, y), Vector2(bar_w * ratio, 5.0)), Color(0.30, 1.00, 0.50, 0.95))
        return
    match visual:
        "boss":
            _draw_boss(col)
        "demon":
            _draw_demon(col)
        "meteor":
            _draw_meteor(col)
        "jelly":
            _draw_jelly(col)
        "bat":
            _draw_bat(col)
        "alien":
            _draw_alien(col)
        "saucer":
            _draw_saucer(col)
        "swarm":
            _draw_asteroid(col, 0.65)
        _:
            _draw_asteroid(col, 1.0)
    if is_elite or is_boss:
        var bar_w := 58.0
        var ratio: float = clamp(hp / max_hp, 0.0, 1.0)
        var y := -46.0 if is_boss else -34.0
        draw_rect(Rect2(Vector2(-bar_w * 0.5, y), Vector2(bar_w, 5.0)), Color(0.06, 0.06, 0.10, 0.9))
        draw_rect(Rect2(Vector2(-bar_w * 0.5, y), Vector2(bar_w * ratio, 5.0)), Color(0.30, 1.00, 0.50, 0.95))

func _draw_asteroid(col: Color, s: float) -> void:
    var pts := PackedVector2Array()
    for p in rock_points:
        pts.append(p * s)
    draw_colored_polygon(pts, _tint(Color(0.40, 0.38, 0.44)))
    var loop := PackedVector2Array(pts)
    loop.append(pts[0])
    draw_polyline(loop, Color(0.76, 0.74, 0.80, 0.9), 1.5, true)
    draw_circle(Vector2(-4, 3) * s, 3.6 * s, Color(0.20, 0.19, 0.25, 0.85))
    draw_circle(Vector2(5, -2) * s, 2.6 * s, Color(0.20, 0.19, 0.25, 0.85))
    var cracks: int = 1 + int(floor(float(tier) / 3.0))
    for i in range(cracks):
        var a := 0.4 + float(i) * 1.8 + tier * 0.2
        draw_arc(Vector2.ZERO, 9.0 * s, a, a + 0.8, 10, Color(col.r, col.g, col.b, 0.9), 1.5)

func _draw_meteor(col: Color) -> void:
    var tail := PackedVector2Array([Vector2(-5, -8), Vector2(-11, -24), Vector2(0, -42), Vector2(11, -24), Vector2(5, -8)])
    draw_colored_polygon(tail, Color(1.0, 0.42, 0.12, 0.32))
    draw_polyline(tail, Color(1.0, 0.68, 0.20, 0.75), 2.0, true)
    _draw_asteroid(col, 0.92)

func _draw_jelly(col: Color) -> void:
    var body := _tint(Color(0.35, 0.45, 0.85))
    draw_arc(Vector2(0, 3), 14.0, PI, TAU, 22, Color(body.r, body.g, body.b, 0.95), 5.0)
    draw_circle(Vector2(0, 3), 12.0, Color(body.r, body.g, body.b, 0.55))
    var arms: int = 4 + int(floor(float(tier) / 3.0))
    for i in range(arms):
        var x := -10.0 + 20.0 * float(i) / float(max(1, arms - 1))
        var pts := PackedVector2Array([
            Vector2(x, 7), Vector2(x + sin(t * 3.0 + float(i)) * 3.0, 14.0),
            Vector2(x + sin(t * 3.0 + float(i) + 1.0) * 4.0, 22.0)
        ])
        draw_polyline(pts, Color(col.r, col.g, col.b, 0.8), 2.0, true)
    draw_circle(Vector2(-4, 1), 2.2, Color(1, 1, 1, 0.95))
    draw_circle(Vector2(4, 1), 2.2, Color(1, 1, 1, 0.95))
    draw_circle(Vector2(-4, 1), 1.0, Color(0.1, 0.1, 0.2))
    draw_circle(Vector2(4, 1), 1.0, Color(0.1, 0.1, 0.2))

func _draw_bat(col: Color) -> void:
    var flap := sin(t * 7.0) * 5.0
    var wing_l := PackedVector2Array([Vector2(-2, -2), Vector2(-17, -7 - flap), Vector2(-24, 5), Vector2(-11, 4), Vector2(-2, 9)])
    var wing_r := PackedVector2Array([Vector2(2, -2), Vector2(17, -7 - flap), Vector2(24, 5), Vector2(11, 4), Vector2(2, 9)])
    var wc := _tint(Color(0.30, 0.16, 0.38))
    draw_colored_polygon(wing_l, Color(wc.r, wc.g, wc.b, 0.92))
    draw_colored_polygon(wing_r, Color(wc.r, wc.g, wc.b, 0.92))
    draw_polyline(wing_l, Color(col.r, col.g, col.b, 0.85), 1.5, true)
    draw_polyline(wing_r, Color(col.r, col.g, col.b, 0.85), 1.5, true)
    draw_circle(Vector2(0, 2), 8.0, Color(0.14, 0.10, 0.20))
    draw_circle(Vector2(-3, 0), 2.0, col)
    draw_circle(Vector2(3, 0), 2.0, col)

func _draw_alien(col: Color) -> void:
    var body := _tint(Color(0.25, 0.62, 0.40))
    draw_circle(Vector2(0, 1), 13.0, Color(body.r, body.g, body.b, 0.95))
    draw_arc(Vector2(0, 1), 13.0, 0.0, TAU, 20, Color(col.r, col.g, col.b, 0.85), 1.5)
    draw_polyline(PackedVector2Array([Vector2(-5, -10), Vector2(-9, -20)]), Color(body.r, body.g, body.b), 2.0, true)
    draw_polyline(PackedVector2Array([Vector2(5, -10), Vector2(9, -20)]), Color(body.r, body.g, body.b), 2.0, true)
    draw_circle(Vector2(-9, -20), 2.0, col)
    draw_circle(Vector2(9, -20), 2.0, col)
    draw_circle(Vector2(0, -2), 7.0, Color(1, 1, 1, 0.92))
    draw_circle(Vector2(sin(t * 1.2) * 2.0, -2), 3.0, Color(0.10, 0.10, 0.18))

func _draw_saucer(col: Color) -> void:
    var hull := PackedVector2Array([Vector2(-19, 0), Vector2(-11, -7), Vector2(11, -7), Vector2(19, 0), Vector2(11, 7), Vector2(-11, 7)])
    draw_colored_polygon(hull, _tint(Color(0.25, 0.30, 0.44)))
    draw_polyline(hull, Color(col.r, col.g, col.b, 0.9), 2.0, true)
    draw_arc(Vector2(0, -4), 10.0, PI, TAU, 16, Color(0.65, 0.85, 1.0, 0.85), 3.0)
    for i in range(-2, 3):
        var blink: float = 0.4 + 0.6 * abs(sin(t * 2.5 + float(i)))
        draw_circle(Vector2(float(i) * 7.0, 3.0), 2.0, Color(col.r, col.g, col.b, blink))

func _draw_demon(col: Color) -> void:
    draw_circle(Vector2.ZERO, 26.0, Color(col.r, col.g, col.b, 0.12))
    var horn_l := PackedVector2Array([Vector2(-8, -8), Vector2(-18, -22), Vector2(-3, -11)])
    var horn_r := PackedVector2Array([Vector2(8, -8), Vector2(18, -22), Vector2(3, -11)])
    draw_colored_polygon(horn_l, Color(0.85, 0.75, 0.55))
    draw_colored_polygon(horn_r, Color(0.85, 0.75, 0.55))
    var head := PackedVector2Array()
    for i in range(6):
        var a := TAU * float(i) / 6.0 + PI / 6.0
        head.append(Vector2(cos(a), sin(a)) * 15.0)
    draw_colored_polygon(head, _tint(Color(0.42, 0.10, 0.18)))
    draw_polyline(head, Color(col.r, col.g, col.b, 0.9), 2.0, true)
    draw_circle(Vector2(-6, -2), 3.5, col)
    draw_circle(Vector2(6, -2), 3.5, col)
    draw_circle(Vector2(-6, -2), 1.5, Color(1, 1, 1))
    draw_circle(Vector2(6, -2), 1.5, Color(1, 1, 1))
    draw_polyline(PackedVector2Array([Vector2(-7, 6), Vector2(-4, 11), Vector2(-1, 6)]), Color(1, 1, 1, 0.9), 1.5, true)
    draw_polyline(PackedVector2Array([Vector2(1, 6), Vector2(4, 11), Vector2(7, 6)]), Color(1, 1, 1, 0.9), 1.5, true)
    draw_arc(Vector2.ZERO, 24.0, spin, spin + PI * 1.5, 26, Color(col.r, col.g, col.b, 0.75), 2.0)

func _draw_boss(col: Color) -> void:
    draw_circle(Vector2.ZERO, 32.0 * 0.8, Color(col.r, col.g, col.b, 0.14))
    for i in range(8):
        var a := TAU * float(i) / 8.0 + spin * 0.5
        var wob := sin(t * 2.0 + float(i)) * 7.0
        var p1 := Vector2(cos(a), sin(a)) * 18.0
        var p2 := Vector2(cos(a), sin(a)) * 32.0 + Vector2(cos(a + PI / 2.0), sin(a + PI / 2.0)) * wob
        draw_polyline(PackedVector2Array([p1, p2]), Color(col.r, col.g, col.b, 0.55), 3.0, true)
    draw_circle(Vector2.ZERO, 24.0 * 0.9, Color(0.13, 0.05, 0.18, 0.96))
    draw_circle(Vector2(0, -2), 13.0 * 0.9, Color(0.96, 0.96, 1.0, 0.95))
    draw_circle(Vector2(sin(t * 0.8) * 3.0, -2), 6.0 * 0.9, col)
    draw_circle(Vector2(sin(t * 0.8) * 3.0, -2), 2.5, Color(0.05, 0.05, 0.10))
    draw_arc(Vector2.ZERO, 34.0, spin, spin + PI * 1.5, 28, Color(col.r, col.g, col.b, 0.85), 2.5)
