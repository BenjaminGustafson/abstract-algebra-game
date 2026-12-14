extends Node

const PATH := "user://save.json"
var data := {}  # whole save state, one key per system

func _ready() -> void:
	if FileAccess.file_exists(PATH):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		if parsed is Dictionary:  # ignore a corrupt or empty file
			data = parsed

func get_value(key: String, default = null):
	return data.get(key, default)

# Saves on every write, since browsers can kill a tab without warning
func set_value(key: String, value) -> void:
	data[key] = value
	_save()

func _save() -> void:
	var f := FileAccess.open(PATH, FileAccess.WRITE)
	f.store_string(JSON.stringify(data))  # file closes when f goes out of scope

# Debug: wipes all saved state
func reset() -> void:
	data = {}
	_save()
