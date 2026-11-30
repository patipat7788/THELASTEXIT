
extends CharacterBody3D

# =========================
# MOVEMENT
# =========================

@export_group("Movement")

@export var walk_speed: float = 2.2
@export var sprint_speed: float = 3.8

@export var acceleration: float = 8.0
@export var deceleration: float = 10.0

# =========================
# MOUSE LOOK
# =========================

@export_group("Mouse Look")

@export var mouse_sensitivity: float = 0.002
@export var min_look_angle: float = -80.0
@export var max_look_angle: float = 80.0

# =========================
# STAMINA
# =========================

@export_group("Stamina")

@export var max_stamina: float = 4.0
@export var stamina_recovery: float = 1.5

var stamina: float
var is_sprinting: bool = false

# =========================
# CAMERA
# =========================

@export_group("Camera")

@export var normal_fov: float = 75.0
@export var sprint_fov: float = 80.0
@export var fov_speed: float = 5.0

@export var walk_bob_frequency: float = 5.0
@export var walk_bob_amplitude: float = 0.025
@export var sprint_bob_amplitude: float = 0.045
@export var mainlight_room : OmniLight3D
var camera_base_position: Vector3
var camera_rotation_x: float = 0.0
var bob_time: float = 0.0
@onready var has_fuse: Label = $"../HUD/HasFuse"
@onready var haskey: Label = $"../HUD/HasKey"

@onready var camera: Camera3D = $Camera3D
@onready var raycast: RayCast3D = $Camera3D/RayCast3D
@onready var interaction_label: Label = $"../HUD/InteractionLabel"
var is_showing_message := false
var current_target = null
var has_key= false
var has_Fuse = false
var mainlight = false
var isRun = false
# =========================
# READY
# =========================

func _ready():
	stamina = max_stamina
	has_fuse.visible = false
	haskey.visible = false
	camera.make_current()
	camera_base_position = camera.position
	camera.fov = normal_fov

	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


# =========================
# INTERACTION
# =========================

func try_interact():

	if not is_instance_valid(current_target):
		return

	if current_target.has_method("interact"):
		current_target.interact(self)

func show_message(message: String):
	is_showing_message = true
	interaction_label.text = message
	interaction_label.show()
	await get_tree().create_timer(4.0).timeout
	is_showing_message = false

func lightmain():
	if not mainlight:
		mainlight_room.visible = false
func update_interaction():
	if is_showing_message:
		return
	current_target = null
	interaction_label.hide()

	# ตรวจสอบว่า RayCast ชนอะไรหรือไม่
	if not raycast.is_colliding():
		return

	# รับ Object ที่ RayCast ตรวจพบ
	var target = raycast.get_collider()

	# ป้องกัน Null Instance
	if not is_instance_valid(target):
		return

	# ตรวจสอบ Group
	if not target.is_in_group("Interactable"):
		return

	# กำหนดเป้าหมายปัจจุบัน
	current_target = target

	# ตรวจสอบว่ามีข้อความ Interaction หรือไม่
	if target.has_method("get_interaction_text"):
		var message = target.get_interaction_text(self)
		if message != "":
			interaction_label.text = message
			interaction_label.show()


# =========================
# INPUT
# =========================
func show_item():
	has_fuse.visible = has_Fuse
	haskey.visible = has_key
func _unhandled_input(event):

	# ปล่อยเมาส์ด้วย ESC
	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	# กด E เพื่อ Interaction
	if event.is_action_pressed("interact"):
		try_interact()

	# คลิกเพื่อจับเมาส์ใหม่
	if event is InputEventMouseButton:
		if event.pressed and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

	# หมุนกล้อง
	if event is InputEventMouseMotion:
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:

			rotate_y(-event.relative.x * mouse_sensitivity)

			camera_rotation_x -= event.relative.y * mouse_sensitivity

			camera_rotation_x = clamp(
				camera_rotation_x,
				deg_to_rad(min_look_angle),
				deg_to_rad(max_look_angle)
			)

			camera.rotation.x = camera_rotation_x


# =========================
# PHYSICS
# =========================

func _physics_process(delta):
	update_interaction()
	show_item()
	handle_gravity(delta)
	handle_movement(delta)
	handle_stamina(delta)
	move_and_slide()
	lightmain()

# =========================
# GRAVITY
# =========================

func handle_gravity(delta):

	if not is_on_floor():
		velocity += get_gravity() * delta


# =========================
# MOVEMENT
# =========================

func handle_movement(delta):

	var input_dir = Input.get_vector(
		"left",
		"right",
		"forward",
		"back"
	)

	var direction = (
		transform.basis *
		Vector3(input_dir.x, 0, input_dir.y)
	).normalized()

	# ตรวจสอบว่าสามารถวิ่งได้หรือไม่
	is_sprinting = (
		Input.is_action_pressed("sprint")
		and stamina > 0.0
		and input_dir.length() > 0.1
	)

	var current_speed = walk_speed

	if is_sprinting:
		current_speed = sprint_speed

	var target_velocity: Vector3 = direction * current_speed

	# เร่งและชะลอการเคลื่อนที่
	var rate = acceleration if direction else deceleration

	velocity.x = move_toward(
		velocity.x,
		target_velocity.x,
		rate * delta
	)

	velocity.z = move_toward(
		velocity.z,
		target_velocity.z,
		rate * delta
	)

	handle_camera(delta, input_dir)


# =========================
# STAMINA
# =========================

func handle_stamina(delta):

	if is_sprinting:
		stamina -= delta
	else:
		stamina += stamina_recovery * delta

	stamina = clamp(stamina, 0.0, max_stamina)


# =========================
# CAMERA EFFECTS
# =========================

func handle_camera(delta, input_dir):

	var moving = input_dir.length() > 0.1

	var target_fov = normal_fov

	if is_sprinting:
		target_fov = sprint_fov

	camera.fov = lerp(
		camera.fov,
		target_fov,
		fov_speed * delta
	)

	# Head Bob
	if moving and is_on_floor():

		var frequency = walk_bob_frequency
		var amplitude = walk_bob_amplitude

		if is_sprinting:
			frequency *= 1.3
			amplitude = sprint_bob_amplitude

		bob_time += delta * frequency

		var bob_offset = sin(bob_time) * amplitude

		camera.position.y = lerp(
			camera.position.y,
			camera_base_position.y + bob_offset,
			10.0 * delta
		)

	else:

		camera.position.y = lerp(
			camera.position.y,
			camera_base_position.y,
			10.0 * delta
		)
