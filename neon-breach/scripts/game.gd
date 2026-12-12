extends Node2D

const MAX_WAVES := 40
const player_script = preload("res://scripts/player.gd")
const enemy_script = preload("res://scripts/enemy.gd")
const bullet_script = preload("res://scripts/bullet.gd")
const item_script = preload("res://scripts/item.gd")
const effect_script = preload("res://scripts/effect.gd")
const starfield_script = preload("res://scripts/starfield.gd")
const hud_script = preload("res://scripts/hud.gd")

var world: Node2D
var player: Node2D = null
var hud: CanvasLayer = null
var flash_rect: ColorRect = null

var wave := 0
var score := 0
var wave_active := false
var spawn_left := 0
var spawn_timer := 0.0
var spawn_interval := 0.8
var clear_delay := 0.0
var alive_enemies: Array = []
var is_over := false

var slow_left := 0.0
var mirror_left := 0.0
var upside_left := 0.0
var reverse_left := 0.0
var magnet_left := 0.0
var rapid_left := 0.0
var shrink_left := 0.0
var ghost_left := 0.0
var chain_left := 0.0
var score_multiplier := 1
var meteor_wave := false

var shoot_streams: Array = []
var explosion_stream: AudioStream = null
var upgrade_stream: AudioStream = null
var hit_stream: AudioStream = null
var sfx_players: Array = []
var sfx_index := 0
var last_explosion_msec := 0

func _ready() -> void:
    randomize()
    add_to_group("game")
    world = Node2D.new()
    world.name = "World"
    add_child(world)
    var bg := starfield_script.new()
    world.add_child(bg)
    var flash_layer := CanvasLayer.new()
    flash_layer.layer = 20
    add_child(flash_layer)
    flash_rect = ColorRect.new()
    flash_rect.color = Color(1, 1, 1, 0)
    flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
    flash_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
    flash_layer.add_child(flash_rect)
    hud = hud_script.new()
    add_child(hud)
    _setup_audio()
    start_game()

func _setup_audio() -> void:
    var base := "res://assets/audio/"
    for i in range(1, 5):
        var p := base + "shoot_%d.wav" % i
        if ResourceLoader.exists(p):
            shoot_streams.append(load(p))
    if ResourceLoader.exists(base + "explosion.wav"):
        explosion_stream = load(base + "explosion.wav")
    if ResourceLoader.exists(base + "upgrade.wav"):
        upgrade_stream = load(base + "upgrade.wav")
    if ResourceLoader.exists(base + "hit.wav"):
        hit_stream = load(base + "hit.wav")
    for i in range(16):
        var pl := AudioStreamPlayer.new()
        add_child(pl)
        sfx_players.append(pl)

func play_sfx(stream: AudioStream, volume_db := -8.0, pitch := 1.0) -> void:
    if stream == null or sfx_players.is_empty():
        return
    var pl: AudioStreamPlayer = sfx_players[sfx_index % sfx_players.size()]
    sfx_index += 1
    pl.stream = stream
    pl.volume_db = volume_db
    pl.pitch_scale = pitch
    pl.play()

func play_shoot() -> void:
    if shoot_streams.is_empty():
        return
    play_sfx(shoot_streams[randi() % shoot_streams.size()], -16.0, randf_range(0.94, 1.08))

func play_explosion(big := false) -> void:
    if explosion_stream == null:
        return
    var now := Time.get_ticks_msec()
    if not big and now - last_explosion_msec < 60:
        return
    last_explosion_msec = now
    if big:
        play_sfx(explosion_stream, -4.0, 0.55)
    else:
        play_sfx(explosion_stream, -10.0, randf_range(0.9, 1.15))

func play_upgrade() -> void:
    play_sfx(upgrade_stream, -8.0, 1.0)

func play_hit() -> void:
    play_sfx(hit_stream, -6.0, randf_range(0.95, 1.05))

func _process(delta: float) -> void:
    slow_left = max(0.0, slow_left - delta)
    mirror_left = max(0.0, mirror_left - delta)
    upside_left = max(0.0, upside_left - delta)
    reverse_left = max(0.0, reverse_left - delta)
    magnet_left = max(0.0, magnet_left - delta)
    rapid_left = max(0.0, rapid_left - delta)
    shrink_left = max(0.0, shrink_left - delta)
    ghost_left = max(0.0, ghost_left - delta)
    chain_left = max(0.0, chain_left - delta)
    _update_world_transform()
    var p = player if is_instance_valid(player) else null
    if hud != null:
        hud.update({
            "wave": wave, "max_waves": MAX_WAVES, "score": score,
            "hp": p.hp if p != null else 0,
            "max_hp": p.max_hp if p != null else 5,
            "shot": p.shot_level if p != null else 1,
            "shield": p.shield if p != null else 0,
            "laser": p.laser_time if p != null else 0.0,
            "slow": slow_left,
            "effects": _effects_text(),
        })
    if is_over or not wave_active:
        return
    if spawn_left > 0:
        spawn_timer -= delta
        if spawn_timer <= 0.0:
            spawn_timer = spawn_interval
            spawn_left -= 1
            _spawn_random_enemy(_tier())
    if spawn_left <= 0 and alive_enemies.is_empty():
        clear_delay += delta
        if clear_delay >= 1.5:
            wave_active = false
            if wave % 5 == 0 and wave < MAX_WAVES:
                _drop_item(Vector2(randf_range(200.0, 1080.0), -20.0))
            next_wave()

func _update_world_transform() -> void:
    var vp := get_viewport()
    if vp == null:
        return
    if world != null:
        world.scale = Vector2.ONE
        world.position = Vector2.ZERO
    var sx := get_view_flip_x()
    var sy := get_view_flip_y()
    if sx > 0.0 and sy > 0.0:
        vp.set_canvas_transform(Transform2D())
        return
    var sz: Vector2 = get_viewport_rect().size
    var t := Transform2D()
    t.x = Vector2(sx, 0.0)
    t.y = Vector2(0.0, sy)
    t.origin = Vector2(sz.x if sx < 0.0 else 0.0, sz.y if sy < 0.0 else 0.0)
    vp.set_canvas_transform(t)

func get_view_flip_x() -> float:
    return -1.0 if mirror_left > 0.0 else 1.0

func get_view_flip_y() -> float:
    return -1.0 if upside_left > 0.0 else 1.0

func _effects_text() -> String:
    var parts: Array = []
    if mirror_left > 0.0: parts.append("거울 %.1f" % mirror_left)
    if upside_left > 0.0: parts.append("상하반전 %.1f" % upside_left)
    if reverse_left > 0.0: parts.append("조작반전 %.1f" % reverse_left)
    if magnet_left > 0.0: parts.append("자석 %.1f" % magnet_left)
    if rapid_left > 0.0: parts.append("연사 %.1f" % rapid_left)
    if shrink_left > 0.0: parts.append("소형 %.1f" % shrink_left)
    if ghost_left > 0.0: parts.append("무적 %.1f" % ghost_left)
    if chain_left > 0.0: parts.append("연쇄 %.1f" % chain_left)
    if score_multiplier > 1: parts.append("점수 x%d" % score_multiplier)
    return " | ".join(parts)

func _unhandled_input(event: InputEvent) -> void:
    if is_over and event is InputEventKey and event.pressed and event.keycode == KEY_R:
        start_game()

func _tier() -> int:
    return int(floor(float(wave - 1) / 5.0))

func start_game() -> void:
    for e in alive_enemies.duplicate():
        if is_instance_valid(e):
            e.queue_free()
    alive_enemies.clear()
    for group_name in ["player_bullets", "enemy_bullets", "items", "effects"]:
        for n in get_tree().get_nodes_in_group(group_name):
            n.queue_free()
    if is_instance_valid(player):
        player.queue_free()
    if world != null:
        world.scale = Vector2.ONE
        world.position = Vector2.ZERO
    get_viewport().set_canvas_transform(Transform2D())
    score = 0
    wave = 0
    wave_active = false
    is_over = false
    slow_left = 0.0
    mirror_left = 0.0
    upside_left = 0.0
    reverse_left = 0.0
    magnet_left = 0.0
    rapid_left = 0.0
    shrink_left = 0.0
    ghost_left = 0.0
    chain_left = 0.0
    score_multiplier = 1
    meteor_wave = false
    player = player_script.new()
    world.add_child(player)
    player.global_position = Vector2(640.0, 610.0)
    if hud != null:
        hud.show_result("", "")
    next_wave()

func next_wave() -> void:
    if is_over:
        return
    wave += 1
    if wave > MAX_WAVES:
        _victory()
        return
    score_multiplier = 1
    meteor_wave = false
    wave_active = true
    clear_delay = 0.0
    spawn_left = 0
    var tier := _tier()
    if wave % 10 == 0:
        hud.announce("WAVE %d  -  BOSS" % wave, 3.0)
        _make_enemy(tier, "boss", true, false, Vector2(640.0, -90.0))
        spawn_left = 3 + int(wave / 4.0)
        flash_screen(Color(1.0, 0.2, 0.45), 0.22)
    else:
        spawn_left = clamp(5 + wave, 6, 22)
        if wave % 5 == 0:
            var chance: float = min(0.65, 0.25 + wave * 0.01)
            if randf() < chance:
                _make_enemy(tier, "elite", false, true, Vector2(randf_range(180.0, 1100.0), -60.0))
                hud.announce("WAVE %d  -  랜덤 보스 등장!" % wave, 3.0)
                flash_screen(Color(1.0, 0.8, 0.2), 0.2)
            else:
                hud.announce("WAVE %d / %d" % [wave, MAX_WAVES], 2.0)
        elif wave % 5 == 1 and wave > 1:
            hud.announce("WAVE %d  -  적 형태 변화!" % wave, 2.5)
        else:
            hud.announce("WAVE %d / %d" % [wave, MAX_WAVES], 1.6)
    spawn_interval = max(0.28, 0.85 - wave * 0.012)
    spawn_timer = 0.4
    _roll_wave_event()

func _roll_wave_event() -> void:
    var chance: float = min(0.55, 0.28 + wave * 0.006)
    if randf() > chance:
        return
    var events := ["METEOR", "ITEM_RAIN", "SWARM", "MIRROR", "DOUBLE", "REPAIR", "ELITE"]
    var ev: String = events[randi() % events.size()]
    match ev:
        "METEOR":
            meteor_wave = true
            spawn_left += 6
            hud.announce("이벤트: 운석 쏟아짐!", 2.6)
        "ITEM_RAIN":
            for i in range(4):
                _drop_item(Vector2(randf_range(120.0, 1160.0), randf_range(60.0, 300.0)))
            hud.announce("이벤트: 아이템 폭주!", 2.6)
        "SWARM":
            spawn_left += 8
            spawn_interval *= 0.65
            hud.announce("이벤트: 벌떼 습격!", 2.6)
        "MIRROR":
            mirror_time(8.0)
            hud.announce("이벤트: 거울 세계!", 2.6)
        "DOUBLE":
            score_multiplier = 2
            hud.announce("이벤트: 더블 스코어!", 2.6)
        "REPAIR":
            repair(1)
            hud.announce("이벤트: 긴급 수리!", 2.6)
        "ELITE":
            _make_enemy(_tier(), "elite", false, true, Vector2(randf_range(180.0, 1100.0), -60.0))
            hud.announce("이벤트: 급습 보스!", 2.6)

func _make_enemy(tier: int, e_kind: String, boss: bool, elite: bool, pos: Vector2) -> Node:
    var e := enemy_script.new()
    e.setup(wave, tier, e_kind, boss, elite, pos)
    world.add_child(e)
    alive_enemies.append(e)
    return e

func _spawn_random_enemy(tier: int) -> Node:
    var e_kind := "asteroid"
    if meteor_wave and randi() % 3 == 0:
        e_kind = "meteor"
    else:
        var kinds := ["asteroid", "jelly", "bat", "alien", "saucer", "swarm"]
        if wave < 3:
            kinds = ["asteroid", "jelly"]
        elif wave < 6:
            kinds = ["asteroid", "jelly", "bat", "swarm"]
        e_kind = kinds[randi() % kinds.size()]
    return _make_enemy(tier, e_kind, false, false, Vector2(randf_range(70.0, 1210.0), -40.0))

func spawn_bullet(pos: Vector2, vel: Vector2, friendly: bool, dmg: float, pierce: bool, col: Color, radius: float, p_chain: bool = false) -> Node:
    var b := bullet_script.new()
    b.setup(pos, vel, friendly, dmg, pierce, col, radius, p_chain)
    world.add_child(b)
    return b

func on_enemy_died(e: Node) -> void:
    if alive_enemies.has(e):
        alive_enemies.erase(e)
    score += int(e.score_value) * score_multiplier
    play_explosion(bool(e.is_boss) or bool(e.is_elite))
    var force := bool(e.is_boss) or bool(e.is_elite)
    if force or randf() < 0.14:
        _drop_item(e.global_position)
    if e.is_boss:
        flash_screen(Color(1.0, 0.85, 0.4), 0.35)

func _drop_item(pos: Vector2) -> void:
    var types := [
        "MULTI", "MULTI", "LASER", "SHIELD", "BOMB", "SLOW",
        "MIRROR", "UPSIDE", "REVERSE", "GHOST", "MAGNET", "RAPID",
        "SHRINK", "CHAIN", "HEAL", "SCORE",
    ]
    var t: String = types[randi() % types.size()]
    var it := item_script.new()
    it.setup(t, pos)
    world.add_child.call_deferred(it)

func collect_item(item: Node, p: Node) -> void:
    if not is_instance_valid(item) or not is_instance_valid(p):
        return
    p.apply_item(item.item_type)
    play_upgrade()
    score += 25 * score_multiplier
    item.queue_free()

func add_score(n: int) -> void:
    score += n * score_multiplier

func repair(n: int) -> void:
    if is_instance_valid(player):
        player.heal(n)

func use_bomb() -> void:
    flash_screen(Color(1.0, 0.75, 0.3), 0.45)
    play_explosion(true)
    var dmg := 30.0 + wave * 0.5
    for e in alive_enemies.duplicate():
        if is_instance_valid(e):
            e.take_damage(dmg, null)
    for b in get_tree().get_nodes_in_group("enemy_bullets"):
        if is_instance_valid(b) and b.has_method("die"):
            b.die(false)
    if is_instance_valid(player):
        spawn_explosion(player.global_position, Color(1.0, 0.72, 0.25), true)
    hud.announce("폭단!", 1.2)

func slow_time(d: float) -> void: slow_left = max(slow_left, d)
func mirror_time(d: float) -> void: mirror_left = max(mirror_left, d)
func upside_time(d: float) -> void: upside_left = max(upside_left, d)
func reverse_time(d: float) -> void: reverse_left = max(reverse_left, d)
func magnet_time(d: float) -> void: magnet_left = max(magnet_left, d)
func rapid_time(d: float) -> void: rapid_left = max(rapid_left, d)
func shrink_time(d: float) -> void: shrink_left = max(shrink_left, d)
func ghost_time(d: float) -> void: ghost_left = max(ghost_left, d)
func chain_time(d: float) -> void: chain_left = max(chain_left, d)

func get_enemy_time_scale() -> float:
    return 0.35 if slow_left > 0.0 else 1.0

func get_background_speed() -> float:
    return 0.4 if slow_left > 0.0 else 1.0

func get_move_sign() -> float:
    return -1.0 if reverse_left > 0.0 else 1.0

func is_rapid() -> bool: return rapid_left > 0.0
func is_shrunk() -> bool: return shrink_left > 0.0
func is_ghost() -> bool: return ghost_left > 0.0
func is_chain() -> bool: return chain_left > 0.0
func is_magnet() -> bool: return magnet_left > 0.0

func damage_laser(x: float, y: float, dmg: float) -> void:
    var sy := get_view_flip_y()
    for e in alive_enemies.duplicate():
        if is_instance_valid(e):
            var dy: float = (e.global_position.y - y) * sy
            if abs(e.global_position.x - x) < 15.0 and dy < 0.0:
                e.take_damage(dmg, null)

func chain_lightning(pos: Vector2, exclude: Node) -> void:
    var target: Node = null
    var best := 9999.0
    for e in alive_enemies.duplicate():
        if is_instance_valid(e) and e != exclude and e.has_method("take_damage"):
            var dist: float = e.global_position.distance_to(pos)
            if dist < best and dist < 260.0:
                best = dist
                target = e
    if target != null:
        target.take_damage(2.0, null)
        spawn_explosion(target.global_position, Color(0.45, 0.8, 1.0), false)

func spawn_explosion(pos: Vector2, col: Color, big: bool) -> void:
    var n := 3 if big else 1
    for i in range(n):
        var fx := effect_script.new()
        fx.setup(pos + Vector2(randf_range(-12.0, 12.0), randf_range(-12.0, 12.0)), col, 30.0 if big else 16.0)
        world.add_child(fx)

func flash_screen(col: Color, alpha: float) -> void:
    if flash_rect == null:
        return
    flash_rect.color = Color(col.r, col.g, col.b, alpha)
    var tw := create_tween()
    tw.tween_property(flash_rect, "color:a", 0.0, 0.35)

func game_over() -> void:
    if is_over:
        return
    is_over = true
    wave_active = false
    play_explosion(true)
    hud.show_result("GAME OVER", "도달 웨이브 %d  ·  SCORE %d
R 키로 재시작" % [wave, score])

func _victory() -> void:
    is_over = true
    wave_active = false
    play_sfx(upgrade_stream, -8.0, 1.4)
    flash_screen(Color(0.3, 1.0, 0.8), 0.4)
    hud.show_result("MISSION COMPLETE", "40 웨이브 전부 클리어!  SCORE %d
R 키로 재시작" % score)
