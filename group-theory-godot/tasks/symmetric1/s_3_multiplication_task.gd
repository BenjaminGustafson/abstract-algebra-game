class_name S3MultiplicationTask
extends TaskWorkspace

var table: MultiplicationTable
var equation := Label.new()  # the hovered cell's product, blank answer
var palette: ElementPalette
var group := SymmetricGroup.new(3)

func _init() -> void:
	super("Complete the multiplication table")
	add_child(group)
	table = MultiplicationTable.new(group, group.elements())
	table.hovered.connect(func(a, b): equation.text = "%s%s = ___" % [group.label(a), group.label(b)])
	add_child(table)
	table.completed.connect(_solve)
	add_child(equation)
	palette = ElementPalette.new(group, group.elements())
	add_child(palette)

func _ready() -> void:
	super()  # places the title
	var view := get_viewport_rect().size
	group.position = Vector2(view.x * 0.125, view.y / 2) - group.size / 2  # centered in left quarter
	palette.position = Vector2(view.x * 0.25, 60)
	equation.position = palette.position + Vector2(150, 0)
	table.position = palette.position + Vector2(150, 40)
	
# Placeholder: the real check (table filled correctly) comes later
func _check_solved(_e) -> void:
	pass
