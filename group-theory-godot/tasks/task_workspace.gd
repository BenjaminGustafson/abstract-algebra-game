@abstract
class_name TaskWorkspace
extends Node2D

signal solved  # a task emits this when done; main will connect it to the node's complete()

var is_solved := false  # solved fires only once
var title_label := Label.new()  # task title; gets "(solved)" appended on completion

func _init(title := "") -> void:
	title_label.text = title
	add_child(title_label)

func _ready() -> void:
	title_label.position = Vector2(get_viewport_rect().size.x * 0.25, 20)

# Marks the task done; later calls do nothing
func _solve() -> void:
	if is_solved:
		return
	is_solved = true
	title_label.text += " (solved)"
	solved.emit()
