extends RefCounted

const Design = preload("res://scripts/ui_design.gd")
const Icons = preload("res://scripts/ui_icons.gd")


static func need(ui: Control, title: String, value: float, icon: String) -> HBoxContainer:
	var box := HBoxContainer.new()
	box.name = title + "Indicator"
	box.set_meta("need_title", title)
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", Design.SPACE)
	var picture := TextureRect.new()
	picture.texture = Icons.icon(icon)
	picture.custom_minimum_size = Vector2(20, 20)
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	box.add_child(picture)
	var label: Label = ui._label("", 14, Design.TEXT)
	label.name = "NeedLabel"
	label.custom_minimum_size.x = label.get_theme_font("font").get_string_size("! " + title + " 100%", HORIZONTAL_ALIGNMENT_LEFT, -1, ui.ui_font_size(14)).x
	label.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	label.autowrap_mode = TextServer.AUTOWRAP_OFF
	box.add_child(label)
	var bar := ProgressBar.new()
	bar.name = "NeedBar"
	bar.custom_minimum_size = Vector2(48, 12)
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bar.show_percentage = false
	var background := StyleBoxFlat.new()
	background.bg_color = Color("#273747")
	bar.add_theme_stylebox_override("background", background)
	box.add_child(bar)
	update_need(box, value)
	return box


static func update_need(box: HBoxContainer, raw_value: float) -> void:
	var value := clampf(raw_value, 0, 100)
	var state := Design.need_state(value)
	var label := box.get_node("NeedLabel") as Label
	label.text = ("! " if state != "normal" else "") + str(box.get_meta("need_title")) + " %d%%" % roundi(value)
	label.add_theme_color_override("font_color", Color("#ffb7a9") if state == "danger" else (Color("#ffe0a0") if state == "warning" else Design.TEXT))
	var bar := box.get_node("NeedBar") as ProgressBar
	bar.value = value
	var fill := StyleBoxFlat.new()
	fill.bg_color = Design.state_color(state)
	bar.add_theme_stylebox_override("fill", fill)
	box.set_meta("need_state", state)
	box.tooltip_text = "Necesidad alta: busca comida o bebida." if state != "normal" else "Cuanto menor el porcentaje, mejor atendida está esta necesidad."
