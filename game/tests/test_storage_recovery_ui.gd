extends SceneTree

const Simulation = preload("res://scripts/student_simulation.gd")
const SaveStore = preload("res://scripts/simulation_save_store.gd")
const GlobalStore = preload("res://scripts/global_profile_store.gd")

class TestGame extends "res://scripts/game.gd":
	func _ready() -> void:
		settings["animations"] = false
		settings["fullscreen"] = false
		_setup_theme()
		_use_neutral_theme()


var assertions := 0
var failures: Array[String] = []
var game: Control


func _initialize() -> void:
	_run.call_deferred()


func _check(condition: bool, description: String) -> void:
	assertions += 1
	if not condition:
		failures.append(description)


func _text_present(text: String) -> bool:
	for label in game.find_children("*", "Label", true, false):
		if label.text.contains(text):
			return true
	return false


func _write(path: String, content: String) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(content)
	file.close()


func _run() -> void:
	var directory := "res://.test-artifacts/recovery-ui-%d" % OS.get_process_id()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(directory))
	game = TestGame.new()
	game.save_store = SaveStore.new(directory)
	game.global_store = GlobalStore.new(directory + "/perfil_global.json")
	root.add_child(game)
	game.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var sim := Simulation.new({"slot": 1, "program_id": "sistemas", "mention_id": "gestion_sistemas", "player_name": "Alex"})
	_check(game.save_store.save_slot(1, sim.profile) == OK, "Partida aislada preparada")
	_check(game.save_store.save_slot(1, sim.profile) == OK, "Respaldo válido preparado")
	_write(game.save_store.path(1), '{"simulation":{"term":"x"}}')
	game._open_slot(1, "solo")
	await process_frame
	_check(_text_present("Partida recuperada") and _text_present("último guardado"), "El jugador recibe aviso de recuperación y posible pérdida reciente")
	_check(game.simulation != null and game.current_profile["player_name"] == "Alex", "La interfaz carga el perfil recuperado")
	_check(FileAccess.get_file_as_string(game.save_store.path(1)) == '{"simulation":{"term":"x"}}', "Abrir la recuperación no sobrescribe el original")
	if OS.get_cmdline_user_args().has("--capture"):
		root.size = Vector2i(1152, 720)
		root.content_scale_size = Vector2i(1152, 720)
		root.mode = Window.MODE_WINDOWED
		for index in range(12):
			await process_frame
		await RenderingServer.frame_post_draw
		var output := "res://.test-artifacts/partida-recuperada.png"
		_check(root.get_texture().get_image().save_png(output) == OK, "Captura real del aviso")
		print("CAPTURE ", output)
	game.current_profile = {}
	game.simulation = null
	game.active_slot = 0
	_write(game.save_store.path(1) + ".bak", "{interrumpido")
	game._show_solo_slots()
	_check(_text_present("archivo dañado; se conserva"), "El espacio dañado no se anuncia vacío")
	_check(game._find_free_slot("solo") == 2, "Nueva carrera omite el espacio dañado")
	game._begin_new_game(1)
	_check(game.active_slot == 0 and game.current_profile.is_empty(), "No se inicia una partida sobre el espacio ocupado")
	game._open_slot(1, "solo")
	_check(_text_present("No se pudo cargar la partida") and _text_present("no está vacío"), "Error de carga visible sin reinicio silencioso")
	_write(directory + "/perfil_global.json", "{dañado")
	game._load_global_profile()
	_check(game._global_profile_notice.contains("dañado"), "Aviso de perfil global disponible al arrancar")
	_check(FileAccess.get_file_as_string(directory + "/perfil_global.json.corrupt") == "{dañado", "El controlador conserva el perfil dañado")
	_check(game.global_profile["achievements"] is Array, "Reconstrucción de logros inicializada")
	game._show_storage_notice(game._global_profile_notice)
	_check(game.find_child("StorageNotice", true, false) is AcceptDialog, "El aviso global tiene confirmación visible")
	game.queue_free()
	await process_frame
	for name in DirAccess.get_files_at(directory):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(directory.path_join(name)))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(directory))
	for failure in failures:
		push_error(failure)
	print("STORAGE_RECOVERY_UI_TESTS: %d assertions, %d failures" % [assertions, failures.size()])
	quit(0 if failures.is_empty() else 1)
