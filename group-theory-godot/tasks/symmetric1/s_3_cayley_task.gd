class_name S3CayleyTask
extends TaskWorkspace

var workspace := Workspace.new()
var group := SymmetricGroup.new(3)
var graph := CayleyGraph.new()

func _init() -> void:
	super("Choose generators to reach all six permutations")
	add_child(workspace)
	var mid := Vector2(workspace.cells * Workspace.CELL) / 2  # grid center
	workspace.add_group(group, mid + Vector2(-400, -200), false)  # no open button here
	workspace.add_object(graph, mid + Vector2(-40, -200))
	graph.stepped.connect(_check_solved)

# Solved once every element is a node
func _check_solved() -> void:
	if graph.is_complete():
		_solve()
