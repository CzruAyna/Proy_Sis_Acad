extends SceneTree

const Simulation = preload("res://scripts/student_simulation.gd")
var assertions := 0
var failures: Array[String] = []


func _check(condition: bool, description: String) -> void:
	assertions += 1
	if not condition:
		failures.append(description)


func _reject(profile: Dictionary, description: String) -> void:
	var before := var_to_bytes(profile)
	_check(not Simulation.validate_profile(profile)["ok"], description + ": validador")
	var rejected := Simulation.new(profile)
	_check(not rejected.load_error.is_empty() and rejected.state.is_empty(), description + ": constructor")
	_check(var_to_bytes(profile) == before, description + ": no reinicia ni modifica")


func _initialize() -> void:
	var original := Simulation.new({"program_id": "sistemas", "mention_id": "gestion_sistemas", "player_name": "Prueba"})
	var profile: Dictionary = JSON.parse_string(JSON.stringify(original.profile))
	_check(Simulation.validate_profile(profile)["ok"], "Números enteros representados como float por JSON")
	for field in ["term", "next_id", "version"]:
		for value in ["x", null, {}, [], true, 1.5, -1, INF, NAN]:
			var candidate := profile.duplicate(true)
			candidate["simulation"][field] = value
			_reject(candidate, "%s=%s" % [field, str(value)])
	for field in ["history", "enrollments", "procedures", "documents", "receipts", "permissions", "applications", "assignments", "plan_changes", "benefits"]:
		var candidate := profile.duplicate(true)
		candidate["simulation"][field] = null
		_reject(candidate, field + " nulo")
	for score in ["texto", {}, -1, 101, NAN, INF]:
		var candidate := profile.duplicate(true)
		candidate["simulation"]["history"] = [{"course_id": "sistemas/gestion_sistemas/FIS 1100", "term": 1, "passed": false, "score": score}]
		_reject(candidate, "Nota inválida " + str(score))
	for field in ["answers", "regulars", "origin", "parallel", "score"]:
		var candidate := profile.duplicate(true)
		candidate["simulation"]["enrollments"].values()[0][field] = {}
		_reject(candidate, "Inscripción " + field)
	var invalid_request := profile.duplicate(true)
	invalid_request["simulation"]["procedures"][0]["step"] = "x"
	_reject(invalid_request, "Paso de trámite textual")
	var future := profile.duplicate(true)
	future["simulation"]["version"] = 999
	_reject(future, "Versión futura conservada")
	var unknown := profile.duplicate(true)
	unknown["simulation"]["enrollments"] = {"sistemas/gestion_sistemas/INVENTADA": profile["simulation"]["enrollments"].values()[0].duplicate(true)}
	_reject(unknown, "Materia inscrita desconocida")
	var long_run := profile.duplicate(true)
	long_run["simulation"]["term"] = 61
	_check(Simulation.validate_profile(long_run)["ok"], "No se inventa un límite de semestres que invalide partidas existentes")
	var legacy := {"program_id": "sistemas", "mention_id": "gestion_sistemas", "passed_subjects": ["FIS 1100"]}
	_check(Simulation.validate_profile(legacy)["ok"], "Partidas anteriores sin simulación siguen siendo migrables")
	for failure in failures:
		push_error(failure)
	print("SAVE_TAMPER_TESTS: %d assertions, %d failures" % [assertions, failures.size()])
	quit(0 if failures.is_empty() else 1)
