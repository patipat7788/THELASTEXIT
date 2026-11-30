extends StaticBody3D


# Called when the node enters the scene tree for the first time.
func get_interaction_text(player):
	if player.mainlight :
		return ""
	return "[E] เปิดไฟ"


func interact(_player):
	if _player.mainlight:
		return
	_player.mainlight = true

	print("เปิดไฟแล้ว")
