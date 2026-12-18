class_name MultiplicationTable
extends GridContainer

signal hovered(a, b)  # cursor entered the cell for the product a·b
signal completed  # every cell has been filled

var filled := 0
var total: int
var group: Group  # used to compare and label elements

# Cell at row a, column b is for the product a·b (b acts first)
func _init(g: Group, elems: Array) -> void:
	group = g
	total = elems.size() * elems.size()
	columns = elems.size() + 1  # extra column for row headers	columns = elems.size() + 1  # extra column for row headers
	_add_cell("·")  # top-left corner
	for b in elems:
		_add_cell(g.label(b))  # column headers
	for a in elems:
		_add_cell(g.label(a))  # row header
		for b in elems:
			var c := _add_cell("")  # blank product cell
			c.mouse_entered.connect(hovered.emit.bind(a, b))
			c.set_drag_forwarding(Callable(), _can_drop.bind(a, b), _drop.bind(c))  # drops only
			
func _add_cell(text: String) -> Button:
	var c := Button.new()
	c.text = text
	c.custom_minimum_size = Vector2(80, 40)
	add_child(c)
	return c
	
# Only the correct product a·b is accepted (b acts first, then a)
func _can_drop(_pos: Vector2, e, a, b) -> bool:
	return group.same(e, b.then(a))

func _drop(_pos: Vector2, e, cell: Button) -> void:
	if cell.text == "":  # count each cell once, even if dropped on again
		filled += 1
		if filled == total:
			completed.emit()
	cell.text = group.label(e)
