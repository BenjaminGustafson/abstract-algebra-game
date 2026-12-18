class_name ElementPalette
extends VBoxContainer

# One draggable button per element; the drag carries the element itself
func _init(g: Group, elems: Array) -> void:
	for e in elems:
		var b := Button.new()
		b.text = g.label(e)
		b.set_drag_forwarding(_drag.bind(b.text, e), Callable(), Callable())  # drag only, no drops
		add_child(b)

func _drag(_pos: Vector2, text: String, e) -> Variant:
	var preview := Button.new()  # ghost that follows the cursor
	preview.text = text
	set_drag_preview(preview)
	return e
