extends RefCounted

const PORTALS := {
	"city": [
		{"bounds": Rect2(1908, 192, 44, 15), "destination": "home", "spawn": Vector2(322, 268), "marker": Vector2(1930, 184)},
		{"bounds": Rect2(1239, 453, 44, 15), "destination": "diner", "spawn": Vector2(320, 276), "marker": Vector2(1261, 445)},
		{"bounds": Rect2(789, 188, 44, 15), "destination": "mall", "spawn": Vector2(320, 291), "marker": Vector2(811, 180)},
		{"bounds": Rect2(409, 835, 44, 15), "destination": "school", "spawn": Vector2(320, 291), "marker": Vector2(431, 827)},
		{"bounds": Rect2(1841, 823, 44, 15), "destination": "city_hall", "spawn": Vector2(320, 281), "marker": Vector2(1863, 815)},
		{"bounds": Rect2(1108, 707, 44, 15), "destination": "theater", "spawn": Vector2(320, 281), "marker": Vector2(1130, 699)},
		{"bounds": Rect2(1955, 538, 44, 15), "destination": "hospital", "spawn": Vector2(320, 291), "marker": Vector2(1977, 530)},
	],
	"theater": [
		{"bounds": Rect2(266, 310, 108, 21), "destination": "city", "spawn": Vector2(1130, 738), "marker": Vector2(320, 315)},
	],
	"home": [
		{"bounds": Rect2(478, 180, 82, 15), "destination": "upstairs", "spawn": Vector2(526, 215), "marker": Vector2(518, 177)},
		{"bounds": Rect2(296, 289, 49, 29), "destination": "city", "spawn": Vector2(1930, 223), "marker": Vector2(321, 283)},
	],
	"upstairs": [
		{"bounds": Rect2(489, 189, 77, 16), "destination": "home", "spawn": Vector2(527, 212), "marker": Vector2(530, 191)},
	],
	"mall": [
		{"bounds": Rect2(282, 315, 76, 17), "destination": "city", "spawn": Vector2(811, 219), "marker": Vector2(320, 321)},
	],
	"school": [
		{"bounds": Rect2(282, 315, 76, 17), "destination": "city", "spawn": Vector2(431, 866), "marker": Vector2(320, 321)},
	],
	"city_hall": [
		{"bounds": Rect2(269, 310, 102, 21), "destination": "city", "spawn": Vector2(1863, 854), "marker": Vector2(320, 316)},
	],
	"hospital": [
		{"bounds": Rect2(282, 315, 76, 17), "destination": "city", "spawn": Vector2(1977, 569), "marker": Vector2(320, 321)},
	],
	"annex": [
		{"bounds": Rect2(282, 311, 76, 21), "destination": "diner", "spawn": Vector2(522, 188), "marker": Vector2(320, 321)},
	],
	"diner": [
		{"bounds": Rect2(505, 155, 35, 20), "destination": "annex", "spawn": Vector2(320, 287), "marker": Vector2(522, 157)},
		{"bounds": Rect2(253, 292, 125, 12), "destination": "city", "spawn": Vector2(1261, 484), "marker": Vector2(320, 299)},
	],
}
const STARTS := {
	"home": Vector2(314, 243), "upstairs": Vector2(390, 226),
	"city": Vector2(1930, 223), "diner": Vector2(320, 276),
}

const LOCAL_ACTORS := {
	"theater": [
		{"id": "guest", "title": "塞西莉亚 · 剧院引座员", "sprite": "lori", "at": Vector2(407, 196),
			"line": "欢迎来东湖剧院。排练还没开始，您可以从门厅窗边看看湖。",
			"question": "平时这里演什么？", "answer": "有社区乐团，也有学校排的戏。傍晚散场时，桥上能看见剧院的灯倒映在湖里。"},
	],
	"mall": [
		{"id": "guest", "title": "乔安 · 商场值班员", "sprite": "lori", "at": Vector2(459, 199),
			"line": "刚开门，喷泉那边现在还很安静。", "question": "早班什么时候忙起来？",
			"answer": "第一班公交车到了就忙。面包店开炉，附近的人都闻得见。"},
	],
	"school": [
		{"id": "guest", "title": "格兰特 · 门厅值班老师", "sprite": "engineer", "at": Vector2(422, 212),
			"line": "来接孩子的话，请在大厅等下课铃。", "question": "孩子们在忙什么？",
			"answer": "他们刚布置完科学展，有人用旧纸箱做了一座城市。"},
	],
	"hospital": [
		{"id": "guest", "title": "安德鲁 · 接待员", "sprite": "engineer", "at": Vector2(192, 197),
			"line": "预约和探访都可以在前台登记，右边是等候区。", "question": "家属能在哪里等？",
			"answer": "窗下那排椅子比较亮。等轮到你们，我会喊名字。"},
	],
	"annex": [
		{"id": "guest", "title": "萨姆 · 餐厅常客", "sprite": "engineer", "at": Vector2(421, 215),
			"line": "主厅谈生意的人不少，这边比较适合慢慢吃。", "question": "你推荐点什么？",
			"answer": "厨房刚烤好吐司。要是想多坐一会儿，再点杯咖啡。"},
	],
}

const RELATIVES := {
	"home": [
		{
			"id": "family", "title": "洛里 · 妻子", "sprite": "lori", "at": Vector2(383, 191),
			"line": "我知道你舍不得那份工作，也知道你盼这一天很久了。去吧，我爱你。晚上回来，跟我讲讲你们聊得怎么样。",
			"question": "你真的不担心吗？",
			"answer": "当然担心。可我了解你，真让你一辈子不试，你才会难过。早点回来，我给你留盏灯。",
		},
	],
	"upstairs": [
		{
			"id": "family", "title": "斯宾塞 · 儿子", "sprite": "son", "at": Vector2(168, 215),
			"line": "爸爸，我把赛车画好了！你做的芯片，能让这辆车在电脑里跑起来吗？",
			"question": "你想让它开去哪儿？",
			"answer": "先绕过那座山，再开回家。我在终点画了咱们家的门。",
		},
		{
			"id": "family", "title": "麦迪逊 · 女儿", "sprite": "daughter", "at": Vector2(373, 228),
			"line": "爸爸，你今天要和朋友工作吗？我把蓝色蜡笔留给你，用它画你的新点子。",
			"question": "我晚上能看你的画吗？",
			"answer": "好啊。你给我讲你们做的东西，我画给你看。我们交换！",
		},
	],
}


static func portal_at(area: String, point: Vector2) -> Dictionary:
	for portal in PORTALS.get(area, []):
		if portal.bounds.has_point(point):
			return portal
	return {}
