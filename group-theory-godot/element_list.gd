class_name ElementList
extends VBoxContainer

var group: Group
var elements: Array  # canonical order, supplied by the caller
var names: Array[Label] = []  # one name label per row; blank until found

func _init(g: Group, elems: Array) -> void:
	group = g
	elements = elems
	for e in elems:
		var row := HBoxContainer.new()  # later columns become extra children of the row
		var l := Label.new()
		l.custom_minimum_size.x = 100  # holds the column width while the name is blank
		row.add_child(l)
		add_child(row)
		names.append(l)
	g.state_changed.connect(_on_state_changed)
	_on_state_changed(g.current)  # the starting state counts as discovered

func _on_state_changed(e) -> void:
	for i in elements.size():
		if group.same(elements[i], e):
			names[i].text = group.label(elements[i])  # text stays once set

# True once every row has a name
func all_found() -> bool:
	return names.all(func(l): return l.text != "")
