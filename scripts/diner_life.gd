extends RefCounted

const ATLAS := preload("res://assets/characters/diner_life.png")
const WALKERS := preload("res://assets/characters/diner_walkers.png")
const CELL := Vector2(96, 96)
const WALK_CELL := Vector2(74, 80)
const WALK_SEQUENCE := [1, 2, 3, 2]
const GUESTS := [
	[0, Vector2(22, 200), Vector2(108, 194), 26.0, false],
	[1, Vector2(54, 200), Vector2(108, 209), 25.0, true],
	[2, Vector2(70, 215), Vector2(108, 226), 18.0, true],
	[4, Vector2(573, 134), Vector2(533, 153), 25.0, false],
	[5, Vector2(609, 134), Vector2(533, 172), 27.0, true],
	[3, Vector2(32, 266), Vector2(108, 279), 27.0, false],
]
const FOOD := [
	[8, Vector2(24, 223), 18.0],
	[9, Vector2(46, 223), 20.0],
	[10, Vector2(67, 224), 16.0],
	[9, Vector2(579, 154), 19.0],
	[10, Vector2(607, 153), 17.0],
	[11, Vector2(32, 284), 16.0],
	[8, Vector2(56, 287), 15.0],
]
const ROUTES := [
	[Vector2(136, 238), Vector2(504, 238), 64.0],
	[Vector2(478, 286), Vector2(174, 286), 49.0],
]
const DETAILS := {
	0: ["丹尼尔 · 父亲", "先吃点鸡蛋。薯条给你留着，妈妈那份可别也吃光了。", "你们常来吗？", "逢周六，只要我没值班。孩子记得这儿的菜单，比我记得自己的电话号码还清楚。"],
	1: ["玛吉 · 母亲", "盘子往中间推一点，埃米。你的汤还烫着。", "今天有什么安排？", "吃完去图书馆。她说要找一本讲电脑怎么画画的书，你有推荐吗？"],
	2: ["埃米 · 女儿", "我照着菜单画了一份薯条。你看，我还在每根薯条上画了盐！", "你喜欢画画吗？", "喜欢！不过我想让画里的东西动起来。你们桌上的电脑也能做到吗？"],
	3: ["弗兰克 · 夜班工人", "终于下班了。这杯喝完，我就回去睡觉。", "夜班做什么？", "修生产线。机器一停，整晚都没人能坐下。今天它倒是比我还准时。"],
	4: ["诺拉 · 约会的女孩", "他第一次约我，就是在这儿。紧张得把盐当成糖倒进了咖啡。", "今天点了什么？", "一份三明治，两把叉子。他还是会先把薯条推给我。"],
	5: ["本 · 约会的男孩", "别听诺拉的，我那次只倒了半包盐。味道嘛……确实喝了一口就够了。", "这家店有什么特别？", "每次来她都点同一桌，靠窗。她说这里能看到外面的人，也能看见玻璃里的我们。"],
	6: ["艾琳 · 服务员", "早上好！当心盘子。你朋友的咖啡我刚续上，他们就在中间那桌。", "早餐有什么？", "炒蛋、香肠、吐司。要是不赶时间，我可以给你添杯咖啡。"],
	7: ["里克 · 路过的顾客", "嘿，借过一下。我在找座位，能看到窗外那辆老皮卡就行。", "赶着去哪儿？", "维修店还没开门，我来吃点东西。一整个早上有的是时间，车可没这么耐心。"],
}

# Each walking route runs along a clear aisle, with a stop at either end.
var clocks := [0.8, 0.6]


func tick(delta: float, player: Vector2) -> void:
	for actor in walkers():
		var index: int = actor.ambient - 6
		if player.distance_to(actor.at) > 26.0:
			clocks[index] += delta


func draw_tables(canvas: CanvasItem) -> void:
	for guest in GUESTS:
		draw_sprite(canvas, guest[0], guest[1], guest[3], guest[4])
	for dish in FOOD:
		draw_sprite(canvas, dish[0], dish[1], dish[2])


func walkers() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for index in ROUTES.size():
		var start: Vector2 = ROUTES[index][0]
		var finish: Vector2 = ROUTES[index][1]
		var length := start.distance_to(finish)
		var travel_time: float = length / ROUTES[index][2]
		var leg_time := travel_time + 1.4
		var phase := fposmod(clocks[index], leg_time * 2.0)
		var returning := phase >= leg_time
		var elapsed := fposmod(phase, leg_time)
		var progress := minf(elapsed / travel_time, 1.0)
		var distance := progress * length
		var point := finish.lerp(start, progress) if returning else start.lerp(finish, progress)
		result.append({
			"at": point, "ambient": index + 6, "flip": (finish.x > start.x) != returning,
			"step": WALK_SEQUENCE[floori(distance / 5.0) % WALK_SEQUENCE.size()] if progress < 1.0 else 0,
		})
	return result


func nearby(player: Vector2, max_distance: float) -> Dictionary:
	var closest := {}
	max_distance = minf(max_distance, 31.0)
	for guest in GUESTS:
		var distance := player.distance_to(guest[2])
		if distance < max_distance:
			closest = conversation(guest[0], guest[1] - Vector2(0, guest[3] + 4.0))
			max_distance = distance
	for walker in walkers():
		var distance := player.distance_to(walker.at)
		if distance < max_distance:
			closest = conversation(walker.ambient, walker.at - Vector2(0, 40))
			max_distance = distance
	return closest


func conversation(index: int, marker: Vector2) -> Dictionary:
	var detail: Array = DETAILS[index]
	return {"id": "guest", "title": detail[0], "line": detail[1], "question": detail[2], "answer": detail[3], "marker": marker}


func draw_walker(canvas: CanvasItem, actor: Dictionary, player: Vector2) -> void:
	var point: Vector2 = actor.at
	var walking: bool = actor.step != 0 and player.distance_to(point) > 26.0
	var row: int = (actor.ambient - 6) * 2
	var col: int = actor.step if walking else 0
	if not walking:
		row += 1
	var size := Vector2(33.0, 36.0)
	canvas.draw_set_transform(point, 0, Vector2(-1, 1) if walking and actor.flip else Vector2.ONE)
	canvas.draw_rect(Rect2(-7, -1, 14, 3), Color(0.08, 0.05, 0.04, 0.36))
	canvas.draw_texture_rect_region(
		WALKERS, Rect2(-size.x * 0.5, -size.y, size.x, size.y),
		Rect2(Vector2(col, row) * WALK_CELL, WALK_CELL)
	)
	canvas.draw_set_transform(Vector2.ZERO)


func draw_sprite(canvas: CanvasItem, id: int, point: Vector2, size: float, flip := false) -> void:
	canvas.draw_set_transform(point, 0, Vector2(-1, 1) if flip else Vector2.ONE)
	canvas.draw_texture_rect_region(
		ATLAS, Rect2(-size * 0.5, -size, size, size),
		Rect2(Vector2(id % 4, id / 4) * CELL, CELL)
	)
	canvas.draw_set_transform(Vector2.ZERO)
