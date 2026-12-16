class_name TaskWorkspace
extends Node2D

signal solved  # a task emits this when done; main will connect it to the node's complete()

var group: Group
var list: ElementList
var is_solved := false  # solved fires only once, even if the player keeps moving the group
var title_label := Label.new()  # task title; gets "(solved)" appended on completion

func _init(g: Group, title := "") -> void:
	title_label.text = title
	add_child(title_label)
	group = g
	list = ElementList.new(g, g.elements())  # canonical order, blanks until found
	add_child(group)
	add_child(list)
	group.state_changed.connect(_check_solved)

func _ready() -> void:
	var view := get_viewport_rect().size
	group.position = Vector2(view.x * 0.125, view.y / 2) - group.size / 2  # centered in left quarter
	title_label.position = Vector2(view.x * 0.25, 20)
	list.position = Vector2(view.x * 0.25, 60)  # below the title

func _check_solved(_e) -> void:
	if not is_solved and list.all_found():
		is_solved = true
		title_label.text += " (solved)"
		solved.emit()
