class_name GeneratorSlot
extends HBoxContainer

const COLORS := [Color.TOMATO, Color.DEEP_SKY_BLUE, Color.ORCHID, Color.ORANGE, Color.AQUAMARINE]  # also the edge colors

signal applied(slot: GeneratorSlot, e)  # the generator was pressed, here or at the far end
signal unwired  # the slot lost its generator
signal changed  # a wire was added or removed
signal removed(slot: GeneratorSlot)  # the (x) was pressed

var color_id: int
var button := Button.new()
var hookups: Array[WireHookup] = []
var _had_generator := false

func _init(id: int, width: float) -> void:
	color_id = id
	custom_minimum_size.x = width / 2  # centered, leaving the sides free for wires
	size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var swatch := ColorRect.new()
	swatch.color = COLORS[id]
	swatch.custom_minimum_size.x = 8
	add_child(swatch)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.pressed.connect(_press)
	add_child(button)
	var del := Button.new()
	del.text = "x"
	del.pressed.connect(removed.emit.bind(self))
	add_child(del)
	for x in [-width / 8, width / 2 + width / 8]:  # center of each side strip
		var h := WireHookup.new(Vector2(x, 0))
		h.host = self
		h.hit_size.x = width / 4
		h.wire_changed.connect(_sync)
		add_child(h)
		hookups.append(h)
	resized.connect(_fit_hookups)  # height is only known after layout
	_sync()

func _fit_hookups() -> void:
	for h in hookups:
		h.position.y = size.y / 2
		h.hit_size.y = size.y

# Far end of this slot's wire, or null when the slot is empty
func far_end() -> WireHookup:
	for h in hookups:
		if h.partner:
			return h.partner
	return null

# Called through a wire when the far-end element is pressed
func apply(e) -> void:
	applied.emit(self, e)

func _press() -> void:
	var far := far_end()
	if far == null:
		return
	applied.emit(self, far.element)
	for h in hookups:
		h.press_partner()  # also press the element at the far end

# Refreshes elements, label and button state after a wire change
func _sync() -> void:
	for h in hookups:
		h.element = h.partner.element if h.partner else null  # the slot's element is its partner's
	var far := far_end()
	button.disabled = far == null
	button.text = "-" if far == null else far.host.label(far.element)
	if _had_generator and far == null:
		unwired.emit()
	_had_generator = far != null
	changed.emit()
