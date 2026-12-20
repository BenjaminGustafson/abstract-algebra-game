class_name ElementButtons
extends VBoxContainer

var group: Group  # the group whose hookups are watched

# One button per element, stacked below the group g and as wide as it
func _init(g: Group, elems: Array) -> void:
	group = g  # new
	position = Vector2(0, g.size.y)
	custom_minimum_size.x = g.size.x
	for e in elems:
		var b := Button.new()
		b.custom_minimum_size.x = g.size.x / 2  # half width, leaving the sides free for wires
		b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER  # centered in the list
		for x in [-g.size.x / 8, b.custom_minimum_size.x + g.size.x / 8]:  # center of each side strip
			var h := WireHookup.new(Vector2(x, 0))
			h.host = g
			h.element = e
			h.hit_size.x = g.size.x / 4  # strip width: from the button edge to the list edge
			h.wire_changed.connect(_refresh)  # new
			b.add_child(h)  # child of the button, so it stays beside it
			b.resized.connect(func():  # height is only known after layout
				h.position.y = b.size.y / 2
				h.hit_size.y = b.size.y)  # strip is as tall as the button
		b.text = g.label(e)
		b.pressed.connect(func():
			g.apply(e)
			for h in b.get_children():  # the hookups on this button
				if h is WireHookup:
					h.press_partner())
		add_child(b)
	var pad := Control.new()  # empty spacer so the last button clears the bottom border
	pad.custom_minimum_size.y = 8
	add_child(pad)

# Locks the group while any button is wired, and disables the unwired buttons
func _refresh() -> void:
	var wired := func(b): return b.get_children().any(func(h): return h is WireHookup and h.partner != null)
	var buttons := get_children().filter(func(c): return c is Button)
	var any: bool = buttons.any(wired)
	group.locked = any
	for b in buttons:
		b.disabled = any and not wired.call(b)

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.1, 0.1, 0.1))  # same background as Group
	draw_rect(Rect2(Vector2.ZERO, size), Color.WHITE, false)  # same border as Group
