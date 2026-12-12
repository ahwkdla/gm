extends Node2D

var stars: Array = []
var nebula: Array = []
var viewport_size := Vector2.ZERO
var bg_texture: Texture2D = null

func _ready() -> void:
	z_index = -10
	randomize()
	viewport_size = get_viewport_rect().size
	var bg_path := "res://assets/sprites/higgsfield/space_background_hf.png"
	if ResourceLoader.exists(bg_path):
		bg_texture = load(bg_path) as Texture2D
	for i in range(200):
		var layer: int = i % 3
		stars.append({
			"pos": Vector2(randf() * viewport_size.x, randf() * viewport_size.y),
			"speed": [22.0, 48.0, 95.0][layer],
			"size": [1.0, 1.6, 2.4][layer],
			"alpha": [0.35, 0.62, 0.95][layer],
			"layer": layer,
		})
	var colors := [Color(0.16, 0.05, 0.34), Color(0.02, 0.18, 0.36), Color(0.32, 0.04, 0.22)]
	for i in range(8):
		nebula.append({
			"pos": Vector2(randf() * viewport_size.x, randf() * viewport_size.y),
			"radius": randf_range(150.0, 360.0),
			"color": colors[i % colors.size()],
		})

func _process(delta: float) -> void:
	var g := get_tree().get_first_node_in_group("game")
	var mul := 1.0
	if g != null and g.has_method("get_background_speed"):
		mul = g.get_background_speed()
	viewport_size = get_viewport_rect().size
	for s in stars:
		s.pos.y += s.speed * delta * mul
		s.pos.x -= s.speed * 0.12 * delta * mul
		if s.pos.y > viewport_size.y + 4.0:
			s.pos.y = -4.0
			s.pos.x = randf() * viewport_size.x
		if s.pos.x < -4.0:
			s.pos.x = viewport_size.x + 4.0
	queue_redraw()

func _draw() -> void:
	if bg_texture != null:
		draw_texture_rect(bg_texture, Rect2(Vector2.ZERO, viewport_size), false, Color(1, 1, 1, 0.80))
	else:
		draw_rect(Rect2(Vector2.ZERO, viewport_size), Color(0.012, 0.018, 0.055), true)
	draw_rect(Rect2(Vector2(8.0, 0.0), Vector2(4.0, viewport_size.y)), Color(0.25, 0.85, 1.0, 0.38))
	draw_rect(Rect2(Vector2(viewport_size.x - 12.0, 0.0), Vector2(4.0, viewport_size.y)), Color(0.25, 0.85, 1.0, 0.38))
	draw_rect(Rect2(Vector2(0.0, 8.0), Vector2(viewport_size.x, 4.0)), Color(0.25, 0.85, 1.0, 0.38))
	draw_rect(Rect2(Vector2(0.0, viewport_size.y - 12.0), Vector2(viewport_size.x, 4.0)), Color(0.25, 0.85, 1.0, 0.38))
	for n in nebula:
		draw_circle(n.pos, n.radius, Color(n.color.r, n.color.g, n.color.b, 0.16))
		draw_circle(n.pos, n.radius * 0.55, Color(n.color.r, n.color.g, n.color.b, 0.13))
	for s in stars:
		var col := Color(0.75, 0.9, 1.0, s.alpha)
		if s.layer == 2:
			col = Color(1.0, 0.85, 0.95, s.alpha)
		draw_circle(s.pos, s.size, col)
