extends Area2D

var hp := 3
var max_hp := 5
var shot_level := 1
var shield := 0
var laser_time := 0.0
var invuln := 0.0
var fire_timer := 0.0
var dead := false
var speed := 380.0
var beam_glow: Line2D
var beam_core: Line2D
var sprite: Sprite2D = null

func _ready() -> void:
    collision_layer = 1
    collision_mask = 4 | 8 | 16
    add_to_group("player")
    var shape := CircleShape2D.new()
    shape.radius = 11.0
    var col := CollisionShape2D.new()
    col.shape = shape
    add_child(col)
    area_entered.connect(_on_area_entered)
    z_index = 5
    var sprite_path := "res://assets/sprites/higgsfield/player_ship.png"
    if ResourceLoader.exists(sprite_path):
        var tex := load(sprite_path) as Texture2D
        if tex != null:
            sprite = Sprite2D.new()
            sprite.texture = tex
            sprite.scale = Vector2(0.105, 0.105)
            add_child(sprite)
    beam_glow = Line2D.new()
    beam_glow.width = 22.0
    beam_glow.default_color = Color(0.2, 1.0, 1.0, 0.16)
    add_child(beam_glow)
    beam_core = Line2D.new()
    beam_core.width = 6.0
    beam_core.default_color = Color(0.7, 1.0, 1.0, 0.95)
    add_child(beam_core)
    beam_glow.visible = false
    beam_core.visible = false

func _game() -> Node:
    return get_tree().get_first_node_in_group("game")

func _physics_process(delta: float) -> void:
    if dead:
        return
    var g := _game()
    if g == null:
        return
    invuln = max(0.0, invuln - delta)
    var dir := Vector2.ZERO
    if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
        dir.x -= 1.0
    if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
        dir.x += 1.0
    if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
        dir.y -= 1.0
    if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
        dir.y += 1.0
    var move := Vector2(dir.x * g.get_move_sign() * g.get_view_flip_x(), dir.y * g.get_view_flip_y())
    if move.length_squared() > 0.0:
        global_position += move.normalized() * speed * delta
    var r := get_viewport_rect()
    global_position.x = clamp(global_position.x, 22.0, r.size.x - 22.0)
    global_position.y = clamp(global_position.y, 22.0, r.size.y - 22.0)
    fire_timer -= delta
    if fire_timer <= 0.0 and laser_time <= 0.0:
        fire_timer = 0.07 if g.is_rapid() else 0.14
        _shoot(g)

func _shoot(g: Node) -> void:
    var spd := 660.0
    var col := Color(0.35, 1.0, 1.0)
    var chain: bool = g.is_chain()
    var fx: float = g.get_view_flip_x()
    var fy: float = g.get_view_flip_y()
    if shot_level == 1:
        g.spawn_bullet(global_position + Vector2(0, -18 * fy), Vector2(0, -spd * fy), true, 2.0, false, col, 4.0, chain)
    elif shot_level == 2:
        g.spawn_bullet(global_position + Vector2(-9 * fx, -14 * fy), Vector2(0, -spd * fy), true, 2.0, false, col, 4.0, chain)
        g.spawn_bullet(global_position + Vector2(9 * fx, -14 * fy), Vector2(0, -spd * fy), true, 2.0, false, col, 4.0, chain)
    else:
        g.spawn_bullet(global_position + Vector2(0, -18 * fy), Vector2(0, -spd * fy), true, 2.0, false, col, 4.0, chain)
        for sgn in [-1.0, 1.0]:
            var a: float = sgn * 0.20
            g.spawn_bullet(global_position + Vector2(sgn * 10.0 * fx, -12.0 * fy), Vector2(sin(a) * spd * fx, -cos(a) * spd * fy), true, 2.0, false, col, 4.0, chain)
    g.play_shoot()

func _process(delta: float) -> void:
    if dead:
        return
    var g := _game()
    if laser_time > 0.0:
        laser_time = max(0.0, laser_time - delta)
        beam_glow.visible = true
        beam_core.visible = true
        var top := Vector2(0.0, -global_position.y * g.get_view_flip_y())
        beam_glow.points = PackedVector2Array([Vector2.ZERO, top])
        beam_core.points = PackedVector2Array([Vector2.ZERO, top])
        if g != null and g.has_method("damage_laser"):
            g.damage_laser(global_position.x, global_position.y, 48.0 * delta)
    else:
        beam_glow.visible = false
        beam_core.visible = false
    if g != null:
        var s := 0.62 if g.is_shrunk() else 1.0
        scale = Vector2(s, s)
        var glow_col := Color(0.2, 1.0, 1.0, 0.16) if g.is_ghost() else Color(0.2, 1.0, 1.0, 0.16)
        beam_glow.default_color = glow_col
    if invuln > 0.0:
        modulate.a = 0.35 if fmod(invuln * 10.0, 2.0) < 1.0 else 1.0
    else:
        modulate.a = 1.0
    queue_redraw()

func _draw() -> void:
    if sprite != null and sprite.texture != null:
        if shield > 0:
            draw_arc(Vector2.ZERO, 21.0 + shield * 2.0, 0.0, TAU, 28, Color(0.45, 0.75, 1.0, 0.85), 2.5)
        return
    var pts := PackedVector2Array([Vector2(0, -17), Vector2(13, 13), Vector2(0, 7), Vector2(-13, 13)])
    draw_colored_polygon(pts, Color(0.10, 0.85, 1.0, 0.95))
    var loop := PackedVector2Array(pts)
    loop.append(pts[0])
    draw_polyline(loop, Color(0.75, 1.0, 1.0, 1.0), 2.0, true)
    draw_circle(Vector2(0, -2), 3.0, Color(1, 1, 1, 0.95))
    if shield > 0:
        draw_arc(Vector2.ZERO, 21.0 + shield * 2.0, 0.0, TAU, 28, Color(0.45, 0.75, 1.0, 0.85), 2.5)

func heal(n: int) -> void:
    if dead or hp >= max_hp:
        return
    hp = min(max_hp, hp + n)
    var g := _game()
    if g != null:
        g.hud.announce("HP +%d" % n, 1.2)
        g.spawn_explosion(global_position, Color(0.3, 1.0, 0.5), false)

func hit(amount: int) -> void:
    if dead or invuln > 0.0:
        return
    var g := _game()
    if g != null and g.is_ghost():
        return
    if shield > 0:
        shield -= 1
        invuln = 1.1
        if g != null:
            g.spawn_explosion(global_position, Color(0.4, 0.8, 1.0), false)
            g.play_hit()
            g.hud.announce("SHIELD!", 0.9)
        return
    hp -= amount
    invuln = 1.4
    if g != null:
        g.spawn_explosion(global_position, Color(1.0, 0.35, 0.45), false)
        g.play_hit()
    if hp <= 0:
        dead = true
        if g != null:
            g.spawn_explosion(global_position, Color(0.3, 1.0, 1.0), true)
            g.game_over()
        visible = false

func apply_item(type: String) -> void:
    var g := _game()
    if g == null:
        return
    match type:
        "LASER":
            laser_time = min(12.0, laser_time + 6.0)
            g.hud.announce("레이저 장착!", 1.3)
        "MULTI":
            shot_level = min(3, shot_level + 1)
            g.hud.announce("산탄 Lv.%d" % shot_level, 1.2)
        "SHIELD":
            shield = min(3, shield + 1)
            g.hud.announce("쉴드 +1", 1.2)
        "BOMB":
            g.use_bomb()
        "SLOW":
            g.slow_time(5.0)
            g.hud.announce("시간 감속!", 1.3)
        "MIRROR":
            g.mirror_time(6.0)
            g.hud.announce("화면 좌우반전!", 1.6)
        "UPSIDE":
            g.upside_time(6.0)
            g.hud.announce("화면 뒤집기!", 1.6)
        "REVERSE":
            g.reverse_time(7.0)
            g.hud.announce("조작 좌우반전!", 1.6)
        "GHOST":
            g.ghost_time(4.0)
            g.hud.announce("무적 상태!", 1.4)
        "MAGNET":
            g.magnet_time(9.0)
            g.hud.announce("아이템 자석!", 1.4)
        "RAPID":
            g.rapid_time(8.0)
            g.hud.announce("초연사!", 1.4)
        "SHRINK":
            g.shrink_time(9.0)
            g.hud.announce("소형화 - 당점 판정 축소!", 1.5)
        "CHAIN":
            g.chain_time(8.0)
            g.hud.announce("연쇄 번개!", 1.4)
        "HEAL":
            heal(1)
        "SCORE":
            g.add_score(500)
            g.hud.announce("+500 POINTS!", 1.2)

func _on_area_entered(area: Area2D) -> void:
    if dead:
        return
    if area.is_in_group("enemy_bullets"):
        if area.has_method("die"):
            area.die()
        hit(1)
    elif area.is_in_group("items"):
        var g := _game()
        if g != null:
            g.collect_item(area, self)
    elif area.is_in_group("enemies"):
        hit(1)
