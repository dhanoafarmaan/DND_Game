extends CharacterBody3D

@onready var mesh_instance: MeshInstance3D = $MeshInstance3D

var default_material: Material
var selected_material: StandardMaterial3D

var current_tile: Vector2i = Vector2i(0, 0)
var movement_allowance: float = 30.0
var remaining_movement: float = 30.0

const SPEED = 5.0
const JUMP_VELOCITY = 4.5

func _ready() -> void:
	default_material = mesh_instance.material_override

	selected_material = StandardMaterial3D.new()
	selected_material.albedo_color = Color.YELLOW


func set_selected(selected: bool) -> void:
	if selected:
		mesh_instance.material_override = selected_material
	else:
		mesh_instance.material_override = default_material

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var input_dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)

	move_and_slide()
