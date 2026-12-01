extends Control

const Diner := preload("res://scripts/diner.gd")
const CityOverview := preload("res://scripts/city_overview.gd")
const City := preload("res://scripts/city.gd")
const Neighborhood := preload("res://scripts/neighborhood.gd")
const Company := preload("res://scripts/company.gd")
const POSTER := preload("res://宣传图以及主页面.png")
const GPU := preload("res://assets/products/gpu.png")
const PROLOGUE := [
	["从洗碗池开始", "少年时，我就在这家 Denny’s 打工。洗碗、收桌，也刷过数不清的厕所。那时我从没想过，有一天我会回来谈创业。", "shift"],
	["说过的话", "我答应过洛里：三十岁那年，一定试着办一家公司。辞掉工程师的工作以后，我还能反悔，但这个念头已经跟了我太久。", "promise"],
	["圣何塞，1993 年", "柏瑞萨路的 Denny’s。克里斯和柯蒂斯约我在靠墙的卡座吃早餐。出门前，我想先和家里人说一声。我要带去的计划只有一页：做一颗让普通电脑也能跑实时 3D 的芯片。", "booth"],
]
const SAVE := "user://startup-v2.cfg"
const SETTINGS := "user://settings.cfg"
const AREAS := {
	"theater": "东湖剧院 · 门厅",
	"city_hall": "市政大厅 · 企业服务",
	"mall": "柏瑞萨商场 · 中庭", "school": "社区小学 · 门厅",
	"hospital": "社区医院 · 大厅", "annex": "Denny’s · 侧厅",
	"home": "黄仁勋的家 · 一楼", "upstairs": "黄仁勋的家 · 二楼",
	"city": "圣何塞 · 东湖城区", "diner": "Denny’s · 创业餐厅",
	"office": "创业办公室", "lab": "研发实验室",
}
const OPENING_TASKS := {
	"home": "和家人聊聊，再从大门走进街区",
	"upstairs": "和孩子聊聊，走到楼梯口下楼",
	"city": "从东北住宅区出发，到东湖北岸的 Denny’s",
	"mall": "探索商场，从门口返回街道", "school": "探索学校，从门口返回街道",
	"hospital": "探索医院，从门口返回街道", "annex": "穿过侧厅，从门口回到主餐厅",
}
const TASKS := [
	"与克里斯、柯蒂斯谈妥创业计划", "找克里斯筹集启动资金", "与柯蒂斯签下办公室租约",
	"在办公室招募第一位工程师", "在实验室完成两轮原型测试", "定稿并发售 NV1",
	"回办公室解决资金危机", "在实验室调整架构并定稿 RIVA 128", "发售 RIVA 128 并达到市场目标",
	"创业篇已通关",
]

var company := Company.new()
var world := Diner.new()
var ui := Control.new()
var map_window := Control.new()
var screen := ""
var area := "diner"
var fullscreen := false
var hint: Label
var toast := ""
var touch_direction := Vector2.ZERO
var working_spec: Dictionary
var evaluation: Label
var sandbox := false
var prologue_page := 0
var cancel_new_game := false
const NOT_ACCEPTED := 0
const REGISTRATION_ACTIVE := 1
const REGISTERED := 2
const REGISTRATION_REWARD := 5000


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("#171c27"))


func _ready() -> void:
	var main_theme := Theme.new()
	var font := SystemFont.new()
	font.font_names = PackedStringArray(["PingFang SC", "Microsoft YaHei", "Noto Sans CJK SC", "sans-serif"])
	main_theme.default_font = font
	main_theme.default_font_size = 13
	for state in ["normal", "hover", "pressed", "disabled", "focus"]:
		var fill: Color = {
			"normal": Color("#222b3c"), "hover": Color("#3c5335"), "pressed": Color("#536e3a"),
			"disabled": Color("#242630"), "focus": Color(0, 0, 0, 0),
		}[state]
		main_theme.set_stylebox(state, "Button", style(fill, Color("#a9bf72")))
	theme = main_theme
	map_window.position = Vector2(0, 48)
	map_window.size = Vector2(640, 285)
	map_window.clip_contents = true
	map_window.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(map_window)
	map_window.add_child(world)
	world.city.signs_font = font
	world.update_camera()
	add_child(ui)
	get_tree().auto_accept_quit = false
	var config := ConfigFile.new()
	if config.load(SETTINGS) == OK:
		fullscreen = config.get_value("display", "fullscreen", false)
	apply_display()
	show_menu()


func style(fill: Color, border: Color) -> StyleBoxFlat:
	var result := StyleBoxFlat.new()
	result.bg_color = fill
	result.border_color = border
	result.set_border_width_all(1)
	result.set_corner_radius_all(4)
	return result


func clear(next: String) -> void:
	screen = next
	touch_direction = Vector2.ZERO
	for child in ui.get_children():
		ui.remove_child(child)
		child.queue_free()


func place(item: Control, bounds: Rect2) -> void:
	item.position = bounds.position
	item.size = bounds.size
	ui.add_child(item)


func art(texture: Texture2D, bounds: Rect2, cover := false) -> void:
	var item := TextureRect.new()
	item.texture = texture
	item.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	if cover:
		item.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	item.mouse_filter = Control.MOUSE_FILTER_IGNORE
	place(item, bounds)


func panel(bounds: Rect2, fill := Color("#191e30")) -> void:
	var item := Panel.new()
	item.add_theme_stylebox_override("panel", style(fill, Color("#b9ae7c")))
	place(item, bounds)


func text(value: String, bounds: Rect2, size_px := 13, color := Color("#fff0d3")) -> Label:
	var item := Label.new()
	item.text = value
	item.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	item.add_theme_font_size_override("font_size", size_px)
	item.add_theme_color_override("font_color", color)
	place(item, bounds)
	return item


func button(value: String, bounds: Rect2, action: Callable) -> Button:
	var item := Button.new()
	item.text = value
	item.pressed.connect(action)
	place(item, bounds)
	return item


func show_menu() -> void:
	cancel_new_game = false
	clear("menu")
	art(POSTER, Rect2(0, 0, 640, 360))
	var actions := [start_new, resume, settings, credits]
	var names := ["新游戏", "继续游戏", "设置", "制作组"]
	for i in actions.size():
		var item := button("", Rect2(24, 131 + i * 31, 119, 28), actions[i])
		item.flat = true
		item.tooltip_text = names[i]
		item.disabled = i == 1 and load_run().is_empty()


func credits() -> void:
	clear("credits")
	panel(Rect2(132, 75, 376, 210))
	text("显卡大亨 · V0.1 创业篇", Rect2(153, 95, 330, 30), 22)
	text("主菜单采用项目参考图。餐厅、办公室、实验室、角色和显卡素材由独立的 ImageGen 生成。\n\n人物对话、经营数值与关键事件经过游戏化改编。", Rect2(153, 136, 329, 96))
	button("返回", Rect2(153, 241, 150, 28), show_menu)
	button("退出游戏", Rect2(317, 241, 163, 28), func(): get_tree().quit())


func settings() -> void:
	clear("settings")
	panel(Rect2(148, 80, 344, 199))
	text("设置", Rect2(173, 98, 290, 34), 23)
	var toggle := CheckButton.new()
	toggle.text = "全屏显示"
	toggle.button_pressed = fullscreen
	place(toggle, Rect2(173, 145, 288, 34))
	toggle.toggled.connect(func(enabled):
		fullscreen = enabled
		apply_display()
		var config := ConfigFile.new()
		config.set_value("display", "fullscreen", enabled)
		if config.save(SETTINGS) != OK:
			text("设置保存失败", Rect2(173, 187, 280, 23))
	)
	button("返回主菜单", Rect2(173, 224, 288, 32), show_menu)


func apply_display() -> void:
	if DisplayServer.get_name() != "headless" and not OS.has_feature("mobile"):
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)


func start_new() -> void:
	if not load_run().is_empty():
		cancel_new_game = true
		choose("开始新游戏", "新存档将在下一次保存时替换当前公司的进度。", [
			["开始新游戏", begin_run], ["返回主菜单", show_menu],
		])
	else:
		begin_run()


func begin_run() -> void:
	company = Company.new()
	toast = ""
	cancel_new_game = false
	prologue_page = 0
	show_prologue()


func show_prologue() -> void:
	clear("prologue")
	var page: Array = PROLOGUE[prologue_page]
	var framing := Rect2(0, 0, 640, 427) if prologue_page == 0 else Rect2(0, 0, 640, 280)
	art(load("res://assets/story/" + page[2] + ".png"), framing, prologue_page != 0)
	panel(Rect2(12, 239, 616, 116), Color("#1f2334"))
	text(page[0], Rect2(27, 245, 500, 29), 20, Color("#e4ef9f"))
	text(page[1], Rect2(27, 276, 580, 42), 14)
	text("剧情演绎   %d / %d" % [prologue_page + 1, PROLOGUE.size()], Rect2(28, 325, 230, 20), 11)
	button("从家里出发" if prologue_page == PROLOGUE.size() - 1 else "继续  →", Rect2(484, 321, 123, 26), advance_prologue)
	if prologue_page > 0:
		button("上一幕", Rect2(387, 321, 84, 26), previous_prologue)


func previous_prologue() -> void:
	prologue_page -= 1
	show_prologue()


func advance_prologue() -> void:
	prologue_page += 1
	if prologue_page == PROLOGUE.size():
		move_to("home")
	else:
		show_prologue()



func load_run() -> Dictionary:
	var config := ConfigFile.new()
	if config.load(SAVE) != OK:
		return {}
	var data: Variant = config.get_value("save", "data", {})
	if not data is Dictionary or not data.has("company") or not data.has("area"):
		return {}
	return data


func save_run() -> bool:
	var config := ConfigFile.new()
	config.set_value("save", "data", {"company": company.export_data(), "area": area, "position": world.player, "city_version": 4})
	return config.save(SAVE + ".tmp") == OK and DirAccess.rename_absolute(SAVE + ".tmp", SAVE) == OK


func resume() -> void:
	var data := load_run()
	if data.is_empty():
		return
	company = Company.new()
	company.restore(data.company)
	move_to(data.area)
	if world.can_stand(data.position) and (area != "city" or data.get("city_version", 0) == 4):
		world.player = data.position
		world.update_camera()
		if area == "city":
			world.city.tick(0.0, world.player)
		if screen == "world":
			update_hint()


func return_to_menu() -> void:
	if save_run():
		show_menu()
	else:
		choose("保存失败", "存档写入失败，你可以返回游戏并重试。", [["返回游戏", show_world]])


func actor(id: String, title: String, sprite: String, at: Vector2, active: bool) -> Dictionary:
	return {"id": id, "title": title, "sprite": sprite, "at": at, "active": active}


func seated(id: String, title: String, seat: Vector2, approach: Vector2, active: bool) -> Dictionary:
	var person := actor(id, title, id + "_seated", seat, active)
	person.approach = approach
	return person


func move_to(destination: String, arrival := Vector2.INF) -> void:
	area = destination
	world.location = destination
	world.player = arrival if arrival.is_finite() else Neighborhood.STARTS.get(destination, Diner.START)
	world.facing = Vector2.UP
	world.walking = false
	world.stride = 0.0
	if destination == "city":
		world.city.tick(0.0, world.player)
	world.update_camera()
	show_world()


func set_actors() -> void:
	match area:
		"city_hall":
			world.actors = [
				actor("registrar", "米勒 · 企业登记窗口", "lori", Vector2(320, 204), company.registration != REGISTERED)
			]
		"home", "upstairs", "mall", "school", "hospital", "annex", "theater":
			world.actors.clear()
			var locals: Array = Neighborhood.RELATIVES.get(area, Neighborhood.LOCAL_ACTORS.get(area, []))
			for relative in locals:
				var entry: Dictionary = relative.duplicate()
				entry.active = false
				world.actors.append(entry)
		"city":
			world.actors.clear()
		"diner":
			world.actors = [
				seated("chris", "克里斯", Vector2(264, 170), Vector2(266, 219), company.stage == 1 or not company.choices[0]),
				seated("curtis", "柯蒂斯", Vector2(420, 170), Vector2(418, 219), company.stage == 2 or not company.choices[1]),
			]
		"office":
			world.actors = [
				actor("chris", "克里斯", "chris", Vector2(190, 216), company.stage == 6 or opportunity_available()),
				actor("recruit", "工程师", "engineer", Vector2(441, 226), company.stage == 3),
			]
		"lab":
			world.actors = [
				actor("research", "研发工作台", "curtis", Vector2(238, 213), company.stage in [4, 5, 7, 8]),
				actor("sales", "试产与发售", "engineer", Vector2(409, 235), company.stage in [5, 8]),
			]
	world.queue_redraw()


func show_world() -> void:
	if not company.ending.is_empty():
		show_ending()
		return
	clear("world")
	set_actors()
	text(AREAS[area] + "  ·  " + company.date(), Rect2(10, 2, 340, 23), 14, Color("#d9ee9f"))
	text("现金 $%d    工程师 %d    月支出 $%d" % [company.cash, company.staff, company.payroll()], Rect2(278, 3, 355, 20), 12)
	var task: String = TASKS[company.stage]
	if company.stage == 0:
		task = OPENING_TASKS.get(area, task)
	text("主线  " + task, Rect2(10, 24, 465, 22), 13)
	button("人物", Rect2(484, 24, 67, 21), profile)
	button("菜单", Rect2(558, 24, 70, 21), return_to_menu)
	button("任务", Rect2(12, 331, 84, 24), show_tasks)
	hint = text("", Rect2(108, 336, 322, 20), 12)
	button("E  交谈", Rect2(442, 331, 78, 24), interact)
	button("地图", Rect2(533, 331, 95, 24), show_city_map)
	if DisplayServer.is_touchscreen_available():
		for direction in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
			var arrow := {Vector2.UP: "↑", Vector2.DOWN: "↓", Vector2.LEFT: "←", Vector2.RIGHT: "→"}[direction] as String
			var item := button(arrow, Rect2(Vector2(55, 268) + direction * 29, Vector2(28, 28)), func(): pass)
			item.button_down.connect(func(): touch_direction = direction)
			item.button_up.connect(func():
				if touch_direction == direction:
					touch_direction = Vector2.ZERO
			)
	update_hint()


func map_menu() -> void:
	if not company.leased:
		show_city_map()
		return
	var options := [
		["圣何塞街区", move_to.bind("city")], ["创业餐厅", move_to.bind("diner")],
		["创业办公室", move_to.bind("office")],
	]
	if company.stage >= 4:
		options.append(["研发实验室", move_to.bind("lab")])
	options.append(["城区地图", show_city_map])
	options.append(["返回", show_world])
	choose("前往", "当前地点 · " + AREAS[area], options)


func show_city_map() -> void:
	clear("city_map")
	panel(Rect2(48, 20, 544, 320))
	text("圣何塞 · 东湖城区", Rect2(68, 26, 510, 30), 19, Color("#dfed9f"))
	var overview := CityOverview.new()
	overview.city = world.city
	overview.captions_font = theme.default_font
	overview.clip_contents = true
	var sectors := {
		"home": City.HOME, "upstairs": City.HOME, "diner": City.DINER, "annex": City.DINER,
		"city_hall": City.HALL, "mall": City.MALL, "hospital": City.HOSPITAL, "school": City.SCHOOL,
	}
	if area == "city":
		overview.current = world.player
	elif area == "theater":
		overview.current = Vector2(1130, 708)
	elif sectors.has(area):
		overview.current = world.city.landmark_point(sectors[area])
	if company.registration == REGISTRATION_ACTIVE:
		overview.target = City.HALL if company.leased else City.DINER
	place(overview, Rect2(162, 51, 315, 235))
	text("● 当前位置    ◆ 支线目的地", Rect2(69, 288, 500, 16), 11)
	if company.leased:
		button("快速前往", Rect2(69, 308, 234, 24), map_menu)
		button("关闭地图", Rect2(319, 308, 252, 24), show_world)
	else:
		button("关闭地图", Rect2(69, 308, 502, 24), show_world)


func registration_status() -> String:
	match company.registration:
		REGISTERED:
			return "已完成 · 已领取登记回执及 $%d 创业补助。" % REGISTRATION_REWARD
		REGISTRATION_ACTIVE:
			if company.leased:
				return "可交付 · 带着办公室租约回市政大厅，找米勒提交登记。"
			return "进行中 · 与创始人谈妥计划，在 Denny’s 筹资并签下办公室租约。"
	return "未接取 · 到 东湖东岸的市政大厅，找米勒领取表格。"


func show_tasks() -> void:
	clear("tasks")
	panel(Rect2(100, 60, 440, 246))
	text("任务日志", Rect2(120, 72, 400, 29), 20, Color("#dfed9f"))
	var main: String = OPENING_TASKS.get(area, TASKS[company.stage]) if company.stage == 0 else TASKS[company.stage]
	text("主线 · " + main, Rect2(120, 113, 398, 34), 14)
	text("支线 · 企业登记", Rect2(120, 160, 398, 25), 15, Color("#f6d584"))
	text(registration_status(), Rect2(120, 189, 398, 46), 13)
	button("查看城区地图", Rect2(120, 254, 185, 28), show_city_map)
	button("返回游戏", Rect2(317, 254, 202, 28), show_world)


func profile() -> void:
	choose("黄仁勋   Lv.%d 初创企业家" % (1 + company.xp / 100),
		"经验 %d / 100   创始人持股 %d%%\n技术 %d   商业 %d   领导 %d   战略 %d   抗压 %d\n已售 %d 张显卡" % [
			company.xp % 100, company.equity, mini(100, 85 + company.xp / 30),
			mini(100, 60 + company.xp / 20), mini(100, 70 + company.xp / 25),
			mini(100, 90 + company.xp / 40), mini(100, 75 + company.xp / 30), company.sold,
		], [["GPU 研发沙盒", show_workbench.bind(true)], ["返回", show_world]])


func choose(title: String, body: String, options: Array) -> void:
	clear("choice")
	panel(Rect2(91, 65, 458, 273 if options.size() > 5 else 259))
	text(title, Rect2(111, 79, 418, 34), 21, Color("#dfed9f"))
	text(body, Rect2(111, 124, 418, 55), 13)
	for i in options.size():
		button(options[i][0], Rect2(111, 184 + i * 26, 417, 24), options[i][1])


func commit(message: String, xp := 20) -> void:
	toast = message
	company.xp += xp
	if not save_run():
		toast = "存档写入失败。 " + toast
	show_world()


func interact() -> void:
	var person := world.nearest()
	if person.is_empty():
		toast = "靠近人物后按 E 交谈。"
		update_hint()
		return
	match person.id:
		"registrar": registration_dialog()
		"guest", "family": talk_to_guest(person)
		"chris": chris()
		"curtis": curtis()
		"recruit": recruit()
		"research": research()
		"sales": sales()


func talk_to_guest(person: Dictionary) -> void:
	choose(person.title, person.line, [
		[person.question, hear_guest_answer.bind(person)],
		["结束对话", show_world],
	])


func hear_guest_answer(person: Dictionary) -> void:
	choose(person.title, person.answer, [["结束对话", show_world]])


func registration_dialog() -> void:
	match company.registration:
		NOT_ACCEPTED:
			choose("米勒 · 企业登记窗口", "打算在这儿开公司？先拿张登记表。办公室租下来以后，把租约一起带回来。我会帮你办登记和创业补助。", [
				["接取任务 · 企业登记", accept_registration], ["离开窗口", show_world],
			])
		REGISTRATION_ACTIVE:
			if company.leased:
				choose("企业登记 · 提交材料", "地址和租约都齐了。交表后我会给你一份登记回执，再把创业补助入账。", [
					["提交登记并领取 $%d" % REGISTRATION_REWARD, finish_registration], ["稍后再办", show_world],
				])
			else:
				choose("企业登记 · 等待租约", "表格可以先留着，租约要等地址定下来。你们可以先回 Denny’s 和合伙人商量。", [
					["查看城区地图", show_city_map], ["离开窗口", show_world],
				])
		REGISTERED:
			choose("米勒 · 企业登记窗口", "登记已经办妥，回执和补助也发了。祝你们的新公司开张顺利。", [["离开窗口", show_world]])


func accept_registration() -> void:
	company.registration = REGISTRATION_ACTIVE
	commit("已接取支线 · 企业登记。点击「任务」查看。", 0)


func finish_registration() -> void:
	if company.registration != REGISTRATION_ACTIVE or not company.leased:
		return
	company.registration = REGISTERED
	company.cash += REGISTRATION_REWARD
	commit("企业登记完成 · 创业补助已到账。", 30)


func founder_pitch(index: int, speaker: String, pitch: String) -> void:
	choose(speaker, pitch, [["就这么做", func():
		company.choices[index] = true
		if company.choices.all(func(value): return value):
			company.stage = 1
			commit("三人达成协议。向克里斯询问融资方案。")
		else:
			commit("还有一位联合创始人等着你。", 10)
	], ["稍后再谈", show_world]])


func chris() -> void:
	if not company.choices[0]:
		founder_pitch(0, "克里斯·马拉科夫斯基", "（放下叉子，给你腾出位置）咖啡给你留了一杯。聊聊你那颗芯片吧：我来负责电路，咱们做台普通电脑也能用的 3D 加速器。")
	elif company.stage == 1:
		choose("筹集启动资金", "投资人要看股权比例。拿到资金后，找柯蒂斯签下办公室租约。", [
			["天使轮  +$120,000   出让 15% 股权", finance.bind(120000, 15)],
			["风险投资  +$185,000   出让 25% 股权", finance.bind(185000, 25)],
			["稍后决定", show_world],
		])
	elif company.stage == 6:
		crisis()
	elif opportunity_available():
		show_opportunity()
	elif company.stage in [7, 8] and company.equity >= 18:
		choose("过桥融资", "下一批芯片投产需要现金。投资人愿意提供 $80,000，交换 18% 股权。", [
			["接受融资", bridge_loan], ["离开", show_world],
		])
	else:
		choose("克里斯", "先完成当前主线。如果现金紧张，可以在发售环节减少首批产量。", [["返回", show_world]])


func opportunity_available() -> bool:
	return area == "office" and company.stage in [4, 5] and not company.opportunity_taken


func show_opportunity() -> void:
	if company.opportunity == 0:
		choose("临时订单", "一家本地图形软件公司愿为兼容性测试付费。承接订单会占用两个月，并照常结算办公室开支。", [
			["承接订单  +$18,000 / 两个月", settle_opportunity.bind(18000, 2)],
			["谢绝", settle_opportunity.bind(0, 0)], ["返回", show_world],
		])
	else:
		choose("合作展演", "一家电脑经销商愿赞助演示原型。团队需要花一个月准备演示，之后才能拿到赞助款。", [
			["接受展演  +$11,000 / 一个月", settle_opportunity.bind(11000, 1)],
			["谢绝", settle_opportunity.bind(0, 0)], ["返回", show_world],
		])


func settle_opportunity(amount: int, months: int) -> void:
	company.opportunity_taken = true
	company.cash += amount
	company.advance(months)
	commit("合作事件已结算。" if amount > 0 else "继续投入主线研发。", 5 if amount > 0 else 0)


func bridge_loan() -> void:
	company.cash += 80000
	company.equity -= 18
	company.advance(1)
	commit("过桥资金已到账。", 5)


func finance(amount: int, dilution: int) -> void:
	company.cash += amount
	company.equity -= dilution
	company.stage = 2
	company.advance(1)
	commit("资金已到账。")


func curtis() -> void:
	if not company.choices[1]:
		founder_pitch(1, "柯蒂斯·普里姆", "（把早餐盘推到一旁，摊开餐巾）我画图形架构，你定产品方向。先写下一个能做出来的目标，再拿原型去见客户。")
	elif company.stage == 2:
		choose("租下第一间办公室", "押金 $6,000，之后每月租金 $1,600。签约后打开地图前往办公室。", [
			["签约", lease_office], ["再聊聊", show_world],
		])
	else:
		choose("柯蒂斯", "实验室会保留每次正式定稿的规格。投产前先看成本和需求预测。", [["返回", show_world]])


func lease_office() -> void:
	company.cash -= 6000
	company.leased = true
	company.stage = 3
	company.advance(1)
	commit("办公室已开放。点击「地图」可快速前往。")


func recruit() -> void:
	var options := []
	if company.staff < 3 and company.cash >= (company.payroll() + 2400) * 2 + 3000:
		options.append(["招聘工程师  签约 $3,000 / 月薪 $2,400", hire_engineer])
	options.append(["返回", show_world])
	choose("招募工程师", "当前团队 %d 人，最多 3 人。成员可缩短原型测试时间。保留两个月开支后才可继续招聘。" % company.staff, options)


func hire_engineer() -> void:
	company.staff += 1
	company.cash -= 3000
	if company.stage == 3:
		company.stage = 4
	company.advance(1)
	commit("人员已到岗。")


func research() -> void:
	if company.stage == 4:
		choose("原型测试  %d / 2" % company.prototypes, "两轮测试分别验证电路稳定性和软件兼容性。团队越大，迭代越快。", [
			["投入一轮测试  $4,000", test_prototype], ["查看 GPU 研发沙盒", show_workbench.bind(true)], ["返回", show_world],
		])
	elif company.stage in [5, 7, 8]:
		show_workbench(false)
	else:
		choose("研发实验室", "科技树  ·  原型测试 → 固定功能架构 → 兼容性改进\n正式产品在试产与发售岗位提交。", [
			["打开 GPU 研发沙盒", show_workbench.bind(true)], ["返回", show_world],
		])


func test_prototype() -> void:
	company.cash -= 4000
	company.prototypes += 1
	company.advance(maxi(1, 3 - company.staff))
	if company.prototypes == 2:
		company.stage = 5
		company.month = maxi(company.month, 24)
		commit("来到 1995 年，NV1 准备定稿。")
	else:
		commit("原型已通过电路测试，下一步验证兼容性。")


func crisis() -> void:
	choose("1996  ·  公司资金危机", "NV1 的兼容性问题拖累销量。合作方提出补偿，投资人也愿意追加资金。现在选择 RIVA 128 的续命方案。", [
		["缩减团队，争取合作方补偿  +$35,000", resolve_crisis.bind("cut")],
		["接受风险投资  +$80,000 / 20% 股权", resolve_crisis.bind("fund")],
		["继续投入研发  −$12,000", resolve_crisis.bind("invest")],
		["稍后决定", show_world],
	])


func resolve_crisis(action: String) -> void:
	match action:
		"cut":
			company.staff = maxi(1, company.staff - 1)
			company.cash += 35000
		"fund":
			company.cash += 80000
			company.equity -= 20
		"invest":
			company.cash -= 12000
	company.design = {"name": "RIVA 128", "cores": 96, "memory": 4, "node": 350, "clock": 100, "price": 299}
	company.product = {}
	company.stage = 7
	company.advance(1)
	commit("危机方案已执行。回实验室研发 RIVA 128。")


func show_workbench(preview: bool) -> void:
	sandbox = preview
	working_spec = (Company.DEFAULT_SPEC if sandbox else company.design).duplicate()
	clear("workbench")
	panel(Rect2(16, 11, 608, 337))
	art(GPU, Rect2(537, 25, 66, 42))
	text("GPU 研发工作台", Rect2(34, 22, 360, 30), 23, Color("#d9ee9f"))
	text("现代参数沙盒 · 与剧情进度独立" if sandbox else company.date() + " · 测试参数并提交投产规格", Rect2(35, 53, 500, 26), 12)
	text("产品名称", Rect2(34, 93, 95, 22))
	var input := LineEdit.new()
	input.text = working_spec.name
	input.max_length = 24
	input.editable = sandbox
	place(input, Rect2(135, 93, 163, 25))
	input.text_changed.connect(func(value):
		working_spec.name = value
		refresh_evaluation()
	)
	spec_range("cores", "CUDA 核心" if sandbox else "处理单元", 128 if sandbox else 32, 2048 if sandbox else 160, 32 if sandbox else 16, 126)
	spec_option("memory", "显存", [2, 4, 8, 16] if sandbox else [2, 4, 8], " GB", 159)
	spec_option("node", "制造工艺", Company.PREVIEW_NODES if sandbox else Company.VINTAGE_NODES, " nm", 192)
	spec_range("clock", "核心频率", 500 if sandbox else 50, 2000 if sandbox else 150, 50 if sandbox else 5, 225)
	spec_range("price", "售价 ($)", 99, 799 if sandbox else 499, 1, 258)
	panel(Rect2(314, 91, 291, 207), Color("#222b3c"))
	evaluation = text("", Rect2(328, 102, 261, 187), 14)
	refresh_evaluation()
	button("返回", Rect2(35, 308, 112, 27), show_world)
	if not sandbox:
		button("支付定稿费用  $5,000", Rect2(345, 308, 259, 27), finalize_design)


func spec_range(key: String, title: String, minimum: int, maximum: int, increment: int, y: int) -> void:
	text(title, Rect2(34, y, 95, 23))
	var input := SpinBox.new()
	input.min_value = minimum
	input.max_value = maximum
	input.step = increment
	input.value = working_spec[key]
	place(input, Rect2(135, y, 163, 25))
	input.value_changed.connect(func(value):
		working_spec[key] = int(value)
		refresh_evaluation()
	)


func spec_option(key: String, title: String, values: Array, unit: String, y: int) -> void:
	text(title, Rect2(34, y, 95, 23))
	var input := OptionButton.new()
	for value in values:
		input.add_item(str(value) + unit)
	input.selected = values.find(working_spec[key])
	place(input, Rect2(135, y, 163, 25))
	input.item_selected.connect(func(index):
		working_spec[key] = values[index]
		refresh_evaluation()
	)


func refresh_evaluation() -> void:
	var result := company.appraisal(working_spec, sandbox)
	var verdict := "预计单张毛利为正。" if result.margin > 0 else "预计售价低于制造成本。"
	if not sandbox and company.stage in [7, 8]:
		verdict += " RIVA 128 通关要求性能 ≥ 80。"
	evaluation.text = "%s 研发评估\n性能评分   %d    功耗   %d W\n单张成本   $%d    单张毛利   $%d\n预计需求   %d 张\n预计总毛利   $%d\n%s" % [
		working_spec.name, result.performance, result.power, result.cost, result.margin,
		result.units, result.profit, verdict,
	]


func finalize_design() -> void:
	var result := company.appraisal(working_spec, false)
	if company.stage in [7, 8] and (result.performance < 80 or result.margin <= 0):
		refresh_evaluation()
		evaluation.text += "\n请提高性能并保留正毛利后定稿。"
		return
	company.cash -= 5000
	company.design = working_spec.duplicate()
	company.product = working_spec.duplicate()
	company.advance(2)
	if company.stage == 7:
		company.stage = 8
	commit("设计已定稿。找发售岗位安排生产。")


func sales() -> void:
	if company.stage not in [5, 8] or company.product.is_empty():
		choose("试产与发售", "需要先在工作台完成当前产品的定稿。", [["返回", show_world]])
		return
	var result := company.appraisal(company.product, false)
	var options := []
	var quantities := [100, 300, 600] if company.stage == 5 else [100, 300, 600, 1800]
	for quantity in quantities:
		var bill: int = result.cost * quantity
		if bill <= company.cash:
			options.append(["生产 %d 张   支付 $%d" % [quantity, bill], launch_product.bind(quantity)])
	if options.is_empty():
		options.append(["清算公司", liquidate])
	options.append(["返回", show_world])
	var effective_demand: int = result.units / 18 if company.stage == 5 else result.units
	var remaining := maxi(0, 1800 - company.sold)
	var explanation := "RIVA 128 累计售出 1,800 张且现金为正即可通关，尚需 %d 张。" % remaining
	if company.stage == 5:
		explanation = "兼容性缩小了 NV1 的实际市场。超出需求的库存将折价处理。"
	choose(company.product.name + " · 试产与发售", "本批预计可售 %d 张。%s" % [effective_demand, explanation], options)


func liquidate() -> void:
	choose("清算公司", "确认后结束本局。你也可以返回办公室尝试融资。", [
		["确认清算", close_company], ["返回", show_world],
	])


func close_company() -> void:
	company.ending = "破产清算"
	commit("公司清算。", 0)


func launch_product(quantity: int) -> void:
	var result := company.appraisal(company.product, false)
	var is_nv1 := company.stage == 5
	var demand: int = result.units / 18 if is_nv1 else result.units
	var sales_count := mini(quantity, demand)
	var revenue: int = sales_count * company.product.price + (quantity - sales_count) * (result.cost / 3)
	var operating_result: int = revenue - quantity * result.cost
	company.cash += operating_result
	company.advance(3)
	if is_nv1:
		company.stage = 6
		company.month = maxi(company.month, 36)
		company.cash -= 22000
		if company.cash <= 0:
			company.ending = "破产清算"
		commit("NV1 售出 %d 张，兼容性善后另支出 $22,000。回办公室找克里斯。" % sales_count)
	else:
		company.sold += sales_count
		if company.sold >= 1800 and company.cash > 0:
			company.stage = 9
			company.month = maxi(company.month, 48)
			company.ending = "创业篇通关"
		commit("本批售出 %d 张，经营结果 $%d。" % [sales_count, operating_result])


func show_ending() -> void:
	clear("ending")
	panel(Rect2(89, 63, 462, 242))
	var victory := company.stage == 9
	text(company.ending, Rect2(112, 83, 415, 45), 31, Color("#d9ee9f"))
	var summary := "RIVA 128 找到了市场。公司穿越了初创期的资金危机。"
	if not victory:
		summary = "公司现金耗尽，团队无法继续经营。"
	text(summary + "\n\n%s   现金 $%d   RIVA 128 销量 %d 张\n创始人持股 %d%%" % [
		company.date(), company.cash, company.sold, company.equity,
	], Rect2(114, 144, 409, 90), 15)
	button("返回主菜单", Rect2(115, 253, 406, 33), show_menu)


func update_hint() -> void:
	var nearest := world.nearest()
	if not nearest.is_empty():
		hint.text = "按 E 交谈  ·  " + nearest.title
	elif not toast.is_empty():
		hint.text = toast
	else:
		hint.text = "WASD / 方向键移动   ·   E 交谈"


func _physics_process(delta: float) -> void:
	if screen != "world":
		return
	var direction := touch_direction
	if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT):
		direction.x -= 1
	if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT):
		direction.x += 1
	if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP):
		direction.y -= 1
	if Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN):
		direction.y += 1
	world.move_player(direction.limit_length(), delta)
	if world.walking:
		var portal := Neighborhood.portal_at(area, world.player)
		if not portal.is_empty():
			move_to(portal.destination, portal.spawn)
			return
	update_hint()


func _unhandled_key_input(event: InputEvent) -> void:
	if not event.is_pressed() or event.is_echo():
		return
	if screen == "prologue" and event.physical_keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE, KEY_RIGHT]:
		advance_prologue()
		get_viewport().set_input_as_handled()
		return
	match event.physical_keycode:
		KEY_E:
			if screen == "world":
				interact()
		KEY_ESCAPE:
			match screen:
				"world": return_to_menu()
				"settings", "credits", "ending": show_menu()
				"choice", "workbench", "city_map", "tasks":
					if cancel_new_game:
						show_menu()
					else:
						show_world()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and is_node_ready():
		if screen == "world":
			save_run()
		get_tree().quit()
	elif what == NOTIFICATION_APPLICATION_PAUSED and screen == "world":
		save_run()
