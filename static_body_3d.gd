
extends StaticBody3D



@onready var pivot: Node3D = $"../.."

var is_open: bool = false
var is_animating: bool = false

var tween: Tween


func get_interaction_text(player):
	if not player.has_key:
		return ""
	if is_open:
		return "[E] ปิดประตู"
	return "[E] เปิดประตู"


func interact(player):
	if not player.has_key:
		player.show_message("ประตูล็อค ต้องหากุญแจ")
		return
	
	if is_animating:
		return

	is_animating = true

	var target_rotation = -90.0

	if is_open:
		target_rotation = 0.0

	tween = create_tween()

	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_IN_OUT)

	tween.tween_property(
		pivot,
		"rotation_degrees:y",
		target_rotation,
		0.8
	)

	await tween.finished

	is_open = not is_open
	is_animating = false
