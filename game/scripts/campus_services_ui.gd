extends RefCounted

const Labs = preload("res://scripts/campus_labs.gd")
const Daily = preload("res://scripts/campus_daily.gd")
const LoadLab = preload("res://scripts/campus_load_lab.gd")
const Icons = preload("res://scripts/ui_icons.gd")
const PRODUCT_ICONS := {
	"agua": "water", "pollo": "chicken", "milanesa": "milanesa", "pan": "bread",
	"cafe": "coffee", "jugo": "juice", "lentes": "glasses", "agenda": "book",
	"leche": "water", "sin_lactosa": "water", "gaseosa": "juice"
}


static func _row(parent: Control, icon: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	parent.add_child(row)
	var picture := TextureRect.new()
	picture.texture = Icons.icon(icon)
	picture.custom_minimum_size = Vector2(28, 28)
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	row.add_child(picture)
	return row


static func shop(explorer: RefCounted, id: String, message: String) -> void:
	var ui: Control = explorer._ui()
	var vendor: Array = Daily.VENDORS[id]
	var daily: RefCounted = explorer._daily()
	var page: VBoxContainer = explorer._play_page(vendor[0], vendor[1], explorer.show_world)
	var full: bool = daily.load_count() >= Daily.CAPACITY
	explorer._text(page, "%s · Mochila %d/%d  [Tab]" % [daily.status(), daily.load_count(), Daily.CAPACITY], 16)
	if full or not message.is_empty():
		explorer._text(page, message + ("  Mochila llena. Usa un objeto con Tab." if full else ""), 15)
	for item in vendor[2]:
		var goods: Array = Daily.ITEMS[item]
		var price := int(goods[1])
		var owned: bool = Daily.GEAR.has(item) and (daily.equipment.has(item) or daily.backpack.has(item))
		var card: VBoxContainer = ui._card(page)
		var row := _row(card, PRODUCT_ICONS.get(item, "food"))
		var details := VBoxContainer.new()
		details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(details)
		explorer._text(details, goods[0], 17)
		var effects := PackedStringArray()
		if goods[2] > 0:
			effects.append("Hambre −%d" % goods[2])
		if goods[3] > 0:
			effects.append("Sed −%d" % goods[3])
		var effect := "   ".join(effects)
		if Daily.GEAR.has(item):
			effect = Daily.GEAR[item]
		elif item == "leche" and daily.student_trait == "Intolerancia a la lactosa":
			effect = "Contiene lactosa · Te dará malestar"
		explorer._text(details, effect, 14)
		var cost: Label = explorer._text(row, "Gratis" if price == 0 else "%d cr." % price, 17)
		cost.size_flags_horizontal = Control.SIZE_SHRINK_END
		cost.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		cost.autowrap_mode = TextServer.AUTOWRAP_OFF
		var caption := "Guardar" if price == 0 else "Comprar"
		if owned:
			caption = "Ya lo tienes"
		elif full:
			caption = "Sin espacio"
		elif daily.balance < price:
			caption = "Faltan %d cr." % (price - daily.balance)
		var action: Button = ui._add_button(row, caption, explorer._buy.bind(id, item), false, 40)
		action.custom_minimum_size.x = 185
		action.icon = Icons.icon("backpack" if price == 0 else "coin")
		action.name = "Buy_" + item
		action.accessibility_name = caption + " " + str(goods[0]) + " · " + cost.text
		action.disabled = owned or full or daily.balance < price
	ui._bind_page_key(KEY_TAB, explorer.show_backpack.bind("", explorer.show_vendor.bind(id)))


static func copies(explorer: RefCounted, shop_id: String, message: String) -> void:
	var ui: Control = explorer._ui()
	var daily: RefCounted = explorer._daily()
	var page: VBoxContainer = explorer._play_page(Daily.COPY_SHOPS[shop_id], "Servicio simulado · 1 crédito por apunte · [Tab] Mochila", explorer.show_world)
	explorer._text(page, "%d créditos · %d copias para repasar" % [daily.balance, daily.copies.size()], 17)
	if not message.is_empty():
		explorer._text(page, message, 16)
	if daily.notes.is_empty():
		explorer._text(page, "Todavía no tienes apuntes. Asiste a una clase o taller y espera a que el docente termine de escribir.", 17)
		ui._add_button(page, "Ver talleres abiertos", explorer.show_workshops.bind(explorer.show_world), true, 40)
	elif daily.balance < Daily.COPY_COST:
		explorer._text(page, "Sin saldo para nuevas copias. La asignación se renueva cada semana.", 15)
	for key in daily.notes:
		var card: VBoxContainer = ui._card(page)
		var row := _row(card, "note")
		explorer._text(row, daily.notes[key]["title"], 17).size_flags_vertical = Control.SIZE_SHRINK_CENTER
		if daily.copies.has(key):
			ui._add_button(row, "Repasar copia", review.bind(explorer, key, explorer.show_copies.bind(shop_id)), false, 38)
		else:
			var button: Button = ui._add_button(row, "Fotocopiar", _copy.bind(explorer, shop_id, key), true, 38)
			button.disabled = daily.balance < Daily.COPY_COST
	ui._bind_page_key(KEY_TAB, explorer.show_backpack.bind("", explorer.show_copies.bind(shop_id), 2))


static func _copy(explorer: RefCounted, shop_id: String, key: String) -> void:
	var daily: RefCounted = explorer._daily()
	var message: String = daily.photocopy(shop_id, key)
	explorer._save_daily(daily)
	explorer.show_copies(shop_id, message)


static func review(explorer: RefCounted, key: String, back: Callable, reveal: bool = false) -> void:
	var note: Dictionary = explorer._daily().notes[key]
	var page: VBoxContainer = explorer._play_page("Repasar copia", note["title"], back)
	var lines: Array = note["lines"]
	var card: VBoxContainer = explorer._ui()._card(page, true)
	explorer._text(card, "Recuerda la última línea del apunte.", 16)
	for index in lines.size():
		if index < lines.size() - 1 or reveal:
			explorer._text(card, lines[index], 19)
		else:
			explorer._text(card, "¿Cómo termina?", 19)
	explorer._ui()._add_button(card, "Ocultar respuesta" if reveal else "Ver respuesta", review.bind(explorer, key, back, not reveal), true, 38)


static func lab(explorer: RefCounted, model: RefCounted = null, feedback: String = "") -> void:
	if model == null:
		model = LoadLab.new()
	var ui: Control = explorer._ui()
	var page: VBoxContainer = explorer._play_page("Centro de datos", "Sistemas A · Reto simulado · El progreso del reto se guarda al completarlo.", explorer.show_world)
	var completed: bool = model.complete()
	if completed:
		explorer._text(page, "Carga equilibrada · Los tres servidores están al 100 %. Ninguna tarea quedó pendiente.", 19)
		ui._add_button(page, "Repetir práctica", lab.bind(explorer), true, 40)
		return
	explorer._text(page, "Reparte las tareas en orden. Cada servidor admite hasta %d unidades." % LoadLab.CAPACITY, 17)
	explorer._text(page, "Cola de tareas   " + model.remaining(), 20)
	for index in model.loads.size():
		var card: VBoxContainer = ui._card(page)
		var row := _row(card, "building")
		var load_value: int = model.loads[index]
		var action := _assign.bind(explorer, model, index)
		ui._add_button(row, "[%d] Servidor %s" % [index + 1, char(65 + index)], action, false, 36)
		ui._bind_page_key(KEY_1 + index, action)
		for unit in LoadLab.CAPACITY:
			var light := ColorRect.new()
			light.color = Color("#5ae7bd") if unit < load_value else Color("#344956")
			light.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			light.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			light.custom_minimum_size.y = 14
			row.add_child(light)
		var label: Label = explorer._text(row, "%d / %d" % [load_value, LoadLab.CAPACITY], 16)
		label.autowrap_mode = TextServer.AUTOWRAP_OFF
		label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		label.size_flags_horizontal = Control.SIZE_SHRINK_END
	if not feedback.is_empty():
		explorer._text(page, feedback, 16)
	if not model.history.is_empty():
		var undo := _undo.bind(explorer, model)
		ui._add_button(page, "[U] Deshacer última tarea", undo, false, 36)
		ui._bind_page_key(KEY_U, undo)


static func _assign(explorer: RefCounted, model: RefCounted, index: int) -> void:
	if not model.assign(index):
		lab(explorer, model, "No cabe. Elige otro servidor o deshaz la última tarea con U.")
		return
	if model.complete():
		var daily: RefCounted = explorer._daily()
		daily.lab_complete = true
		explorer._save_daily(daily)
	lab(explorer, model)


static func _undo(explorer: RefCounted, model: RefCounted) -> void:
	model.undo()
	lab(explorer, model)


static func experiment(explorer: RefCounted, room: String, answer: int = -1) -> void:
	var ui: Control = explorer._ui()
	var lesson: Array = Labs.LESSONS[room]
	var page: VBoxContainer = explorer._play_page("Práctica · " + room, "Ejercicio del juego · Sin efecto en el expediente", explorer.show_world)
	var daily: RefCounted = explorer._daily()
	if explorer._needs_lenses(page, daily, experiment.bind(explorer, room)):
		return
	var board: VBoxContainer = ui._card(page, true)
	explorer._text(board, lesson[1], 20)
	explorer._text(board, lesson[2], 17)
	explorer._text(board, lesson[3], 17)
	if answer == lesson[5]:
		var note := {"title": lesson[1], "lines": [lesson[2], lesson[3], lesson[4][answer] + " · " + lesson[6]]}
		explorer._text(board, "Correcto · " + str(lesson[6]), 17)
		var status: Label = explorer._text(board, "", 15)
		if explorer._write_note(board, status, daily, "lab/" + room, note):
			ui._add_button(page, "Ver apunte en mochila", explorer.show_backpack.bind("", explorer.show_world, 2), true, 40)
		return
	if answer >= 0:
		explorer._text(board, "Revisa los datos y prueba otra opción.", 15)
	for i in lesson[4].size():
		var action := experiment.bind(explorer, room, i)
		ui._add_button(page, "[%d] %s" % [i + 1, lesson[4][i]], action, false, 40)
		ui._bind_page_key(KEY_1 + i, action)
