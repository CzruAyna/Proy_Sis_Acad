extends RefCounted

const DAY := 1440
const WEEK := 7 * DAY
const START := 540.0
const ALLOWANCE := 100
const CAPACITY := 12
const COPY_COST := 1
const COPY_SHOPS := {"fotocopias": "Fotocopias · Decanato", "copias_basicas": "Fotocopias · Ciclo Básico"}
const TRAITS := ["Miopía", "Intolerancia a la lactosa", "Cabeza de pollo"]
const GEAR := {"lentes": "Lentes para leer la pizarra", "agenda": "Agenda de bolsillo"}
const ITEMS := {
	"lentes": ["Lentes", 10, 0, 0], "agenda": ["Agenda", 5, 0, 0],
	"leche": ["Leche", 4, 10, 25], "sin_lactosa": ["Leche sin lactosa", 4, 10, 25],
	"agua": ["Agua", 0, 0, 45], "pollo": ["Porción de pollo", 9, 58, 0],
	"milanesa": ["Sándwich de milanesa", 7, 48, 2], "cafe": ["Café espumoso", 4, 4, 25],
	"jugo": ["Jugo", 3, 4, 37], "pan": ["Pan", 3, 25, 0],
	"gaseosa": ["Gaseosa", 4, 2, 30],
	"almuerzo": ["Almuerzo del comedor", 6, 55, 12]
}
const VENDORS := {
	"comedor": ["Comedor FNI", "Dentro del campus · junto a la puerta del comedor", ["almuerzo", "agua"]],
	"kiosco": ["Kiosco del campus", "Dentro del campus · junto al ingreso principal", ["pan", "jugo", "agua", "leche", "sin_lactosa"]],
	"pollo": ["Puesto de pollo", "Fuera del campus · cruza el ingreso principal", ["pollo", "agua"]],
	"cafe": ["Café espumoso", "Fuera del campus · por la acera del ingreso", ["cafe", "pan", "agua"]],
	"tienda": ["Tienda de útiles y bebidas", "Fuera del campus · por la acera del ingreso", ["gaseosa", "jugo", "agua", "lentes", "agenda"]],
	"camion": ["Camión de milanesas", "Fuera del campus · frente al ingreso, hacia el norte", ["milanesa", "jugo", "agua"]]
}

var student_trait := ""
var equipment: Dictionary = {}
var shops: Dictionary = {}
var finds: Dictionary = {}
var minutes := START
var balance := ALLOWANCE
var hunger := 0.0
var thirst := 0.0
var backpack: Dictionary = {}
var tasks: Dictionary = {}
var notes: Dictionary = {}
var copies: Dictionary = {}
var lab_complete := false
# Keep old inventory out of the playable catalog without losing it on save.
var _legacy_stock := 0


func restore(data: Variant) -> void:
	var stored: Dictionary = data if data is Dictionary else {}
	student_trait = str(stored.get("student_trait", ""))
	if student_trait not in TRAITS:
		student_trait = ""
	equipment = {}
	for id in GEAR:
		if stored.get("equipment") is Dictionary and stored["equipment"].get(id) == true:
			equipment[id] = true
	finds = {}
	for id in ["vidrio_verde", "vidrio_ambar", "dorada"]:
		if stored.get("finds") is Dictionary and stored["finds"].get(id) in ["vacía", "llena"]:
			finds[id] = stored["finds"][id]
	shops = stored["shops"].duplicate() if stored.get("shops") is Dictionary else {}
	minutes = _number(stored.get("minutes"), START, START, 1000000000.0)
	balance = int(_number(stored.get("balance"), ALLOWANCE, 0.0, 1000000000.0))
	hunger = _number(stored.get("hunger"), 0.0, 0.0, 100.0)
	thirst = _number(stored.get("thirst"), 0.0, 0.0, 100.0)
	backpack.clear()
	var stock: Variant = stored.get("backpack")
	_legacy_stock = 0
	if stock is Dictionary:
		_legacy_stock = int(_number(stock.get("licor"), 0, 0, CAPACITY))
		for id in ITEMS:
			var count := int(_number(stock.get(id), 0.0, 0.0, CAPACITY - load_count()))
			if count > 0:
				backpack[id] = count
	tasks = stored["tasks"].duplicate() if stored.get("tasks") is Dictionary else {}
	var saved_notes: Variant = stored.get("notes")
	notes = {}
	copies = {}
	lab_complete = stored.get("lab_complete") is bool and stored["lab_complete"]
	if saved_notes is Dictionary:
		for key in saved_notes:
			var note: Variant = saved_notes[key]
			if key is String and valid_note(note):
				notes[key] = note.duplicate(true)
				if stored.get("copies") is Dictionary and stored["copies"].get(key) == true:
					copies[key] = true


static func valid_note(note: Variant) -> bool:
	return note is Dictionary and note.get("title") is String and note.get("lines") is Array \
		and not note["lines"].is_empty() and note["lines"].all(func(line: Variant) -> bool: return line is String)


func photocopy(shop: String, key: String) -> String:
	if not COPY_SHOPS.has(shop) or not valid_note(notes.get(key)):
		return "Elige un apunte guardado en tu mochila."
	if copies.has(key):
		return "Ya tienes esta copia en la mochila."
	if balance < COPY_COST:
		return "Te falta un crédito para la copia."
	balance -= COPY_COST
	copies[key] = true
	return "Copia guardada en Apuntes · " + str(notes[key]["title"])


func _number(value: Variant, fallback: float, low: float, high: float) -> float:
	if (value is int or value is float) and is_finite(float(value)):
		return clampf(float(value), low, high)
	return fallback


func snapshot() -> Dictionary:
	var stock := backpack.duplicate()
	if _legacy_stock > 0:
		stock["licor"] = _legacy_stock
	return {"copies": copies.duplicate(), "lab_complete": lab_complete, "finds": finds.duplicate(), "student_trait": student_trait, "equipment": equipment.duplicate(), "shops": shops.duplicate(), "minutes": minutes, "balance": balance, "hunger": hunger, "thirst": thirst,
		"backpack": stock, "tasks": tasks.duplicate(), "notes": notes.duplicate(true)}


func advance(elapsed: float) -> void:
	if not is_finite(elapsed) or elapsed <= 0:
		return
	var week := floori(minutes / WEEK)
	minutes += elapsed
	balance += ALLOWANCE * (floori(minutes / WEEK) - week)
	hunger = minf(100.0, hunger + elapsed / 15.0)
	thirst = minf(100.0, thirst + elapsed / 12.0)


func load_count() -> int:
	var count := 0
	for amount in backpack.values():
		count += int(amount)
	return count


func buy(vendor: String, item: String) -> String:
	if not VENDORS.has(vendor) or not VENDORS[vendor][2].has(item):
		return "Ese producto no está disponible aquí."
	var price: int = ITEMS[item][1]
	if balance < price:
		return "Te faltan %d créditos." % (price - balance)
	if load_count() >= CAPACITY:
		return "Tu mochila está llena."
	if GEAR.has(item) and (equipment.has(item) or backpack.has(item)):
		return "Ya tienes ese objeto."
	shops[vendor] = true
	balance -= price
	backpack[item] = int(backpack.get(item, 0)) + 1
	return "%s guardado en la mochila." % ITEMS[item][0]


func consume(item: String) -> String:
	var count := int(backpack.get(item, 0))
	if count <= 0 or not ITEMS.has(item):
		return "Ese producto ya no está en tu mochila."
	if count == 1:
		backpack.erase(item)
	else:
		backpack[item] = count - 1
	if GEAR.has(item):
		equipment[item] = true
		return "%s en uso." % ITEMS[item][0]
	if item == "leche" and student_trait == "Intolerancia a la lactosa":
		hunger = minf(100.0, hunger + 8)
		return "El personaje tiene malestar. En el kiosco hay leche sin lactosa."
	hunger = maxf(0.0, hunger - float(ITEMS[item][2]))
	thirst = maxf(0.0, thirst - float(ITEMS[item][3]))
	return "%s · hambre %d%% · sed %d%%." % [ITEMS[item][0], roundi(hunger), roundi(thirst)]


func collect_bottle(id: String, seed_value: int) -> String:
	if finds.has(id) or id not in ["vidrio_verde", "vidrio_ambar", "dorada"]:
		return ""
	var full := id == "dorada" and posmod(hash("botella/%d" % seed_value), 100) == 0
	finds[id] = "llena" if full else "vacía"
	return "Encontraste una %s %s." % ["botella dorada" if id == "dorada" else "botella de vidrio", finds[id]]


func needs_glasses() -> bool:
	return student_trait == "Miopía" and not equipment.has("lentes")


func status() -> String:
	return "%d créditos · Hambre %d%% · Sed %d%%" % [balance, roundi(hunger), roundi(thirst)]
