@abstract
class_name Group
extends WorkspaceObject

signal state_changed(element)

var current
var locked := false  # true while any element button is wired; unwired buttons are disabled

# Every element, identity first
@abstract func elements() -> Array

func identity():
	return elements()[0]

func set_current(e) -> void:
	current = e
	queue_redraw()
	state_changed.emit(e)

# Applies element e to the current state; e must provide then() (true for Permutation)
func apply(e) -> void:
	set_current(e.then(current))

func same(a, b) -> bool: return a == b
func label(e) -> String: return str(e)
