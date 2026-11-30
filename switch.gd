extends StaticBody3D



func get_interaction_text(player):
	return "[E] เปิด/ปิดไฟ"


func interact(player):
	if player.mainlight:
		player.mainlight_room.visible = !player.mainlight_room.visible
	print("เปิดไฟ")
