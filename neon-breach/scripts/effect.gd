extends Node2D

var color := Color(1, 1, 1, 1)
var size := 20.0
var age := 0.0
var duration := 0.35
var sprite: Sprite2D = null

func setup(pos: Vector2, col: Color, s: float) -> void:
    global_position = pos
    color = col
    size = s

func _ready() -> void:
    add_to_group("effects")
    z_index = 8
    var sprite_path := "res://assets/sprites/higgsfield/explosion_hf.png"
    if ResourceLoader.exists(sprite_path):
        var tex := load(sprite_path) as Texture2D
        if tex != null:
            sprite = Sprite2D.new()
            sprite.texture = tex
            var base: float = size * 3.2 / float(tex.get_width())
            sprite.scale = Vector2(base, base)
            add_child(sprite)

func _process(delta: float) -> void:
    age += delta
    if sprite != null and sprite.texture != null:
        var t: float = clamp(age / duration, 0.0, 1.0)
        var base: float = size * 3.2 / float(sprite.texture.get_width())
        var s: float = base * (0.25 + t * 1.35)
        sprite.scale = Vector2(s, s)
        sprite.modulate = Color(1, 1, 1, 1.0 - t)
    queue_redraw()
    if age >= duration:
        queue_free()

func _draw() -> void:
    if sprite != null and sprite.texture != null:
        return
    var t: float = clamp(age / duration, 0.0, 1.0)
    var r: float = size * (0.25 + t * 1.35)
    var a: float = 1.0 - t
    draw_arc(Vector2.ZERO, r, 0.0, TAU, 32, Color(color.r, color.g, color.b, a), 3.0 * a + 0.5)
    draw_circle(Vector2.ZERO, max(1.0, size * 0.3 * a), Color(color.r, color.g, color.b, a * 0.7))
