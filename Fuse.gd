extends StaticBody3D




func get_interaction_text(player):
	return "[E] เก็บ Fuse"


func interact(_player):
	_player.has_Fuse = true
	queue_free()
	print("เก็บ Fuse แล้ว")
