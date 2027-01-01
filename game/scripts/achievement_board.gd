extends RefCounted

const Icons = preload("res://scripts/ui_icons.gd")
const GROUPS := ["Todos", "Pendientes", "Ganados", "Secretos"]
const GOLD := Color("#ffdd86")
const MINT := Color("#92f6ce")


static func render(ui: Control, content: VBoxContainer, catalog: Dictionary, back: Callable, group: int) -> HBoxContainer:
	var filters := HBoxContainer.new()
	filters.name = "AchievementFilters"
	filters.add_theme_constant_override("separation", 8)
	# Dejar los filtros a la vista incluso al cambiar de página.
	var pager := ui.find_child("PageNavigator", true, false)
	var layout := pager.get_parent()
	layout.add_child(filters)
	layout.move_child(filters, pager.get_index())
	for index in GROUPS.size():
		var choose: Callable = ui._show_global_achievements.bind(back, index)
		var selected := index == group
		var tab: Button = ui._add_button(filters, "[%d] %s" % [index + 1, GROUPS[index]], choose, selected, 40)
		tab.name = "AchievementGroup%d" % index
		tab.icon = Icons.icon("success" if selected else ["medal", "clock", "star", "lock"][index])
		tab.accessibility_name = GROUPS[index] + (" · seleccionado" if selected else "")
		tab.custom_minimum_size.x = 0
		tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tab.add_theme_font_size_override("font_size", ui.ui_font_size("detalle"))
		tab.set_meta("selected", selected)
		ui._bind_page_key(KEY_1 + index, choose)
	var grid: GridContainer = ui._adaptive_grid(content, 330, 2)
	if group != 3:
		for item in catalog["public"]:
			if (group == 1 and item["unlocked"]) or (group == 2 and not item["unlocked"]):
				continue
			_card(ui, grid, item)
	if group != 1:
		for item in catalog["secrets"]:
			_card(ui, grid, item)
	if group in [0, 3]:
		var remaining: int = catalog["hidden_total"] - catalog["secrets"].size()
		if remaining > 0:
			var secrets: VBoxContainer = ui._card(content)
			secrets.add_child(ui._label("Secretos por descubrir · %d" % remaining, 17))
			var silhouettes := HBoxContainer.new()
			silhouettes.name = "SecretMedals"
			silhouettes.add_theme_constant_override("separation", 10)
			secrets.add_child(silhouettes)
			for index in remaining:
				silhouettes.add_child(_medal(false, true))
	if group in [0, 2] and not catalog["legacy"].is_empty():
		content.add_child(ui._label("Logros de recorridos anteriores", 18))
		for title in catalog["legacy"]:
			var card: VBoxContainer = ui._card(content)
			card.add_child(ui._label(str(title), 16, GOLD))
	if grid.get_child_count() == 0:
		grid.visible = false
		if content.get_child_count() == 1:
			var message := "Todos los logros públicos están completos." if group == 1 else "Aún no has ganado logros. Consulta las metas pendientes con [2]."
			content.add_child(ui._label(message, 17))
	return filters


static func _medal(unlocked: bool, secret: bool) -> TextureRect:
	var image := TextureRect.new()
	image.texture = Icons.icon("star" if secret and unlocked else "medal")
	image.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	image.custom_minimum_size = Vector2(32, 32)
	image.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	if not unlocked:
		image.modulate = Color("#53718a") if secret else Color("#8aabcc")
	return image


static func _card(ui: Control, parent: Control, item: Dictionary) -> void:
	var earned: bool = item["unlocked"]
	var secret: bool = item["hidden"]
	var card: VBoxContainer = ui._card(parent, earned)
	card.name = "Achievement_" + str(item["id"])
	card.set_meta("achievement_id", item["id"])
	card.set_meta("unlocked", earned)
	card.add_theme_constant_override("separation", 4)
	var heading := HBoxContainer.new()
	heading.add_theme_constant_override("separation", 9)
	card.add_child(heading)
	heading.add_child(_medal(earned, secret))
	# La segunda mitad de algunos títulos históricos describe el logro en pasado.
	var short_title := str(item["title"]).get_slice(" · ", 0)
	heading.add_child(ui._label(short_title, 18, GOLD if earned else ui._current_theme["text"]))
	var description: Label = ui._label(item["description"], 14, ui._current_theme["sub"])
	description.size_flags_vertical = Control.SIZE_EXPAND_FILL
	card.add_child(description)
	var target := int(item.get("target", 1))
	var current := int(item.get("progress", 1 if earned else 0))
	var status := ("Secreto descubierto" if secret else "Ganado") if earned else "Pendiente"
	if item.get("needs_run", false):
		status = "Consulta el avance en tu partida"
	elif target > 1:
		status = "%s · %d / %d" % [("Ganado" if earned else "Avance"), current, target]
	card.add_child(ui._label(status, 14, MINT if earned else ui._current_theme["sub"]))
	if target > 1 and not item["needs_run"]:
		var bar := ProgressBar.new()
		bar.name = "AchievementProgress"
		bar.accessibility_name = short_title + " · " + status
		bar.custom_minimum_size.y = 8
		bar.show_percentage = false
		bar.max_value = target
		bar.value = current
		var track := StyleBoxFlat.new()
		track.bg_color = Color("#34495d")
		bar.add_theme_stylebox_override("background", track)
		var fill := StyleBoxFlat.new()
		fill.bg_color = MINT if earned else GOLD
		bar.add_theme_stylebox_override("fill", fill)
		card.add_child(bar)
