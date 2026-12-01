extends RefCounted

# Coordinates are traced from the second planning image, north at the top.
const SCALE := Vector2(2400.0 / 908.0, 1330.0 / 676.0)
const EAST_LAKE_SHORE := [
	Vector2(309, 332), Vector2(324, 305), Vector2(354, 274), Vector2(389, 259),
	Vector2(427, 255), Vector2(467, 268), Vector2(495, 295), Vector2(517, 337),
	Vector2(536, 366), Vector2(615, 366), Vector2(628, 374), Vector2(629, 496),
	Vector2(610, 504), Vector2(565, 507), Vector2(541, 519), Vector2(574, 524),
	Vector2(621, 529), Vector2(629, 550), Vector2(629, 655), Vector2(610, 668),
	Vector2(471, 664), Vector2(446, 650), Vector2(446, 558), Vector2(456, 535),
	Vector2(487, 516), Vector2(439, 501), Vector2(426, 475), Vector2(397, 460),
	Vector2(357, 449), Vector2(326, 425), Vector2(309, 397), Vector2(301, 369),
]
const PRIMARY := [
	[Vector2(-32, 31), Vector2(944, 31)],
	[Vector2(69, -25), Vector2(69, 681)],
	[Vector2(825, -25), Vector2(825, 706)],
	[Vector2(422, -24), Vector2(422, 235), Vector2(413, 247)],
	[Vector2(-30, 350), Vector2(276, 350), Vector2(286, 337)],
	[Vector2(525, 350), Vector2(823, 350), Vector2(860, 349), Vector2(944, 349)],
	[Vector2(-30, 516), Vector2(944, 516)],
	[Vector2(641, 350), Vector2(641, 699)],
	[Vector2(430, 516), Vector2(430, 699)],
	[Vector2(285, 350), Vector2(298, 312), Vector2(318, 283), Vector2(349, 260),
		Vector2(385, 248), Vector2(423, 244), Vector2(455, 250), Vector2(483, 266),
		Vector2(504, 288), Vector2(520, 320), Vector2(524, 339), Vector2(536, 349)],
	[Vector2(285, 350), Vector2(285, 380), Vector2(295, 411), Vector2(313, 440),
		Vector2(345, 459), Vector2(380, 469), Vector2(414, 472), Vector2(428, 481), Vector2(430, 516)],
	[Vector2(30, 350), Vector2(30, 419), Vector2(4, 461), Vector2(-23, 488)],
	[Vector2(825, 350), Vector2(830, 440), Vector2(909, 509)],
]
const LOCAL := [
	[Vector2(69, 108), Vector2(421, 108)],
	[Vector2(69, 177), Vector2(421, 177)],
	[Vector2(218, 31), Vector2(218, 345)],
	[Vector2(422, 108), Vector2(741, 108), Vector2(764, 121), Vector2(773, 154), Vector2(773, 350)],
	[Vector2(422, 176), Vector2(768, 176)],
	[Vector2(594, 31), Vector2(594, 238), Vector2(605, 273), Vector2(620, 300), Vector2(637, 350)],
	[Vector2(642, 34), Vector2(642, 258), Vector2(651, 277), Vector2(681, 284), Vector2(771, 284)],
	[Vector2(69, 350), Vector2(109, 382), Vector2(109, 443), Vector2(152, 489), Vector2(196, 515)],
	[Vector2(225, 350), Vector2(225, 507), Vector2(215, 523), Vector2(220, 690)],
	[Vector2(641, 443), Vector2(716, 443), Vector2(749, 430), Vector2(767, 402), Vector2(768, 350)],
	[Vector2(70, 561), Vector2(106, 579), Vector2(147, 585), Vector2(430, 585)],
	[Vector2(641, 516), Vector2(684, 554), Vector2(683, 690)],
	[Vector2(682, 554), Vector2(730, 567), Vector2(822, 620)],
]
const ROAD_LABELS := [
	[Vector2(313, 28), "复兴路"], [Vector2(63, 240), "东二环"],
	[Vector2(824, 215), "东三环"], [Vector2(418, 145), "焦银路"],
	[Vector2(153, 348), "规划二路"], [Vector2(713, 347), "规划二路"],
	[Vector2(274, 514), "七一路"], [Vector2(641, 470), "规划一路"],
	[Vector2(339, 252), "环湖路"],
]

const ENTRANCES := {
	"home": Vector2(730, 98), "diner": Vector2(477, 231), "mall": Vector2(307, 96),
	"school": Vector2(163, 425), "city_hall": Vector2(705, 419), "hospital": Vector2(748, 274),
	"theater": Vector2(427.5167, 359.8526),
}
const GYM_DOOR := Vector2(311, 657)
const PEDESTRIAN_STARTS := [
	Vector2(91, 48), Vector2(241, 48), Vector2(441, 49), Vector2(650, 49),
	Vector2(92, 120), Vector2(242, 120), Vector2(442, 122), Vector2(681, 122),
	Vector2(94, 325), Vector2(233, 324), Vector2(655, 330), Vector2(663, 455),
	Vector2(99, 488), Vector2(234, 485), Vector2(238, 548), Vector2(710, 550),
]
const CAR_ROWS := [31.0, 350.0, 516.0]


static func entrance(key: String) -> Vector2:
	return world(ENTRANCES[key]).round()


static func world(point: Vector2) -> Vector2:
	return point * SCALE


static func path(points: Array) -> PackedVector2Array:
	var result := PackedVector2Array()
	for point in points:
		result.append(world(point))
	return result
