extends Node2D

const City := preload("res://scripts/city.gd")
const Neighborhood := preload("res://scripts/neighborhood.gd")
const DinerLife := preload("res://scripts/diner_life.gd")

const MAPS := {
	"theater": preload("res://assets/maps/theater_foyer.png"),
	"city_hall": preload("res://assets/maps/city_hall.png"),
	"annex": preload("res://assets/maps/annex.png"),
	"hospital": preload("res://assets/maps/hospital.png"),
	"school": preload("res://assets/maps/school.png"),
	"mall": preload("res://assets/maps/mall.png"),
	"home": preload("res://assets/maps/home.png"),
	"upstairs": preload("res://assets/maps/upstairs.png"),
	"diner": preload("res://assets/maps/berryessa.png"),
	"office": preload("res://assets/maps/office.png"),
	"lab": preload("res://assets/maps/lab.png"),
}
const SPRITES := {
	"lori": preload("res://assets/characters/lori.png"),
	"son": preload("res://assets/characters/son.png"),
	"daughter": preload("res://assets/characters/daughter.png"),
	"chris_seated": preload("res://assets/characters/chris_seated.png"),
	"curtis_seated": preload("res://assets/characters/curtis_seated.png"),
	"chris": preload("res://assets/characters/chris.png"),
	"curtis": preload("res://assets/characters/curtis.png"),
	"engineer": preload("res://assets/characters/engineer.png"),
}
const WALLS := {
	"theater": Rect2(147, 157, 346, 171),
	"city_hall": Rect2(70, 175, 500, 152),
	"annex": Rect2(176, 175, 284, 153),
	"hospital": Rect2(101, 177, 428, 151),
	"school": Rect2(89, 188, 463, 140),
	"mall": Rect2(84, 153, 473, 175),
	"home": Rect2(90, 130, 461, 191),
	"upstairs": Rect2(88, 182, 480, 131),
	"diner": Rect2(102, 155, 440, 149),
	"office": Rect2(100, 162, 436, 164),
	"lab": Rect2(115, 181, 425, 145),
}
const FURNITURE := {
	"mall": [Rect2(216, 146, 210, 71)],
	"home": [Rect2(85, 138, 73, 131), Rect2(320, 111, 112, 58)],
	"upstairs": [Rect2(83, 158, 91, 28), Rect2(405, 158, 75, 29)],
}
const DINER_BOOTH := Rect2(209, 105, 263, 101)
const MAP_BOUNDS := Rect2(0, 48, 640, 285)
const START := Vector2(320, 302)
const STRIDE_LENGTH := 45.0
const PLAYER_HEIGHT := 42.0
const WALK_ATLAS := preload("res://assets/characters/player_walk.png")
const WALK_CELL := Vector2(64, 108)
const WALK_FRAME_COUNT := 4

var location := "diner"
var player := START
var actors: Array[Dictionary] = []
var stride := 0.0
var facing := Vector2.DOWN
var walking := false
var life := DinerLife.new()
var city := City.new()
var camera := Vector2.ZERO


func can_stand(point: Vector2) -> bool:
	if location == "city":
		return city.can_stand(point)
	if not WALLS[location].has_point(point):
		return false
	if location == "diner" and DINER_BOOTH.has_point(point):
		return false
	for obstacle in FURNITURE.get(location, []):
		if obstacle.has_point(point):
			return false
	if location == "home" and point.y >= 286 and (point.x < 296 or point.x >= 345):
		return false
	for actor in actors:
		if not actor.has("approach") and point.distance_to(actor.at) < 17:
			return false
	return true


func move_player(direction: Vector2, delta: float) -> void:
	if location == "diner":
		life.tick(delta, player)
	var previous := player
	if direction != Vector2.ZERO:
		if absf(direction.x) > absf(direction.y):
			facing = Vector2(signf(direction.x), 0)
		elif absf(direction.y) > absf(direction.x) or direction.dot(facing) <= 0:
			facing = Vector2(0, signf(direction.y))
		var step := direction * 132.0 * delta
		for axis in [Vector2(step.x, 0), Vector2(0, step.y)]:
			if can_stand(player + axis):
				player += axis
	var distance := previous.distance_to(player)
	walking = distance > 0.001
	if walking:
		stride = fposmod(stride + distance / STRIDE_LENGTH, 1.0)
	else:
		stride = 0.0

	if location == "city":
		city.tick(delta, player)
	update_camera()


func update_camera() -> void:
	camera = city.camera_at(player) if location == "city" else Vector2(0, 48)
	position = -camera
	queue_redraw()


func nearest() -> Dictionary:
	if location == "city":
		return city.nearest(player)
	var closest := {}
	var best := 47.0
	for actor in actors:
		var distance := player.distance_to(actor.get("approach", actor.at))
		if distance < best:
			best = distance
			closest = actor
	if location == "diner":
		var guest := life.nearby(player, best)
		if not guest.is_empty():
			return guest
	return closest


func _draw() -> void:
	if location == "city":
		city.draw_city(self, camera)
	else:
		draw_texture_rect(MAPS[location], MAP_BOUNDS, false)
	for portal in Neighborhood.PORTALS.get(location, []):
		var mark: Vector2 = portal.marker
		draw_colored_polygon(PackedVector2Array([
			mark + Vector2(-5, -4), mark + Vector2(5, -4), mark + Vector2(0, 3),
		]), Color("#f5de92"))
	var visible_actors := actors.duplicate()
	if location == "diner":
		life.draw_tables(self)
		visible_actors.append_array(life.walkers())
	if location == "city":
		for npc in city.visible_people:
			visible_actors.append({"at": npc.at, "city_person": npc})
	visible_actors.append({"at": player, "sprite": "player", "active": false})
	visible_actors.sort_custom(func(a, b): return a.at.y < b.at.y)
	for actor in visible_actors:
		if actor.has("city_person"):
			city.draw_person(self, actor.city_person, player)
		elif actor.has("ambient"):
			life.draw_walker(self, actor, player)
		else:
			_draw_actor(actor)

	var person := nearest()
	if person.has("marker"):
		draw_talk_marker(person.marker)
	elif person.get("id") in ["family", "guest"]:
		draw_talk_marker(person.at - Vector2(0, 43))


func draw_talk_marker(point: Vector2) -> void:
	var origin := point.round()
	draw_rect(Rect2(origin - Vector2(9, 7), Vector2(18, 10)), Color("#141820"))
	draw_rect(Rect2(origin - Vector2(8, 6), Vector2(16, 8)), Color("#f2dfb4"))
	draw_colored_polygon(PackedVector2Array([
		origin + Vector2(-3, 1), origin + Vector2(-3, 6), origin + Vector2(3, 1),
	]), Color("#f2dfb4"))
	for dot in [-4, 0, 4]:
		draw_rect(Rect2(origin + Vector2(dot - 1, -3), Vector2(2, 2)), Color("#312832"))


func _draw_actor(actor: Dictionary) -> void:
	var point: Vector2 = actor.at.round()
	if actor.sprite == "player":
		_draw_player(actor.at)
		return
	var tex: Texture2D = SPRITES[actor.sprite]
	var height := 29.0 if actor.has("approach") or actor.sprite in ["son", "daughter"] else 39.0
	var width := roundf(height * float(tex.get_width()) / tex.get_height())
	draw_set_transform(point)
	if not actor.has("approach"):
		draw_rect(Rect2(-11, -3, 22, 5), Color(0.05, 0.05, 0.08, 0.4))
	draw_texture_rect(tex, Rect2(-width / 2, -height, width, height), false)
	draw_set_transform(Vector2.ZERO)
	if actor.active:
		point.y += 39 - height
		draw_circle(point + Vector2(0, -47), 5, Color("#141820"))
		draw_rect(Rect2(point + Vector2(-1, -51), Vector2(2, 5)), Color("#dfed82"))
		draw_rect(Rect2(point + Vector2(-1, -44), Vector2(2, 2)), Color("#dfed82"))


func _draw_player(point: Vector2) -> void:
	var row := 0
	if facing.x != 0.0:
		row = 1
	elif facing == Vector2.UP:
		row = 2
	var column := 1 + floori(stride * WALK_FRAME_COUNT) if walking else 0
	var frame := Rect2(Vector2(column, row) * WALK_CELL, WALK_CELL)
	var size_in_world := WALK_CELL * (PLAYER_HEIGHT / WALK_CELL.y)
	draw_set_transform(point, 0, Vector2(-1, 1) if facing == Vector2.RIGHT else Vector2.ONE)
	draw_rect(Rect2(-10, -2, 20, 4), Color(0.05, 0.05, 0.08, 0.4))
	draw_texture_rect_region(
		WALK_ATLAS,
		Rect2(Vector2(-size_in_world.x * 0.5, -size_in_world.y + 0.8), size_in_world),
		frame
	)
	draw_set_transform(Vector2.ZERO)
