extends Area2D

const TYPES := {
    "LASER": Color(0.20, 1.00, 1.00), "MULTI": Color(0.30, 1.00, 0.50),
    "SHIELD": Color(0.35, 0.65, 1.00), "BOMB": Color(1.00, 0.55, 0.20),
    "SLOW": Color(0.78, 0.42, 1.00), "MIRROR": Color(1.00, 0.30, 0.80),
    "UPSIDE": Color(0.85, 0.50, 1.00), "REVERSE": Color(0.45, 1.00, 0.80),
    "GHOST": Color(0.92, 0.96, 1.00), "MAGNET": Color(1.00, 0.82, 0.30),
    "RAPID": Color(1.00, 0.48, 0.28), "SHRINK": Color(0.55, 0.92, 0.70),
    "CHAIN": Color(0.40, 0.70, 1.00), "HEAL": Color(1.00, 0.40, 0.52),
    "SCORE": Color(1.00, 0.95, 0.40),
}

var item_type := "MULTI"
var color := Color.CYAN
var age := 0.0

func setup(type: String, pos: Vector2) -> void:
    item_type = type
    color = TYPES.get(type, Color.WHITE)
    global_position = pos

func _ready() -> void:
    collision_layer = 16
    collision_mask = 1
    add_to_group("items")
    var shape := CircleShape2D.new()
    shape.radius = 13.0
    var col := CollisionShape2D.new()
    col.shape = shape
    add_child(col)
    z_index = 4
    var orb_path := "res://assets/sprites/higgsfield/power_orb.png"
    if ResourceLoader.exists(orb_path):
        var tex := load(orb_path) as Texture2D
        if tex != null:
            var orb := Sprite2D.new()
            orb.texture = tex
            var orb_scale := 42.0 / float(tex.get_width())
            orb.scale = Vector2(orb_scale, orb_scale)
            orb.modulate = color.lerp(Color.WHITE, 0.55)
            orb.z_index = -1
            add_child(orb)

func _process(delta: float) -> void:
    age += delta
    rotation += delta * 1.4
    position.y += 34.0 * delta
    var g := get_tree().get_first_node_in_group("game")
    if g != null and g.has_method("is_magnet") and g.is_magnet():
        var p = g.player
        if p != null and is_instance_valid(p) and global_position.distance_to(p.global_position) < 250.0:
            var dir: Vector2 = (p.global_position - global_position).normalized()
            global_position += dir * 280.0 * delta
    queue_redraw()
    if global_position.y > get_viewport_rect().size.y + 40.0:
        queue_free()

func _draw() -> void:
    var pulse := 1.0 + sin(age * 6.0) * 0.13
    var pts := PackedVector2Array([Vector2(0, -14), Vector2(12, 0), Vector2(0, 14), Vector2(-12, 0)])
    draw_colored_polygon(pts, Color(color.r, color.g, color.b, 0.30))
    var loop := PackedVector2Array([pts[0], pts[1], pts[2], pts[3], pts[0]])
    draw_polyline(loop, Color(color.r, color.g, color.b, 0.95), 2.0, true)
    draw_circle(Vector2.ZERO, 8.0 * pulse, Color(color.r, color.g, color.b, 0.18))
    _draw_symbol()

func _draw_symbol() -> void:
    var c := Color(1, 1, 1, 0.95)
    match item_type:
        "LASER":
            draw_polyline(PackedVector2Array([Vector2(0, -7), Vector2(0, 7)]), c, 2.5, true)
        "MULTI", "RAPID":
            draw_circle(Vector2(-5, 0), 2.0, c)
            draw_circle(Vector2(0, -3), 2.0, c)
            draw_circle(Vector2(5, 0), 2.0, c)
        "SHIELD":
            draw_arc(Vector2.ZERO, 6.0, 0.2, PI * 1.8, 16, c, 2.0)
        "BOMB":
            draw_circle(Vector2.ZERO, 5.0, c)
            draw_polyline(PackedVector2Array([Vector2(0, -8), Vector2(0, -5)]), c, 2.0, true)
        "SLOW", "CLOCK":
            draw_arc(Vector2.ZERO, 6.0, 0.0, TAU * 0.7, 20, c, 2.0)
        "MIRROR":
            draw_polyline(PackedVector2Array([Vector2(-6, 3), Vector2(-6, -3), Vector2(2, -3)]), c, 2.0, true)
            draw_polyline(PackedVector2Array([Vector2(6, -3), Vector2(6, 3), Vector2(-2, 3)]), c, 2.0, true)
        "UPSIDE":
            draw_polyline(PackedVector2Array([Vector2(-5, 2), Vector2(0, -4), Vector2(5, 2)]), c, 2.0, true)
            draw_polyline(PackedVector2Array([Vector2(-5, -2), Vector2(0, 4), Vector2(5, -2)]), c, 2.0, true)
        "REVERSE":
            draw_polyline(PackedVector2Array([Vector2(-7, 0), Vector2(-3, -4), Vector2(-3, 4), Vector2(-7, 0)]), c, 2.0, true)
            draw_polyline(PackedVector2Array([Vector2(7, 0), Vector2(3, -4), Vector2(3, 4), Vector2(7, 0)]), c, 2.0, true)
        "GHOST":
            draw_circle(Vector2(0, -1), 5.0, c)
            draw_rect(Rect2(Vector2(-5, 0), Vector2(10, 6)), c)
        "MAGNET":
            draw_arc(Vector2(0, -1), 6.0, 0.0, PI, 16, c, 2.5)
            draw_polyline(PackedVector2Array([Vector2(-6, -1), Vector2(-6, 5)]), c, 2.0, true)
            draw_polyline(PackedVector2Array([Vector2(6, -1), Vector2(6, 5)]), c, 2.0, true)
        "SHRINK":
            draw_rect(Rect2(Vector2(-3, -3), Vector2(6, 6)), c, false, 2.0)
        "CHAIN":
            draw_circle(Vector2(-5, 2), 2.5, c)
            draw_circle(Vector2(5, -2), 2.5, c)
            draw_polyline(PackedVector2Array([Vector2(-4, 1), Vector2(4, -1)]), c, 1.5, true)
        "HEAL":
            draw_rect(Rect2(Vector2(-2, -6), Vector2(4, 12)), c)
            draw_rect(Rect2(Vector2(-6, -2), Vector2(12, 4)), c)
        "SCORE":
            var star := PackedVector2Array()
            for i in range(10):
                var a := -PI / 2.0 + TAU * float(i) / 10.0
                var r := 7.0 if i % 2 == 0 else 3.0
                star.append(Vector2(cos(a), sin(a)) * r)
            draw_colored_polygon(star, c)
        _:
            draw_circle(Vector2.ZERO, 4.0, c)
