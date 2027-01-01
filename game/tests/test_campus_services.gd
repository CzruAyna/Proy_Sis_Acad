extends "res://tests/test_compact_navigation.gd"

const World = preload("res://scripts/campus_world.gd")
const Map = preload("res://scripts/campus_map.gd")
const Labs = preload("res://scripts/campus_labs.gd")
const Daily = preload("res://scripts/campus_daily.gd")
const LoadLab = preload("res://scripts/campus_load_lab.gd")
const Achievements = preload("res://scripts/achievement_catalog.gd")


func _key(code: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	viewport.push_input(event, true)
	event.pressed = false
	viewport.push_input(event, true)
	await _settle()


func _click(title: String) -> void:
	for button in game.find_children("*", "Button", true, false):
		if button.text == title and not button.disabled:
			button.pressed.emit()
			await _settle()
			return
	_check(false, "Falta la acción " + title)


func _models() -> void:
	var lab := LoadLab.new()
	_check(not lab.assign(-1) and not lab.assign(3), "Rechaza índices de servidor inválidos.")
	_check(lab.assign(0) and lab.assign(0) and not lab.assign(0), "Una sobrecarga no acepta otra tarea.")
	lab.undo()
	lab.undo()
	lab.undo()
	_check(lab.loads[0] == 0 and lab.history.is_empty(), "Deshacer conserva la cola y las cargas.")
	for rack in [0, 1, 1, 2, 0, 2]:
		_check(lab.assign(rack), "Existe una asignación válida.")
	_check(lab.complete() and not lab.assign(0), "El reto termina al asignar todas las tareas.")
	var daily := Daily.new()
	daily.restore({"backpack": {"licor": 2}, "notes": {"invalida": {"lines": [4]}}, "copies": {"invalida": true}})
	daily.buy("tienda", "licor")
	daily.consume("licor")
	_check(daily.balance == Daily.ALLOWANCE and daily.load_count() == 0 and not daily.backpack.has("licor"), "El inventario anterior queda fuera de la tienda y del consumo.")
	_check(daily.snapshot()["backpack"].get("licor") == 2, "Se conservan existencias anteriores sin exponerlas.")
	_check(daily.notes.is_empty() and daily.copies.is_empty(), "No admite copias sin apunte válido.")
	daily.notes["test"] = {"title": "Física", "lines": ["uno", "dos"]}
	daily.balance = 0
	daily.photocopy("fotocopias", "test")
	_check(daily.copies.is_empty() and daily.balance == 0, "No crea copias sin saldo.")
	daily.balance = 5
	daily.photocopy("inexistente", "test")
	daily.photocopy("fotocopias", "otro")
	_check(daily.copies.is_empty() and daily.balance == 5, "Puesto y apunte deben existir.")
	daily.photocopy("fotocopias", "test")
	daily.photocopy("copias_basicas", "test")
	_check(daily.copies.size() == 1 and daily.balance == 5 - Daily.COPY_COST, "Una misma copia se cobra una sola vez.")
	var restored := Daily.new()
	restored.restore(JSON.parse_string(JSON.stringify(daily.snapshot())))
	_check(restored.copies == daily.copies and restored.balance == daily.balance, "Las copias sobreviven a la recarga.")
	for block in Map.buildings():
		for room in block["rooms"]:
			if Map.room_kind(block["id"], room) in ["computer_lab", "chemistry_lab", "physics_lab"]:
				_check(Labs.LESSONS.has(room), "Cada laboratorio tiene una práctica " + str(room))
				var lesson: Array = Labs.LESSONS[room]
				_check(lesson[5] >= 0 and lesson[5] < lesson[4].size() and Labs.board(room).size() == 3, "Pregunta con respuesta y datos en pizarra.")


func _run() -> void:
	_models()
	viewport = SubViewport.new()
	viewport.size = Vector2i(900, 640)
	root.add_child(viewport)
	game = TestGame.new()
	viewport.add_child(game)
	game.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	game.active_slot = 1
	game.draft_player_name = "Prueba compacta"
	game.settings["font_scale"] = 1.2
	game._create_solo_save("sistemas", "gestion_sistemas")
	var academic := JSON.stringify(game.simulation.snapshot())
	game._show_exploration()
	var ui: RefCounted = game._explorer()
	var world: Control = game.find_child("CampusWorld", true, false)
	world.daily.student_trait = "Miopía"
	world.enter_room("sis_b", "LSIB-1")
	world.player = Vector2(410, 145)
	world.interact()
	await _settle()
	await _click("Pedir lentes prestados y ponérmelos")
	_check(not ui._daily().needs_glasses(), "También se pueden pedir lentes en el laboratorio.")
	await _inspect("Práctica de datos")
	await _key(KEY_1)
	_check(ui._daily().notes.is_empty(), "Sin apunte al fallar.")
	await _key(KEY_3)
	_check(ui._daily().notes.has("lab/LSIB-1"), "La práctica correcta guarda el apunte.")
	await _click("Ver apunte en mochila")
	await _inspect("Apuntes de laboratorio")
	ui.show_world()
	world = game.find_child("CampusWorld", true, false)
	world.daily.student_trait = "Cabeza de pollo"
	world.enter_room("fisica", "CU-19")
	world.player = Vector2(410, 145)
	world.interact()
	await _settle()
	await _key(KEY_3)
	_check(not ui._daily().notes.has("lab/CU-19"), "Sin agenda el apunte espera el copiado manual.")
	await _click("Copiar apunte")
	_check(ui._daily().notes.has("lab/CU-19"), "Copiar guarda la práctica.")
	for shop in World.service_positions():
		ui.show_world()
		world = game.find_child("CampusWorld", true, false)
		world.leave_room()
		world.player = World.service_positions()[shop]
		_check(world._can_stand(world.player) and world.interaction_text().contains("Fotocopias"), "Se identifica la fotocopiadora de " + str(shop))
		world.interact()
		await _inspect("Fotocopias")
		if ui._daily().copies.is_empty():
			await _click("Fotocopiar")
		await _click("Repasar copia")
		await _click("Ver respuesta")
		await _inspect("Repaso de la copia")
	ui.show_world()
	world = game.find_child("CampusWorld", true, false)
	world.enter_room(Map.DATA_BUILDING, Map.DATA_ROOM)
	var clone := World.new()
	clone.restore(JSON.parse_string(JSON.stringify(world.snapshot())))
	_check(clone.room_name == Map.DATA_ROOM and clone.visited.has("sis_a/" + Map.DATA_ROOM), "Se recupera la sala recreada.")
	clone.free()
	world.player = Vector2(408, 140)
	world.interact()
	await _inspect("Centro de datos")
	await _key(KEY_1)
	await _key(KEY_U)
	for code in [KEY_1, KEY_2, KEY_2, KEY_3, KEY_1, KEY_3]:
		await _key(code)
	_check(ui._daily().lab_complete, "El teclado completa el reparto.")
	var profile := {}
	Achievements.evaluate(profile, game.current_profile)
	_check(profile["achievement_ids"].has("data_lab") and profile["achievement_ids"].has("first_copy"), "Se conceden ambos logros.")
	for section in 3:
		ui.show_directions(section)
		await _inspect("Guía " + str(section))
	await _click("Marcar Fotocopias · Decanato")
	var map = game.find_child("CampusOverview", true, false)
	_check(map != null and map.destination == World.service_positions()["fotocopias"], "El marcador apunta al mismo sitio que la interacción.")
	for vendor in Daily.VENDORS:
		ui.show_vendor(vendor)
		await _inspect("Tienda " + str(vendor))
	_check(academic == JSON.stringify(game.simulation.snapshot()), "Las actividades optativas preservan el expediente.")
	game.queue_free()
	viewport.queue_free()
	await process_frame
	for failure in failures:
		push_error(failure)
	print("CAMPUS_SERVICES_TESTS: %d assertions, %d failures" % [assertions, failures.size()])
	quit(0 if failures.is_empty() else 1)
