@tool
class_name ProgressNode
extends Button

enum Kind { VIDEO, TASK }
enum State { LOCKED, UNLOCKED, COMPLETE }

const PREFIX := {Kind.VIDEO: "Video: ", Kind.TASK: "Task: "}
const BORDER := {Kind.VIDEO: Color.RED, Kind.TASK: Color.BLUE}

signal video_requested(link: String)
@export var link := ""  # YouTube video id, e.g. "dQw4w9WgXcQ"; videos only

signal task_requested(node: ProgressNode)
@export var scene: PackedScene  # bespoke workspace for this task; tasks only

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

var just_unlocked := false  # set while the tree is off screen; consumed when it returns

func _ready() -> void:
	if not Engine.is_editor_hint():  # SaveData doesn't exist in the editor
		state = int(SaveData.get_value("progress", {}).get(name, state))  # JSON gives floats
	_refresh()  # the setter never runs for the default value
	autowrap_mode = TextServer.AUTOWRAP_WORD_SMART  # wrap long labels to the button's width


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

func _pressed() -> void:
	if kind == Kind.VIDEO:
		video_requested.emit(link)
		complete()
	elif scene:
		task_requested.emit(self)  # the task's scene will call complete() when solved
	else:
		complete()  # placeholder for tasks that have no scene yet


# Marks this node done and unlocks the locked nodes it points to
func complete() -> void:
	state = State.COMPLETE
	_save()
	for m in next:
		if m != null and m.state == State.LOCKED:
			m.state = State.UNLOCKED
			m._save()
			if m.is_inside_tree():
				m.pulse()  # tree is on screen, so pulse now
			else:
				m.just_unlocked = true  # pulse when the tree comes back



# Writes this node's state into the shared progress dictionary
func _save() -> void:
	var all: Dictionary = SaveData.get_value("progress", {})
	all[String(name)] = state
	SaveData.set_value("progress", all)

# Brief grow-and-shrink to draw the eye
func pulse() -> void:
	pivot_offset = size / 2  # scale around the center
	var t := create_tween()
	t.tween_property(self, "scale", Vector2.ONE * 1.3, 0.2)
	t.tween_property(self, "scale", Vector2.ONE, 0.2)
