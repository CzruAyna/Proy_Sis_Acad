extends RefCounted

const FONT_SIZES := {"titulo": 28, "subtitulo": 20, "cuerpo": 16, "detalle": 14, "pie": 12}
const SPACE := 8
const SUCCESS := Color("#4caf7a")
const WARNING := Color("#e8b04a")
const DANGER := Color("#e0564c")
const INFO := Color("#4da3ff")
const PANEL := Color("#101b29")
const TEXT := Color("#edf8ff")


static func font_size(level: Variant, scale: float) -> int:
	# Los tamaños numéricos conservan compatibilidad durante la migración de vistas.
	var base: int = int(level) if level is int else int(FONT_SIZES.get(str(level), FONT_SIZES["cuerpo"]))
	return maxi(10, roundi(maxi(12, base) * clampf(scale, 0.8, 1.2)))


static func need_state(value: float) -> String:
	return "danger" if value >= 80 else ("warning" if value >= 60 else "normal")


static func state_color(state: String) -> Color:
	return {"success": SUCCESS, "warning": WARNING, "danger": DANGER, "info": INFO}.get(state, Color("#83edbe"))
