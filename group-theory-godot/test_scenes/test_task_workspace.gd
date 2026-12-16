extends Node2D

func _ready() -> void:
	var t := TaskWorkspace.new(SymmetricGroup.new(3))
	t.solved.connect(func(): print("solved"))
	add_child(t)
