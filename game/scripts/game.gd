extends Control

const Catalog = preload("res://scripts/catalog.gd")
const NeonVisuals = preload("res://scripts/neon_visuals.gd")
const PixelStyle = preload("res://scripts/pixel_style_box.gd")
const BrokenPanel = preload("res://scripts/broken_pixel_panel.gd")
const CareerLogo = preload("res://scripts/procedural_career_logo.gd")
const FractureAnimator = preload("res://scripts/fracture_animator.gd")
const Achievements = preload("res://scripts/achievement_catalog.gd")
const Simulation = preload("res://scripts/student_simulation.gd")
const SimulationCommands = preload("res://scripts/simulation_commands.gd")
const SimulationProcedures = preload("res://scripts/simulation_procedures.gd")
const SimulationSaveStore = preload("res://scripts/simulation_save_store.gd")
const GlobalProfileStore = preload("res://scripts/global_profile_store.gd")
const CareerStoryUI = preload("res://scripts/career_story_ui.gd")
const ExplorationUI = preload("res://scripts/campus_exploration_ui.gd")
const CareerPresentationView = preload("res://scripts/career_presentation_view.gd")
const APP_ICON = preload("res://assets/branding/sis_inf_pixel.png")
const SAVE_DIR := "user://partidas"
const SAVE_COUNT := 3
const GLOBAL_PROFILE_PATH := "user://perfil_global.json"
const INK := Color("#272b25")
const PAPER := Color("#f5f0e5")
const RULE := Color("#ddd5c5")
const GREEN := Color("#526b57")
const GOLD := Color("#b77a43")
const NEUTRAL_THEME := {"bg": Color("#101216"), "panel": Color("#1b1f25"), "accent": Color("#56636d"), "text": Color("#ece9e2"), "sub": Color("#a2a8ad"), "grid": Color("#30353b")}
const NEON_THEME := {"bg": Color("#050713"), "panel": Color("#0b1322"), "accent": Color("#42eaff"), "text": Color("#e9fbff"), "sub": Color("#adc4d5"), "grid": Color("#18324a")}
const HOME_NAME := "SIS-INF"
const HOME_CURVE_DURATION := 5.5
const HOME_VISIBLE_FORMULAS := 12
const HOME_FORMULAS := [
	{"text": "E = mc²", "subject": "physics"}, {"text": "a² + b² = c²", "subject": "math"},
	{"text": "eⁱπ + 1 = 0", "subject": "math"}, {"text": "x = (−b ± √(b²−4ac))/2a", "subject": "math"},
	{"text": "(a+b)² = a² + 2ab + b²", "subject": "math"}, {"text": "Σ 1/n² = π²/6", "subject": "math"},
	{"text": "eˣ = Σ xⁿ/n!", "subject": "math"}, {"text": "sin²x + cos²x = 1", "subject": "math"},
	{"text": "d/dx sin x = cos x", "subject": "math"}, {"subject": "math", "kind": "integral", "integrand": "1/x dx", "result": "= ln|x| + C"},
	{"text": "∇²φ = 0", "subject": "physics"}, {"text": "F = ma", "subject": "physics"},
	{"text": "F = Gm₁m₂/r²", "subject": "physics"}, {"text": "p = mv", "subject": "physics"},
	{"text": "K = ½mv²", "subject": "physics"}, {"text": "W = F·d", "subject": "physics"},
	{"text": "V = IR", "subject": "physics"}, {"text": "P = IV", "subject": "physics"},
	{"text": "F = q(E + v×B)", "subject": "physics"}, {"text": "∇·E = ρ/ε₀", "subject": "physics"},
	{"text": "∇·B = 0", "subject": "physics"}, {"text": "∇×E = −∂B/∂t", "subject": "physics"},
	{"text": "∇×B = μ₀J + μ₀ε₀∂E/∂t", "subject": "physics"}, {"text": "v = fλ", "subject": "physics"},
	{"text": "PV = nRT", "subject": "chemistry"}, {"text": "p + ½ρv² + ρgh = cte.", "subject": "physics"},
	{"text": "x(t) = A cos(ωt + φ)", "subject": "physics"}, {"text": "θ = θ₀ + ω₀t + ½αt²", "subject": "physics"},
	{"text": "τ = Iα", "subject": "physics"}, {"text": "Q = mcΔT", "subject": "physics"},
	{"text": "∮ E·dA = Q/ε₀", "subject": "physics"}, {"text": "n₁ sin θ₁ = n₂ sin θ₂", "subject": "physics"},
	{"text": "f = 1/T", "subject": "physics"}, {"text": "∂²u/∂t² = c²∇²u", "subject": "physics"},
	{"text": "F = −kx", "subject": "physics"}, {"text": "Eₖ + Eₚ = cte.", "subject": "physics"},
	{"text": "∑ F = dp/dt", "subject": "physics"}, {"text": "sₙ = n(a₁+aₙ)/2", "subject": "math"},
	{"text": "φ = (1+√5)/2", "subject": "math"}, {"text": "limₓ→₀ sin x/x = 1", "subject": "math"},
	{"subject": "math", "kind": "definite_integral", "integrand": "sin(x) dx", "upper": "π", "lower": "0", "result": "= 2"},
	{"subject": "math", "kind": "definite_integral", "integrand": "e⁻ˣ dx", "upper": "∞", "lower": "0", "result": "= 1"},
	{"text": "∇·(∇×A) = 0", "subject": "math"},
	{"text": "x̄ = Σxᵢ/n", "subject": "math"}, {"text": "pH = −log₁₀[H₃O⁺]", "subject": "chemistry"},
	{"text": "ΔG = ΔH − TΔS", "subject": "chemistry"}, {"text": "Kₐ = [H⁺][A⁻]/[HA]", "subject": "chemistry"},
	{"text": "C₁V₁ = C₂V₂", "subject": "chemistry"}, {"text": "n = m/M", "subject": "chemistry"},
	{"text": "rate = k[A]ᵐ[B]ⁿ", "subject": "chemistry"}, {"text": "Q = mcΔT", "subject": "physics"},
	{"text": "T(n) = T(n/2) + 1", "subject": "computing"}, {"text": "f(n) = O(n log n)", "subject": "computing"},
	{"text": "SELECT * FROM datos", "subject": "computing"}, {"text": "∑ᵢ₌₀ⁿ xᵢ", "subject": "math"}
]
const HOME_CURVES := ["sin", "cos", "tan", "parabola", "cubic", "sqrt", "log", "exp", "gaussian", "heart", "rose", "lissajous", "spiral", "butterfly"]
const HOME_COSMIC_EVENTS := ["black_hole", "sun", "nebula", "eclipse", "pulsar"]


class MenuTransitionEffect extends Control:
	var progress: float = 0.0:
		set(value):
			progress = value
			queue_redraw()
	var center := Vector2.ZERO

	func _draw() -> void:
		var radius := Vector2(size.x, size.y).length() * 1.35 * progress
		for layer in range(8, 0, -1):
			draw_circle(center, radius * (1.0 + float(layer) * 0.055), Color("#ff582c", 0.025 + progress * 0.025))
		draw_circle(center, radius, Color("#ff862e", 0.96 * progress))
		draw_circle(center, radius * 0.72, Color("#ffd76d", 0.68 * progress))
		draw_circle(center, radius * 0.46, Color("#fff4c4", 0.8 * progress))
		if progress > 0.08:
			for ray in range(12):
				var angle := TAU * float(ray) / 12.0 + progress * 0.18
				var direction := Vector2(cos(angle), sin(angle))
				draw_line(center + direction * radius * 0.84, center + direction * radius * 1.12, Color("#fff0b0", 0.72 * progress), 2.0 + progress * 2.0, true)

var _current_theme: Dictionary = {}
var _visual_program_id := ""
var _visual_mention_id := ""

const ASSISTANT_CASES := [
	{"question": "En la tutoría, alguien memoriza una fórmula pero no entiende cuándo usarla. ¿Qué haces?", "options": ["Resolver todo por esa persona", "Proponer un ejemplo sencillo y pedirle que explique el paso", "Decir que vuelva cuando ya sepa"], "best": 1, "good": "La persona practica el razonamiento y puede detectar qué parte le cuesta.", "bad": "La tutoría sirve más cuando ayuda a entender el proceso, no solo a copiar el resultado."},
	{"question": "Dos estudiantes piden ayuda al mismo tiempo y queda poco de la hora. ¿Cómo organizas el apoyo?", "options": ["Acordar una prioridad y dejar un siguiente paso claro para ambas personas", "Atender solo a quien habla más fuerte", "Cerrar la tutoría sin avisar"], "best": 0, "good": "La prioridad queda clara y nadie se va sin saber qué hacer después.", "bad": "Coordinar tiempos y expectativas evita que el apoyo dependa de quién insiste más."},
	{"question": "Una respuesta de la guía parece tener un error. ¿Qué haces antes de difundirla?", "options": ["Verificar el procedimiento y consultar al docente si sigue la duda", "Cambiarla en silencio y repartir otra versión", "Decir al grupo que la guía no sirve"], "best": 0, "good": "Revisar la evidencia y avisar del cambio evita que el error se replique.", "bad": "Una duda se resuelve mejor comprobando el procedimiento y comunicando el resultado."},
]

var current_profile: Dictionary = {}
const CampusUI = preload("res://scripts/student_campus.gd")
const PagedView = preload("res://scripts/paged_view.gd")
const UIDesign = preload("res://scripts/ui_design.gd")
const UIIcons = preload("res://scripts/ui_icons.gd")
const Ambient = preload("res://scripts/mention_ambient.gd")
var _ambient: TextureRect
var _effects: Node
var _page_style: StyleBox
var _page_width := 880.0
var _options_section := "Pantalla"
var campus_ui: RefCounted
var career_story_ui: RefCounted
var exploration_ui: RefCounted
var _campus_section := "resumen"
var _save_feedback := ""
var _save_failed := false
var simulation: RefCounted
var simulation_console: Control
var save_store := SimulationSaveStore.new()
var global_store := GlobalProfileStore.new(GLOBAL_PROFILE_PATH)
var _global_profile_notice := ""
var global_profile: Dictionary = {"achievements": [], "completed_programs": [], "completed_subjects": []}
var active_slot := 0
var selected_faculty := ""
var draft_player_name := ""
var current_question: Dictionary = {}
var _study_return := Callable()
var settings := {"fullscreen": true, "animations": true, "font_scale": 1.2, "antialiasing": false, "low_performance": false}
var formula_font: Font
var random := RandomNumberGenerator.new()
var _active_back := Callable()
var _keyboard_page := false
var _page_keys: Dictionary = {}
var _keyboard_content: VBoxContainer
var _keyboard_pager: CampusPagedView
var _home_art := false
var _menu_backdrop_active := false
var _reading_page := false
var _transitioning := false
var _transition_revealing := false
var _transition_overlay: Control
var _home_curve_index := 0
var _home_curve_time := 0.0
var _home_curve_forward: Array[PackedVector2Array] = []
var _home_curve_backward: Array[PackedVector2Array] = []
var _home_formula_bodies: Array[Dictionary] = []
var _home_formula_order: Array = []
var _home_formula_cursor := 0
var _home_formula_time := 0.0
var _home_stars: Array[Dictionary] = []
var _home_nebulae: Array[Dictionary] = []
var _home_sparks: Array[Dictionary] = []
var _home_cosmic_event := "nebula"
var _home_cosmic_center := Vector2(0.75, 0.5)
var _home_cosmic_time := 0.0
var _pixel_disc_texture: ImageTexture


func _ready() -> void:
	get_tree().auto_accept_quit = false
	random.randomize()
	_load_settings()
	_load_global_profile()
	_setup_theme()
	_use_menu_theme()
	get_window().min_size = Vector2i(900, 640)
	_apply_image_settings()
	DisplayServer.set_icon(APP_ICON.get_image())
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if settings["fullscreen"] else DisplayServer.WINDOW_MODE_WINDOWED)
	_show_main()
	if not _global_profile_notice.is_empty():
		_show_storage_notice(_global_profile_notice)
	queue_redraw()


func _draw() -> void:
	if _current_theme.is_empty():
		_current_theme = NEUTRAL_THEME
	var bg: Color = _current_theme.get("bg", PAPER)
	draw_rect(Rect2(Vector2.ZERO, size), bg)
	if _home_art:
		_draw_home_science()
	elif _page_style != null:
		var width := minf(_page_width, size.x - 64)
		draw_style_box(_page_style, Rect2(Vector2((size.x - width) * 0.5, 24), Vector2(width, maxf(0, size.y - 48))))


func _draw_home_cosmos() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("#050714"))
	for cloud in _home_nebulae:
		var cloud_center: Vector2 = cloud["position"] * size
		var radius := minf(size.x, size.y) * float(cloud["radius"])
		var tint: Color = cloud["color"]
		for layer in range(8, 0, -1):
			var layer_color := tint
			layer_color.a = 0.018 + (8 - layer) * 0.004
			_draw_pixel_disc(cloud_center, radius * float(layer) / 5.0, layer_color)
	for star in _home_stars:
		var position: Vector2 = star["position"] * size
		var radius := float(star["radius"])
		var pulse := 0.62 + 0.38 * sin(_home_cosmic_time * float(star["speed"]) + float(star["phase"]))
		var star_color: Color = star["color"]
		star_color.a *= pulse
		_draw_pixel_disc(position, radius, star_color)
		if radius > 1.65:
			var sparkle := Color(star_color, star_color.a * 0.48)
			draw_line(position - Vector2(3.0, 0.0), position + Vector2(3.0, 0.0), sparkle, 0.8)
			draw_line(position - Vector2(0.0, 3.0), position + Vector2(0.0, 3.0), sparkle, 0.8)
	var center := _home_cosmic_center * size
	match _home_cosmic_event:
		"black_hole": _draw_home_black_hole(center)
		"sun": _draw_home_sun(center)
		"eclipse": _draw_home_eclipse(center)
		"pulsar": _draw_home_pulsar(center)
		_: pass


func _draw_pixel_disc(center: Vector2, radius: float, color: Color) -> void:
	if _pixel_disc_texture == null:
		var image := Image.create(48, 48, false, Image.FORMAT_RGBA8)
		for y in range(48):
			for x in range(48):
				if Vector2(x + 0.5, y + 0.5).distance_to(Vector2(24, 24)) < 24:
					image.set_pixel(x, y, Color.WHITE)
		_pixel_disc_texture = ImageTexture.create_from_image(image)
	var diameter := maxf(2, roundf(radius * 2))
	draw_texture_rect(_pixel_disc_texture, Rect2((center - Vector2.ONE * diameter * 0.5).round(), Vector2.ONE * diameter), false, color)


func _draw_home_black_hole(center: Vector2) -> void:
	var rotation := _home_cosmic_time * 0.16
	_draw_cosmic_ellipse(center, 118.0, 0.27, rotation, Color("#ff6d34", 0.24), 14.0)
	_draw_cosmic_ellipse(center, 91.0, 0.32, -rotation * 1.35, Color("#ffba62", 0.68), 5.0)
	_draw_cosmic_ellipse(center, 62.0, 0.39, rotation * 1.8, Color("#71dfff", 0.72), 3.0)
	_draw_pixel_disc(center, 44.0, Color("#8f45ff", 0.09))
	_draw_pixel_disc(center, 34.0, Color("#010107"))
	_draw_pixel_disc(center, 29.0, Color("#000004"))
	draw_arc(center, 34.0, PI * 1.05, PI * 1.95, 52, Color("#fff0bf", 0.94), 2.0, true)


func _draw_home_sun(center: Vector2) -> void:
	var pulse := 1.0 + 0.045 * sin(_home_cosmic_time * 2.1)
	var detail_layers := 6 if bool(settings.get("low_performance", false)) else 12
	for layer in range(detail_layers, 0, -1):
		var radius := (26.0 + layer * 11.0) * pulse
		var glow := Color("#ff4a20", 0.016 + float(detail_layers - layer) * 0.002)
		if layer < 5:
			glow = Color("#ff9d26", 0.03 + float(5 - layer) * 0.012)
		_draw_pixel_disc(center, radius, glow)
	_draw_pixel_disc(center, 30.0 * pulse, Color("#ff7a19"))
	_draw_pixel_disc(center, 23.0 * pulse, Color("#ffe88a"))
	var ray_count := 8 if bool(settings.get("low_performance", false)) else 12
	for ray in range(ray_count):
		var angle := TAU * float(ray) / float(ray_count) + _home_cosmic_time * 0.11
		var direction := Vector2(cos(angle), sin(angle))
		draw_line(center + direction * 36.0, center + direction * (54.0 + 8.0 * sin(_home_cosmic_time + ray)), Color("#ffad39", 0.42), 2.0, true)
	for flare in range(5):
		var angle := TAU * float(flare) / 5.0 + _home_cosmic_time * 0.08
		var direction := Vector2(cos(angle), sin(angle))
		var tangent := Vector2(-direction.y, direction.x)
		var height := 10.0 + 17.0 * (0.5 + 0.5 * sin(_home_cosmic_time * 1.7 + float(flare) * 2.1))
		var base := center + direction * 27.0 * pulse
		var flare_points := PackedVector2Array([
			base - tangent * 3.5,
			base + direction * height * 0.45 - tangent * 1.8,
			base + direction * height + tangent * 1.2,
			base + direction * height * 0.45 + tangent * 4.0,
			base + tangent * 3.5
		])
		draw_polyline(flare_points, Color("#ffb34c", 0.72), 2.2, true)


func _draw_home_eclipse(center: Vector2) -> void:
	for layer in range(10, 0, -1):
		_draw_pixel_disc(center, 32.0 + layer * 9.0, Color("#53d9ff", 0.018 + float(10 - layer) * 0.003))
	_draw_pixel_disc(center, 38.0, Color("#ffe996", 0.9))
	var moon_orbit := Vector2(cos(_home_cosmic_time * 0.52), sin(_home_cosmic_time * 0.52) * 0.22)
	_draw_pixel_disc(center + moon_orbit * 28.0, 34.0, Color("#030612"))
	draw_arc(center, 43.0, -0.38, PI + 0.38, 72, Color("#bdefff", 0.9), 2.0, true)


func _draw_home_pulsar(center: Vector2) -> void:
	var pulse := pow(maxf(0.0, sin(_home_cosmic_time * 2.3)), 7.0)
	for layer in range(9, 0, -1):
		_draw_pixel_disc(center, 18.0 + layer * 9.0, Color("#5f75ff", 0.014 + pulse * 0.012))
	var angle := _home_cosmic_time * 0.42
	for beam in [-1.0, 1.0]:
		var direction: Vector2 = Vector2(cos(angle), sin(angle)) * beam
		draw_line(center - direction * 190.0, center + direction * 190.0, Color("#8fc9ff", 0.05 + pulse * 0.36), 3.0 + pulse * 8.0, true)
	_draw_pixel_disc(center, 11.0, Color("#e9f5ff"))
	_draw_pixel_disc(center, 5.0, Color("#ffffff"))


func _draw_cosmic_ellipse(center: Vector2, radius: float, flattening: float, rotation: float, color: Color, width: float) -> void:
	var points := PackedVector2Array()
	var steps := 48 if bool(settings.get("low_performance", false)) else 96
	for step in range(steps + 1):
		var angle := TAU * float(step) / float(steps)
		var local := Vector2(cos(angle) * radius, sin(angle) * radius * flattening).rotated(rotation)
		points.append(center + local)
	draw_polyline(points, color, width, true)


func _draw_home_science() -> void:
	_draw_home_cosmos()
	var center := size * 0.5
	var scale_px := minf(size.x, size.y) / 24.0
	var grid_color := Color("#d8e0e6", 0.14)
	var major_grid_color := Color("#f0f4f6", 0.27)
	var axis_color := Color("#ffffff", 0.78)
	var step := scale_px
	var x := fmod(center.x, step)
	while x < size.x:
		var vertical_step := int(round((x - center.x) / step))
		draw_line(Vector2(x, 0), Vector2(x, size.y), major_grid_color if vertical_step % 5 == 0 else grid_color, 1.0)
		x += step
	var y := fmod(center.y, step)
	while y < size.y:
		var horizontal_step := int(round((y - center.y) / step))
		draw_line(Vector2(0, y), Vector2(size.x, y), major_grid_color if horizontal_step % 5 == 0 else grid_color, 1.0)
		y += step
	var horizontal_range := int(ceil(center.x / scale_px))
	var vertical_range := int(ceil(center.y / scale_px))
	for tick in range(-maxi(horizontal_range, vertical_range), maxi(horizontal_range, vertical_range) + 1):
		if tick == 0:
			continue
		var tx := center.x + float(tick) * scale_px
		if tx >= 0 and tx <= size.x:
			if tick % 5 == 0:
				draw_string(NeonVisuals.PIXEL_FONT, Vector2(tx + 3, center.y + 15), str(tick), HORIZONTAL_ALIGNMENT_LEFT, 26, 9, Color("#aab6bb", 0.62))
		var ty := center.y - float(tick) * scale_px
		if ty >= 0 and ty <= size.y:
			if tick % 5 == 0:
				draw_string(NeonVisuals.PIXEL_FONT, Vector2(center.x + 7, ty - 3), str(tick), HORIZONTAL_ALIGNMENT_LEFT, 26, 9, Color("#ffffff", 0.72))
	var curve_color := Color("#ffffff", 0.94) if str(HOME_CURVES[_home_curve_index]) not in ["heart", "rose", "lissajous", "spiral", "butterfly"] else _home_curve_color()
	_draw_home_axes(center, axis_color)
	_draw_home_trace(_home_curve_forward, curve_color)
	_draw_home_trace(_home_curve_backward, curve_color)
	for body in _home_formula_bodies:
		_draw_home_formula(body)
	for spark in _home_sparks:
		var life_ratio := clampf(float(spark["life"]) / float(spark["duration"]), 0.0, 1.0)
		var spark_color: Color = spark["color"]
		spark_color.a *= 1.0 - life_ratio
		var spark_position: Vector2 = spark["position"]
		draw_line(spark_position, spark_position - Vector2(0.0, 5.0 + 8.0 * (1.0 - life_ratio)), spark_color, 1.5, true)
		_draw_pixel_disc(spark_position, 1.0 + (1.0 - life_ratio), spark_color)


func _draw_home_axes(center: Vector2, axis_color: Color) -> void:
	draw_line(Vector2(0, center.y), Vector2(size.x - 14, center.y), axis_color, 1.8, true)
	draw_line(Vector2(center.x, size.y), Vector2(center.x, 14), axis_color, 1.8, true)
	draw_colored_polygon(PackedVector2Array([Vector2(size.x - 3, center.y), Vector2(size.x - 15, center.y - 5), Vector2(size.x - 15, center.y + 5)]), axis_color)
	draw_colored_polygon(PackedVector2Array([Vector2(center.x, 3), Vector2(center.x - 5, 15), Vector2(center.x + 5, 15)]), axis_color)
	draw_string(NeonVisuals.PIXEL_FONT, Vector2(size.x - 25, center.y - 10), "x", HORIZONTAL_ALIGNMENT_LEFT, 16, 13, Color.WHITE)
	draw_string(NeonVisuals.PIXEL_FONT, Vector2(center.x + 9, 18), "y", HORIZONTAL_ALIGNMENT_LEFT, 16, 13, Color.WHITE)
	draw_string(NeonVisuals.PIXEL_FONT, center + Vector2(8, 17), "0", HORIZONTAL_ALIGNMENT_LEFT, 12, 10, Color("#ffffff", 0.78))
	var scale_px := minf(size.x, size.y) / 24.0
	var tick_range := int(ceil(maxf(center.x, center.y) / scale_px))
	for tick in range(-tick_range, tick_range + 1):
		if tick == 0:
			continue
		var tx := center.x + float(tick) * scale_px
		if tx >= 0 and tx <= size.x:
			draw_line(Vector2(tx, center.y - 4), Vector2(tx, center.y + 4), axis_color, 1.0, true)
		var ty := center.y - float(tick) * scale_px
		if ty >= 0 and ty <= size.y:
			draw_line(Vector2(center.x - 4, ty), Vector2(center.x + 4, ty), axis_color, 1.0, true)


func _draw_home_formula(body: Dictionary) -> void:
	var position: Vector2 = body["pos"]
	var font_size := int(body["font_size"])
	var color: Color = body["color"]
	var burn := clampf(float(body.get("burn", 0.0)), 0.0, 1.0)
	if burn > 0.0:
		color = color.lerp(Color("#ff3d16"), burn * 0.92)
		color.a *= 1.0 - burn * 0.35
	if _home_cosmic_event == "sun" and burn > 0.08:
		_draw_home_flames(body, burn)
	var economical := bool(settings.get("low_performance", false))
	var kind := str(body.get("kind", "text"))
	if kind in ["integral", "definite_integral"]:
		var symbol_size := int(round(font_size * 1.58))
		var limit_size := maxi(10, int(round(font_size * 0.58)))
		var symbol_width := formula_font.get_string_size("∫", HORIZONTAL_ALIGNMENT_LEFT, -1, symbol_size).x
		NeonVisuals.text(self, formula_font, position + Vector2(0.0, font_size * 1.72), "∫", symbol_size, color, economical)
		if kind == "definite_integral":
			NeonVisuals.text(self, formula_font, position + Vector2(symbol_width * 0.72, font_size * 0.67), str(body["upper"]), limit_size, color, economical)
			NeonVisuals.text(self, formula_font, position + Vector2(symbol_width * 0.78, font_size * 2.05), str(body["lower"]), limit_size, color, economical)
		NeonVisuals.text(self, formula_font, position + Vector2(symbol_width + 7.0, font_size * 1.35), str(body["integrand"]) + " " + str(body["result"]), font_size, color, economical)
	else:
		NeonVisuals.text(self, formula_font, position + Vector2(0.0, font_size), str(body["text"]), font_size, color, economical)


func _draw_home_flames(body: Dictionary, burn: float) -> void:
	var position: Vector2 = body["pos"]
	var extent: Vector2 = body["extent"]
	var flame_count := clampi(int(extent.x / 20.0), 2, 8)
	for flame in range(flame_count):
		var phase := _home_cosmic_time * 8.0 + float(flame) * 1.71 + float(body["font_size"])
		var x := position.x + extent.x * (float(flame) + 0.5) / float(flame_count)
		var base := position.y + extent.y - 1.0
		var height := burn * (4.0 + 8.0 * (0.5 + 0.5 * sin(phase)))
		var tip := Vector2(x + sin(phase * 0.7) * height * 0.22, base - height)
		draw_line(Vector2(x, base), tip, Color("#ff682b", 0.72 * burn), 1.6, true)
		_draw_pixel_disc(tip, 1.2 + burn, Color("#ffd46b", 0.68 * burn))


func _draw_home_trace(segments: Array[PackedVector2Array], color: Color) -> void:
	for segment in segments:
		if segment.size() < 2:
			continue
		var visible_points := PackedVector2Array()
		for point in segment:
			visible_points.append(_home_curve_visual_point(point))
		if str(HOME_CURVES[_home_curve_index]) != "tan":
			NeonVisuals.path(self, visible_points, color, 2.8, bool(settings.get("low_performance", false)))
			continue
		for i in range(1, visible_points.size()):
			if absf(visible_points[i].y - visible_points[i - 1].y) < minf(size.y * 0.15, 120.0):
				NeonVisuals.line(self, visible_points[i - 1], visible_points[i], color, 2.8, 1.0, bool(settings.get("low_performance", false)))


func _home_curve_aura() -> Color:
	match _home_cosmic_event:
		"black_hole": return Color("#9e73ff")
		"sun": return Color("#ff9138")
		"eclipse": return Color("#65dcff")
		"pulsar": return Color("#8aa5ff")
	return Color("#63d7ff")


func _home_curve_visual_point(point: Vector2) -> Vector2:
	var center := _home_cosmic_center * size
	var delta := point - center
	var distance := delta.length()
	var influence := clampf(1.0 - distance / (minf(size.x, size.y) * 0.44), 0.0, 1.0)
	if influence <= 0.0:
		return point
	var perpendicular := Vector2(-delta.y, delta.x).normalized()
	match _home_cosmic_event:
		"black_hole":
			return point + perpendicular * influence * influence * (30.0 + 12.0 * sin(_home_cosmic_time + distance * 0.016))
		"sun":
			return point + delta.normalized() * influence * 18.0 * sin(_home_cosmic_time * 1.7 + distance * 0.02)
		"eclipse":
			return point + perpendicular * influence * 16.0 * sin(_home_cosmic_time * 0.55)
		"pulsar":
			return point + perpendicular * influence * 23.0 * sin(_home_cosmic_time * 2.3)
	return point


func _process(delta: float) -> void:
	if (_transitioning and not _transition_revealing) or not _home_art or not bool(settings.get("animations", true)) or bool(settings.get("low_performance", false)):
		return
	_home_formula_time += delta
	if _home_formula_time >= 2.4 and not _home_formula_order.is_empty():
		_home_formula_time = 0.0
		if _home_formula_cursor >= _home_formula_order.size():
			_home_formula_order.shuffle()
			_home_formula_cursor = 0
		var body_slot := _home_formula_cursor % _home_formula_bodies.size()
		_home_formula_bodies[body_slot] = _make_home_body(_home_formula_order[_home_formula_cursor])
		_home_formula_cursor += 1
	_home_cosmic_time += delta
	_home_curve_time += delta
	if _home_curve_time >= HOME_CURVE_DURATION:
		_home_curve_time = 0.0
		_home_curve_index = (_home_curve_index + 1) % HOME_CURVES.size()
		_home_curve_forward.clear()
		_home_curve_backward.clear()
	for body_index in range(_home_formula_bodies.size()):
		var body: Dictionary = _home_formula_bodies[body_index]
		body["collision_cooldown"] = maxf(0.0, float(body.get("collision_cooldown", 0.0)) - delta)
		var pos: Vector2 = body["pos"]
		var velocity: Vector2 = body["velocity"]
		var extent: Vector2 = body["extent"]
		pos += velocity * minf(delta, 0.05)
		if pos.x < 6.0 or pos.x + extent.x > size.x - 6.0:
			velocity.x *= -1.0
			pos.x = clampf(pos.x, 6.0, maxf(6.0, size.x - extent.x - 6.0))
		if pos.y < 6.0 or pos.y + extent.y > size.y - 6.0:
			velocity.y *= -1.0
			pos.y = clampf(pos.y, 6.0, maxf(6.0, size.y - extent.y - 6.0))
		body["pos"] = pos
		body["velocity"] = velocity
		body = _apply_home_cosmic_effect(body, delta)
		_home_formula_bodies[body_index] = body
	_resolve_formula_collisions()
	_advance_home_sparks(delta)
	_advance_home_curve(delta)
	queue_redraw()


func _advance_home_curve(delta: float) -> void:
	var name := str(HOME_CURVES[_home_curve_index])
	var scale_px := minf(size.x, size.y) / 24.0
	var x_extent := size.x * 0.5 / scale_px
	var y_extent := size.y * 0.5 / scale_px
	var old_fraction := clampf((_home_curve_time - delta) / HOME_CURVE_DURATION, 0.0, 1.0)
	var new_fraction := clampf(_home_curve_time / HOME_CURVE_DURATION, 0.0, 1.0)
	var old_progress := old_fraction * x_extent
	var new_progress := new_fraction * x_extent
	if name in ["heart", "rose", "lissajous", "spiral", "butterfly"]:
		var angle_range := TAU * (3.0 if name == "spiral" else (12.0 if name == "butterfly" else 1.0))
		var start_angle := old_fraction * angle_range
		var end_angle := minf(angle_range, maxf(start_angle + 0.005, new_fraction * angle_range))
		var curve_points := PackedVector2Array()
		var sample_rate := 38.0 if bool(settings.get("low_performance", false)) else 70.0
		var samples := maxi(2, int((end_angle - start_angle) * sample_rate))
		for j in range(samples + 1):
			var angle := lerpf(start_angle, end_angle, float(j) / samples)
			curve_points.append(_home_parametric_point(name, angle, scale_px))
		if curve_points.size() > 1:
			if _home_curve_forward.is_empty() or _home_curve_forward.back().is_empty():
				_home_curve_forward.append(curve_points)
			else:
				var segment: PackedVector2Array = _home_curve_forward.back()
				segment.append_array(curve_points.slice(1))
				_home_curve_forward[_home_curve_forward.size() - 1] = segment
		return
	var first_x := maxf(0.0, old_progress)
	var last_x := new_progress
	var sample_step := 0.02 if bool(settings.get("low_performance", false)) else 0.012
	var samples_count := maxi(1, int((last_x - first_x) / sample_step))
	for j in range(samples_count + 1):
		var x_value := lerpf(first_x, last_x, float(j) / samples_count)
		var y_value := _home_function_value(name, x_value)
		if is_finite(y_value) and absf(y_value) < y_extent:
			_append_home_curve_point(_home_curve_forward, Vector2(size.x * 0.5 + x_value * scale_px, size.y * 0.5 - y_value * scale_px))
		else:
			_break_home_curve(_home_curve_forward)
		if name != "log":
			var back_y := _home_function_value(name, -x_value)
			if is_finite(back_y) and absf(back_y) < y_extent:
				_append_home_curve_point(_home_curve_backward, Vector2(size.x * 0.5 - x_value * scale_px, size.y * 0.5 - back_y * scale_px))
			else:
				_break_home_curve(_home_curve_backward)
	while _home_curve_forward.size() > 4:
		_home_curve_forward.remove_at(0)
	while _home_curve_backward.size() > 4:
		_home_curve_backward.remove_at(0)


func _append_home_curve_point(segments: Array[PackedVector2Array], point: Vector2) -> void:
	if segments.is_empty() or segments.back().is_empty():
		segments.append(PackedVector2Array())
	var segment: PackedVector2Array = segments.back()
	segment.append(point)
	segments[segments.size() - 1] = segment


func _break_home_curve(segments: Array[PackedVector2Array]) -> void:
	if not segments.is_empty() and not segments.back().is_empty():
		segments.append(PackedVector2Array())


func _home_function_value(name: String, x: float) -> float:
	match name:
		"sin": return sin(x)
		"cos": return cos(x)
		"tan": return tan(x)
		"parabola": return x * x * 0.16
		"cubic": return x * x * x * 0.025
		"sqrt": return sqrt(absf(x)) * 0.62
		"log": return log(maxf(x, 0.035)) * 1.15
		"exp": return exp(x * 0.28) - 1.0
		"gaussian": return 3.2 * exp(-x * x * 0.16) - 0.75
	return 0.0


func _home_parametric_point(name: String, t: float, scale_px: float) -> Vector2:
	var x := 0.0
	var y := 0.0
	match name:
		"heart":
			x = 16.0 * pow(sin(t), 3.0) * 0.48
			y = (13.0 * cos(t) - 5.0 * cos(2.0 * t) - 2.0 * cos(3.0 * t) - cos(4.0 * t)) * 0.48
		"rose":
			var r := 5.5 * cos(4.0 * t)
			x = r * cos(t)
			y = r * sin(t)
		"lissajous":
			x = 6.0 * sin(3.0 * t)
			y = 6.0 * sin(2.0 * t + PI / 2.0)
		"spiral":
			var r := 0.29 * t
			x = r * cos(t)
			y = r * sin(t)
		"butterfly":
			var r := exp(cos(t)) - 2.0 * cos(4.0 * t) + pow(sin(t / 12.0), 5.0)
			x = sin(t) * r * 1.45
			y = cos(t) * r * 1.45
	return Vector2(size.x * 0.5 + x * scale_px, size.y * 0.5 - y * scale_px)


func _home_curve_color() -> Color:
	match str(HOME_CURVES[_home_curve_index]):
		"heart": return Color("#ff6b91")
		"rose": return Color("#c7a6ff")
		"lissajous": return Color("#56d8cc")
		"spiral": return Color("#ffc66d")
		"butterfly": return Color("#ff9b64")
	return Color.WHITE


func _initialize_home_formulas() -> void:
	_home_formula_bodies.clear()
	_home_formula_order = HOME_FORMULAS.duplicate()
	_home_formula_order.shuffle()
	_home_formula_cursor = 0
	_home_formula_time = 0.0
	var formula_limit := 10 if bool(settings.get("low_performance", false)) else HOME_VISIBLE_FORMULAS
	var count := mini(formula_limit, _home_formula_order.size())
	for i in range(count):
		_home_formula_bodies.append(_make_home_body(_home_formula_order[i]))
	_home_formula_cursor = count


func _initialize_home_cosmos() -> void:
	var previous_event := _home_cosmic_event
	_home_cosmic_event = HOME_COSMIC_EVENTS[random.randi_range(0, HOME_COSMIC_EVENTS.size() - 1)]
	if HOME_COSMIC_EVENTS.size() > 1 and _home_cosmic_event == previous_event:
		_home_cosmic_event = HOME_COSMIC_EVENTS[(HOME_COSMIC_EVENTS.find(_home_cosmic_event) + 1) % HOME_COSMIC_EVENTS.size()]
	_home_cosmic_center = Vector2(random.randf_range(0.18, 0.82), random.randf_range(0.18, 0.82))
	_home_cosmic_time = 0.0
	_home_stars.clear()
	_home_nebulae.clear()
	_home_sparks.clear()
	var star_colors := [Color("#ffffff"), Color("#bde8ff"), Color("#ffe3bd"), Color("#d4c5ff")]
	var star_count := 52 if bool(settings.get("low_performance", false)) else (96 if size.x < 900.0 else 150)
	for i in range(star_count):
		_home_stars.append({
			"position": Vector2(random.randf(), random.randf()),
			"radius": random.randf_range(0.55, 2.0),
			"phase": random.randf_range(0.0, TAU),
			"speed": random.randf_range(0.35, 1.6),
			"color": star_colors[random.randi_range(0, star_colors.size() - 1)]
		})
	var cloud_colors := [Color("#633cff"), Color("#008ce0"), Color("#ff3d95"), Color("#15bfa7")]
	var cloud_count := 2 if bool(settings.get("low_performance", false)) else 5
	for i in range(cloud_count):
		_home_nebulae.append({
			"position": Vector2(random.randf(), random.randf()),
			"radius": random.randf_range(0.17, 0.34),
			"color": cloud_colors[random.randi_range(0, cloud_colors.size() - 1)]
		})


func _make_home_body(formula: Dictionary) -> Dictionary:
	var kind := str(formula.get("kind", "text"))
	var text := str(formula.get("text", "∫ " + str(formula.get("integrand", "")) + " " + str(formula.get("result", ""))))
	var subject := str(formula["subject"])
	var font_size := random.randi_range(20, 25)
	if text.length() > 25:
		font_size = random.randi_range(16, 20)
	var extent: Vector2
	if kind in ["integral", "definite_integral"]:
		var symbol_width := formula_font.get_string_size("∫", HORIZONTAL_ALIGNMENT_LEFT, -1, int(font_size * 1.58)).x
		var main_text := str(formula["integrand"]) + " " + str(formula["result"])
		extent = Vector2(symbol_width + formula_font.get_string_size(main_text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x + 10.0, font_size * 2.45)
	else:
		extent = formula_font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size) + Vector2(6, font_size + 8)
	var viewport_size := get_viewport_rect().size
	var pos := _home_random_formula_position(extent, viewport_size)
	var velocity := Vector2(random.randf_range(19.0, 36.0) * (-1.0 if random.randf() < 0.5 else 1.0), random.randf_range(16.0, 31.0) * (-1.0 if random.randf() < 0.5 else 1.0))
	var body := {"text": text, "kind": kind, "pos": pos, "velocity": velocity, "extent": extent, "font_size": font_size, "color": _home_subject_color(subject), "subject": subject, "collision_cooldown": 0.0, "burn": 0.0}
	for key in ["integrand", "result", "upper", "lower"]:
		if formula.has(key):
			body[key] = formula[key]
	return body


func _home_random_formula_position(extent: Vector2, viewport_size: Vector2) -> Vector2:
	return Vector2(
		random.randf_range(8.0, maxf(8.0, viewport_size.x - extent.x - 8.0)),
		random.randf_range(8.0, maxf(8.0, viewport_size.y - extent.y - 8.0))
	)


func _home_subject_color(subject: String) -> Color:
	match subject:
		"physics": return Color("#35c8ff", 0.98)
		"chemistry": return Color("#75ff4c", 0.98)
		"computing": return Color("#ff65d4", 0.98)
	return Color("#fff0a0", 0.98)


func _random_home_formula(excluding: String) -> Dictionary:
	for attempt in range(8):
		var formula: Dictionary = HOME_FORMULAS[random.randi_range(0, HOME_FORMULAS.size() - 1)]
		var candidate_text := str(formula.get("text", "∫ " + str(formula.get("integrand", "")) + " " + str(formula.get("result", ""))))
		if candidate_text != excluding:
			return formula
	return HOME_FORMULAS[random.randi_range(0, HOME_FORMULAS.size() - 1)]


func _recompose_home_body(body: Dictionary, respawn: bool) -> Dictionary:
	var replacement := _make_home_body(_random_home_formula(str(body["text"])))
	var old_position: Vector2 = body["pos"]
	var old_extent: Vector2 = body["extent"]
	if respawn:
		replacement["pos"] = _home_random_formula_position(replacement["extent"], size)
		for attempt in range(10):
			var center: Vector2 = replacement["pos"] + replacement["extent"] * 0.5
			var cosmic_center: Vector2 = _home_cosmic_center * size
			var minimum_distance := minf(size.x, size.y) * (0.26 if _home_cosmic_event == "black_hole" else 0.2)
			if center.distance_to(cosmic_center) >= minimum_distance:
				break
			replacement["pos"] = _home_random_formula_position(replacement["extent"], size)
		if replacement["pos"].distance_to(_home_cosmic_center * size) < minf(size.x, size.y) * 0.12:
			var left_side := _home_cosmic_center.x > 0.5
			replacement["pos"].x = 10.0 if left_side else maxf(10.0, size.x - replacement["extent"].x - 10.0)
	else:
		replacement["pos"] = old_position + (old_extent - replacement["extent"]) * 0.5
		replacement["pos"].x = clampf(replacement["pos"].x, 6.0, maxf(6.0, size.x - replacement["extent"].x - 6.0))
		replacement["pos"].y = clampf(replacement["pos"].y, 6.0, maxf(6.0, size.y - replacement["extent"].y - 6.0))
	var velocity: Vector2 = body["velocity"]
	if velocity.length_squared() > 0.0:
		replacement["velocity"] = velocity.rotated(random.randf_range(-0.55, 0.55)).normalized() * random.randf_range(23.0, 42.0)
	replacement["collision_cooldown"] = 0.8
	return replacement


func _apply_home_cosmic_effect(body: Dictionary, delta: float) -> Dictionary:
	var position: Vector2 = body["pos"] + body["extent"] * 0.5
	var center := _home_cosmic_center * size
	var distance := position.distance_to(center)
	var cosmic_scale := minf(size.x, size.y)
	if _home_cosmic_event == "black_hole":
		var radius := cosmic_scale * 0.48
		if distance < 38.0:
			return _recompose_home_body(body, true)
		if distance < radius:
			var influence := 1.0 - distance / radius
			var velocity: Vector2 = body["velocity"]
			velocity += (center - position).normalized() * 250.0 * influence * influence * delta
			if velocity.length() > 94.0:
				velocity = velocity.normalized() * 94.0
			body["velocity"] = velocity
	elif _home_cosmic_event in ["sun", "eclipse"]:
		var radius := cosmic_scale * (0.29 if _home_cosmic_event == "sun" else 0.18)
		var burn := float(body.get("burn", 0.0))
		if distance < radius:
			var heat := 1.0 - distance / radius
			burn += delta * (0.8 + heat * 0.8)
			if _home_cosmic_event == "sun" and random.randf() < 0.28:
				var body_position: Vector2 = body["pos"]
				var body_extent: Vector2 = body["extent"]
				_spawn_home_spark(body_position + Vector2(random.randf_range(0.0, body_extent.x), random.randf_range(0.0, body_extent.y)))
			if burn >= 1.0:
				return _recompose_home_body(body, true)
		else:
			burn = maxf(0.0, burn - delta * 0.72)
		body["burn"] = burn
	elif _home_cosmic_event == "pulsar" and distance < cosmic_scale * 0.3:
		var pulse := pow(maxf(0.0, sin(_home_cosmic_time * 2.3)), 10.0)
		var velocity: Vector2 = body["velocity"]
		velocity += Vector2(-(position - center).y, (position - center).x).normalized() * pulse * 180.0 * delta
		body["velocity"] = velocity
	return body


func _spawn_home_spark(position: Vector2) -> void:
	var spark_limit := 24 if bool(settings.get("low_performance", false)) else 72
	if _home_sparks.size() >= spark_limit:
		return
	_home_sparks.append({
		"position": position,
		"velocity": Vector2(random.randf_range(-16.0, 16.0), random.randf_range(-28.0, -8.0)),
		"life": 0.0,
		"duration": random.randf_range(0.28, 0.7),
		"color": Color("#ffb750") if random.randf() < 0.5 else Color("#fff0a2")
	})


func _advance_home_sparks(delta: float) -> void:
	for index in range(_home_sparks.size() - 1, -1, -1):
		var spark: Dictionary = _home_sparks[index]
		spark["life"] = float(spark["life"]) + delta
		if float(spark["life"]) >= float(spark["duration"]):
			_home_sparks.remove_at(index)
			continue
		spark["position"] = Vector2(spark["position"]) + Vector2(spark["velocity"]) * delta
		spark["velocity"] = Vector2(spark["velocity"]) + Vector2(0.0, 18.0 * delta)
		_home_sparks[index] = spark


func _resolve_formula_collisions() -> void:
	for i in range(_home_formula_bodies.size()):
		for j in range(i + 1, _home_formula_bodies.size()):
			var a: Dictionary = _home_formula_bodies[i]
			var b: Dictionary = _home_formula_bodies[j]
			var rect_a := Rect2(a["pos"], a["extent"])
			var rect_b := Rect2(b["pos"], b["extent"])
			if not rect_a.intersects(rect_b):
				continue
			var velocity_a: Vector2 = a["velocity"]
			var velocity_b: Vector2 = b["velocity"]
			var overlap := rect_a.intersection(rect_b).size
			if overlap.x < overlap.y:
				velocity_a.x = -velocity_a.x
				velocity_b.x = -velocity_b.x
				var push_x := overlap.x * 0.5 + 1.0
				a["pos"] = Vector2(a["pos"].x - push_x, a["pos"].y)
				b["pos"] = Vector2(b["pos"].x + push_x, b["pos"].y)
			else:
				velocity_a.y = -velocity_a.y
				velocity_b.y = -velocity_b.y
				var push_y := overlap.y * 0.5 + 1.0
				a["pos"] = Vector2(a["pos"].x, a["pos"].y - push_y)
				b["pos"] = Vector2(b["pos"].x, b["pos"].y + push_y)
			a["velocity"] = velocity_a
			b["velocity"] = velocity_b
			if float(a.get("collision_cooldown", 0.0)) <= 0.0 and float(b.get("collision_cooldown", 0.0)) <= 0.0:
				a = _recompose_home_body(a, false)
				b = _recompose_home_body(b, false)
			_home_formula_bodies[i] = a
			_home_formula_bodies[j] = b


func _use_neutral_theme() -> void:
	_visual_program_id = ""
	_visual_mention_id = ""
	_current_theme = NEUTRAL_THEME.duplicate()
	_sync_ambient()
	RenderingServer.set_default_clear_color(NEUTRAL_THEME["bg"])
	queue_redraw()


func _use_menu_theme() -> void:
	_visual_program_id = ""
	_visual_mention_id = ""
	_current_theme = NEON_THEME.duplicate()
	match _home_cosmic_event:
		"sun": _current_theme["accent"] = Color("#ffae48")
		"black_hole": _current_theme["accent"] = Color("#b78aff")
		"eclipse": _current_theme["accent"] = Color("#43eaff")
		"pulsar": _current_theme["accent"] = Color("#91a9ff")
		_: _current_theme["accent"] = Color("#ff67d8")
	_sync_ambient()
	RenderingServer.set_default_clear_color(NEON_THEME["bg"])
	queue_redraw()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		queue_redraw()
	elif what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		Engine.max_fps = 10
	elif what == NOTIFICATION_APPLICATION_FOCUS_IN:
		Engine.max_fps = 30 if bool(settings.get("low_performance", false)) else 60
	elif what == NOTIFICATION_WM_CLOSE_REQUEST:
		_exit_game()


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F10 and not current_profile.is_empty():
		_show_simulation_console()
		get_viewport().set_input_as_handled()
		return
	if is_instance_valid(simulation_console) and simulation_console.visible and event.is_action_pressed("ui_cancel"):
		_close_simulation_console()
		get_viewport().set_input_as_handled()
		return
	if _transitioning:
		return
	if event is InputEventKey and event.pressed and not event.echo and _keyboard_page:
		if _handle_page_key(event):
			get_viewport().set_input_as_handled()
			return
	if event.is_action_pressed("ui_cancel") and _active_back.is_valid():
		if _menu_backdrop_active:
			_transition_to(_active_back)
		else:
			_active_back.call()
		get_viewport().set_input_as_handled()


func _bind_page_key(key: Key, action: Callable) -> void:
	_page_keys[key] = action


func _handle_page_key(event: InputEventKey) -> bool:
	if event.alt_pressed or event.ctrl_pressed or event.meta_pressed:
		return false
	var focused := get_viewport().gui_get_focus_owner()
	if focused is LineEdit or focused is TextEdit or _has_gameplay_overlay():
		return false
	var key := event.keycode if event.keycode != 0 else event.physical_keycode
	if _page_keys.has(key) and (key != KEY_TAB or not event.shift_pressed):
		var action: Callable = _page_keys[key]
		action.call_deferred()
		return true
	if is_instance_valid(_keyboard_pager) and key in [KEY_PAGEUP, KEY_PAGEDOWN]:
		_keyboard_pager.change_page(-1 if key == KEY_PAGEUP else 1)
		if focused != null and not _keyboard_pager.on_page(focused):
			focused.release_focus()
		return true
	if not is_instance_valid(_keyboard_content) or (focused != null and focused.has_meta("gameplay_surface")):
		return false
	if key not in [KEY_UP, KEY_DOWN, KEY_ENTER, KEY_KP_ENTER]:
		return false
	var choices: Array[Control] = []
	for item in _keyboard_content.find_children("*", "Control", true, false):
		if item is Control and item.is_visible_in_tree() and item.focus_mode == Control.FOCUS_ALL:
			if item is BaseButton and item.disabled:
				continue
			choices.append(item)
	var index := choices.find(focused)
	if index < 0 and is_instance_valid(_keyboard_pager):
		var visible_choices: Array[Control] = []
		for choice in choices:
			if _keyboard_pager.on_page(choice):
				visible_choices.append(choice)
		choices = visible_choices
	if choices.is_empty():
		return false
	if key in [KEY_ENTER, KEY_KP_ENTER]:
		if index >= 0 or focused != null:
			return false
		choices[0].grab_focus()
		return true
	var next := (choices.size() - 1 if key == KEY_UP else 0) if index < 0 else clampi(index + (-1 if key == KEY_UP else 1), 0, choices.size() - 1)
	choices[next].grab_focus()
	return true


func _has_gameplay_overlay() -> bool:
	for child in get_children():
		if child.has_meta("gameplay_overlay") and not child.is_queued_for_deletion():
			return true
	return false


func _key_hint(parent: Control, text: String, centered: bool = false) -> Label:
	var hint := _label(text, 14, _current_theme.get("highlight", _current_theme.get("accent", INK)), centered)
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(hint)
	return hint


func _setup_theme() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	formula_font = NeonVisuals.PIXEL_FONT
	var game_theme := Theme.new()
	var pixel_font: FontFile = NeonVisuals.PIXEL_FONT
	pixel_font.fallbacks = [ThemeDB.fallback_font]
	game_theme.default_font = pixel_font
	game_theme.default_font_size = 18
	game_theme.set_font("font", "Button", NeonVisuals.PIXEL_FONT)
	game_theme.set_stylebox("panel", "PopupPanel", NeonVisuals.panel(NEON_THEME))
	game_theme.set_stylebox("panel", "AcceptDialog", NeonVisuals.panel(NEON_THEME))
	game_theme.set_stylebox("normal", "Button", NeonVisuals.button(NEON_THEME, false, "normal"))
	game_theme.set_stylebox("hover", "Button", NeonVisuals.button(NEON_THEME, false, "hover"))
	game_theme.set_stylebox("pressed", "Button", NeonVisuals.button(NEON_THEME, false, "pressed"))
	theme = game_theme
	_effects = FractureAnimator.new()
	_effects.name = "FractureEffects"
	add_child(_effects)
	_effects.configure(bool(settings["animations"]), bool(settings.get("low_performance", false)))


func _apply_image_settings() -> void:
	var viewport := get_viewport()
	if viewport:
		viewport.msaa_2d = Viewport.MSAA_4X if bool(settings["antialiasing"]) else Viewport.MSAA_DISABLED
	Engine.max_fps = 30 if bool(settings.get("low_performance", false)) else 60
	RenderingServer.set_default_clear_color(_current_theme.get("bg", PAPER))


func _load_settings() -> void:
	var config := ConfigFile.new()
	if config.load("user://settings.cfg") == OK:
		settings["fullscreen"] = config.get_value("game", "fullscreen", false)
		settings["animations"] = config.get_value("game", "animations", true)
		settings["font_scale"] = config.get_value("game", "font_scale", 1.2)
		settings["antialiasing"] = config.get_value("game", "antialiasing", false)
		settings["low_performance"] = config.get_value("game", "low_performance", false)


func _save_settings() -> void:
	var config := ConfigFile.new()
	for setting in settings:
		config.set_value("game", setting, settings[setting])
	config.save("user://settings.cfg")


func _load_global_profile() -> void:
	var loaded := global_store.load_profile()
	global_profile = loaded["profile"]
	_global_profile_notice = loaded["message"]
	var changed := Achievements.ensure_profile(global_profile)
	for slot in range(1, SAVE_COUNT + 1):
		var saved := _read_save(slot, "solo")
		if not saved.is_empty():
			changed = Achievements.evaluate(global_profile, saved) or changed
	if changed:
		_save_global_profile()


func _append_global_achievement(title: String) -> bool:
	return Achievements.record_title(global_profile, title)


func _award_title_once(title: String) -> void:
	if _append_global_achievement(title):
		_save_global_profile()


func _record_completed_subject(program_id: String, mention_id: String, sigla: String, persist: bool = true) -> bool:
	var changed := Achievements.ensure_profile(global_profile)
	var key := "%s:%s:%s" % [program_id, mention_id, sigla]
	if not global_profile["completed_subjects"].has(key):
		global_profile["completed_subjects"].append(key)
		changed = true
	changed = Achievements.evaluate(global_profile) or changed
	if persist and changed:
		_save_global_profile()
	return changed


func _record_completed_career(program_id: String, career_title: String, persist: bool = true) -> bool:
	var changed := Achievements.ensure_profile(global_profile)
	if not global_profile["completed_programs"].has(program_id):
		global_profile["completed_programs"].append(program_id)
		changed = true
	changed = _append_global_achievement("Título: " + career_title) or changed
	changed = Achievements.evaluate(global_profile) or changed
	if persist and changed:
		_save_global_profile()
	return changed


func _save_global_profile() -> void:
	var result := global_store.save_profile(global_profile)
	if result != OK:
		var message := "No se pudieron guardar los logros globales: " + error_string(result)
		if not _global_profile_notice.contains(message):
			_global_profile_notice += ("\n" if not _global_profile_notice.is_empty() else "") + message
			if is_node_ready():
				_show_storage_notice(message)


func _show_storage_notice(message: String) -> void:
	var dialog := AcceptDialog.new()
	dialog.name = "StorageNotice"
	dialog.title = "Aviso de guardado"
	dialog.dialog_text = message
	dialog.confirmed.connect(dialog.queue_free)
	dialog.canceled.connect(dialog.queue_free)
	add_child(dialog)
	dialog.popup_centered(Vector2i(560, 180))


func _show_global_achievements(back: Callable = Callable(), _menu_backdrop: bool = true) -> void:
	_refresh_global_achievements()
	if not back.is_valid():
		back = Callable(self, "_show_main")
	_use_neutral_theme()
	var content := _make_page("Logros globales", "Consulta todos los logros públicos. Los ocultos se revelan cuando los consigues.", back, false)
	var catalog := Achievements.presentation(global_profile)
	content.add_child(_label("%d / %d logros públicos desbloqueados" % [int(catalog["public_unlocked"]), catalog["public"].size()], 17, _current_theme.get("accent", GREEN)))
	content.add_child(_label("Los logros se conservan entre partidas y al borrar un recorrido.", 14, _current_theme.get("sub", INK)))
	for item in catalog["public"]:
		_achievement_card(content, item)
	content.add_child(_label("Logros ocultos · %d / %d descubiertos" % [catalog["secrets"].size(), int(catalog["hidden_total"])], 21, _current_theme.get("accent", GREEN)))
	if catalog["secrets"].size() < int(catalog["hidden_total"]):
		content.add_child(_label("Todavía quedan secretos por descubrir durante tus recorridos.", 15, _current_theme.get("sub", INK)))
	for item in catalog["secrets"]:
		_achievement_card(content, item)
	if not catalog["legacy"].is_empty():
		content.add_child(_label("Logros de recorridos anteriores", 21, _current_theme.get("accent", GREEN)))
		for title in catalog["legacy"]:
			var card := _card(content)
			card.add_child(_label("✦ " + str(title), 16, _current_theme.get("text", INK)))


func _make_page(title: String, subtitle: String, back: Callable = Callable(), menu_backdrop: bool = false, campus_navigation: bool = true, use_pager: bool = true, keyboard_play: bool = false) -> VBoxContainer:
	_reading_page = not menu_backdrop and title not in ["Tu malla y sus conexiones", "Explora el plan de estudios", "Grafo de la historia", "Explorar FNI", "Mapa del campus", "Billar", "Ping-pong", "Ajedrez", "Monopolio · Ruta del campus", "Demostración automática"]
	_keyboard_page = not menu_backdrop and (keyboard_play or (not current_profile.is_empty() and simulation != null and title not in ["Crea tu recorrido", "Menciones y enfoques"]))
	_page_keys.clear()
	_keyboard_content = null
	_keyboard_pager = null
	if not current_profile.is_empty() and simulation != null and not menu_backdrop:
		_apply_career_theme(str(current_profile["program_id"]), str(current_profile["mention_id"]))
	if menu_backdrop:
		_activate_menu_backdrop()
	else:
		_menu_backdrop_active = false
		_home_art = false
		set_process(false)
	_active_back = back
	_sync_ambient()
	for child in get_children():
		if child == _transition_overlay or child == _ambient or child == _effects:
			continue
		remove_child(child)
		child.queue_free()
	var margin := MarginContainer.new()
	margin.name = "PageMargin"
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(margin)
	_effects.clear()
	_page_style = _home_panel_style()
	_effects.register(self, _page_style)
	var graph_workspace := title in ["Tu malla y sus conexiones", "Explora el plan de estudios", "Grafo de la historia", "Explorar FNI", "Mapa del campus", "Plano aportado"]
	var game_workspace := title in ["Billar", "Ping-pong", "Ajedrez", "Monopolio · Ruta del campus"]
	var maximum_width := 1100.0 if graph_workspace or game_workspace else 880.0
	if title in ["Jugar", "Simular", "Opciones del juego", "Partidas de estudiante", "Crea tu recorrido", "Menciones y enfoques", "Explora la FNI"]:
		maximum_width = 720.0
	_page_width = maximum_width
	var resize_page := func() -> void:
		var side := 12 if title in ["Explorar FNI", "Mapa del campus"] else maxi(24, int((size.x - maximum_width) * 0.5))
		margin.add_theme_constant_override("margin_left", side)
		margin.add_theme_constant_override("margin_right", side)
	resized.connect(resize_page)
	margin.tree_exiting.connect(func() -> void:
		if resized.is_connected(resize_page):
			resized.disconnect(resize_page))
	resize_page.call()
	for edge in ["top", "bottom"]:
		margin.add_theme_constant_override("margin_" + edge, 16)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 8)
	margin.add_child(layout)
	if not current_profile.is_empty() and simulation != null and (not menu_backdrop or title in ["Jugar", "Simular"]):
		var program_name := "Sistemas" if current_profile["program_id"] == "sistemas" else "Informática"
		var identity := _label("PARTIDA %d · %s · %s · Periodo %d" % [active_slot, str(current_profile.get("player_name", "Estudiante")).left(40), program_name, int(simulation.state["term"])], 13, _current_theme.get("neon", Color.WHITE))
		identity.name = "PlayerIdentity"
		identity.tooltip_text = str(current_profile.get("player_name", "")) + " · " + str(current_profile.get("mention_name", ""))
		layout.add_child(identity)
	if not title.is_empty() and title not in ["Jugar", "Explorar FNI"]:
		layout.add_child(_label(title, 28, _current_theme.get("text", INK), title in ["Jugar", "Simular", "Opciones del juego"]))
	if not subtitle.is_empty() and not graph_workspace and not game_workspace:
		layout.add_child(_label(subtitle, 13, _current_theme.get("sub", INK), title in ["Jugar", "Simular", "Opciones del juego"]))
	if not current_profile.is_empty() and simulation != null and not menu_backdrop and not graph_workspace and campus_navigation:
		_add_campus_navigation(layout)
	var content: VBoxContainer
	if use_pager:
		var pager := PagedView.new()
		layout.add_child(pager)
		pager.configure(self, _keyboard_page)
		if _keyboard_page:
			_keyboard_pager = pager
		content = pager.content
	else:
		content = VBoxContainer.new()
		content.name = "PageContent"
		content.add_theme_constant_override("separation", 10)
		content.size_flags_vertical = Control.SIZE_EXPAND_FILL
		layout.add_child(content)
	if _keyboard_page:
		_keyboard_content = content
	if back.is_valid():
		var footer := HBoxContainer.new()
		layout.add_child(footer)
		var back_label := "Guardar y salir" if back == Callable(self, "_return_to_menu") else "Atrás"
		if _keyboard_page:
			if graph_workspace or game_workspace:
				var label := "Pausa" if title == "Explorar FNI" else back_label
				_key_hint(footer, "[Esc] " + label)
			else:
				_key_hint(footer, "[↑/↓] Seleccionar   [Enter] Confirmar   [Esc] " + back_label)
		else:
			var action := Callable(self, "_transition_to").bind(back) if menu_backdrop else back
			var button := _add_button(footer, "← " + back_label if back_label == "Atrás" else back_label, action, false, 42)
			button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		if not _save_feedback.is_empty() and not current_profile.is_empty():
			footer.add_child(_label(_save_feedback, 13, _current_theme.get("sub", INK)))
	if bool(settings["animations"]):
		margin.modulate.a = 0.0
		margin.create_tween().tween_property(margin, "modulate:a", 1.0, 0.14)
	return content


func _campus() -> RefCounted:
	if campus_ui == null:
		campus_ui = CampusUI.new(self)
	return campus_ui


func _show_campus_section(section: String) -> void:
	if simulation == null:
		_show_solo_slots()
		return
	_campus_section = section
	if section == "exploracion":
		_show_exploration()
		return
	if section == "malla":
		_show_curriculum_graph(str(current_profile["program_id"]), true)
	else:
		_campus().render(section)


func _add_campus_navigation(parent: Control) -> void:
	var navigation := HBoxContainer.new()
	navigation.name = "CampusNavigation"
	navigation.add_theme_constant_override("separation", UIDesign.SPACE)
	parent.add_child(navigation)
	var sections := ["resumen", "materias", "malla", "exploracion"]
	var captions := ["F2 · Mi campus", "F3 · Materias", "F4 · Malla", "F5 · Recorrido"]
	var icons := ["student", "book", "graph", "map"]
	for index in sections.size():
		var selected: bool = _campus_section == sections[index]
		var tab := _add_button(navigation, captions[index], _show_campus_section.bind(sections[index]), selected, 40)
		tab.name = "CampusTab_" + sections[index]
		tab.icon = UIIcons.icon(icons[index])
		tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tab.custom_minimum_size.x = 0
		tab.add_theme_font_size_override("font_size", ui_font_size(14))
		tab.set_meta("selected", selected)
		if selected:
			var style := StyleBoxFlat.new()
			style.bg_color = _current_theme.get("fill", UIDesign.PANEL)
			style.border_color = _current_theme.get("highlight", Color.WHITE)
			style.border_width_bottom = 3
			style.content_margin_left = 12
			style.content_margin_right = 12
			style.content_margin_top = 6
			style.content_margin_bottom = 6
			tab.add_theme_stylebox_override("normal", style)
	_bind_page_key(KEY_F2, _show_campus_section.bind("resumen"))
	_bind_page_key(KEY_F3, _show_campus_section.bind("materias"))
	_bind_page_key(KEY_F4, _show_campus_section.bind("malla"))
	_bind_page_key(KEY_F5, _show_campus_section.bind("exploracion"))


func _adaptive_grid(parent: Control, minimum_width: float = 360.0, maximum_columns: int = 3) -> GridContainer:
	var grid := GridContainer.new()
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 14)
	parent.add_child(grid)
	var update := func() -> void:
		grid.columns = clampi(floori((grid.size.x + 14.0) / (minimum_width * float(settings["font_scale"]) + 14.0)), 1, maximum_columns)
	grid.resized.connect(update)
	update.call_deferred()
	return grid


func _focus_control(reference: WeakRef) -> void:
	var control = reference.get_ref()
	if is_instance_valid(control) and control.is_inside_tree() and control.is_visible_in_tree():
		control.grab_focus()


func _label(text: String, font_size: int = 18, color: Color = INK, centered: bool = false) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_override("font", NeonVisuals.PIXEL_FONT)
	label.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if _current_theme.is_empty():
		_current_theme = Catalog.THEME.get("sistemas", {})
	var tcolor = color
	if color == INK:
		tcolor = _current_theme.get("text", INK)
	label.add_theme_color_override("font_color", tcolor)
	label.add_theme_font_size_override("font_size", ui_font_size(font_size))
	label.add_theme_constant_override("line_spacing", 3)
	if _menu_backdrop_active:
		label.add_theme_color_override("font_outline_color", Color(_current_theme.get("accent", NEON_THEME["accent"]), 0.38))
		label.add_theme_constant_override("outline_size", 1)
	if _current_theme.has("neon") and font_size >= 20:
		label.add_theme_color_override("font_shadow_color", Color(_current_theme["neon"], 0.5))
		label.add_theme_constant_override("shadow_outline_size", 0)
		label.add_theme_constant_override("shadow_offset_x", 2)
		label.add_theme_constant_override("shadow_offset_y", 2)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if centered:
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return label


func ui_font_size(level: Variant = "cuerpo") -> int:
	return UIDesign.font_size(level, float(settings["font_scale"]))


func _add_button(parent: Control, text: String, action: Callable, accent: bool = true, height: int = 56) -> Button:
	var button := Button.new()
	button.text = text
	button.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	button.add_theme_constant_override("icon_max_width", 16)
	button.expand_icon = true
	button.add_theme_constant_override("h_separation", UIDesign.SPACE)
	button.custom_minimum_size = Vector2(0, height)
	button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.custom_minimum_size.x = clampf(NeonVisuals.PIXEL_FONT.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, ui_font_size("cuerpo")).x + 60, 112, 420)
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.add_theme_font_size_override("font_size", ui_font_size("cuerpo"))
	if accent:
		button.add_theme_color_override("font_color", _current_theme.get("text", Color("#fbf8ee")))
		button.add_theme_color_override("font_hover_color", Color("#ffffff"))
		button.add_theme_color_override("font_pressed_color", Color("#f0f0f0"))
		button.add_theme_color_override("font_focus_color", Color("#ffffff"))
		button.add_theme_color_override("font_disabled_color", Color("#b0b0b0"))
	else:
		button.add_theme_color_override("font_color", _current_theme.get("text", INK))
		button.add_theme_color_override("font_hover_color", _current_theme.get("accent", GREEN))
		button.add_theme_color_override("font_pressed_color", _current_theme.get("accent", GREEN))
		button.add_theme_color_override("font_focus_color", _current_theme.get("accent", GREEN))
		button.add_theme_color_override("font_disabled_color", Color("#9c9688"))
	if _current_theme.has("neon"):
		button.add_theme_color_override("font_shadow_color", Color(_current_theme["neon"], 0.4))
		button.add_theme_constant_override("shadow_outline_size", 0)
	button.add_theme_stylebox_override("normal", _button_style(accent, "normal"))
	button.add_theme_stylebox_override("hover", _button_style(accent, "hover"))
	button.add_theme_stylebox_override("pressed", _button_style(accent, "pressed"))
	button.add_theme_stylebox_override("disabled", _button_style(accent, "disabled"))
	button.add_theme_stylebox_override("focus", _focus_style())
	button.icon = UIIcons.icon(UIIcons.action_icon(text))
	button.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
	if _keyboard_page:
		_style_keyboard_choice(button, accent)
	if text.to_lower().begins_with("cancelar"):
		button.set_meta("role", "danger")
		for state in ["normal", "hover", "pressed"]:
			var danger := _button_style(false, state)
			danger.border_color = UIDesign.DANGER
			button.add_theme_stylebox_override(state, danger)
		button.add_theme_color_override("font_color", Color("#ffb7a9"))
	if action.is_valid():
		button.pressed.connect(action)
	parent.add_child(button)
	return button


func _style_keyboard_choice(choice: Button, emphasis: bool = false) -> void:
	choice.alignment = HORIZONTAL_ALIGNMENT_LEFT
	choice.custom_minimum_size.y = clampf(choice.custom_minimum_size.y, 40, 48)
	for state in ["normal", "hover", "pressed", "disabled"]:
		var style := _button_style(emphasis, state)
		style.shadow_size = 0
		choice.add_theme_stylebox_override(state, style)
	choice.add_theme_stylebox_override("focus", _focus_style())
	choice.add_theme_color_override("font_color", _current_theme.get("text", INK))
	choice.add_theme_color_override("font_focus_color", Color.WHITE)
	choice.add_theme_constant_override("outline_size", 0)


func _add_menu_button(parent: Control, text: String, action: Callable, accent: bool = true, height: int = 48) -> Button:
	return _add_button(parent, text, Callable(self, "_transition_to").bind(action), accent, height)


func _style_menu_tabs(tabs: TabContainer) -> void:
	tabs.tab_alignment = TabBar.ALIGNMENT_CENTER
	tabs.add_theme_stylebox_override("tab_selected", _button_style(true, "normal"))
	tabs.add_theme_stylebox_override("tab_unselected", _button_style(false, "normal"))
	tabs.add_theme_stylebox_override("tab_hovered", _button_style(true, "hover"))
	tabs.add_theme_font_size_override("font_size", roundi(15 * float(settings["font_scale"])))


func _style_menu_action(button: Button, primary: bool, width: float, translucent: bool = false) -> void:
	button.icon = null
	button.custom_minimum_size.x = width
	button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	button.autowrap_mode = TextServer.AUTOWRAP_OFF
	var font_size := roundi(17 * float(settings["font_scale"]))
	button.add_theme_font_size_override("font_size", font_size)
	for state in ["normal", "hover", "pressed", "disabled"]:
		var style := PixelStyle.new()
		style.translucent = translucent
		style.bg_color = Color("#173d57") if primary else Color("#102533")
		style.border_color = Color("#72ddea") if primary else Color("#7a9bab")
		if state == "hover":
			style.bg_color = Color("#2d5266")
			style.border_color = Color("#ffd394")
		elif state == "pressed":
			style.bg_color = Color("#0d2330")
			style.border_color = Color("#fff1cb")
		elif state == "disabled":
			style.border_color = Color("#4b5c68")
		style.bg_color.a = (0.66 if state == "normal" else 0.73) if translucent else 1.0
		style.border_width = 3 if state == "hover" or state == "pressed" else 2
		style.raised = true
		style.pressed = state == "pressed"
		style.shadow_size = 0
		button.add_theme_stylebox_override(state, style)
	var focus := _focus_style()
	focus.border_color = Color("#fff1cb")
	button.add_theme_stylebox_override("focus", focus)
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		button.add_theme_color_override(state, Color("#f6fcff"))
	button.add_theme_color_override("font_outline_color", Color.BLACK)
	button.add_theme_constant_override("outline_size", 2)


func _button_style(accent: bool, state: String) -> PixelStyle:
	return NeonVisuals.button(_current_theme, accent, state, bool(settings.get("low_performance", false)))


func _focus_style() -> PixelStyle:
	var style := PixelStyle.new()
	style.draw_center = false
	style.border_color = _current_theme.get("core", Color.WHITE)
	style.shadow_size = 0
	return style


func _card(parent: Control, tinted: bool = false) -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var style := _card_style(tinted)
	panel.add_theme_stylebox_override("panel", style)
	parent.add_child(panel)
	_effects.register(panel, style)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 7)
	panel.add_child(box)
	return box


func _card_style(tinted: bool) -> PixelStyle:
	var style := NeonVisuals.panel(_current_theme, tinted, bool(settings.get("low_performance", false)))
	if _reading_page:
		style.fractured = false
		style.bg_color = UIDesign.PANEL.lightened(0.025) if tinted else UIDesign.PANEL
		style.shadow_size = 0
	return style


func _input_style(focused: bool) -> PixelStyle:
	var style := NeonVisuals.panel(_current_theme, focused, bool(settings.get("low_performance", false)))
	style.bg_color = _current_theme.get("bg", Color("#050713"))
	style.fractured = false
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	return style


func _style_input(field: LineEdit) -> void:
	field.add_theme_stylebox_override("normal", _input_style(false))
	field.add_theme_stylebox_override("focus", _input_style(true))
	field.add_theme_color_override("font_color", _current_theme.get("text", Color("#edf8ff")))
	field.add_theme_color_override("font_placeholder_color", _current_theme.get("sub", Color("#b3cde6")))
	field.add_theme_color_override("caret_color", _current_theme.get("neon", Color("#39bcff")))
	field.add_theme_color_override("selection_color", Color(_current_theme.get("accent", Color("#338aff")), 0.5))
	field.add_theme_font_size_override("font_size", int(round(18 * float(settings["font_scale"]))))


func _style_select(field: Control) -> void:
	field.add_theme_stylebox_override("normal", _input_style(false))
	field.add_theme_stylebox_override("focus", _input_style(true))
	field.add_theme_color_override("font_color", _current_theme.get("text", Color("#edf8ff")))
	field.add_theme_color_override("font_hover_color", _current_theme.get("core", Color.WHITE))
	if field.has_method("configure"):
		field.add_theme_stylebox_override("hover", _button_style(false, "hover"))
		field.add_theme_stylebox_override("pressed", _button_style(false, "pressed"))
		field.configure(self)
		field.tooltip_text = "Elegir mediante botones o buscar una opción"


func _apply_career_theme(program_id: String, mention_id: String = "") -> void:
	_visual_program_id = program_id
	_visual_mention_id = mention_id
	_current_theme = NeonVisuals.career(program_id, mention_id)
	_sync_ambient()
	RenderingServer.set_default_clear_color(_current_theme["bg"])
	queue_redraw()


func _add_compact_list(parent: Control) -> VBoxContainer:
	var rows := VBoxContainer.new()
	rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rows.add_theme_constant_override("separation", 11)
	rows.size_flags_vertical = Control.SIZE_EXPAND_FILL
	parent.add_child(rows)
	return rows


func _show_main() -> void:
	_keyboard_page = false
	_page_keys.clear()
	_keyboard_content = null
	_keyboard_pager = null
	_active_back = Callable()
	_effects.clear()
	_page_style = null
	for child in get_children():
		if child == _transition_overlay or child == _ambient or child == _effects:
			continue
		remove_child(child)
		child.queue_free()
	var stage := Control.new()
	stage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(stage)
	_activate_menu_backdrop()
	var menu_panel := PanelContainer.new()
	menu_panel.name = "MainMenuPanel"
	var menu_style := _home_panel_style()
	menu_style.animated_cave = true
	menu_panel.add_theme_stylebox_override("panel", menu_style)
	stage.add_child(menu_panel)
	_effects.register(menu_panel, menu_style)
	var menu := VBoxContainer.new()
	menu.name = "PageContent"
	menu.add_theme_constant_override("separation", 7)
	menu_panel.add_child(menu)
	menu.add_child(_label("SISTEMAS · INFORMÁTICA", 12, Color("#8ff5ff"), true))
	var logo := CareerLogo.new()
	logo.name = "SisInfLogo"
	logo.modulate.a = 0.75
	stage.add_child(logo)
	stage.move_child(logo, 0)
	_effects.register_actor(logo)
	var place_logo := func() -> void:
		var extent := floorf(minf(stage.size.x * 0.48, stage.size.y * 0.72) / CareerLogo.SIDE) * CareerLogo.SIDE
		logo.size = Vector2.ONE * maxf(CareerLogo.SIDE, extent)
		logo.position = (Vector2(stage.size.x * 0.76, stage.size.y * 0.5) - logo.size * 0.5).round()
	stage.resized.connect(place_logo)
	place_logo.call_deferred()
	menu.add_child(_label(HOME_NAME, 34, Color("#f4fdff"), true))
	menu.add_child(_label("Tu carrera, tu campus, tu recorrido.", 13, Color("#c6d0d4"), true))
	var actions := VBoxContainer.new()
	actions.add_theme_constant_override("separation", 12)
	menu.add_child(actions)
	var first_action := _add_menu_button(actions, "Jugar", _show_play, true, 46)
	first_action.name = "PlayEntry"
	_add_menu_button(actions, "Simular", _show_simulate, false, 46).name = "SimulateEntry"
	_add_menu_button(actions, "Opciones", _show_options, false, 46)
	_add_button(actions, "Salir", Callable(self, "_exit_game"), false, 46)
	for action in actions.get_children():
		_style_menu_action(action, action == first_action, 194, true)
	for label in menu.find_children("*", "Label", true, false):
		label.add_theme_color_override("font_outline_color", Color.BLACK)
		label.add_theme_constant_override("outline_size", 2)
		label.add_theme_color_override("font_shadow_color", Color.BLACK)
		label.add_theme_constant_override("shadow_offset_x", 1)
		label.add_theme_constant_override("shadow_offset_y", 1)
	var fit_menu := func() -> void:
		if not is_instance_valid(menu_panel) or not menu_panel.is_inside_tree():
			return
		var width := minf(368, maxf(0, stage.size.x - 48))
		menu_panel.size.x = width
		menu_panel.size.y = menu_panel.get_combined_minimum_size().y
		menu_panel.position = ((stage.size - menu_panel.size) * 0.5).round()
		if first_action != null:
			menu_style.terminal_inset_top = maxf(0, first_action.get_global_rect().position.y - menu_panel.get_global_rect().position.y - 18)
	stage.resized.connect(fit_menu)
	menu.minimum_size_changed.connect(func() -> void: fit_menu.call_deferred())
	fit_menu.call_deferred()


func _home_panel_style() -> BrokenPanel:
	var style := BrokenPanel.new()
	style.border_color = _current_theme.get("accent", Color("#42eaff"))
	return style


func _show_play() -> void:
	_use_neutral_theme()
	var page := _make_page("Jugar", "", _show_main, true, false, false)
	page.alignment = BoxContainer.ALIGNMENT_CENTER
	var menu := _card(page)
	var panel := menu.get_parent() as PanelContainer
	panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	panel.custom_minimum_size.x = 354
	menu.name = "PlayActions"
	menu.add_theme_constant_override("separation", 12)
	menu.add_child(_label("Jugar", 28, _current_theme["text"], true))
	var recent := _recent_slot()
	var primary_action: Button
	if recent > 0:
		var saved := _read_save(recent, "solo")
		menu.add_child(_label("Última partida · " + str(saved.get("player_name", "Estudiante")).left(38), 13, _current_theme["sub"], true))
		var resume := _add_menu_button(menu, "Continuar", _open_slot.bind(recent, "solo", true), true, 46)
		resume.tooltip_text = "Última partida · " + str(saved.get("player_name", "Estudiante"))
		primary_action = resume
	else:
		menu.add_child(_label("Elige tu recorrido", 13, _current_theme["sub"], true))
	var new_game := _add_menu_button(menu, "Nueva carrera", _new_available_game, recent == 0, 46)
	if primary_action == null:
		primary_action = new_game
	_add_menu_button(menu, "Mis partidas", _show_solo_slots, false, 46)
	_add_menu_button(menu, "Explorar la facultad", _show_exploration, false, 46).name = "ExplorationEntry"
	_add_menu_button(menu, "Logros", _show_global_achievements.bind(Callable(self, "_show_play")), false, 46)
	for action in menu.get_children():
		if action is Button:
			_style_menu_action(action, action == primary_action, 276)


func _show_simulate() -> void:
	_use_neutral_theme()
	var page := _make_page("Simular", "Dos formas de conocer el recorrido académico", _show_main, true, false)
	var demo := _card(page)
	demo.add_child(_label("Ver y aprender", 21))
	demo.add_child(_label("Presentación automática de las carreras y sus menciones. Puedes pausarla cuando quieras.", 16))
	_add_menu_button(demo, "Demostración automática", _show_career_presentation, true, 40).name = "CareerPresentationEntry"
	var story := _card(page)
	story.add_child(_label("Probar una historia", 21))
	story.add_child(_label("Genera un recorrido con decisiones y resultados variables, separado de tus partidas.", 16))
	_add_menu_button(story, "Historia de una carrera", _show_career_story, false, 40).name = "CareerStoryEntry"


func _show_exploration() -> void:
	_explorer().open()


func _explorer() -> RefCounted:
	if exploration_ui == null:
		exploration_ui = ExplorationUI.new(self)
	return exploration_ui


func _show_career_presentation() -> void:
	if exploration_ui != null:
		exploration_ui.capture()
		if exploration_ui.minigames != null:
			exploration_ui.minigames.suspend()
	_use_neutral_theme()
	var page := _make_page("Demostración automática", "Sistemas e Informática · recorrido explicativo en bucle", _show_simulate, false, false, true, true)
	page.add_child(_label(CareerPresentationView.Presentation.NOTICE, 12, Color("#a2b7c1")))
	var presentation := CareerPresentationView.new()
	presentation.reduced_motion = not bool(settings["animations"]) or bool(settings["low_performance"])
	presentation.build(self, page)


func _show_career_story() -> void:
	if career_story_ui == null:
		career_story_ui = CareerStoryUI.new(self)
	career_story_ui.show_setup()


func _activate_menu_backdrop() -> void:
	_reading_page = false
	_menu_backdrop_active = true
	_home_art = true
	_home_curve_index = random.randi_range(0, HOME_CURVES.size() - 1)
	_home_curve_time = 0.0
	_home_curve_forward.clear()
	_home_curve_backward.clear()
	_initialize_home_cosmos()
	_initialize_home_formulas()
	_use_menu_theme()
	set_process(bool(settings.get("animations", true)) and not bool(settings.get("low_performance", false)))
	queue_redraw()


func _transition_to(action: Callable) -> void:
	if _transitioning or not action.is_valid():
		return
	if not _menu_backdrop_active or not bool(settings.get("animations", true)):
		action.call()
		return
	_transitioning = true
	_home_cosmic_event = "sun"
	_home_cosmic_center = Vector2(random.randf_range(0.18, 0.82), random.randf_range(0.18, 0.82))
	var effect := MenuTransitionEffect.new()
	effect.center = _home_cosmic_center * size
	effect.z_index = 4096
	effect.mouse_filter = Control.MOUSE_FILTER_STOP
	effect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(effect)
	_transition_overlay = effect
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(effect, "progress", 1.0, 0.16)
	tween.tween_callback(Callable(self, "_reveal_menu_target").bind(action, effect))


func _reveal_menu_target(action: Callable, effect: Control) -> void:
	if action.is_valid():
		action.call()
	if not is_instance_valid(effect):
		_complete_menu_transition(effect)
		return
	_transition_revealing = true
	var reveal := create_tween()
	reveal.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	reveal.tween_property(effect, "progress", 0.0, 0.2)
	reveal.tween_callback(Callable(self, "_complete_menu_transition").bind(effect))


func _complete_menu_transition(effect: Control) -> void:
	if is_instance_valid(effect):
		effect.queue_free()
	if _transition_overlay == effect:
		_transition_overlay = null
	_transition_revealing = false
	_transitioning = false
	set_process(_home_art and bool(settings.get("animations", true)) and not bool(settings.get("low_performance", false)))
	queue_redraw()


func _show_options() -> void:
	_use_neutral_theme()
	var content := _make_page("Opciones del juego", "Los cambios se guardan en este equipo.", Callable(self, "_show_main"), true, false, false)
	_menu_backdrop_active = false
	_home_art = false
	set_process(false)
	_apply_career_theme("sistemas")
	# Options stays visually quiet even when motion is enabled elsewhere.
	if is_instance_valid(_ambient):
		_ambient.visible = false
		_ambient.set_process(false)
	var tabs := TabContainer.new()
	tabs.name = "OptionsCategories"
	_style_menu_tabs(tabs)
	content.add_child(tabs)
	var sections := {}
	for title in ["Pantalla", "Accesibilidad", "Rendimiento"]:
		var section := VBoxContainer.new()
		section.name = title
		section.add_theme_constant_override("separation", 10)
		tabs.add_child(section)
		sections[title] = section
		if title == _options_section:
			tabs.current_tab = tabs.get_tab_count() - 1
	var choices := [
		["DisplayOption", "Modo de pantalla", "Cambia entre pantalla completa y ventana.", "Usar ventana" if settings["fullscreen"] else "Usar pantalla completa", _toggle_fullscreen, "Pantalla completa" if settings["fullscreen"] else "En ventana", "Pantalla"],
		["MotionOption", "Movimiento y efectos", "Controla las animaciones decorativas del juego.", "Reducir movimiento" if settings["animations"] else "Activar animaciones", _toggle_animations, "Animaciones activas" if settings["animations"] else "Movimiento reducido", "Accesibilidad"],
		["SmoothingOption", "Bordes y líneas", "Suaviza la geometría. El texto y las texturas conservan su estilo pixel art.", "Desactivar suavizado" if settings["antialiasing"] else "Activar suavizado", _toggle_antialiasing, "Suavizado activado" if settings["antialiasing"] else "Suavizado desactivado", "Pantalla"],
		["PerformanceOption", "Calidad gráfica", "Bajo consumo reduce partículas y halos, deja estático el fondo y limita el juego a 30 FPS.", "Usar calidad normal" if settings["low_performance"] else "Activar bajo consumo", _toggle_low_performance, "Bajo consumo" if settings["low_performance"] else "Calidad normal", "Rendimiento"]
	]
	for item in choices:
		var card := _card(sections[item[6]])
		card.name = item[0]
		card.add_child(_label(item[1], 21))
		card.add_child(_label(item[2], 14, _current_theme["sub"]))
		card.add_child(_label("Actual: " + item[5], 14, _current_theme.get("neon", _current_theme["accent"])))
		_add_button(card, item[3], item[4], true, 40)
	var text_card := _card(sections["Accesibilidad"], true)
	text_card.name = "TextScaleChoices"
	text_card.add_child(_label("Tamaño de las letras", 21))
	var sample := _label("Así leerás los textos · %d%%" % int(float(settings["font_scale"]) * 100), 18)
	sample.name = "TextScalePreview"
	text_card.add_child(sample)
	var sizes := HFlowContainer.new()
	sizes.add_theme_constant_override("h_separation", 10)
	text_card.add_child(sizes)
	for value in [0.8, 1.0, 1.2]:
		var button := _add_button(sizes, "%d%%" % int(value * 100), _set_font_scale.bind(value), is_equal_approx(float(settings["font_scale"]), value), 40)
		button.name = "TextScale%d" % int(value * 100)
	tabs.tab_changed.connect(func(index: int) -> void: _options_section = tabs.get_tab_title(index))


func _set_font_scale(value: float) -> void:
	settings["font_scale"] = clampf(value, 0.8, 1.2)
	_save_settings()
	_show_options()


func _toggle_fullscreen() -> void:
	settings["fullscreen"] = not bool(settings["fullscreen"])
	if settings["fullscreen"]:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	_save_settings()
	_show_options()


func _toggle_animations() -> void:
	settings["animations"] = not bool(settings["animations"])
	_save_settings()
	_show_options()


func _toggle_antialiasing() -> void:
	settings["antialiasing"] = not bool(settings["antialiasing"])
	_apply_image_settings()
	_save_settings()
	_show_options()


func _toggle_low_performance() -> void:
	settings["low_performance"] = not bool(settings["low_performance"])
	_apply_image_settings()
	_save_settings()
	_show_options()


func _show_modes() -> void:
	_show_solo_slots()


func _show_solo_slots() -> void:
	_show_slots("solo")


func _show_slots(mode: String) -> void:
	if mode != "solo":
		return
	_use_neutral_theme()
	var content := _make_page("Partidas de estudiante", "Tres espacios guardados en este equipo.", Callable(self, "_show_play"), true)
	var rows := _add_compact_list(content)
	for slot in range(1, SAVE_COUNT + 1):
		var save := _read_save(slot, "solo")
		var damaged := save.is_empty() and save_store.has_slot_data(slot)
		var card := _card(rows)
		var row := HBoxContainer.new()
		card.add_child(row)
		var description := "Espacio %d · vacío" % slot
		if damaged:
			description = "Espacio %d · archivo dañado; se conserva" % slot
		if not save.is_empty():
			var program := Catalog.program_by_id(str(save.get("program_id", "")))
			description = "Espacio %d · %s · %s" % [slot, save.get("player_name", "Estudiante"), program.get("name", "Carrera")]
		var label := _label(description, 16)
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(label)
		if damaged:
			_add_menu_button(row, "Revisar", _open_slot.bind(slot, "solo"), true, 42)
			_add_button(row, "Borrar", _delete_slot.bind(slot, "solo"), false, 42)
		elif save.is_empty():
			_add_menu_button(row, "Nueva", _begin_new_game.bind(slot), true, 42)
		else:
			_add_menu_button(row, "Continuar", _open_slot.bind(slot, "solo", true), true, 42)
			_add_button(row, "Borrar", _delete_slot.bind(slot, "solo"), false, 42)


func _begin_new_game(slot: int) -> void:
	if save_store.has_slot_data(slot):
		_show_slots("solo")
		return
	_save_profile()
	if _save_failed:
		_show_result("No se pudo guardar", _save_feedback, false, _show_solo_hub)
		return
	current_profile = {}
	simulation = null
	active_slot = slot
	draft_player_name = ""
	campus_ui = null
	_show_new_solo()


func _open_slot(slot: int, mode: String, into_world: bool = false) -> void:
	if mode != "solo":
		return
	_save_profile()
	if _save_failed:
		_show_result("No se pudo guardar", _save_feedback, false, _show_solo_hub)
		return
	var loaded := _read_save(slot, mode)
	var read_result := save_store.read_slot_result(slot)
	if loaded.is_empty():
		if read_result["status"] == "invalid":
			_show_result("No se pudo cargar la partida", read_result["message"], false, _show_solo_slots)
		else:
			_show_slots(mode)
		return
	var validation := Simulation.validate_profile(loaded)
	if not validation["ok"]:
		var page := _make_page("No se pudo cargar la partida", str(validation["message"]), _show_solo_slots)
		_add_button(page, "Volver a partidas", _show_solo_slots, true, 46)
		return
	current_profile = loaded
	current_profile["slot"] = slot
	active_slot = slot
	simulation = Simulation.new(current_profile)
	campus_ui = null
	if read_result["status"] == "recovered":
		_show_result("Partida recuperada", read_result["message"], true, _show_exploration if into_world else _show_solo_hub)
		return
	_save_profile()
	if into_world:
		_show_exploration()
	else:
		_show_solo_hub()


func _delete_slot(slot: int, mode: String) -> void:
	var save := _read_save(slot, mode)
	var dialog := ConfirmationDialog.new()
	dialog.title = "Borrar partida"
	dialog.dialog_text = "¿Borrar la partida de %s del espacio %d? Esta acción no se puede deshacer." % [str(save.get("player_name", "Estudiante")), slot]
	dialog.confirmed.connect(_remove_slot.bind(slot, mode, dialog))
	dialog.canceled.connect(dialog.queue_free)
	add_child(dialog)
	dialog.popup_centered()


func _remove_slot(slot: int, mode: String, dialog: ConfirmationDialog) -> void:
	dialog.queue_free()
	if mode != "solo":
		return
	var result := save_store.remove_slot(slot)
	if result != OK:
		push_error("No se pudo borrar la partida: %s." % error_string(result))
		return
	if active_slot == slot:
		current_profile = {}
		simulation = null
		active_slot = 0
	_show_slots("solo")


func _find_free_slot(mode: String) -> int:
	for slot in range(1, SAVE_COUNT + 1):
		if _read_save(slot, mode).is_empty() and not save_store.has_slot_data(slot):
			return slot
	return 0


func _show_new_solo(name_error: String = "") -> void:
	_use_neutral_theme()
	selected_faculty = "ingenieria"
	var content := _make_page("Crea tu recorrido", "Facultad de Ingeniería · Sistemas e Informática", _show_solo_slots)
	content.add_child(_label("¿Cómo te llamas?", 18))
	var field := LineEdit.new()
	field.name = "StudentName"
	field.placeholder_text = "Tu nombre o apodo"
	field.text = draft_player_name
	field.max_length = 48
	field.custom_minimum_size.y = 48
	_style_input(field)
	content.add_child(field)
	var error_label := _label(name_error, 14, Color("#ffc7a3"))
	error_label.name = "StudentNameError"
	error_label.visible = not name_error.is_empty()
	content.add_child(error_label)
	var name_hint := _label("Escribe un nombre para continuar.", 14, _current_theme.get("sub", Color.WHITE))
	name_hint.name = "StudentNameHint"
	name_hint.visible = draft_player_name.strip_edges().is_empty()
	content.add_child(name_hint)
	var career_buttons: Array[Button] = []
	field.text_changed.connect(func(value: String) -> void:
		draft_player_name = value
		var valid := not value.strip_edges().is_empty()
		name_hint.visible = not valid
		for button in career_buttons:
			button.disabled = not valid
		error_label.visible = not valid and not error_label.text.is_empty())
	field.text_submitted.connect(func(_value: String) -> void: _choose_faculty_from_field(field))
	content.add_child(_label("Elige una carrera y después explora sus menciones. Puedes consultar el plan antes de comenzar.", 15))
	var grid := _adaptive_grid(content, 315.0, 2)
	for program in Catalog.PROGRAMS:
		var card := _card(grid)
		var preview_theme := NeonVisuals.career(str(program["id"]))
		card.get_parent().add_theme_stylebox_override("panel", NeonVisuals.panel(preview_theme, true))
		card.add_child(_label(str(program["name"]), 22, preview_theme["neon"]))
		card.add_child(_label(str(program["summary"]), 16))
		var button := _add_button(card, "Explorar menciones", _choose_new_program.bind(str(program["id"])), true, 46)
		button.custom_minimum_size.x = 238
		button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		for state in ["normal", "hover", "pressed", "disabled"]:
			button.add_theme_stylebox_override(state, NeonVisuals.button(preview_theme, true, state))
		button.disabled = draft_player_name.strip_edges().is_empty()
		button.tooltip_text = "Escribe tu nombre para elegir una carrera."
		career_buttons.append(button)
	_focus_control.call_deferred(weakref(field))


func _choose_new_program(program_id: String) -> void:
	selected_faculty = "ingenieria"
	_show_mentions(program_id)


func _choose_faculty_from_field(name_field: LineEdit) -> void:
	draft_player_name = name_field.text.strip_edges()
	_show_mentions("sistemas")


func _require_player_name() -> bool:
	draft_player_name = draft_player_name.strip_edges()
	if not draft_player_name.is_empty():
		return true
	_show_new_solo("Escribe tu nombre o apodo antes de elegir una carrera.")
	return false


func _show_faculties() -> void:
	_show_new_solo()


func _select_faculty(faculty_id: String) -> void:
	selected_faculty = faculty_id
	_show_programs()


func _show_programs() -> void:
	_show_new_solo()


func _show_mentions(program_id: String) -> void:
	if not _require_player_name():
		return
	_use_neutral_theme()
	var program := Catalog.program_by_id(program_id)
	if program.is_empty():
		_show_programs()
		return
	_apply_career_theme(program_id)
	var theme := _current_theme
	var accent: Color = theme.get("accent", GREEN)
	var content := _make_page("Menciones y enfoques", str(program["name"]) + " · planes FNI publicados en 2011; los temarios detallados requieren revisión", _show_programs)
	var info_card := _card(content)
	info_card.add_child(_label(str(program["name"]), 21, accent))
	info_card.add_child(_label(str(program.get("description", "")), 15, theme.get("sub", Color("#5f6257"))))
	var tabs := TabContainer.new()
	_style_menu_tabs(tabs)
	content.add_child(tabs)
	var names := {"gestion_sistemas": "Gestión empresarial", "gestion_informacion": "Información", "modelamiento_optimizacion": "Optimización", "desarrollo_sw": "Software", "telematica": "Telemática"}
	for mention in Catalog.mentions_for_program(program_id):
		var tab := VBoxContainer.new()
		tab.name = names[mention["id"]]
		tabs.add_child(tab)
		var card := _card(tab)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 14)
		card.add_child(row)
		var color: Color = theme["neon"]
		var illustration := MentionArt.new()
		illustration.setup(str(mention["id"]), color)
		row.add_child(illustration)
		var copy := VBoxContainer.new()
		copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(copy)
		copy.add_child(_label(str(mention["name"]), 18, color))
		copy.add_child(_label(str(mention["focus"]), 14, theme.get("sub", Color("#5f6257"))))
		copy.add_child(_label("Proyecto de muestra: " + str(mention["activity"]), 13, theme.get("sub", Color("#767262"))))
		var actions := HFlowContainer.new()
		actions.add_theme_constant_override("h_separation", 8)
		actions.alignment = FlowContainer.ALIGNMENT_CENTER
		card.add_child(actions)
		_add_button(actions, "Empezar carrera", _create_solo_save.bind(program_id, str(mention["id"]), true), true, 42).custom_minimum_size.x = 240
		_add_button(actions, "Plan y simulación", Callable(self, "_show_curriculum").bind(program_id, str(mention["id"])), false, 42).custom_minimum_size.x = 240


func _create_solo_save(program_id: String, mention_id: String, into_world: bool = false) -> void:
	if not _require_player_name():
		return
	var mention := Catalog.mention_by_id(program_id, mention_id)
	if Catalog.program_by_id(program_id).is_empty() or mention.is_empty():
		_show_solo_slots()
		return
	current_profile = {"slot": active_slot, "mode": "solo", "player_name": draft_player_name,
		"program_id": program_id, "mention_id": mention_id, "mention_name": mention.get("name", ""),
		"role_id": "estudiante", "confidence": 60, "chanchullo_used": [],
		"created_at": Time.get_datetime_string_from_system()}
	simulation = Simulation.new(current_profile)
	campus_ui = null
	_save_profile()
	if into_world:
		_show_exploration()
	else:
		_show_solo_hub()


func _show_solo_hub() -> void:
	if current_profile.is_empty():
		_show_solo_slots()
		return
	if simulation == null:
		simulation = Simulation.new(current_profile)
	_show_campus_section("resumen")


const PROJECT_COURSES := ["SIS 1110", "SIS 2210", "INF 2430"]
var _scheduled_week := -1


func _start_subject(key: String, back: Callable = Callable()) -> void:
	_scheduled_week = -1
	_study_return = back if back.is_valid() else _show_solo_hub
	if simulation == null or simulation.state["phase"] != "CURSANDO" or not simulation.state["enrollments"].has(key):
		_study_return.call()
		return
	var entry: Dictionary = simulation.state["enrollments"][key]
	if entry["score"] != null:
		_study_return.call()
		return
	current_profile["current_subject"] = key
	_campus_section = "materias"
	_campus().section = "materias"
	current_profile["partial_index"] = entry["answers"].size()
	_save_profile()
	_show_exam()


func _show_exam() -> void:
	if simulation == null:
		_show_solo_hub()
		return
	var key := str(current_profile.get("current_subject", ""))
	var subject: Dictionary = simulation.course_data(key)
	var entry: Dictionary = simulation.state["enrollments"].get(key, {})
	if subject.is_empty() or entry.is_empty() or entry["score"] != null or simulation.state["phase"] != "CURSANDO":
		_show_solo_hub()
		return
	var course := Catalog.course_for_sigla(str(subject["program_id"]), str(subject["sigla"]), str(subject["mention_id"]))
	var partial_index: int = entry["answers"].size()
	current_profile["partial_index"] = partial_index
	current_question = course["partials"][partial_index].duplicate(true)
	var theme := NeonVisuals.career(str(current_profile["program_id"]), str(current_profile["mention_id"]))
	var accent: Color = theme.get("accent", GREEN)
	_current_theme = theme
	var content := _make_page("Parcial %d / 3 · %s (%s)" % [partial_index + 1, course["name"], subject["sigla"]], "Semestre cursado %d · Tres parciales determinan la nota final" % int(simulation.state["term"]), _study_return if _study_return.is_valid() else _show_solo_hub, false, false)
	var is_project := PROJECT_COURSES.has(str(subject["sigla"]))
	var teacher: String = ["Vega", "Quispe", "Flores", "Mamani", "Rojas"][posmod(str(subject["sigla"]).hash(), 5)]
	var hits := 0
	for response in entry["answers"]:
		if response:
			hits += 1
	content.add_child(_label("Proyecto · revisión con %s" % teacher if is_project else "Hoja de examen · Prof. %s" % teacher, 20, accent))
	content.add_child(_label("Avance %d de 3 · %d aciertos · objetivo: acertar al menos dos" % [partial_index + 1, hits], 15))
	if is_project:
		_project_review(content, entry, partial_index)
		return
	var columns := _adaptive_grid(content, 470.0, 1)
	var exam := VBoxContainer.new()
	exam.set_meta("page_atomic", true)
	exam.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columns.add_child(exam)
	var paper := PanelContainer.new()
	var sheet := StyleBoxFlat.new()
	sheet.bg_color = UIDesign.PANEL
	sheet.border_width_left = 5
	sheet.border_color = accent
	sheet.content_margin_left = 16
	sheet.content_margin_top = 12
	sheet.content_margin_bottom = 12
	paper.add_theme_stylebox_override("panel", sheet)
	exam.add_child(paper)
	paper.add_child(_label(str(current_question["q"]), 20, UIDesign.TEXT))
	for option in range(current_question["options"].size()):
		var answer := _answer_subject.bind(option)
		var row := _add_button(exam, str(current_question["options"][option]), answer, false, 38)
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.custom_minimum_size.x = 0
		row.custom_minimum_size.y = 48
		row.text = "[%d] %s" % [option + 1, row.text]
		_bind_page_key(KEY_1 + option, answer)
	var cheat_key := "%d:%s:%d" % [int(simulation.state["term"]), key, partial_index]
	var cheat := _add_button(exam, "[U] Chanchullo · usar apunte", _try_chanchullo.bind(cheat_key), true, 42)
	cheat.tooltip_text = "Solo un intento por parcial. Puede resolverlo o reducir tu confianza si te descubren."
	cheat.disabled = current_profile.get("chanchullo_used", []).has(cheat_key)
	if not cheat.disabled:
		_bind_page_key(KEY_U, _try_chanchullo.bind(cheat_key))

	var lesson := _card(columns, true)
	lesson.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lesson.add_child(_label("APUNTE RÁPIDO", 13, accent))
	lesson.add_child(_label(str(course.get("desc", "")), 13, theme.get("sub", INK)))
	var demo := StudyDemo.new()
	demo.setup(course, partial_index, float(settings["font_scale"]), _current_theme, self)
	lesson.add_child(demo)


func _project_review(content: Control, entry: Dictionary, phase: int) -> void:
	var stages := ["Prototipo", "Pruebas", "Entrega"]
	var actions := ["Construir el prototipo", "Contrastar con un caso de prueba", "Entregar el informe"]
	var card := _card(content, true)
	card.add_child(_label("Hito · " + str(stages[phase]), 20))
	if not entry.has("draft_option"):
		card.add_child(_label("Decide cómo resolver esta parte del proyecto: " + str(current_question["q"]), 17))
		for index in current_question["options"].size():
			var choose := _project_draft.bind(index)
			var answer := _add_button(card, "[%d] %s" % [index + 1, current_question["options"][index]], choose, false, 48)
			answer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			answer.custom_minimum_size.x = 0
			_bind_page_key(KEY_1 + index, choose)
	else:
		var choice := clampi(int(entry["draft_option"]), 0, current_question["options"].size() - 1)
		card.add_child(_label("Tu propuesta · " + str(current_question["options"][choice]), 17))
		card.add_child(_label("Elige la acción que acredita este hito ante el docente.", 16))
		for offset in actions.size():
			var action := (phase + offset + 1) % actions.size()
			var deliver := _deliver_project.bind(action)
			var answer := _add_button(card, "[%d] %s" % [offset + 1, actions[action]], deliver, false, 48)
			answer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			answer.custom_minimum_size.x = 0
			_bind_page_key(KEY_1 + offset, deliver)


func _project_draft(index: int) -> void:
	var key := str(current_profile["current_subject"])
	simulation.state["enrollments"][key]["draft_option"] = index
	_save_profile()
	_show_exam()


func _deliver_project(action: int) -> void:
	var entry: Dictionary = simulation.state["enrollments"][current_profile["current_subject"]]
	if not entry.has("draft_option"):
		return
	var correct: bool = int(entry["draft_option"]) == int(current_question["answer"]) and action == entry["answers"].size()
	entry.erase("draft_option")
	_finish_subject_question(correct, false)


func _answer_subject(option_index: int) -> void:
	if not current_question.has("answer"):
		return
	_finish_subject_question(option_index == int(current_question["answer"]), false)


func _try_chanchullo(key: String) -> void:
	var used: Array = current_profile.get("chanchullo_used", [])
	if used.has(key):
		return
	used.append(key)
	current_profile["chanchullo_used"] = used
	if random.randi_range(1, 100) <= 55:
		_finish_subject_question(true, true)
	else:
		current_profile["confidence"] = maxi(0, int(current_profile.get("confidence", 60)) - 8)
		_save_profile()
		_show_result("Te pillaron", "El apunte no ayudó y bajó un poco tu confianza. Este parcial sigue pendiente; puedes volver a intentarlo sin hacer chanchullo.", false, _show_exam)


func _finish_subject_question(correct: bool, cheated: bool) -> void:
	if simulation == null or not current_question.has("answer"):
		return
	var key := str(current_profile.get("current_subject", ""))
	var partial := int(current_profile.get("partial_index", 0))
	var explanation := str(current_question.get("why", ""))
	var result: Dictionary = simulation.answer(key, partial, correct)
	if not result["ok"]:
		_show_result("Resultado pendiente", str(result["message"]), false, _show_solo_hub)
		return
	if _scheduled_week >= 0:
		simulation.state["enrollments"][key]["last_assessment_week"] = _scheduled_week
	current_question = {}
	current_profile["confidence"] = clampi(int(current_profile.get("confidence", 60)) + (4 if correct and not cheated else -3), 0, 100)
	current_profile["partial_index"] = partial + 1
	if result["finished"]:
		var subject: Dictionary = simulation.course_data(key)
		explanation += " Nota final %.2f. El resultado se consolida al cerrar el semestre." % float(result["score"])
		_save_profile()
		_show_result("Materia aprobada" if result["passed"] else "Materia reprobada", explanation, bool(result["passed"]), _study_return if _study_return.is_valid() else _show_solo_hub)
	else:
		_save_profile()
		_show_result("Parcial registrado", explanation + " La nota final se calcula con los tres parciales.", correct, _study_return if _scheduled_week >= 0 else _show_exam)


func _show_titles() -> void:
	_show_global_achievements(Callable(self, "_show_solo_hub"), false)


func _return_to_menu() -> void:
	_save_profile()
	if _save_failed:
		_show_result("No se pudo guardar", _save_feedback + ". La partida sigue abierta; vuelve a intentar guardar.", false, _show_solo_hub)
		return
	current_profile = {}
	simulation = null
	campus_ui = null
	active_slot = 0
	_show_main()


func _exit_game() -> void:
	_save_profile()
	if _save_failed:
		_show_result("No se pudo guardar", _save_feedback + ". La partida sigue abierta; vuelve a intentar guardar.", false, _show_solo_hub)
		return
	get_tree().quit()


func _show_result(title: String, body: String, positive: bool, next: Callable) -> void:
	var content := _make_page(title, "", Callable(self, "_show_solo_hub"))
	var card := _card(content)
	card.add_child(_label(body, 20, _current_theme.get("text", Color("#e9fbff")), true))
	_add_button(content, "Continuar", next, true, 62)


func _save_path(slot: int, mode: String) -> String:
	return "%s/%s_partida_%d.json" % [SAVE_DIR, mode, slot]


func _legacy_save_path(slot: int) -> String:
	return "%s/partida_%d.json" % [SAVE_DIR, slot]


func _read_save(slot: int, mode: String) -> Dictionary:
	return save_store.read_slot(slot) if mode == "solo" else {}


func _save_profile() -> void:
	_save_failed = false
	if exploration_ui != null:
		exploration_ui.capture()
	if current_profile.is_empty() or active_slot < 1 or active_slot > SAVE_COUNT:
		return
	current_profile["updated_at"] = Time.get_datetime_string_from_system()
	var result := save_store.save_slot(active_slot, current_profile)
	if result != OK:
		_save_failed = true
		_save_feedback = "Error de guardado: " + error_string(result)
		push_error("No se pudo guardar la partida: %s." % error_string(result))
	else:
		_save_feedback = "Guardado · " + Time.get_time_string_from_system()
		if not save_store.last_warning.is_empty():
			_save_feedback += " · " + save_store.last_warning
			_show_storage_notice(save_store.last_warning)
		_refresh_global_achievements()


const GraphScene := preload("res://scripts/curriculum_graph.gd")
const StudyDemo := preload("res://scripts/study_demo.gd")
const MentionArt := preload("res://scripts/mention_art.gd")

func _show_curriculum_graph(program_id: String, return_to_hub: bool = false, selected_mention_id: String = "") -> void:
	if return_to_hub:
		_campus_section = "malla"
	_campus().show_graph(program_id, return_to_hub, selected_mention_id)


func _show_curriculum(program_id: String, mention_id: String) -> void:
	_show_curriculum_graph(program_id, false, mention_id)


func _show_course_preview(key: String) -> void:
	_campus().show_course_preview(key)


func _run_simulation_action(command: String) -> void:
	var result: Dictionary = SimulationCommands.execute(simulation, command)
	_save_profile()
	if result["ok"] and command == "/cerrar":
		for sigla in current_profile.get("passed_subjects", []):
			_record_completed_subject(str(current_profile["program_id"]), str(current_profile["mention_id"]), str(sigla))
	_show_result("Gestión registrada" if result["ok"] else "Revisa los requisitos", str(result["message"]), bool(result["ok"]), _show_solo_hub)


func _show_simulation_console() -> void:
	if current_profile.is_empty() or simulation == null:
		return
	if is_instance_valid(simulation_console):
		_close_simulation_console()
		return
	var page := _make_page("Consola de exploración · F10", "Gestión opcional por comandos. Los atajos del recorrido aparecen en pantalla.", _close_simulation_console)
	simulation_console = page
	var field := LineEdit.new()
	field.placeholder_text = "Comando de gestión o /ayuda"
	_style_input(field)
	page.add_child(field)
	var output := VBoxContainer.new()
	output.name = "ConsoleOutput"
	page.add_child(output)
	_fill_console_output(output, SimulationCommands.describe(simulation))
	field.text_submitted.connect(_submit_simulation_command.bind(field, output))
	_add_button(page, "Ejecutar comando", func() -> void: _submit_simulation_command(field.text, field, output), true, 40)
	field.grab_focus()


func _fill_console_output(output: VBoxContainer, text: String) -> void:
	for child in output.get_children():
		output.remove_child(child)
		child.queue_free()
	for line in text.split("\n", false):
		output.add_child(_label(line, 14))


func _close_simulation_console() -> void:
	simulation_console = null
	_show_solo_hub()


func _submit_simulation_command(text: String, field: LineEdit, output: VBoxContainer) -> void:
	var result: Dictionary = SimulationCommands.execute(simulation, text)
	_save_profile()
	field.clear()
	if result.has("activity"):
		_close_simulation_console()
		_show_simulation_activity(str(result["activity"]), str(result["id"]))
		return
	if simulation.state["graduated"]:
		var program := Catalog.program_by_id(str(current_profile["program_id"]))
		_record_completed_career(str(current_profile["program_id"]), str(program.get("title", "Carrera")))
	_fill_console_output(output, str(result["message"]) + "\n\n" + SimulationCommands.describe(simulation))


func _show_simulation_activity(kind: String, id: String) -> void:
	var question := {}
	var index := 0
	if kind == "examen":
		var application: Dictionary = simulation._application(id)
		if application.is_empty() or application["status"] != "HABILITADA":
			_show_result("Postulación pendiente", "Completa primero el expediente de postulación desde Auxiliatura.", false, _show_solo_hub)
			return
		index = application["answers"].size()
		var subject: Dictionary = simulation.course_data(str(application["course_id"]))
		var course := Catalog.course_for_sigla(str(subject["program_id"]), str(subject["sigla"]), str(subject["mention_id"]))
		question = course["partials"][index].duplicate(true)
	elif kind == "apoyo":
		var request: Dictionary = simulation.procedure(id)
		if request.is_empty() or request["kind"] != "trabajo_auxiliar" or not ["PENDIENTE", "OBSERVADO"].has(request["status"]) or int(request["step"]) != 2:
			_show_result("Actividad pendiente", "Primero consigue la firma del plan y el permiso de aula.", false, _show_solo_hub)
			return
		index = int(request["payload"].get("sessions", 0))
		if index >= 3:
			_show_result("Actividades completas", "Puedes continuar el expediente desde Trámites.", true, _show_solo_hub)
			return
		var item: Dictionary = ASSISTANT_CASES[index]
		question = {"q": item["question"], "options": item["options"], "answer": item["best"], "why": item["good"] + " " + item["bad"]}
	elif kind == "defensa":
		var request: Dictionary = simulation.procedure(id)
		var step := SimulationProcedures.current_step(request)
		if step.is_empty() or not step.get("requires_defense", false) or request["payload"].get("defense_passed", false):
			_show_result("Defensa pendiente", "Completa la habilitación del tribunal o continúa el trámite si ya aprobaste.", false, _show_solo_hub)
			return
		index = request["payload"].get("defense_answers", []).size()
		var questions := [
			{"q": "¿Cómo justificas el problema de tu trabajo?", "options": ["Con evidencia, objetivos y alcance", "Solo con una opinión", "Sin revisar antecedentes"], "answer": 0, "why": "El trabajo necesita un problema y objetivos sustentados."},
			{"q": "¿Cómo sostienes que la solución funciona?", "options": ["Omitiendo los resultados negativos", "Con pruebas y resultados contrastables", "Por la cantidad de páginas"], "answer": 1, "why": "La validación relaciona resultados con objetivos y evidencia."},
			{"q": "¿Cómo presentas las limitaciones?", "options": ["Las ocultas", "Prometes que no existen", "Explicas sus efectos y mejoras posibles"], "answer": 2, "why": "Reconocer límites permite evaluar con honestidad el alcance."}
		]
		question = questions[index].duplicate(true)
	else:
		return
	current_question = question
	current_question["activity"] = kind
	current_question["activity_id"] = id
	current_question["activity_index"] = index
	var activity_titles := {"examen": "Competencia de auxiliatura", "apoyo": "Trabajo con el docente", "defensa": "Defensa ante tribunal"}
	var content := _make_page("%s · actividad %d/3" % [activity_titles.get(kind, kind.capitalize()), index + 1], id, _show_campus_section.bind("auxiliatura" if kind != "defensa" else "graduacion"))
	content.add_child(_label(str(question["q"]), 22, _current_theme.get("accent", GREEN), true))
	for option in range(question["options"].size()):
		var answer := _add_button(content, str(question["options"][option]), _answer_simulation_activity.bind(option), false, 48)
		answer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		answer.custom_minimum_size.x = 0


func _answer_simulation_activity(option: int) -> void:
	if not current_question.has("activity"):
		return
	var kind := str(current_question["activity"])
	var id := str(current_question["activity_id"])
	var index := int(current_question["activity_index"])
	var correct := option == int(current_question["answer"])
	var explanation := str(current_question.get("why", ""))
	current_question = {}
	var result := {}
	if kind == "examen":
		result = simulation.assistant_answer(id, index, correct)
	elif kind == "apoyo":
		result = simulation.support_session(id, index, correct)
	else:
		result = simulation.defense_answer(id, index, correct)
	_save_profile()
	var next := _show_simulation_activity.bind(kind, id)
	if result.get("finished", false) or (kind == "apoyo" and index == 2 and result["ok"]):
		if kind == "examen":
			next = _campus().open_request.bind(str(result["request_id"])) if result.has("request_id") else _show_campus_section.bind("auxiliatura")
		else:
			next = _campus().open_request.bind(id)
	var positive := bool(result.get("selected", result.get("passed", result["ok"])))
	_show_result("Actividad registrada" if result["ok"] else "Repasa la actividad", str(result["message"]) + "\n" + explanation, positive, next)


func _recent_slot() -> int:
	var found := 0
	var updated := ""
	for slot in range(1, SAVE_COUNT + 1):
		var saved := _read_save(slot, "solo")
		if not saved.is_empty() and (found == 0 or str(saved.get("updated_at", "")) > updated):
			found = slot
			updated = str(saved.get("updated_at", ""))
	return found


func _new_available_game() -> void:
	var slot := _find_free_slot("solo")
	if slot > 0:
		_begin_new_game(slot)
	else:
		_show_solo_slots()


func _refresh_global_achievements() -> void:
	if Achievements.evaluate(global_profile, current_profile):
		_save_global_profile()


func _achievement_card(parent: Control, item: Dictionary) -> void:
	var card := _card(parent, bool(item["unlocked"]))
	card.name = "Achievement_" + str(item["id"])
	card.set_meta("achievement_id", item["id"])
	card.set_meta("unlocked", item["unlocked"])
	card.add_child(_label(("✦ " if item["unlocked"] else "◇ ") + str(item["title"]), 18, _current_theme.get("accent", GREEN) if item["unlocked"] else _current_theme.get("text", INK)))
	card.add_child(_label(str(item["description"]), 15, _current_theme.get("sub", INK)))
	card.add_child(_label("Desbloqueado" if item["unlocked"] else "Pendiente", 14, _current_theme.get("sub", INK)))


func _sync_ambient() -> void:
	if is_instance_valid(_effects):
		_effects.configure(bool(settings["animations"]), bool(settings.get("low_performance", false)))
	var enabled := not _home_art and not _reading_page and not _visual_program_id.is_empty()
	if not is_instance_valid(_ambient):
		if not enabled:
			return
		_ambient = Ambient.new()
		add_child(_ambient)
		move_child(_ambient, 0)
	_ambient.visible = enabled
	if enabled:
		_ambient.configure(_current_theme, bool(settings["animations"]), bool(settings.get("low_performance", false)))
	else:
		_ambient.set_process(false)
