extends RefCounted

const Simulation = preload("res://scripts/student_simulation.gd")

var directory: String
var slot_count: int
var last_warning := ""


func _init(save_directory: String = "user://partidas", count: int = 3) -> void:
	directory = save_directory.trim_suffix("/")
	slot_count = count


func path(slot: int) -> String:
	return "%s/solo_partida_%d.json" % [directory, slot]


func read_slot(slot: int) -> Dictionary:
	return read_slot_result(slot)["profile"]


func has_slot_data(slot: int) -> bool:
	if slot < 1 or slot > slot_count:
		return false
	for candidate in [path(slot), path(slot) + ".bak"]:
		if FileAccess.file_exists(candidate):
			return true
	var legacy_path := "%s/partida_%d.json" % [directory, slot]
	if not FileAccess.file_exists(legacy_path):
		return false
	var legacy: Variant = _parse_file(legacy_path)
	return not legacy is Dictionary or legacy.get("mode", "solo") == "solo"


func read_slot_result(slot: int) -> Dictionary:
	var result := {"profile": {}, "status": "empty", "message": "", "source": ""}
	if slot < 1 or slot > slot_count:
		return result
	var invalid := false
	for candidate in [path(slot), path(slot) + ".bak", "%s/partida_%d.json" % [directory, slot]]:
		if not FileAccess.file_exists(candidate):
			continue
		var parsed: Variant = _parse_file(candidate)
		if candidate.ends_with("/partida_%d.json" % slot) and parsed is Dictionary and parsed.get("mode", "solo") != "solo":
			continue
		if parsed is Dictionary and parsed.get("mode", "solo") == "solo" and Simulation.validate_profile(parsed)["ok"] and parsed.get("slot", slot) == slot:
			result["profile"] = parsed
			result["source"] = candidate
			result["status"] = "recovered" if invalid else "ok"
			if invalid:
				result["message"] = "Se recuperó una copia válida de la partida. Puede faltar el progreso del último guardado. El archivo dañado se conserva hasta que vuelvas a guardar."
			return result
		invalid = true
	if invalid:
		result["status"] = "invalid"
		result["message"] = "La partida y sus copias no contienen un expediente válido. Los archivos se conservaron; este espacio no está vacío."
	return result


func save_slot(slot: int, profile: Dictionary) -> Error:
	last_warning = ""
	if slot < 1 or slot > slot_count or profile.is_empty() or profile.get("slot", slot) != slot or profile.get("mode", "solo") != "solo" or not Simulation.validate_profile(profile)["ok"]:
		return ERR_INVALID_PARAMETER
	var create_error := DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(directory))
	if create_error != OK:
		return create_error
	var target := path(slot)
	var temporary := target + ".tmp"
	var file := FileAccess.open(temporary, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_string(JSON.stringify(profile, "\t"))
	file.flush()
	var write_error := file.get_error()
	file.close()
	if write_error != OK:
		return write_error
	if FileAccess.file_exists(target):
		var previous: Variant = _parse_file(target)
		if previous is Dictionary and Simulation.validate_profile(previous)["ok"] and previous.get("slot", slot) == slot:
			var backup_error := DirAccess.copy_absolute(ProjectSettings.globalize_path(target), ProjectSettings.globalize_path(target + ".bak"))
			if backup_error != OK:
				last_warning = "La partida se guardó, pero no se pudo actualizar el respaldo: " + error_string(backup_error)
	return DirAccess.rename_absolute(ProjectSettings.globalize_path(temporary), ProjectSettings.globalize_path(target))


func remove_slot(slot: int) -> Error:
	if slot < 1 or slot > slot_count:
		return ERR_INVALID_PARAMETER
	var targets := [path(slot), path(slot) + ".bak", path(slot) + ".tmp"]
	var legacy := "%s/partida_%d.json" % [directory, slot]
	if FileAccess.file_exists(legacy):
		var parsed: Variant = _parse_file(legacy)
		if parsed is Dictionary and str(parsed.get("mode", "solo")) == "solo":
			targets.append(legacy)
	for target in targets:
		if FileAccess.file_exists(target):
			var remove_error := DirAccess.remove_absolute(ProjectSettings.globalize_path(target))
			if remove_error != OK:
				return remove_error
	return OK


func _parse_file(file_path: String) -> Variant:
	var decoder := JSON.new()
	if decoder.parse(FileAccess.get_file_as_string(file_path)) != OK:
		return null
	return decoder.data
