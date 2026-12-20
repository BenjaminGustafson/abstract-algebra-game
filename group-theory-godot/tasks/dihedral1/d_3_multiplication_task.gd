class_name D3MultiplicationTask
extends TaskWorkspace

var table: MultiplicationTable
var equation := Label.new()  # the hovered cell's product, blank answer
var group := DihedralGroup.new(3)

## TODO: Duplicate code from s_3 task
func _init() -> void:
	super("Complete the multiplication table")
	add_child(group)
	table = MultiplicationTable.new(group, group.elements())
	table.hovered.connect(func(a, b): equation.text = "%s%s = ___" % [group.label(a), group.label(b)])
	add_child(table)
	table.completed.connect(_solve)
	add_child(equation)

func _ready() -> void:
	super()  # places the title
	var view := get_viewport_rect().size
	group.position = Vector2(view.x * 0.125, view.y / 2) - group.size / 2  # centered in left quarter
	var t := table.get_combined_minimum_size()
	table.position = ((view - t) / 2).floor()  # centered in the canvas
	equation.position = table.position + Vector2(0, t.y + 8)  # just below the table0-
