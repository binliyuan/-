extends Control

const Plan := preload("res://scripts/city_plan.gd")
const City := preload("res://scripts/city.gd")

var city: RefCounted
var current := Vector2.INF
var target := Vector2i(-1, -1)
var captions_font: Font


func _draw() -> void:
	var scale_to_map := size / City.SIZE
	draw_rect(Rect2(Vector2.ZERO, size), Color("#63734d"))
	for building in city.blocks:
		var bounds: Rect2 = building.rect
		draw_rect(Rect2(bounds.position * scale_to_map, bounds.size * scale_to_map), Color("#87916a"))
	for i in city.streets.size():
		var street: PackedVector2Array = city.streets[i]
		var line := PackedVector2Array()
		for point in street:
			line.append(point * scale_to_map)
		var major: bool = i < city.main_street_count
		draw_polyline(line, Color("#e3d1a8"), 4.7 if major else 2.1, true)
		draw_polyline(line, Color("#636363"), 2.5 if major else 1.1, true)
	var water := PackedVector2Array()
	for point in city.lake.water:
		water.append(point * scale_to_map)
	draw_colored_polygon(water, Color("#559faa"))
	var causeway: Rect2 = city.lake.SOUTH_CAUSEWAY
	draw_rect(Rect2(causeway.position * scale_to_map, causeway.size * scale_to_map), Color("#77746a"))
	var island: Rect2 = city.lake.ISLAND
	var island_shape := PackedVector2Array()
	for step in 24:
		var rim := Vector2.from_angle(step * TAU / 24.0) * island.size * 0.5
		island_shape.append((island.get_center() + rim) * scale_to_map)
	draw_colored_polygon(island_shape, Color("#87916a"))
	for bridge in city.lake.FOOTBRIDGES:
		draw_rect(Rect2(bridge.position * scale_to_map, bridge.size * scale_to_map), Color("#d9b47f"))
	for label in Plan.ROAD_LABELS:
		road_name(Plan.world(label[0]) * scale_to_map, label[1])
	for sector in City.LANDMARKS:
		var label: String = City.LANDMARKS[sector][1]
		if sector == City.HOME:
			label = "主角的家"
		elif sector == City.HOSPITAL:
			label = "社区医院"
		elif sector == City.DINER:
			label = "Denny’s 餐厅"
		tag(city.landmark_point(sector) * scale_to_map, label, sector == target)
	tag(Vector2(1130, 650) * scale_to_map, "湖心剧院", false)
	tag(Vector2(1280, 871) * scale_to_map, "东湖", false)
	if current.is_finite():
		draw_circle(current * scale_to_map, 5.0, Color("#21323c"))
		draw_circle(current * scale_to_map, 3.3, Color("#caff86"))


func road_name(at: Vector2, title: String) -> void:
	var width := captions_font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x
	var origin := Vector2(at.x - width * 0.5, at.y - 4)
	draw_rect(Rect2(origin + Vector2(-2, -7), Vector2(width + 4, 10)), Color("#c9c09c"))
	draw_string(captions_font, origin, title, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color("#343d3b"))


func tag(at: Vector2, title: String, marked: bool) -> void:
	if marked:
		title = "◆ " + title
	var width := captions_font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
	var color := Color("#ffdc82") if marked else Color("#fff7dc")
	var left := clampf(at.x - width * 0.5, 3.0, size.x - width - 3.0)
	draw_rect(Rect2(left - 2, at.y - 9, width + 4, 15), Color("#263541"))
	draw_string(captions_font, Vector2(left, at.y + 2), title, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, color)
