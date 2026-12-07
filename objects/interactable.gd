# objects/interactable.gd
extends Node3D
class_name Interactable

@export var prompt_text: String = "Interact"
@export var is_door: bool = false
@export var is_light_switch: bool = false

@onready var interaction_area: Area3D = $InteractionArea

var is_open: bool = false
var player_ref: Player = null

func _ready() -> void:
    if interaction_area:
        interaction_area.connect("body_entered", _on_body_entered)
        interaction_area.connect("body_exited", _on_body_exited)

func interact(player: Player) -> void:
    player_ref = player
    if is_door:
        is_open = !is_open
        # Rotate door placeholder logic would go here
        print("Door toggled. Open: ", is_open)
        player.behavior_stats["obsessed_with_doors"] += 1.2
    elif is_light_switch:
        # Toggle nearby lights
        player.behavior_stats["flipped_lights"] += 1.0
        print("Light switch used.")
    else:
        print("Generic interaction.")

    var hud = get_tree().get_first_node_in_group("hud")
    if hud:
        hud.hide_interaction_prompt()

func _on_body_entered(body: Node3D) -> void:
    var hud = get_tree().get_first_node_in_group("hud")
    if hud and body.is_in_group("player"):
        hud.show_interaction_prompt(prompt_text)

func _on_body_exited(body: Node3D) -> void:
    var hud = get_tree().get_first_node_in_group("hud")
    if hud and body.is_in_group("player"):
        hud.hide_interaction_prompt()
