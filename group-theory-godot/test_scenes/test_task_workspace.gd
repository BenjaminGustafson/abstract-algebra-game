extends Node2D

func _ready() -> void:
	var t := ElementFindingTask.new(SymmetricGroup.new(3), "Test")
	t.solved.connect(func(): print("solved"))
	add_child(t)
