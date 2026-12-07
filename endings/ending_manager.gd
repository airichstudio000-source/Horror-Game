# endings/ending_manager.gd
extends Node

@export var required_clues: int = 3

var clues_found: int = 0
var player_entered_room13: bool = false
var ghost_influence: float = 0.0

func _ready() -> void:
    add_to_group("ending_manager")

func collect_clue() -> void:
    clues_found += 1
    var hud = get_tree().get_first_node_in_group("hud")
    if hud:
        hud.update_objective("Clues found: " + str(clues_found) + "/" + str(required_clues))
    print("Clue collected. Total: ", clues_found)
    
    if clues_found >= required_clues:
        print("All clues found. Good ending path unlocked.")

func enter_room_13() -> void:
    player_entered_room13 = true
    var hud = get_tree().get_first_node_in_group("hud")
    ghost_influence = 0.0
    for key in ["ran_a_lot", "hiding_in_dark", "flipped_lights", "obsessed_with_doors"]:
        if get_tree().get_first_node_in_group("player"):
            ghost_influence += get_tree().get_first_node_in_group("player").get_behavior_score(key)
    
    var is_good_ending = (clues_found >= required_clues and ghost_influence < 25.0)
    if hud:
        hud.show_ending(is_good_ending)
    print("Game ended. Good ending: ", is_good_ending, " (Influence: ", ghost_influence, ")")

func get_ghost_influence() -> float:
    return ghost_influence
