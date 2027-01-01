extends RefCounted

# A placement puzzle. The assignment history is also the undo stack.
const CAPACITY := 6
const JOBS := [3, 2, 4, 2, 3, 4]
var loads := PackedInt32Array([0, 0, 0])
var history: Array[int] = []


func complete() -> bool:
	return history.size() == JOBS.size()


func assign(server: int) -> bool:
	if complete() or server < 0 or server >= loads.size():
		return false
	var cost: int = JOBS[history.size()]
	if loads[server] + cost > CAPACITY:
		return false
	loads[server] += cost
	history.append(server)
	return true


func undo() -> void:
	if not history.is_empty():
		var server: int = history.pop_back()
		loads[server] -= JOBS[history.size()]


func remaining() -> String:
	var queue := PackedStringArray()
	for i in range(history.size(), JOBS.size()):
		queue.append(str(JOBS[i]))
	return "  →  ".join(queue)
