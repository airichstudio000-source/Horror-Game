# ui/hud.gd
extends CanvasLayer

@onready var objective_label: Label = $ObjectiveLabel
@onready var interaction_prompt: Label = $InteractionPrompt
@onready var ending_screen: Control = $EndingScreen
@onready var ending_title: Label = $EndingScreen/Title
@onready var ending_text: Label = $EndingScreen/Text

var current_objective: String = "Enter the hotel and find Room 13."

func _ready() -> void:
    update_objective(current_objective)
    interaction_prompt.visible = false
    ending_screen.visible = false

func update_objective(new_objective: String) -> void:
    current_objective = new_objective
    objective_label.text = "Objective: " + current_objective

func show_interaction_prompt(text: String) -> void:
    interaction_prompt.text = "[E] " + text
    interaction_prompt.visible = true

func hide_interaction_prompt() -> void:
    interaction_prompt.visible = false

func show_ending(is_good_ending: bool) -> void:
    ending_screen.visible = true
    Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    if is_good_ending:
        ending_title.text = "YOU ESCAPED"
        ending_text.text = "You pieced together the clues and left the hotel unharmed.\nThe ghost finally found peace."
        ending_title.modulate = Color(0.2, 1.0, 0.4)
    else:
        ending_title.text = "CHECKED OUT"
        ending_text.text = "The ghost learned your every habit.\nIt used them against you in Room 13."
        ending_title.modulate = Color(1.0, 0.3, 0.2)
