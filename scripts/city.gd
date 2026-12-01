extends RefCounted

const Plan := preload("res://scripts/city_plan.gd")
const EastLake := preload("res://scripts/east_lake.gd")
const CityLeisure := preload("res://scripts/city_leisure.gd")
const HALL_ART := preload("res://assets/maps/city_hall_exterior.png")
const ATLAS := preload("res://assets/maps/city_objects.png")
const CELL := Vector2(128, 128)
const BLOCK := Vector2(400, 266)
const GRID := Vector2i(6, 5)
const SIZE := Vector2(2400, 1330)
const VIEW := Vector2(640, 285)
const HOME := Vector2i(5, 0)
const DINER := Vector2i(3, 1)
const MALL := Vector2i(2, 0)
const SCHOOL := Vector2i(0, 2)
const HOSPITAL := Vector2i(5, 2)
const HALL := Vector2i(4, 2)
const HALL_ART_ID := 12
const GYM := Vector2i(1, 3)
const PARK := Vector2i(3, 0)
const PLAZA := Vector2i(0, 0)
const POND := Vector2i(0, 3)
const STADIUM := Vector2i(5, 4)
const DESTINATION_KEYS := {
	HOME: "home", DINER: "diner", MALL: "mall", SCHOOL: "school",
	HOSPITAL: "hospital", HALL: "city_hall",
}
const OUTDOOR_ANCHORS := {
	PLAZA: Vector2(335, 80), PARK: Vector2(1375, 81),
	POND: Vector2(422, 919), STADIUM: Vector2(1985, 1081),
}
const OUTDOOR_PLACES := {PLAZA: "雕像广场", PARK: "社区花园", POND: "街角水塘", STADIUM: "足球体育场"}
const LANDMARKS := {
	HOME: [0, "住宅 · 黄仁勋的家"], DINER: [4, "Denny’s 餐厅"],
	MALL: [5, "柏瑞萨商场"], SCHOOL: [6, "社区小学"],
	HOSPITAL: [7, "圣何塞社区医院"], HALL: [HALL_ART_ID, "市政大厅"], GYM: [8, "街区健身房"], PARK: [-1, "社区花园"],
	PLAZA: [-1, "雕像广场"], POND: [-1, "街角水塘"], STADIUM: [-1, "足球体育场"],
}

# Two local routes per block. Each person has a separate conversation and schedule.
const RESIDENTS := [
	["安娜", "赶去上班", "上班前先买杯咖啡。不然我在第一场会就会走神。", "在哪儿上班？", "街对面的商场。我管早班的收银台。"],
	["马丁", "去上学", "差点把数学作业忘在家，今天可得早点出门。", "最喜欢哪门课？", "科学课。老师让我们用纸板搭一座桥。"],
	["艾薇", "晨跑", "我沿这条路跑三圈，最后一圈才敢看表。", "天天都跑吗？", "下雨就去健身房。今天风不大，出来跑正好。"],
	["诺曼", "送孙女上学", "再走快些就赶上校门开了。她的书包比我去钓鱼的包还重。", "每天都来送吗？", "周二和周四我送。她坚持让我走到校门就回家，说自己长大了。"],
	["索菲娅", "商场店员", "新橱窗布置好了，我得赶在开门前去亮灯。", "你卖什么？", "鞋。每个周末都有孩子来试第一双球鞋。"],
	["威尔", "来买东西", "我只想买电池，出门时却收到了一整张购物清单。", "最急着买什么？", "袜子。昨天洗衣机又吃掉了我一只。"],
	["艾伦", "修自行车", "这条路挺好骑。只要别开进停车场那个坑。", "能帮看辆旧车吗？", "随时。用手捏着前刹试推一下，先确定它停得住。"],
	["洁西", "公园晨练", "早一点来，树下那张长椅就归我。", "在哪里练？", "商场东边的公园。走累了就坐下看鸟。"],
	["维克托", "通勤", "我把车留给家里了。今天走路，正好能想清楚工作上的事。", "你做什么工作？", "我修办公室的电话线，新楼总有接错的插座。"],
	["萝丝", "去买早餐", "那家店一开门就有咖啡香，隔着马路都闻得到。", "通常点什么？", "炒蛋和吐司，咖啡加一点奶。"],
	["帕特", "送货", "早班卸完货，终于轮到我去吃饭了。", "今天运的什么？", "纸箱和冰块。再迟几分钟，冰块就该算水了。"],
	["梅", "等同事", "同事说五分钟，我已经把路边的招牌念了两遍。", "你们要去哪？", "去办公室，顺路给同组的人带饭。"],
	["凯文", "工程师", "昨晚在实验室待到十一点，还有个信号没搞明白。", "还要回去试？", "吃完饭再去。饿着的时候我总爱怪电路。"],
	["迪娜", "带狗回家", "刚绕完一圈。它跑得痛快，我倒得回家换双鞋。", "你们常来这条街？", "每天。我不用牵着它认路，它认得家门。"],
	["卡拉", "去复诊", "预约单带了，药袋也带了。这次肯定没漏东西。", "医院在哪边？", "往南一条街，看到蓝绿玻璃和红十字就到了。"],
	["路易斯", "下早班", "终于不用看时间了。我找个地方慢慢把早餐吃完。", "夜班累吗？", "机器一响就得去。这一顿吃完，我能睡到下午。"],
	["伊芙琳", "接外孙", "我来早了，等他一下课就看见我。", "他放学后去哪里？", "他要先给我看今天的图画，再一起回家。"],
	["泰勒", "学生", "同桌借我橡皮了。我得记着明天还回去。", "今天有什么课？", "下午有体育，妈妈把球鞋装在书包底下了。"],
	["里娜", "老师", "我在想怎么跟孩子们讲电，他们一提到电就想到插座。", "准备怎么讲？", "先用电池点亮一颗小灯泡。等他们想自己试，课就好上了。"],
	["亨利", "去医院探望", "我给住院的朋友买了份报纸。病房里待一天，什么新闻都想看。", "还带了什么？", "一本填字游戏。他总能猜得比我快。"],
	["玛雅", "购物回家", "买的罐头有点沉。我得在拐角换只手提。", "需要帮忙吗？", "多谢。我离家就剩一条街，走慢点就行。"],
	["克莱尔", "带孩子看病", "他从早上就咳嗽，我打算带他让医生听一听。", "约到医生了吗？", "约到了。前台让我们早点来填表。"],
	["艾米丽", "护士", "换班还有一会儿。我先把午餐放到休息室。", "今天忙吗？", "上午预约排满了。希望大家都来了就能尽快看上。"],
	["乔治", "等检查结果", "一会儿还要回医院拿单子，我出来透口气。", "离得远吗？", "不远，隔着这条街。护士说过十点回来就好。"],
	["罗伯特", "遛弯", "我退休后每天走到四个街口，绕回去正好能吃饭。", "哪条路最安静？", "靠住宅的那条。中午听得见学校的钟。"],
	["朱莉", "去训练", "我把今天的训练时间写在手心里，怕下班后又找借口。", "准备练什么？", "先热身，再练深蹲。练完回去给家里做饭。"],
	["托尼", "健身教练", "我刚教人该怎么把腰放直。累的时候最容易忘。", "刚开始练有什么建议？", "轻一点，动作顺了再加重量。来得勤比练一次猛更重要。"],
	["贝丝", "健身后回家", "今天没偷懒，最后一公里也走完了。", "接下来去哪里？", "回家冲澡，然后带孩子去买双球鞋。"],
	["杰克", "去值班", "今天要顶同事两小时，走的时候天应该还亮。", "现在几点上班？", "提前十分钟到。我想有空和交班的人把事情说清楚。"],
	["蕾切尔", "志愿者", "我今天帮图书馆把捐赠书分一分。最难的是忍住不先看。", "家附近有图书馆？", "和小学共用一间阅读室。下午校门口有指路牌。"],
	["戴夫", "采购晚餐", "清单上明明写着西红柿，我到店里差点拿了苹果。", "今晚吃什么？", "煮意面。要是又买错，就得改成烤苹果了。"],
	["艾达", "接孙子回家", "我带着他的小外套。下午出校门那阵风总是凉。", "你们走哪条路？", "沿人行道回家，过马路等车停了再走。"],
]
const CAR_COLORS := [
	Color("#92b5bb"), Color("#edde98"), Color("#d59184"), Color("#a7aa98"),
]
const CARS_PER_LANE := 3
const TRAFFIC_MARGIN := 77.0
const CAR_FOOTPRINT := Rect2(-34, -16, 68, 29)
const PERSON_FOOTPRINT := Rect2(-6, -5, 12, 10)
const FOLLOW_DISTANCE := 82.0

var traffic: Array[Vector2] = []
var leisure := CityLeisure.new()
var lake := EastLake.new()
var streets: Array[PackedVector2Array] = []
var main_street_count := 0
var pedestrian_clocks: Array[float] = []
var visible_people: Array[Dictionary] = []
var signs_font: Font
var blocks: Array[Dictionary] = []


func _init() -> void:
	build_streets()
	for i in RESIDENTS.size():
		pedestrian_clocks.append(float(i % 7) * 0.68)
	for row in Plan.CAR_ROWS.size():
		for lane in 2:
			for car in CARS_PER_LANE:
				var limits := drive_limits(row, car)
				var offset := float(car * 544 + row * 207 + lane * 310)
				var x := limits.x + fposmod(offset, limits.y - limits.x)
				if lane == 1:
					x = limits.y - (x - limits.x)
				traffic.append(Vector2(x, lane_y(row, lane, x)))
	for sector in LANDMARKS:
		var place: Array = LANDMARKS[sector]
		if place[0] < 0:
			continue
		var door := landmark_point(sector)
		var width := 121.0 if sector == HOME else 148.0
		blocks.append({"id": place[0], "label": place[1],
			"rect": Rect2(door.x - width * 0.5, door.y - 100.0, width, 93.0)})
	for y in range(112, int(SIZE.y) - 20, 117):
		for x in range(55, int(SIZE.x) - 64, 109):
			var at := Vector2(x + (y % 3) * 11, y)
			var lot := Rect2(at - Vector2(39, 72), Vector2(78, 72))
			if can_build(lot):
				blocks.append({"id": (x + y) % 4, "label": "", "rect": lot})


func landmark_point(sector: Vector2i) -> Vector2:
	if DESTINATION_KEYS.has(sector):
		return Plan.entrance(DESTINATION_KEYS[sector])
	if sector == GYM:
		return Plan.world(Plan.GYM_DOOR)
	return OUTDOOR_ANCHORS[sector]


func can_build(lot: Rect2) -> bool:
	for start in Plan.PEDESTRIAN_STARTS:
		if lot.intersects(Rect2(Plan.world(start) - Vector2(8, 8), Vector2(157, 30))):
			return false
	for zone in [CityLeisure.PLAZA, CityLeisure.FLOWERS, CityLeisure.POND, CityLeisure.PITCH]:
		if zone.grow(12).intersects(lot):
			return false
	for building in blocks:
		if building.rect.grow(15).intersects(lot):
			return false
	for point in [lot.position, lot.get_center(), lot.end, Vector2(lot.end.x, lot.position.y), Vector2(lot.position.x, lot.end.y)]:
		if not lake.walkable(point) or Geometry2D.is_point_in_polygon(point, lake.water):
			return false
	for road_index in streets.size():
		var road := streets[road_index]
		var road_margin := 33.0 if road_index < main_street_count else 20.0
		for i in range(1, road.size()):
			var closest := Geometry2D.get_closest_point_to_segment(lot.get_center(), road[i - 1], road[i])
			if lot.grow(road_margin).has_point(closest):
				return false
	return true


func can_stand(point: Vector2) -> bool:
	if not Rect2(Vector2(12, 12), SIZE - Vector2(24, 24)).has_point(point):
		return false
	for building in blocks:
		var bounds: Rect2 = building.rect
		if bounds.grow(5.0).has_point(point):
			return false
	return lake.walkable(point) and leisure.can_walk(point) and not touches_vehicle(point)


func camera_at(player: Vector2) -> Vector2:
	return (player - VIEW * 0.5).clamp(Vector2.ZERO, SIZE - VIEW).round()


func tick(delta: float, player: Vector2) -> void:
	if delta > 0.0:
		leisure.elapsed += delta
		move_traffic(delta, player)
	visible_people.clear()
	var view := Rect2(camera_at(player), VIEW).grow(70)
	for i in RESIDENTS.size():
		var current := person(i)
		if player.distance_to(current.at) > 24.0:
			pedestrian_clocks[i] += delta
			var next := person(i)
			if touches_vehicle(next.at):
				pedestrian_clocks[i] -= delta
			else:
				current = next
		if view.has_point(current.at):
			visible_people.append(current)


func person(index: int) -> Dictionary:
	var block_index := index / 2
	var origin: Vector2 = Plan.PEDESTRIAN_STARTS[block_index]
	var start := Plan.world(origin) + Vector2(0, float(index % 2) * 11)
	var offset := Vector2(106 + (index % 4) * 11, 0)
	var speed := float(37 + (index % 5) * 6)
	var travel_time := offset.x / speed
	var leg_time := travel_time + 1.05 + float(index % 3) * 0.27
	var phase := fposmod(pedestrian_clocks[index], leg_time * 2.0)
	var returning := phase >= leg_time
	var progress := minf(fposmod(phase, leg_time) / travel_time, 1.0)
	var point := start + offset * (1.0 - progress if returning else progress)
	return {"index": index, "at": point, "right": not returning, "progress": progress}


func nearest(player: Vector2) -> Dictionary:
	var distance := 32.0
	var closest := {}
	for npc in visible_people:
		var gap := player.distance_to(npc.at)
		if gap < distance:
			var details: Array = RESIDENTS[npc.index]
			closest = {"id": "guest", "title": details[0] + " · " + details[1], "line": details[2],
				"question": details[3], "answer": details[4], "marker": npc.at - Vector2(0, 42)}
			distance = gap
	return closest


func lane_y(row: int, lane: int, _x: float) -> float:
	return float(Plan.CAR_ROWS[row]) * Plan.SCALE.y + (-15.5 if lane == 0 else 15.5)


func build_streets() -> void:
	for points in Plan.PRIMARY:
		streets.append(Plan.path(points))
	main_street_count = streets.size()
	for points in Plan.LOCAL:
		streets.append(Plan.path(points))


func draw_city(canvas: CanvasItem, camera: Vector2) -> void:
	var view := Rect2(camera, VIEW).grow(18)
	canvas.draw_rect(view, Color("#6b8550"))
	for y in GRID.y:
		for x in GRID.x:
			var origin := Vector2(x, y) * BLOCK
			if Rect2(origin, BLOCK).intersects(view):
				draw_block(canvas, origin, x, y)
	draw_streets(canvas, view)
	lake.draw_world(canvas, view, leisure.elapsed)
	leisure.draw(canvas, view)
	if view.has_point(Vector2(1130, 555)):
		draw_sign(canvas, Vector2(1130, 555), "东湖剧院")
	if view.has_point(Vector2(1260, 864)):
		draw_sign(canvas, Vector2(1260, 864), "东湖")
	for sector in OUTDOOR_PLACES:
		var at := landmark_point(sector)
		if view.has_point(at):
			draw_sign(canvas, at, OUTDOOR_PLACES[sector])
	for building in blocks:
		if building.rect.intersects(view):
			draw_building(canvas, building)
	draw_traffic(canvas, view)


func draw_block(canvas: CanvasItem, origin: Vector2, x: int, y: int) -> void:
	var grass := Color("#627f4c") if (x + y) % 2 == 0 else Color("#758e55")
	canvas.draw_rect(Rect2(origin + Vector2(0, 4), Vector2(335, 191)), grass)
	for dot in 8:
		var at := origin + Vector2(21 + (dot * 49 + x * 13) % 302, 19 + (dot * 23 + y * 7) % 133)
		canvas.draw_rect(Rect2(at, Vector2(2, 2)), Color("#aeb478"))


func draw_streets(canvas: CanvasItem, view: Rect2) -> void:
	for i in streets.size():
		canvas.draw_polyline(streets[i], Color("#d3c1a6"), 66.0 if i < main_street_count else 32.0, true)
	for i in streets.size():
		var road := streets[i]
		canvas.draw_polyline(road, Color("#535563"), 49.0 if i < main_street_count else 22.0, true)
		if i >= main_street_count:
			continue
		for segment in range(1, road.size()):
			var start := road[segment - 1]
			var finish := road[segment]
			var direction := start.direction_to(finish)
			for distance in range(12, int(start.distance_to(finish)) - 10, 41):
				var at := start + direction * distance
				if view.has_point(at):
					canvas.draw_line(at, at + direction * 17, Color("#e4b473"), 1.5, true)


func draw_sign(canvas: CanvasItem, at: Vector2, title: String) -> void:
	if signs_font == null:
		return
	var label_width := signs_font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
	var label_x := at.x - label_width * 0.5
	var plaque := Rect2(label_x - 7, at.y - 9, label_width + 14, 20)
	canvas.draw_rect(plaque, Color("#252c32"))
	canvas.draw_string(signs_font, Vector2(label_x, plaque.position.y + 15), title, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#f4e8c8"))


func draw_building(canvas: CanvasItem, building: Dictionary) -> void:
	var bounds: Rect2 = building.rect
	canvas.draw_rect(Rect2(bounds.position.x, bounds.end.y - 3, bounds.size.x, 7), Color(0.18, 0.18, 0.13, 0.30))
	if building.id == HALL_ART_ID:
		var height := bounds.size.x * float(HALL_ART.get_height()) / HALL_ART.get_width()
		canvas.draw_texture_rect(HALL_ART, Rect2(bounds.position.x, bounds.end.y - height, bounds.size.x, height), false)
	else:
		draw_object(canvas, building.id, bounds)
	if not building.label.is_empty():
		draw_sign(canvas, Vector2(bounds.get_center().x, bounds.position.y), building.label)

func car_position(row: int, lane: int, car: int) -> Vector2:
	return traffic[(row * 2 + lane) * CARS_PER_LANE + car]


func drive_limits(row: int, car: int) -> Vector2:
	if row == 1:
		return Vector2(-TRAFFIC_MARGIN, 706.0) if car < 2 else Vector2(1426.0, SIZE.x + TRAFFIC_MARGIN)
	return Vector2(-TRAFFIC_MARGIN, SIZE.x + TRAFFIC_MARGIN)


func touches_vehicle(point: Vector2) -> bool:
	var person_bounds := Rect2(point + PERSON_FOOTPRINT.position, PERSON_FOOTPRINT.size)
	for car in traffic:
		if person_bounds.intersects(Rect2(car + CAR_FOOTPRINT.position, CAR_FOOTPRINT.size)):
			return true
	return false


func move_traffic(delta: float, player: Vector2) -> void:
	var people: Array[Vector2] = [player]
	for index in RESIDENTS.size():
		people.append(person(index).at)
	for lane_index in Plan.CAR_ROWS.size() * 2:
		var direction := 1.0 if lane_index % 2 == 0 else -1.0
		var speed := 85.0 + float((lane_index / 2) % 5) * 13.0
		var lane_start := lane_index * CARS_PER_LANE
		for index in range(lane_start, lane_start + CARS_PER_LANE):
			var current := traffic[index]
			var limits := drive_limits(lane_index / 2, index % CARS_PER_LANE)
			var distance := speed * delta
			for other in range(lane_start, lane_start + CARS_PER_LANE):
				if other != index and drive_limits(lane_index / 2, other % CARS_PER_LANE) == limits:
					var gap := fposmod((traffic[other].x - current.x) * direction, limits.y - limits.x)
					distance = minf(distance, maxf(0.0, gap - FOLLOW_DISTANCE))
			var x := current.x + distance * direction
			var proposed := Vector2(x, lane_y(lane_index / 2, lane_index % 2, x))
			var wrapped_x := wrapf(x, limits.x, limits.y)
			var arrival := Vector2(wrapped_x, proposed.y)
			if not people_block_car(current, proposed, people) and not people_block_car(arrival, arrival, people):
				traffic[index] = arrival


func people_block_car(from: Vector2, to: Vector2, people: Array[Vector2]) -> bool:
	var swept := Rect2(from + CAR_FOOTPRINT.position, CAR_FOOTPRINT.size).merge(
		Rect2(to + CAR_FOOTPRINT.position, CAR_FOOTPRINT.size)
	)
	for point in people:
		if swept.intersects(Rect2(point + PERSON_FOOTPRINT.position, PERSON_FOOTPRINT.size)):
			return true
	return false


func draw_traffic(canvas: CanvasItem, view: Rect2) -> void:
	for row in Plan.CAR_ROWS.size():
		for lane in 2:
			for car in CARS_PER_LANE:
				var point := car_position(row, lane, car)
				if not view.grow(50).has_point(point):
					continue
				var limits := drive_limits(row, car)
				var fade := clampf(minf(point.x - limits.x, limits.y - point.x) / 40.0, 0.0, 1.0)
				canvas.draw_set_transform(point, 0.0, Vector2(-1, 1) if lane == 1 else Vector2.ONE)
				canvas.draw_rect(Rect2(-34, 7, 68, 5), Color(0.12, 0.11, 0.11, fade * 0.6))
				draw_object(canvas, 10 + (car + lane) % 2, Rect2(-38, -64, 76, 76), Color(CAR_COLORS[(row + car + lane) % CAR_COLORS.size()], fade))
				canvas.draw_set_transform(Vector2.ZERO)


func draw_object(canvas: CanvasItem, id: int, bounds: Rect2, tint := Color.WHITE) -> void:
	canvas.draw_texture_rect_region(ATLAS, bounds, Rect2(Vector2(id % 4, id / 4) * CELL, CELL), tint)


const PEDESTRIANS := preload("res://assets/characters/city_walkers.png")
const WALK_CELL := Vector2(64, 92)
const WALK_STEPS := [1, 2, 3, 2]
const ELDERLY := [3, 7, 16, 24, 31]
const STUDENTS := [1, 17]
const RUNNERS := [2, 25, 26, 27]
const STREETWEAR := [5, 6, 9, 10, 13, 15, 19, 20, 23, 30]


func draw_person(canvas: CanvasItem, npc: Dictionary, player: Vector2) -> void:
	var index: int = npc.index
	var point: Vector2 = npc.at
	var walking: bool = npc.progress < 1.0 and player.distance_to(point) > 24.0
	var sequence_index := floori(float(npc.progress) * 283 / 6.0) % WALK_STEPS.size()
	var column: int = WALK_STEPS[sequence_index] if walking else 0
	var costume := 0
	if index in ELDERLY:
		costume = 1
	elif index in RUNNERS:
		costume = 2
	elif index in STUDENTS:
		costume = 3
	var height := 29.0 if costume == 3 else 38.0
	var size := WALK_CELL * (height / WALK_CELL.y)
	var tint := Color.WHITE.lerp(CAR_COLORS[(index / 3) % CAR_COLORS.size()], float(index % 4) * 0.12)
	canvas.draw_set_transform(point, 0, Vector2(-1, 1) if npc.right else Vector2.ONE)
	canvas.draw_rect(Rect2(-6, -1, 12, 3), Color(0.13, 0.12, 0.10, 0.35))
	if index in STREETWEAR:
		canvas.draw_texture_rect_region(DinerLifeAsset, Rect2(-16, -38, 32, 38), Rect2(Vector2(column, 2) * Vector2(74, 80), Vector2(74, 80)), tint)
	else:
		canvas.draw_texture_rect_region(PEDESTRIANS, Rect2(-size.x * 0.5, -size.y, size.x, size.y), Rect2(Vector2(column, costume) * WALK_CELL, WALK_CELL), tint)
	canvas.draw_set_transform(Vector2.ZERO)


const DinerLifeAsset := preload("res://assets/characters/diner_walkers.png")
