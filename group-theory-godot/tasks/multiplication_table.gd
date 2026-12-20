class_name MultiplicationTable
extends GridContainer

signal hovered(a, b)  # cursor entered the cell for the product a·b
signal completed  # every cell has been filled

const MAX_WIDTH := 600  # px, the whole table including headers
const MAX_CELL := 72  # px, side of a square cell
const SEP := 4  # px between neighbouring cells
const GAP := 16  # px of extra space between the headers and the grid; holds the divider
const HUE_START := 0.75  # violet
const HUE_END := 0.0  # red
const SAT := 0.45  # low saturation and value keep white text legible
const VAL := 0.45

var filled := 0
var total: int
var group: Group  # used to compare and label elements
var elements: Array  # canonical order; headers and colors follow it
var colors: Array[Color] = []  # one per element, violet to red
var cell_size: int  # side of a cell; shrinks if the table would exceed MAX_WIDTH

# Cell at row a, column b is for the product a·b (b acts first)
func _init(g: Group, elems: Array) -> void:
	group = g
	elements = elems
	var n := elems.size()
	total = n * n
	cell_size = mini(MAX_CELL, floori((MAX_WIDTH - GAP - (n + 1) * SEP) / float(n + 1)))
	columns = n + 2  # row headers, a spacer column, then the products
	add_theme_constant_override("h_separation", SEP)
	add_theme_constant_override("v_separation", SEP)
	for i in n:
		var hue := lerpf(HUE_START, HUE_END, i / float(maxi(n - 1, 1)))
		colors.append(Color.from_hsv(hue, SAT, VAL))
	_add_spacer()  # top-left corner stays empty
	_add_spacer()  # spacer column
	for b in elems:
		_add_header(b)  # column headers
	for i in n + 2:
		_add_spacer()  # spacer row
	for a in elems:
		_add_header(a)  # row header
		_add_spacer()
		for b in elems:
			var c := _add_cell("")  # blank product cell
			c.mouse_entered.connect(hovered.emit.bind(a, b))
			c.set_drag_forwarding(Callable(), _can_drop.bind(a, b), _drop.bind(c))  # drops only

# L-shaped divider through the middle of the spacer column and row
func _draw() -> void:
	var s := get_combined_minimum_size()
	var p := cell_size + SEP + GAP / 2.0
	draw_line(Vector2(p, 0), Vector2(p, s.y), Color.WHITE)
	draw_line(Vector2(0, p), Vector2(s.x, p), Color.WHITE)

func _add_cell(text: String) -> Button:
	var c := Button.new()
	c.text = text
	c.clip_text = true  # long labels get clipped instead of stretching the cell
	c.custom_minimum_size = Vector2(cell_size, cell_size)
	add_child(c)
	return c

# Draggable, colored header for element e
func _add_header(e) -> void:
	var b := _add_cell(group.label(e))
	_tint(b, _color_of(e))
	b.set_drag_forwarding(_drag.bind(e), Callable(), Callable())  # drag only, no drops

func _add_spacer() -> void:
	var s := Control.new()
	s.custom_minimum_size = Vector2(GAP, GAP)
	s.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(s)

func _color_of(e) -> Color:
	return colors[elements.find_custom(func(x): return group.same(x, e))]

# Flat colored background in every state; hover is a lighter shade
func _tint(b: Button, color: Color) -> void:
	for s in ["normal", "hover", "pressed"]:
		var box := StyleBoxFlat.new()
		box.bg_color = color.lightened(0.2) if s == "hover" else color
		box.set_corner_radius_all(3)
		box.set_content_margin_all(4)
		b.add_theme_stylebox_override(s, box)

# The drag carries the element itself
func _drag(_pos: Vector2, e) -> Variant:
	var preview := Button.new()  # ghost that follows the cursor
	preview.text = group.label(e)
	preview.custom_minimum_size = Vector2(cell_size, cell_size)
	_tint(preview, _color_of(e))
	set_drag_preview(preview)
	return e

# Only the correct product a·b is accepted (b acts first, then a)
func _can_drop(_pos: Vector2, e, a, b) -> bool:
	return group.same(e, b.then(a))

func _drop(_pos: Vector2, e, cell: Button) -> void:
	var first := cell.text == ""  # count each cell once, even if dropped on again
	cell.text = group.label(e)
	_tint(cell, _color_of(e))
	if first:
		filled += 1
		if filled == total:
			completed.emit()
