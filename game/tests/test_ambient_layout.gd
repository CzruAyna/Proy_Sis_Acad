extends SceneTree

class PreviewGame extends "res://tests/test_neon_visuals.gd".PreviewGame:
	func _recent_slot() -> int:
		return 1

var assertions := 0
var failures: Array[String] = []


func _initialize() -> void:
	_run.call_deferred()


func _check(value: bool, message: String) -> void:
	assertions += 1
	if not value:
		failures.append(message)


func _settle() -> void:
	for frame in range(16):
		await process_frame


func _run() -> void:
	var viewport := SubViewport.new()
	viewport.size = Vector2i(1152, 720)
	root.add_child(viewport)
	var game := PreviewGame.new()
	viewport.add_child(game)
	game.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	game.active_slot = 1
	game.draft_player_name = "Prueba visual"
	game._show_main()
	await _settle()
	var menu = game.find_child("PageContent", true, false)
	var widths := []
	var labels: Array[String] = []
	for button in menu.find_children("*", "Button", true, false):
		widths.append(button.size.x)
		labels.append(button.text)
	_check(labels == ["Jugar", "Simular", "Opciones", "Salir"], "El inicio conserva cuatro acciones con una partida reciente")
	for width in widths:
		_check(is_equal_approx(width, widths[0]), "Todos los botones del inicio tienen el mismo ancho")
	var motifs := {}
	for program in game.Catalog.PROGRAMS:
		for mention in game.Catalog.mentions_for_program(program["id"]):
			game._create_solo_save(program["id"], mention["id"])
			game.settings["animations"] = true
			game.settings["low_performance"] = false
			game._show_campus_section("resumen")
			await _settle()
			var initial := JSON.stringify(game.simulation.snapshot())
			var reading_ambient = game.find_child("MentionAmbient", true, false)
			_check(reading_ambient == null or not reading_ambient.visible, "El resumen mantiene un fondo de lectura limpio")
			_check(game._card_style(false).bg_color.a == 1.0 and not game._card_style(false).fractured, "Las tarjetas de lectura son opacas y sin ruptura interior")
			game._show_campus_section("malla")
			await _settle()
			var ambient = game.find_child("MentionAmbient", true, false)
			_check(ambient != null and ambient.visible, "Cada mención tiene una capa ambiental")
			_check(ambient.material is ShaderMaterial and ambient.surface.size == Vector2i(600, 340), "Desenfoque real sobre una superficie de resolución reducida")
			_check(ambient.find_children("*", "PanelContainer", true, false).is_empty() and ambient.find_children("*", "Window", true, false).is_empty(), "El fondo no contiene ventanas ni paneles falsos")
			_check(ambient.mouse_filter == Control.MOUSE_FILTER_IGNORE, "El fondo no captura acciones del jugador")
			var phase: float = ambient.motif.phase
			ambient._process(0.4)
			_check(ambient.motif.phase > phase and ambient.running, "La temática se anima cuando el movimiento está activado")
			motifs[ambient.motif.kind] = true
			_check(game._card_style(false).bg_color.a == 1.0, "Las tarjetas son opacas")
			game.settings["animations"] = false
			game._show_campus_section("malla")
			_check(not ambient.running and not ambient.is_processing(), "Reducir movimiento detiene la animación ambiental")
			game.settings["animations"] = true
			game.settings["low_performance"] = true
			game._show_campus_section("malla")
			_check(not ambient.running, "Bajo consumo conserva un fondo estático")
			_check(initial == JSON.stringify(game.simulation.snapshot()), "El ambiente no cambia la partida")
	_check(motifs.size() == 5, "Las cinco menciones tienen ambientes propios")
	game.settings["low_performance"] = false
	game.settings["animations"] = false
	game._show_campus_section("malla")
	await _settle()
	var graph = game.find_child("ExpandedCurriculumGraph", true, false)
	var offset: Vector2 = graph.view_offset
	var node: Dictionary = graph.visible_nodes[-1].duplicate(true)
	graph.subject_selected.emit(str(node["sigla"]), node)
	await _settle()
	var details = game.find_child("GraphSubjectDetail", true, false)
	var popup = game.find_child("GraphSubjectPopup", true, false)
	_check(details.is_visible_in_tree() and graph.is_visible_in_tree(), "La ficha se superpone al grafo visible")
	_check(popup._panel.size.x <= 680, "La ficha utiliza un ancho de lectura contenido")
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	click.position = Vector2(5, 5)
	popup._gui_input(click)
	await _settle()
	_check(not is_instance_valid(popup) and graph.has_focus() and graph.view_offset == offset, "Clic fuera cierra y conserva encuadre y foco")
	game._show_main()
	_check(not game._ambient.visible and not game._ambient.is_processing(), "El menú principal conserva su fondo anterior")
	viewport.queue_free()
	await process_frame
	for failure in failures:
		push_error(failure)
	print("AMBIENT_LAYOUT_TESTS: %d assertions, %d failures" % [assertions, failures.size()])
	quit(0 if failures.is_empty() else 1)
