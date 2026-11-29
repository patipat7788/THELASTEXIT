extends Node3D

@export var light: OmniLight3D
func get_interaction_text(player):
	return "[E] เปิดไฟ"
func interact(_player):
	light.visible = true
	print("เก็บกุญแจแล้ว")
