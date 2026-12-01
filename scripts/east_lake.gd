extends RefCounted

const Plan := preload("res://scripts/city_plan.gd")
const THEATER := preload("res://assets/maps/east_lake_theater.png")
const DOOR := Vector2(1130, 708)
const ISLAND := Rect2(1019, 553, 223, 228)
const BUILDING := Rect2(1041, 565, 178, 135)
const BRIDGE := Rect2(746, 713, 307, 30)
const EAST_BRIDGE := Rect2(1185, 741, 506, 27)
const SOUTH_CAUSEWAY := Rect2(1115, 989, 580, 52)
const FOOTBRIDGES := [BRIDGE, EAST_BRIDGE]
const VIEW_BOUNDS := Rect2(700, 470, 1030, 850)

var water := PackedVector2Array()


func _init() -> void:
	for i in Plan.EAST_LAKE_SHORE.size():
		var a: Vector2 = Plan.EAST_LAKE_SHORE[posmod(i - 1, Plan.EAST_LAKE_SHORE.size())]
		var b: Vector2 = Plan.EAST_LAKE_SHORE[i]
		var c: Vector2 = Plan.EAST_LAKE_SHORE[(i + 1) % Plan.EAST_LAKE_SHORE.size()]
		var d: Vector2 = Plan.EAST_LAKE_SHORE[(i + 2) % Plan.EAST_LAKE_SHORE.size()]
		for step in 6:
			water.append(Plan.world(b.cubic_interpolate(c, a, d, step / 6.0)))


func walkable(point: Vector2) -> bool:
	if BUILDING.grow(5).has_point(point):
		return false
	if BRIDGE.grow(-4).has_point(point) or EAST_BRIDGE.grow(-4).has_point(point) or SOUTH_CAUSEWAY.has_point(point) or on_island(point):
		return true
	return not Geometry2D.is_point_in_polygon(point, water)


func on_island(point: Vector2) -> bool:
	return ((point - ISLAND.get_center()) / (ISLAND.size * 0.5 - Vector2(6, 6))).length_squared() <= 1.0


func draw_world(canvas: CanvasItem, view: Rect2, elapsed: float) -> void:
	if not VIEW_BOUNDS.intersects(view):
		return
	var shore := water.duplicate()
	shore.append(water[0])
	canvas.draw_polyline(shore, Color("#506c49"), 54, true)
	canvas.draw_polyline(shore, Color("#b5a279"), 32, true)
	canvas.draw_polyline(shore, Color("#e5d3ae"), 21, true)
	canvas.draw_colored_polygon(water, Color("#438d94"))
	canvas.draw_polyline(shore, Color("#79b2a8"), 8, true)
	for index in 106:
		var point := Vector2(784 + (index * 97 % 874), 493 + (index * 83 % 832))
		if view.has_point(point) and Geometry2D.is_point_in_polygon(point, water):
			var at := point + Vector2(sin(elapsed * 0.9 + index) * 5, 0)
			canvas.draw_line(at, at + Vector2(9 + index % 6, 0), Color(0.72, 0.89, 0.80, 0.48), 1.4)
	canvas.draw_rect(SOUTH_CAUSEWAY, Color("#535563"))
	for x in range(int(SOUTH_CAUSEWAY.position.x), int(SOUTH_CAUSEWAY.end.x), 34):
		canvas.draw_rect(Rect2(x, SOUTH_CAUSEWAY.get_center().y, 16, 2), Color("#e4b473"))
	draw_island(canvas)
	for bridge in FOOTBRIDGES:
		canvas.draw_rect(bridge, Color("#d4ad78"))
		canvas.draw_rect(Rect2(bridge.position, Vector2(bridge.size.x, 4)), Color("#6a523c"))
		canvas.draw_rect(Rect2(bridge.position.x, bridge.end.y - 4, bridge.size.x, 4), Color("#6a523c"))
		for x in range(int(bridge.position.x), int(bridge.end.x), 12):
			if x >= view.position.x and x <= view.end.x:
				canvas.draw_line(Vector2(x, bridge.position.y + 4), Vector2(x, bridge.end.y - 4), Color("#b48b60"), 1)
	canvas.draw_texture_rect(THEATER, BUILDING, false)
	canvas.draw_rect(Rect2(1103, 698, 54, 24), Color("#c5b192"))


func draw_island(canvas: CanvasItem) -> void:
	canvas.draw_set_transform(ISLAND.get_center(), 0.0, Vector2(1.0, ISLAND.size.y / ISLAND.size.x))
	canvas.draw_circle(Vector2.ZERO, ISLAND.size.x * 0.5, Color("#e5d2ab"))
	canvas.draw_circle(Vector2.ZERO, ISLAND.size.x * 0.5 - 7, Color("#75915c"))
	canvas.draw_set_transform(Vector2.ZERO)
