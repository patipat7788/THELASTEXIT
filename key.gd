extends StaticBody3D



@onready var key: Node3D = $"../../../../../.."


func get_interaction_text(player):
	return "[E] เก็บกุญแจ"


func interact(_player):
	_player.has_key = true
	key.queue_free()
	print("เก็บกุญแจแล้ว")
