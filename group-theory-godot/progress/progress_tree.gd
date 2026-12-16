@tool
class_name ProgressTree
extends Node2D

signal task_requested(node: ProgressNode)

func _process(_delta: float) -> void:
	queue_redraw()  # nodes can move at any time, including in the editor

func _ready() -> void:
	if Engine.is_editor_hint():
		return
	for n in find_children("*", "ProgressNode", true, false):
		n.video_requested.connect(_play)
		n.task_requested.connect(task_requested.emit)  # forward to main


# Asks the host page to play a video; on desktop it just prints
func _play(link: String) -> void:
	if link == "":
		return  # video node with no link filled in yet
	if OS.has_feature("web"):
		JavaScriptBridge.eval("window.parent.postMessage({video: %s}, '*')" % JSON.stringify(link))  # stringify quotes and escapes the id
	else:
		print("play ", link)

func _draw() -> void:
	for n in find_children("*", "ProgressNode", true, false):
		for m in n.next:
			if m != null:  # an empty slot in the Inspector array is null
				draw_line(_edge(n, true), _edge(m, false), Color.WHITE, 1.5, true)

# Midpoint of a node's right edge (out) or left edge (in), in tree space
func _edge(n: ProgressNode, out: bool) -> Vector2:
	var p := Vector2(n.size.x if out else 0.0, n.size.y / 2)
	return to_local(n.get_global_transform() * p)

func _unhandled_key_input(event: InputEvent) -> void:
	if not Engine.is_editor_hint() and event.pressed and event.keycode == KEY_F9:
		SaveData.reset()
		get_tree().reload_current_scene()  # nodes re-read the now-empty save


# Runs each time main puts the tree back on screen
func _enter_tree() -> void:
	if Engine.is_editor_hint():
		return
	await get_tree().process_frame  # children enter the tree after this node
	for n in find_children("*", "ProgressNode", true, false):
		if n.just_unlocked:
			n.just_unlocked = false
			n.pulse()
