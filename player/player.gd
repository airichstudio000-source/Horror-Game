# player/player.gd
extends CharacterBody3D
class_name Player

@export var speed: float = 4.0
@export var sprint_multiplier: float = 1.7
@export var sensitivity: float = 0.002
@export var flashlight_max_energy: float = 6.0

var look_rotation: Vector2 = Vector2.ZERO
var is_sprinting: bool = false
var flashlight_energy: float = 4.0
var is_flashlight_on: bool = true

# Behavior tracking for ghost
var behavior_stats = {
	"ran_a_lot": 0,
	"hiding_in_dark": 0,
	"flipped_lights": 0,
	"obsessed_with_doors": 0
}

@onready var head: Node3D = $Head
@onready var camera: Camera3D = $Head/Camera3D
@onready var flashlight: SpotLight3D = $Head/Flashlight
@onready var footsteps: AudioStreamPlayer3D = $Footsteps
@onready var interact_ray: RayCast3D = $Head/Camera3D/InteractRay  # Add a RayCast3D child named InteractRay, cast 3m

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	flashlight.light_energy = flashlight_energy
	flashlight.visible = is_flashlight_on

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		look_rotation.x -= event.relative.x * sensitivity
		look_rotation.y = clamp(look_rotation.y - event.relative.y * sensitivity, -1.57, 1.57)
		head.rotation.x = look_rotation.y
		rotation.y = look_rotation.x

	if Input.is_action_just_pressed("flashlight"):
		is_flashlight_on = !is_flashlight_on
		flashlight.visible = is_flashlight_on

	if Input.is_action_just_pressed("interact"):
		_try_interact()

func _physics_process(delta: float) -> void:
	var input_dir = Input.get_vector("left", "right", "forward", "backward")
	var direction = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	is_sprinting = Input.is_action_pressed("sprint")
	var current_speed = speed * (sprint_multiplier if is_sprinting else 1.0)
	
	velocity.x = direction.x * current_speed
	velocity.z = direction.z * current_speed
	
	if is_sprinting and direction.length() > 0.1:
		behavior_stats["ran_a_lot"] += delta
	
	move_and_slide()
	
	# Footsteps placeholder
	if velocity.length() > 0.5 and !footsteps.playing:
		footsteps.pitch_scale = 1.0 if !is_sprinting else 1.4
		footsteps.play()
	
	_update_flashlight_battery(delta)

func _update_flashlight_battery(delta: float) -> void:
	if is_flashlight_on:
		flashlight_energy = max(flashlight_energy - delta * 0.3, 0.5)
		flashlight.light_energy = flashlight_energy
	else:
		flashlight_energy = min(flashlight_energy + delta * 1.2, flashlight_max_energy)
		flashlight.light_energy = flashlight_energy

func _try_interact() -> void:
	if interact_ray.is_colliding():
		var obj = interact_ray.get_collider()
		if obj.has_method("interact"):
			obj.interact(self)

# Called by Ghost when it wants to punish a behavior
func add_behavior_score(key: String, amount: float = 1.0) -> void:
	if behavior_stats.has(key):
		behavior_stats[key] += amount
