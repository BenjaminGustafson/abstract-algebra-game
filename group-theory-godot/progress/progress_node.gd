@tool
class_name ProgressNode
extends Button

enum Kind { VIDEO, TASK }
enum State { LOCKED, UNLOCKED, COMPLETE }

const PREFIX := {Kind.VIDEO: "Video: ", Kind.TASK: "Task: "}
const BORDER := {Kind.VIDEO: Color.RED, Kind.TASK: Color.BLUE}

@export var kind := Kind.TASK:
	set(k):
		kind = k
		_refresh()
@export var label := "":  # text shown on the button, after the Video/Task prefix
	set(l):
		label = l
		_refresh()
@export var next: Array[ProgressNode] = []  # nodes this one points to
@export var state := State.LOCKED:
	set(s):
		state = s
		_refresh()

func _ready() -> void:
	if not Engine.is_editor_hint():  # SaveData doesn't exist in the editor
		state = int(SaveData.get_value("progress", {}).get(name, state))  # JSON gives floats
	_refresh()  # the setter never runs for the default value
	
func _refresh() -> void:
	text = PREFIX[kind] + label
	disabled = state == State.LOCKED  # locked nodes get the greyed-out button style
	modulate = Color.GREEN if state == State.COMPLETE else Color.WHITE
	for s in ["normal", "hover", "pressed", "disabled"]:
		if state == State.UNLOCKED:
			var box: StyleBoxFlat = get_theme_stylebox(s).duplicate()  # keep the default look
			box.set_border_width_all(2)
			box.border_color = BORDER[kind]
			add_theme_stylebox_override(s, box)
		else:
			remove_theme_stylebox_override(s)  # locked and complete use the plain style

# Pressing a video starts it. Pressing a task is a temporary stand-in for solving it
func _pressed() -> void:
	complete()

# Marks this node done and unlocks the locked nodes it points to
func complete() -> void:
	state = State.COMPLETE
	_save()
	for m in next:
		if m != null and m.state == State.LOCKED:
			m.state = State.UNLOCKED
			m._save()

# Writes this node's state into the shared progress dictionary
func _save() -> void:
	var all: Dictionary = SaveData.get_value("progress", {})
	all[String(name)] = state
	SaveData.set_value("progress", all)
