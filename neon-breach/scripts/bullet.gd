extends Area2D

var velocity := Vector2.ZERO
var damage := 1.0
var friendly := true
var pierce := false
var chain := false
var radius := 4.0
var color := Color.CYAN
var life := 6.0
var dead := false
var hit_ids: Dictionary = {}
var sprite: Sprite2D = null

func setup(pos: Vector2, vel: Vector2, is_friendly: bool, dmg: float, is_pierce: bool, col: Color, r: float, is_chain: bool = false) -> void:
    global_position = pos
    velocity = vel
    friendly = is_friendly
    damage = dmg
    pierce = is_pierce
    color = col
    radius = r
    chain = is_chain

func _ready() -> void:
    collision_layer = 2 if friendly else 8
    collision_mask = 4 if friendly else 1
    add_to_group("player_bullets" if friendly else "enemy_bullets")
    var shape := CircleShape2D.new()
    shape.radius = radius * (2.0 if friendly else 1.0)
    var col := CollisionShape2D.new()
    col.shape = shape
    add_child(col)
    area_entered.connect(_on_area_entered)
    z_index = 6
    var sprite_path := "res://assets/sprites/higgsfield/bullet_player.png" if friendly else "res://assets/sprites/higgsfield/bullet_enemy.png"
    if ResourceLoader.exists(sprite_path):
        var tex := load(sprite_path) as Texture2D
        if tex != null:
            sprite = Sprite2D.new()
            sprite.texture = tex
            var target_h := 32.0 if friendly else 20.0
            var bs := target_h / float(tex.get_height())
            sprite.scale = Vector2(bs, bs)
            add_child(sprite)

func _physics_process(delta: float) -> void:
    if dead:
        return
    var mul := 1.0
    if not friendly:
        var g := get_tree().get_first_node_in_group("game")
        if g != null and g.has_method("get_enemy_time_scale"):
            mul = float(g.get_enemy_time_scale())
    global_position += velocity * delta * mul
    life -= delta
    var r := get_viewport_rect()
    var p := global_position
    if life <= 0.0 or p.x < -60.0 or p.x > r.size.x + 60.0 or p.y < -60.0 or p.y > r.size.y + 60.0:
        die(false)

func _draw() -> void:
    if sprite != null and sprite.texture != null:
        return
    draw_circle(Vector2.ZERO, radius, color)
    draw_circle(Vector2.ZERO, max(1.0, radius * 0.45), Color(1, 1, 1, 0.9))
    if not friendly:
        draw_arc(Vector2.ZERO, radius + 2.0, 0.0, TAU, 12, Color(color.r, color.g, color.b, 0.5), 1.0)

func _on_area_entered(area: Area2D) -> void:
    if dead:
        return
    if friendly:
        if area.is_in_group("enemies") and area.has_method("take_damage"):
            var id := area.get_instance_id()
            if pierce and hit_ids.has(id):
                return
            hit_ids[id] = true
            area.take_damage(damage, self)
            if chain:
                var g := get_tree().get_first_node_in_group("game")
                if g != null and g.has_method("chain_lightning"):
                    g.chain_lightning(global_position, area)
            if not pierce:
                die()
    elif area.is_in_group("player") and area.has_method("hit"):
        area.hit(1)
        die()

func die(with_effect: bool = true) -> void:
    if dead:
        return
    dead = true
    if with_effect:
        var g := get_tree().get_first_node_in_group("game")
        if g != null and g.has_method("spawn_explosion"):
            g.spawn_explosion(global_position, color, false)
    queue_free()
