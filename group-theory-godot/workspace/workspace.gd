class_name Workspace
extends Node2D

const ZOOM_MIN := 0.8
const ZOOM_MAX := 4.0
const ZOOM_STEP := 1.1  # scale factor per wheel notch
const CELL := 40

var cells := Vector2i(40, 25)  # 40x25 cells keeps the area at 800x500 px
var panning := false  # true while right mouse button is held

var content := Node2D.new()  # holds zoom/offset; groups will be its children
signal group_opened(g: Group)

var dragged: WorkspaceObject  # object currently held, or null
var grab := Vector2.ZERO  # cursor offset from the group's origin

func _init() -> void:
	add_child(content)

func _ready() -> void:
	get_viewport().size_changed.connect(_clamp)
	var view := get_viewport_rect().size
	# Start at the middle of the clamp range, so there's equal slack on every side
	content.position = (view - Vector2(cells * CELL) * content.scale.x) / 2

# Places any object on the grid
func add_object(o: WorkspaceObject, pos: Vector2) -> void:
	o.position = pos
	content.add_child(o)

# Places a group with its element buttons and, optionally, an open button
func add_group(g: Group, pos: Vector2, openable := true) -> void:
	add_object(g, pos)
	g.overlay.add_child(ElementButtons.new(g, g.elements()))
	if openable:
		var b := Button.new()
		b.text = "open"
		b.position = Vector2(0, -32)  # just above the group's top-left corner
		b.pressed.connect(group_opened.emit.bind(g))
		g.overlay.add_child(b)


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT:
		panning = event.pressed
	elif event is InputEventMouseButton and event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		_zoom(ZOOM_STEP if event.button_index == MOUSE_BUTTON_WHEEL_UP else 1 / ZOOM_STEP)
	elif event is InputEventMouseMotion and panning:
		content.position += event.relative  # pan the content, not the workspace
		_clamp()


func _draw() -> void:
	var t := content.transform  # grid points go through this; shapes stay unscaled
	var r := 1.5 * t.get_scale().x  # dot half-width grows with zoom
	for x in range(cells.x + 1):
		for y in range(cells.y + 1):
			draw_rect(Rect2(t * (Vector2(x, y) * CELL) - Vector2(r, r), Vector2(r, r) * 2), Color.WHITE)  # rects batch

func _zoom(factor: float) -> void:
	var before := content.get_local_mouse_position()  # grid point under the cursor
	content.scale = Vector2.ONE * clampf(content.scale.x * factor, ZOOM_MIN, ZOOM_MAX)
	# After scaling, that point has drifted; shift content to put it back
	content.position += (content.get_local_mouse_position() - before) * content.scale.x
	content.get_children().map(func(c): c.queue_redraw())  # text depends on zoom
	_clamp()  # keep the view inside the grid; also redraws
	
func _clamp() -> void:
	var view := get_viewport_rect().size
	var grid := (Vector2(cells)+Vector2(0,0)) * CELL * content.scale.x  # grid size on screen
	# Corner must stay in [view - grid, 0] so the view never leaves the grid
	content.position = content.position.clamp(view - grid, Vector2(0,0))
	queue_redraw()  # dots are drawn through content's transform

# _unhandled_input so buttons inside an object get clicks first
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		dragged = _object_at(content.get_local_mouse_position()) if event.pressed else null
		if dragged:
			grab = content.get_local_mouse_position() - dragged.position
	elif event is InputEventMouseMotion and dragged:
		var cell := ((content.get_local_mouse_position() - grab) / CELL).round()  # snap to grid
		var limit := Vector2(cells * CELL) - dragged.size  # keep inside the border
		dragged.position = (cell * CELL).clamp(Vector2.ZERO, limit)

func _object_at(p: Vector2) -> WorkspaceObject:
	var kids := content.get_children()
	kids.reverse()  # topmost (last added) first
	for c in kids:
		if c is WorkspaceObject and Rect2(c.position, c.size).has_point(p):
			return c
	return null
