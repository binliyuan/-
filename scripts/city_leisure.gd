extends RefCounted

const STATUE := preload("res://assets/maps/city_statue.png")
const FOUNTAIN := preload("res://assets/maps/city_fountain.png")
const GARDEN := preload("res://assets/maps/city_garden.png")
const STADIUM := preload("res://assets/maps/city_stadium.png")
const SOCCER := preload("res://assets/characters/soccer_team.png")
const BALL_POINTS := [
	Vector2(62, 67), Vector2(108, 46), Vector2(146, 82), Vector2(252, 69),
	Vector2(173, 54), Vector2(106, 79), Vector2(17, 70),
]
const BASES := [
	Vector2(58, 72), Vector2(101, 43), Vector2(144, 83),
	Vector2(182, 55), Vector2(117, 79), Vector2(198, 85),
]
const PASSERS := [0, 1, 2, 3, 3, 4, 0]
const SEGMENT_SECONDS := 1.85
const PITCH := Rect2(1850, 1090, 271, 151)
const PLAZA := Rect2(225, 80, 224, 125)
const FLOWERS := Rect2(1261, 84, 229, 110)
const POND := Rect2(325, 918, 200, 97)
const STATUE_SPACE := Rect2(260, 106, 52, 66)
const WATER_SPACE := Rect2(342, 118, 76, 63)

var elapsed := 0.0
var paving := plaza_paving()


func can_walk(point: Vector2) -> bool:
	var pond_offset := (point - POND.get_center()) / Vector2(96, 47)
	return not (PITCH.grow(3).has_point(point) or STATUE_SPACE.has_point(point)
		or WATER_SPACE.has_point(point) or pond_offset.length_squared() < 1.0)


func draw(canvas: CanvasItem, view: Rect2) -> void:
	if PLAZA.intersects(view):
		draw_plaza(canvas)
	if FLOWERS.intersects(view):
		canvas.draw_texture_rect(GARDEN, FLOWERS, false)
	if POND.intersects(view):
		draw_pond(canvas)
	if PITCH.intersects(view):
		canvas.draw_texture_rect(STADIUM, PITCH, false)
		draw_match(canvas)


func draw_plaza(canvas: CanvasItem) -> void:
	canvas.draw_style_box(paving, PLAZA)
	canvas.draw_texture_rect(STATUE, Rect2(249, 96, 75, 86), false)
	canvas.draw_texture_rect(FOUNTAIN, Rect2(333, 104, 96, 84), false)
	for i in 3:
		var radius := 5.0 + fposmod(elapsed * 9.0 + i * 6.0, 20.0)
		canvas.draw_arc(Vector2(381, 145), radius, 0.18, 2.94, 20, Color(0.81, 0.98, 1.0, 0.34), 1.0)


func plaza_paving() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#c0ae92")
	style.border_color = Color("#ded0aa")
	style.set_border_width_all(3)
	style.set_corner_radius_all(21)
	return style


func draw_pond(canvas: CanvasItem) -> void:
	canvas.draw_set_transform(POND.get_center(), 0.0, Vector2(1.0, 0.48))
	canvas.draw_circle(Vector2.ZERO, 102.0, Color("#9a9761"))
	canvas.draw_circle(Vector2.ZERO, 95.0, Color("#3f777d"))
	canvas.draw_circle(Vector2(-3, 2), 82.0, Color("#518e92"))
	for i in 7:
		var at := Vector2(-74 + i * 23, sin(i * 1.8) * 50 + sin(elapsed * 1.2 + i) * 3.0)
		canvas.draw_rect(Rect2(at, Vector2(10 + i % 3 * 4, 3)), Color("#8bc2b2"))
	canvas.draw_set_transform(Vector2.ZERO)


func ball_position() -> Vector2:
	var cycle := elapsed / SEGMENT_SECONDS
	var section := floori(cycle) % BALL_POINTS.size()
	var next := (section + 1) % BALL_POINTS.size()
	var progress := clampf((fposmod(cycle, 1.0) - 0.30) / 0.62, 0.0, 1.0)
	return PITCH.position + BALL_POINTS[section].lerp(BALL_POINTS[next], progress)


func draw_match(canvas: CanvasItem) -> void:
	var cycle := elapsed / SEGMENT_SECONDS
	var section := floori(cycle) % BALL_POINTS.size()
	var beat := fposmod(cycle, 1.0)
	var active: int = PASSERS[section]
	var ball := ball_position()
	for i in BASES.size():
		var base: Vector2 = BASES[i]
		var shift := Vector2(sin(elapsed * (1.2 + i * 0.08) + i) * 15, cos(elapsed * 1.8 + i) * 7)
		var point := PITCH.position + base + shift
		var direction := ball.x >= point.x
		if i == active:
			var start: Vector2 = BALL_POINTS[section]
			var target: Vector2 = BALL_POINTS[(section + 1) % BALL_POINTS.size()]
			direction = target.x >= start.x
			var reach := Vector2(9 if direction else -9, 0)
			var approach := PITCH.position + start - reach
			point = point.lerp(approach, clampf(1.0 - absf(beat - 0.28) / 0.28, 0.0, 1.0))
		draw_player(canvas, i, point, direction, i == active and beat >= 0.26 and beat <= 0.43)
	canvas.draw_circle(ball, 3.4, Color("#242c28"))
	canvas.draw_circle(ball + Vector2(-0.4, -0.65), 2.7, Color("#fff9e7"))
	canvas.draw_rect(Rect2(ball, Vector2(1.5, 1.4)), Color("#32342b"))


func draw_player(canvas: CanvasItem, index: int, point: Vector2, right: bool, kicking: bool) -> void:
	var frame := 2 if kicking else floori(elapsed * 9.0 + index) % 2
	var row := 0 if index < 3 else 1
	canvas.draw_set_transform(point, 0.0, Vector2.ONE if right else Vector2(-1, 1))
	canvas.draw_rect(Rect2(-7, 0, 14, 3), Color(0.08, 0.18, 0.10, 0.31))
	canvas.draw_texture_rect_region(SOCCER, Rect2(-13, -23, 26, 26), Rect2(frame * 72, row * 72, 72, 72))
	canvas.draw_set_transform(Vector2.ZERO)
