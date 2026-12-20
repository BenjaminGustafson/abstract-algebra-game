class_name CayleyGraph
extends WorkspaceObject

signal stepped  # the token moved along an edge

const RADIUS := 80.0  # of the circle the nodes sit on
const NODE_R := 5.0

var group: Group  # bound by the first wire; null until then
var model: CayleyModel
var all: Array = []  # group.elements(); an element's index here fixes its position
var slots: GeneratorSlots

func _init() -> void:
	size = Vector2(7, 7) * Workspace.CELL
	slots = GeneratorSlots.new(size.x, _accepts)
	slots.position = Vector2(0, size.y)
	slots.applied.connect(_on_applied)
	slots.changed.connect(_on_changed)
	slots.unwired.connect(_on_unwired)
	overlay.add_child(slots)

func is_complete() -> bool:
	return model != null and model.nodes.size() == all.size()

# Wire veto: one group, no duplicate elements, one wire per slot
func _accepts(mine: WireHookup, other: WireHookup) -> bool:
	var g = other.host
	if not (g is Group) or (group != null and g != group):
		return false
	return mine.host.far_end() == null and not slots.uses(g, other.element)

func _bind(g: Group) -> void:
	group = g
	all = g.elements()
	model = CayleyModel.new(g)
	g.set_current(g.identity())  # keep the group in step with the token
	queue_redraw()

func _on_changed() -> void:
	if group == null:
		var far := slots.any_far_end()
		if far:
			_bind(far.host)

func _on_unwired() -> void:
	if model:
		model.reset()
		group.set_current(group.identity())
	if slots.any_far_end() == null:  # nothing wired, so free to bind elsewhere
		group = null
		model = null
		all = []
	queue_redraw()

func _on_applied(slot: GeneratorSlot, e) -> void:
	if model == null:
		return
	model.step(e, slot.color_id)
	stepped.emit()
	queue_redraw()

# Node position: fixed by element index on a circle, e at the top
func _pos(e) -> Vector2:
	var i := 0
	if group:
		i = all.find_custom(func(x): return group.same(x, e))
	var a := TAU * i / maxi(all.size(), 1)
	return size / 2 + RADIUS * Vector2(sin(a), -cos(a))

func _draw() -> void:
	super._draw()
	if model == null:
		_draw_node(_pos(null), "e", true)  # lone e until a group is wired
		return
	for ed in model.edges:
		_draw_edge(_pos(model.nodes[ed.x]), _pos(model.nodes[ed.y]), ed.z)
	for i in model.nodes.size():
		_draw_node(_pos(model.nodes[i]), group.label(model.nodes[i]), i == model.current)

func _draw_node(p: Vector2, s: String, lit: bool) -> void:
	draw_circle(p, NODE_R, Color.YELLOW if lit else Color.WHITE, true, -1.0, true)
	var w := ThemeDB.fallback_font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x
	var out := (p - size / 2).normalized()  # away from the center
	var c := p + out * 16 + Vector2(out.x * w / 2, out.y * 8)  # label center, pushed outward
	draw_text(Vector2(clampf(c.x - w / 2, 4, size.x - w - 4), c.y + 5), s)  # kept inside the box

# Straight edge with an arrowhead just short of the target node
func _draw_edge(a: Vector2, b: Vector2, id: int) -> void:
	var color: Color = GeneratorSlot.COLORS[id]
	if a.is_equal_approx(b):  # identity: a small loop beside the node
		draw_arc(a + (a - size / 2).normalized() * 9, 9, 0, TAU, 20, color, 2.0, true)
		return
	var d := (b - a).normalized()
	var tip := b - d * (NODE_R + 2)  # stops at the node's edge so the head isn't hidden
	draw_line(a, tip, color, 2.0, true)
	draw_colored_polygon(PackedVector2Array([tip, tip - d * 8 + d.orthogonal() * 4, tip - d * 8 - d.orthogonal() * 4]), color)
