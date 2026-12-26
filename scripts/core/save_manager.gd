extends RefCounted
class_name SaveManager

# 纯数据序列化与 JSON 存档读写模块（与 run_save.json / meta_save.json v1 格式完全兼容）

static func encode_value(value: Variant) -> Variant:
	if value is Vector2:
		return {"__type": "Vector2", "x": value.x, "y": value.y}
	if value is Vector2i:
		return {"__type": "Vector2i", "x": value.x, "y": value.y}
	if value is Color:
		return {"__type": "Color", "r": value.r, "g": value.g, "b": value.b, "a": value.a}
	if value is Dictionary:
		var out: Dictionary = {}
		for key in value.keys():
			out[str(key)] = encode_value(value[key])
		return out
	if value is Array:
		var arr: Array = []
		for item in value:
			arr.append(encode_value(item))
		return arr
	if value == null or value is String or value is bool or value is int or value is float:
		return value
	return str(value)

static func decode_value(value: Variant) -> Variant:
	if value is Array:
		var arr: Array = []
		for item in value:
			arr.append(decode_value(item))
		return arr
	if value is Dictionary:
		var dict_value: Dictionary = value
		var marker := str(dict_value.get("__type", ""))
		if marker == "Vector2":
			return Vector2(float(dict_value.get("x", 0.0)), float(dict_value.get("y", 0.0)))
		if marker == "Vector2i":
			return Vector2i(int(dict_value.get("x", 0)), int(dict_value.get("y", 0)))
		if marker == "Color":
			return Color(float(dict_value.get("r", 1.0)), float(dict_value.get("g", 1.0)), float(dict_value.get("b", 1.0)), float(dict_value.get("a", 1.0)))
		var out: Dictionary = {}
		for key in dict_value.keys():
			out[str(key)] = decode_value(dict_value[key])
		return out
	return value

static func encode_grid_map(source: Dictionary) -> Array:
	var out: Array = []
	for cell in source.keys():
		if not (cell is Vector2i):
			continue
		var c: Vector2i = cell
		out.append({"x": c.x, "y": c.y, "data": encode_value(source[cell])})
	return out

static func restore_grid_map(target: Dictionary, encoded: Variant) -> void:
	target.clear()
	if not encoded is Array:
		return
	for item in encoded:
		if not item is Dictionary:
			continue
		var entry: Dictionary = item
		var cell := Vector2i(int(entry.get("x", -1)), int(entry.get("y", -1)))
		if cell.x < 0 or cell.y < 0:
			continue
		target[cell] = decode_value(entry.get("data", {}))

static func file_exists(path: String) -> bool:
	return FileAccess.file_exists(path)

static func read_json_variant(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		return null
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return null
	var text := file.get_as_text()
	file.close()
	return JSON.parse_string(text)

static func write_json_file(path: String, data: Variant) -> bool:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(data))
	file.close()
	return true

static func remove_file(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
