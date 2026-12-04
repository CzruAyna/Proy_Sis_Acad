extends RefCounted

const IDS := ["food", "water", "coin", "book", "graph", "map", "phone", "clock", "backpack", "folder", "note", "glasses", "key", "lock", "star", "medal", "diploma", "warning", "success", "error", "info", "arrow_right", "arrow_left", "pin", "building", "coffee", "bread", "chicken", "milanesa", "juice", "teacher", "student", "task", "procedure", "stamp", "calendar"]
static var _cache: Dictionary = {}


static func icon(id: String) -> Texture2D:
	var key := id if IDS.has(id) else "arrow_right"
	if not _cache.has(key):
		_cache[key] = load("res://assets/ui/icons/%s.svg" % key)
	return _cache[key]


static func action_icon(text: String) -> String:
	var value := text.to_lower()
	if value.contains("cancelar") or value.contains("borrar"):
		return "error"
	if value.contains("atrás") or value.contains("volver") or value.contains("anterior"):
		return "arrow_left"
	if value.contains("mapa") or value.begins_with("marcar"):
		return "pin"
	if value.contains("horario") or value.contains("esperar"):
		return "clock"
	if value.contains("comprar") or value.contains("consumir"):
		return "food"
	if value.contains("agua"):
		return "water"
	if value.contains("documento") or value.contains("expediente"):
		return "folder"
	if value.contains("matrícula") or value.contains("presentar"):
		return "procedure"
	if value.contains("pago") or value.contains("comprobante"):
		return "coin"
	if value.contains("logro"):
		return "medal"
	if value.contains("apunte"):
		return "note"
	return "arrow_right"
