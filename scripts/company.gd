extends RefCounted

const DEFAULT_SPEC := {"name": "GTX 100", "cores": 512, "memory": 4, "node": 28, "clock": 1000, "price": 299}
const VINTAGE_SPEC := {"name": "NV1", "cores": 64, "memory": 2, "node": 500, "clock": 75, "price": 239}
const VINTAGE_NODES := [500, 350, 250]
const PREVIEW_NODES := [28, 14, 7, 4]

var cash := 10000
var month := 0
var staff := 0
var xp := 0
var stage := 0
var equity := 100
var choices := [false, false]
var leased := false
var opportunity := randi_range(0, 1)
var opportunity_taken := false
var prototypes := 0
var sold := 0
var design := VINTAGE_SPEC.duplicate()
var product: Dictionary = {}
var ending := ""
var registration := 0


func date() -> String:
	return "%d 年 %02d 月" % [1993 + month / 12, month % 12 + 1]


func payroll() -> int:
	return staff * 2400 + (1600 if leased else 0)


func advance(months: int) -> void:
	month += months
	cash -= payroll() * months
	if cash <= 0:
		ending = "破产清算"


func appraisal(spec: Dictionary, sandbox: bool) -> Dictionary:
	var cores := float(spec.cores)
	var clock := float(spec.clock)
	var memory := int(spec.memory)
	var node := float(spec.node)
	var price := int(spec.price)
	var performance: int
	var power: int
	var cost: int
	var demand: int
	if sandbox:
		performance = roundi(80 * sqrt(cores / 512.0) * sqrt(clock / 1000.0) + 3 * memory)
		power = roundi(20 + 88 * (cores / 512.0) * (clock / 1000.0) * sqrt(node / 28.0))
		cost = roundi(70 + cores / 16.0 + memory * 9 + 364 / node)
		demand = roundi(39154 * performance / 92.0 * pow(299.0 / price, 1.4))
	else:
		performance = roundi(46 * sqrt(cores / 64.0) * sqrt(clock / 75.0) + 4 * memory)
		power = roundi(4 + 15 * (cores / 64.0) * (clock / 75.0) * sqrt(node / 500.0))
		cost = roundi(35 + cores / 2 + memory * 9 + 16000 / node)
		demand = roundi(6500.0 * performance / 54.0 * pow(239.0 / price, 1.3))
	var margin := price - cost
	return {
		"performance": performance, "power": power, "cost": cost,
		"margin": margin, "units": demand, "profit": demand * margin,
	}


func export_data() -> Dictionary:
	return {
		"cash": cash, "month": month, "staff": staff, "xp": xp, "stage": stage,
		"equity": equity, "choices": choices, "leased": leased, "opportunity": opportunity, "opportunity_taken": opportunity_taken,
		"prototypes": prototypes, "sold": sold, "design": design, "product": product, "ending": ending, "registration": registration,
	}


func restore(data: Dictionary) -> void:
	for field in export_data():
		if data.has(field):
			set(field, data[field])
