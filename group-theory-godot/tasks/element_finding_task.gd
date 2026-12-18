class_name ElementFindingTask
extends TaskWorkspace

var group: Group
var list: ElementList

func _init(g: Group, title := "") -> void:
	super(title)
	group = g
	list = ElementList.new(g, g.elements())  # canonical order, blanks until found
	add_child(group)
	add_child(list)
	group.state_changed.connect(_check_solved)

func _ready() -> void:
	super()  # places the title
	var view := get_viewport_rect().size
	group.position = Vector2(view.x * 0.125, view.y / 2) - group.size / 2  # centered in left quarter
	list.position = Vector2(view.x * 0.25, 60)  # below the title

# Solved once every element has been found
func _check_solved(_e) -> void:
	if list.all_found():
		_solve()
