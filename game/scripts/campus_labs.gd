extends RefCounted

# Original classroom exercises. Locations, examples and capacity are illustrative.
const LESSONS := {
	"LSIA-1": ["SIS", "Coordenadas de un mapa", "P = (2, 3) · traslado (4, 1)", "¿Dónde termina P?", ["(6, 4)", "(8, 3)", "(2, 4)"], 0, "Se suman las componentes de cada eje."],
	"LSIA-4": ["SIS", "Recorrido de un arreglo", "valores = [2, 5, 8]", "¿Qué suma devuelve un ciclo que acumula todos los valores?", ["8", "15", "3"], 1, "El acumulador empieza en cero y recibe 2, 5 y 8."],
	"LSIB-1": ["INF", "Consulta de datos", "Notas de prueba · 40, 70, 80", "¿Cuántas filas devuelve WHERE nota >= 70?", ["1", "3", "2"], 2, "Tanto 70 como 80 cumplen la condición."],
	"LSIB-2": ["SIS", "Prueba de límites", "Una función acepta valores de 1 a 10", "¿Qué par prueba ambos límites válidos?", ["1 y 10", "0 y 11", "5 y 6"], 0, "El primero y el último valor del intervalo son válidos."],
	"LSIB-4": ["INF", "Red de área local", "Estrella con 4 equipos y un switch", "¿Cuántos enlaces de equipo a switch hacen falta?", ["3", "4", "6"], 1, "Cada equipo usa un enlace al nodo central."],
	"CU-19": ["FIS", "Movimiento uniforme", "Recorrido 12 m · tiempo 3 s", "¿Cuál es la rapidez media?", ["9 m/s", "36 m/s", "4 m/s"], 2, "Divide la distancia recorrida entre el tiempo."],
	"CU-20": ["FIS", "Periodo de un péndulo", "10 oscilaciones en 20 s", "¿Cuánto dura una oscilación?", ["2 s", "10 s", "0.5 s"], 0, "El periodo es el tiempo total dividido entre las oscilaciones."],
	"CU-L-1": ["QMC", "Medición de volumen", "Lecturas de bureta · 3 mL y 18 mL", "¿Qué volumen se dispensó?", ["21 mL", "15 mL", "18 mL"], 1, "Resta la lectura inicial a la final."],
	"CU-L-2": ["QMC", "Densidad de una muestra", "Masa 18 g · volumen 6 mL", "¿Qué densidad tiene la muestra?", ["3 g/mL", "12 g/mL", "108 g/mL"], 0, "La densidad se calcula dividiendo masa entre volumen."],
	"CU-L-3": ["QMC", "Concentración en masa", "5 g de soluto · 0.5 L de solución", "¿Qué concentración tiene la solución?", ["2.5 g/L", "5 g/L", "10 g/L"], 2, "Divide los gramos de soluto entre los litros de solución."],
	"CU-L-4": ["QMC", "Lectura de pH", "Indicador · pH = 4 a 25 °C", "¿Cómo se clasifica la disolución acuosa?", ["Básica", "Ácida", "Neutra"], 1, "A esa temperatura un pH inferior a 7 indica acidez."],
	"CU-L-5": ["QMC", "Volumen y unidades", "Probeta · 250 mL", "¿Cuál es el volumen expresado en litros?", ["0.25 L", "2.5 L", "25 L"], 0, "Un litro equivale a mil mililitros."]
}


static func board(room: String) -> Array:
	var lesson: Array = LESSONS[room]
	return [lesson[1], lesson[2], "E · Resolver la práctica"]


static func workstation(canvas: CanvasItem, pos: Vector2, room: String, detail: int) -> void:
	# Tower with intake slots, headset and LCD. Mouse and keyboard come from the shared monitor.
	var tower := pos + Vector2(3, 3)
	canvas.draw_rect(Rect2(tower, Vector2(10, 24)), Color("#152532"))
	canvas.draw_rect(Rect2(tower + Vector2(1, 2), Vector2(7, 2)), Color("#546376"))
	for i in 4:
		canvas.draw_rect(Rect2(tower + Vector2(2, 10 + i * 3), Vector2(6, 1)), Color("#344957"))
	canvas.draw_rect(Rect2(tower + Vector2(6, 6), Vector2(2, 2)), Color("#70efc5"))
	var screen := pos + Vector2(18, 4)
	if room == "LSIA-1":
		canvas.draw_rect(Rect2(screen, Vector2(26, 12)), Color("#58887b"))
		for i in 6:
			canvas.draw_rect(Rect2(screen + Vector2(i * 4, 10 - i * 2), Vector2(6, 2)), Color("#f4d780"))
		canvas.draw_rect(Rect2(screen + Vector2(12, 3), Vector2(3, 3)), Color("#df5743"))
	elif room == "LSIB-4":
		canvas.draw_rect(Rect2(screen, Vector2(26, 12)), Color("#23344a"))
		for node in [Vector2(2, 2), Vector2(21, 2), Vector2(21, 9), Vector2(2, 9)]:
			canvas.draw_line(screen + node, screen + Vector2(12, 6), Color("#67c29d"), 1)
			canvas.draw_rect(Rect2(screen + node, Vector2(3, 3)), Color("#ffd780"))
	elif room == "LSIB-1":
		for y in [0, 4, 8]:
			for x in [0, 9, 18]:
				canvas.draw_rect(Rect2(screen + Vector2(x, y), Vector2(8, 3)), Color("#76cdbd") if y == 0 else Color("#416e91"))
	if detail % 2 == 0:
		var band := pos + Vector2(49, 6)
		canvas.draw_rect(Rect2(band, Vector2(9, 2)), Color("#213445"))
		for x in [0, 7]:
			canvas.draw_rect(Rect2(band + Vector2(x, 2), Vector2(2, 7)), Color("#213445"))
			canvas.draw_rect(Rect2(band + Vector2(x - 1, 7), Vector2(4, 5)), Color("#1c2834"))


static func experiment(canvas: CanvasItem, pos: Vector2, chemistry: bool) -> void:
	var steel := Color("#324658")
	var glass := Color("#cef6ee")
	var amber := Color("#efc56e")
	canvas.draw_rect(Rect2(pos + Vector2(2, 2), Vector2(136, 26)), Color("#577576") if chemistry else Color("#917353"))
	canvas.draw_rect(Rect2(pos + Vector2(5, 24), Vector2(130, 2)), Color("#cddad9"))
	canvas.draw_rect(Rect2(pos + Vector2(13, 20), Vector2(33, 4)), steel)
	canvas.draw_rect(Rect2(pos + Vector2(18, -10), Vector2(3, 30)), steel)
	canvas.draw_rect(Rect2(pos + Vector2(18, -10), Vector2(26, 3)), steel)
	if chemistry:
		# Graduated burette, clamp, conical flasks, test tubes and a wash basin.
		canvas.draw_rect(Rect2(pos + Vector2(36, -17), Vector2(5, 24)), glass)
		canvas.draw_rect(Rect2(pos + Vector2(37, -9), Vector2(3, 14)), Color("#3eb6ce"))
		for y in range(-15, 4, 4):
			canvas.draw_rect(Rect2(pos + Vector2(35, y), Vector2(3, 1)), steel)
		canvas.draw_rect(Rect2(pos + Vector2(34, 5), Vector2(10, 2)), amber)
		for x in [38, 56]:
			canvas.draw_rect(Rect2(pos + Vector2(x - 2, 10), Vector2(5, 8)), glass)
			for step in 4:
				canvas.draw_rect(Rect2(pos + Vector2(x - step * 2 - 2, 13 + step * 2), Vector2(5 + step * 4, 2)), glass if step < 2 else Color("#eda7a4"))
		for x in [78, 85, 92]:
			canvas.draw_rect(Rect2(pos + Vector2(x, 5), Vector2(4, 15)), glass)
			canvas.draw_rect(Rect2(pos + Vector2(x, 14), Vector2(4, 6)), amber)
		canvas.draw_rect(Rect2(pos + Vector2(74, 12), Vector2(25, 3)), steel)
		canvas.draw_rect(Rect2(pos + Vector2(106, 5), Vector2(24, 15)), glass)
		canvas.draw_rect(Rect2(pos + Vector2(109, 8), Vector2(18, 9)), steel)
		canvas.draw_rect(Rect2(pos + Vector2(116, 1), Vector2(4, 10)), Color("#a3bec6"))
	else:
		canvas.draw_line(pos + Vector2(41, -8), pos + Vector2(52, 13), steel, 2)
		canvas.draw_circle(pos + Vector2(52, 13), 5, amber)
		canvas.draw_rect(Rect2(pos + Vector2(66, 6), Vector2(23, 14)), glass)
		for x in range(68, 88, 4):
			canvas.draw_rect(Rect2(pos + Vector2(x, 6), Vector2(1, 4)), steel)
		canvas.draw_rect(Rect2(pos + Vector2(97, 0), Vector2(35, 21)), steel)
		for x in 25:
			var y := 9 + roundi(5 * sin(x * 0.5))
			canvas.draw_rect(Rect2(pos + Vector2(101 + x, y), Vector2(2, 2)), Color("#86e7bf"))
