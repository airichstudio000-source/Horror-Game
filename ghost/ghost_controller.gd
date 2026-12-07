# ghost/ghost_controller.gd - Adaptive Ghost AI
extends Node
class_name GhostController

@export var observation_interval: float = 8.0

var player: Player
var current_state: String = "observing"
var observation_timer: float = 0.0

# Authored events
var events = {
	"lights_on_in_hide": preload("res://events/lights_on_in_hide.tscn"), # example scene with light + sound
	"fake_footsteps": "res://audio/fake_steps.ogg",
	"door_knock_voice": "A soft voice whispers: 'Please... let me in...'",
	"radio_disturbance": "Static + child's laugh",
	"shadow_in_mirror": "A silhouette appears briefly in a mirror",
	"temperature_drop": "Screen desaturates and breath particles appear"
}

var observed_behaviors = {
	"ran_a_lot": 0,
	"hiding_in_dark": 0,
	"flipped_lights": 0,
	"obsessed_with_doors": 0
}

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player")
	assert(player != null, "Player not found")

func _process(delta: float) -> void:
	observation_timer += delta
	if observation_timer > observation_interval:
		_observe_player()
		observation_timer = 0.0
	
	if current_state == "active":
		_execute_ghost_behavior()

func _observe_player() -> void:
	observed_behaviors["ran_a_lot"] += player.behavior_stats["ran_a_lot"] * 0.3
	observed_behaviors["flipped_lights"] += player.behavior_stats["flipped_lights"] * 0.4
	
	# Simple hiding detection (placeholder - expand with room dark checks)
	if !player.is_flashlight_on and player.velocity.length() < 1.0:
		observed_behaviors["hiding_in_dark"] += 1.2
	
	# Choose next event based on highest observed behavior
	var highest = observed_behaviors.keys()[0]
	for key in observed_behaviors:
		if observed_behaviors[key] > observed_behaviors[highest]:
			highest = key
	
	match highest:
		"ran_a_lot":
			_trigger_event("fake_footsteps")
		"hiding_in_dark":
			_trigger_event("lights_on_in_hide")
		"flipped_lights":
			_trigger_event("radio_disturbance")
		"obsessed_with_doors":
			_trigger_event("door_knock_voice")

func _trigger_event(event_name: String) -> void:
	current_state = "active"
	print("GHOST: Triggering event - " + event_name) # replace with actual scene/sound later
	# In full version this would instance scenes, play audio, change lights, etc.
	# For prototype we telegraph clearly then give player 4 seconds to react

func _execute_ghost_behavior() -> void:
	# This runs for a short time after triggering. Real version spawns visual/audio cues.
	pass
