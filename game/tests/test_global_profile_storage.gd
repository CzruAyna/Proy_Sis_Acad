extends SceneTree

const Store = preload("res://scripts/global_profile_store.gd")
var assertions := 0
var failures: Array[String] = []


func _check(condition: bool, description: String) -> void:
	assertions += 1
	if not condition:
		failures.append(description)


func _write(path: String, text: String) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(text)
	file.close()


func _initialize() -> void:
	var directory := "res://.test-artifacts/global-profile-%d" % OS.get_process_id()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(directory))
	var path := directory + "/perfil_global.json"
	var store := Store.new(path)
	_check(store.load_profile()["profile"].is_empty(), "Instalación sin perfil")
	var profile := {"achievements": ["Primer paso"], "completed_subjects": ["sistemas:gestion_sistemas:FIS 1100"]}
	_check(store.save_profile(profile) == OK, "Primer guardado de logros")
	_check(store.load_profile()["profile"] == profile, "Lectura sin perder logros antiguos")
	profile["achievements"].append("Otro logro")
	_check(store.save_profile(profile) == OK and store.load_profile()["profile"] == profile, "Reemplazo atómico del perfil")
	_check(not FileAccess.file_exists(path + ".tmp"), "No queda el temporal tras confirmar")
	DirAccess.make_dir_absolute(ProjectSettings.globalize_path(path + ".tmp"))
	_check(store.save_profile({"achievements": []}) != OK, "Fallo de apertura del temporal comunicado")
	_check(store.load_profile()["profile"] == profile, "El fallo no trunca los logros anteriores")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path + ".tmp"))
	for content in ["{truncado", '{"achievements":null}', '{"completed_programs":[{}]}']:
		_write(path, content)
		var loaded := store.load_profile()
		_check(loaded["profile"].is_empty() and not loaded["message"].is_empty(), "Corrupción notificada: " + content)
		_check(FileAccess.get_file_as_string(path) == content, "El original no se modifica al leer")
		_check(store.save_profile(profile) == OK, "Se puede reconstruir tras preservar el original")
	_check(FileAccess.get_file_as_string(path + ".corrupt") == "{truncado", "El primer archivo dañado no se sobrescribe")
	_check(FileAccess.get_file_as_string(path + ".corrupt.1") == '{"achievements":null}', "Cada corrupción conserva una copia distinta")
	_check(store.save_profile({"achievement_ids": {}}) == ERR_INVALID_DATA, "No se escribe un perfil con colecciones inválidas")
	store.writable = false
	_check(store.save_profile(profile) == ERR_FILE_CANT_WRITE, "No se sobrescribe si no se pudo preservar el original")
	for name in DirAccess.get_files_at(directory):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(directory.path_join(name)))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(directory))
	for failure in failures:
		push_error(failure)
	print("GLOBAL_PROFILE_STORAGE_TESTS: %d assertions, %d failures" % [assertions, failures.size()])
	quit(0 if failures.is_empty() else 1)
