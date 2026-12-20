class_name GeneratorSlots
extends VBoxContainer

signal applied(slot: GeneratorSlot, e)
signal unwired
signal changed

var slots: Array[GeneratorSlot] = []
var width: float
var accepts: Callable  # wire veto, handed to every slot hookup
var add_button := Button.new()

func _init(w: float, accepts_fn: Callable) -> void:
	width = w
	accepts = accepts_fn
	custom_minimum_size.x = w
	add_button.text = "+"
	add_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	add_button.pressed.connect(_add_slot)
	add_child(add_button)
	var pad := Control.new()  # spacer so the (+) clears the bottom border
	pad.custom_minimum_size.y = 8
	add_child(pad)
	_add_slot()  # starts with one empty slot

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.1, 0.1, 0.1))  # same background as Group
	draw_rect(Rect2(Vector2.ZERO, size), Color.WHITE, false)

func _add_slot() -> void:
	var s := GeneratorSlot.new(_free_color(), width)
	for h in s.hookups:
		h.accepts = accepts
	s.applied.connect(applied.emit)
	s.unwired.connect(unwired.emit)
	s.changed.connect(changed.emit)
	s.removed.connect(_remove_slot)
	add_child(s)
	move_child(s, add_button.get_index())  # rows stay above the (+)
	slots.append(s)
	add_button.disabled = slots.size() >= GeneratorSlot.COLORS.size()

func _remove_slot(s: GeneratorSlot) -> void:
	for h in s.hookups:
		h.remove_wire()  # a wired slot reports unwired, which resets the graph
	slots.erase(s)
	s.queue_free()
	add_button.disabled = false

# Lowest palette index no slot is using
func _free_color() -> int:
	var used := slots.map(func(s): return s.color_id)
	for i in GeneratorSlot.COLORS.size():
		if not used.has(i):
			return i
	return -1

# Far end of the first wired slot, or null when nothing is wired
func any_far_end() -> WireHookup:
	for s in slots:
		var far := s.far_end()
		if far:
			return far
	return null

# True if some slot already holds element e of group g
func uses(g: Group, e) -> bool:
	for s in slots:
		var far := s.far_end()
		if far and g.same(far.element, e):
			return true
	return false
