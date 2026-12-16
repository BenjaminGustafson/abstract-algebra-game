extends Node2D

var workspace := Workspace.new()
var tree: ProgressTree = preload("res://progress/progress_tree.tscn").instantiate()
var current: Node  # view on screen: tree, workspace, or an interior
var last_game: Node = workspace  # last non-tree view, so the toggle can return to it
var toggle := Button.new()  # top-right button between tree and the last game view
var task_views := {}  # ProgressNode -> its task scene, created on first press and kept

func _ready() -> void:
	var groups := [SymmetricGroup.new(3), DihedralGroup.new(3)]
	for i in groups.size():
		workspace.add_group(groups[i], Vector2(200 + 400 * i, 200))  # S3 left, D3 right
	workspace.group_opened.connect(_open)
	tree.task_requested.connect(_launch)
	_show(tree)  # first boot lands on the progression tree
	var layer := CanvasLayer.new()  # draws over whichever view is showing
	toggle.text = "tree"
	toggle.pressed.connect(_toggle)
	layer.add_child(toggle)
	add_child(layer)
	toggle.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE, 10)  # after text, so min size is right

# Switches between the tree and the last game view, and clears the solved highlight
func _toggle() -> void:
	toggle.modulate = Color.WHITE
	_show(last_game if current == tree else tree)

func _open(g: Group) -> void:
	var pos := g.position
	g.get_parent().remove_child(g)
	g.enter_interior()
	var interior := IntraGroupWorkspace.new(g)
	interior.back_requested.connect(_close.bind(interior, g, pos))
	_show(interior)  # replaces the workspace on screen

func _close(interior: IntraGroupWorkspace, g: Group, pos: Vector2) -> void:
	g.get_parent().remove_child(g)
	g.exit_interior()
	g.position = pos
	workspace.content.add_child(g)
	_show(workspace)
	interior.queue_free()


# Swaps the on-screen view. Removed views stay alive but out of the tree, so they get no input
func _show(n: Node) -> void:
	if current:
		remove_child(current)
	current = n
	if n != tree:
		last_game = n
	add_child(n)
	

# Shows the task's scene, creating it on first press and reusing it afterward
func _launch(n: ProgressNode) -> void:
	if not task_views.has(n):
		task_views[n] = n.scene.instantiate()
		task_views[n].solved.connect(n.complete)  # solving unlocks the node's children
		task_views[n].solved.connect(func(): toggle.modulate = Color.GREEN)  # nudge the player back to the map
	_show(task_views[n])
