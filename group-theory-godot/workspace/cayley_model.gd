class_name CayleyModel
extends RefCounted

var group: Group
var nodes: Array = []  # discovered elements; the index is the node id
var edges: Array[Vector3i] = []  # (from node, to node, slot color id)
var current := 0  # node id the token is on

func _init(g: Group) -> void:
	group = g
	reset()

func reset() -> void:
	nodes = [group.identity()]
	edges = []
	current = 0

# Moves the token along generator gen, adding the node and edge if new
func step(gen, color_id: int) -> void:
	var to := _node_of(gen.then(nodes[current]))  # same rule as Group.apply
	var edge := Vector3i(current, to, color_id)
	if not edges.has(edge):
		edges.append(edge)
	current = to

# Node id of element e, adding a node if it's new
func _node_of(e) -> int:
	for i in nodes.size():
		if group.same(nodes[i], e):
			return i
	nodes.append(e)
	return nodes.size() - 1
