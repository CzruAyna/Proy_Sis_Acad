extends RefCounted

var path: String
var writable := true


func _init(profile_path: String = "user://perfil_global.json") -> void:
	path = profile_path


func _valid(data: Variant) -> bool:
	if not data is Dictionary:
		return false
	for key in ["achievements", "achievement_ids", "completed_programs", "completed_subjects"]:
		if not data.has(key):
			continue # Perfiles anteriores no incluían todas las colecciones.
		if not data[key] is Array:
			return false
		for entry in data[key]:
			if not entry is String:
				return false
	return true


func load_profile() -> Dictionary:
	writable = true
	if not FileAccess.file_exists(path):
		return {"profile": {}, "message": ""}
	var decoder := JSON.new()
	if decoder.parse(FileAccess.get_file_as_string(path)) == OK and _valid(decoder.data):
		return {"profile": decoder.data, "message": ""}
	var preserved := path + ".corrupt"
	var suffix := 1
	while FileAccess.file_exists(preserved) or DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(preserved)):
		preserved = path + ".corrupt.%d" % suffix
		suffix += 1
	var result := DirAccess.copy_absolute(ProjectSettings.globalize_path(path), ProjectSettings.globalize_path(preserved))
	writable = result == OK
	if not writable:
		return {"profile": {}, "message": "El perfil de logros está dañado y no pudo copiarse. Se conservó el original y se bloqueó su escritura para evitar perderlo."}
	return {"profile": {}, "message": "El perfil de logros estaba dañado. Se conservó como %s y se reconstruirán los logros disponibles desde las partidas válidas." % preserved.get_file()}


func save_profile(profile: Dictionary) -> Error:
	if not writable:
		return ERR_FILE_CANT_WRITE
	if not _valid(profile):
		return ERR_INVALID_DATA
	var temporary := path + ".tmp"
	var file := FileAccess.open(temporary, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_string(JSON.stringify(profile, "\t"))
	file.flush()
	var result := file.get_error()
	file.close()
	if result != OK:
		return result
	return DirAccess.rename_absolute(ProjectSettings.globalize_path(temporary), ProjectSettings.globalize_path(path))
