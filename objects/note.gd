# objects/note.gd
extends Node3D
class_name Note

@export var note_title: String = "Guest Note"
@export_multiline var note_text: String = "The date is December 7, 2026.\nI keep hearing footsteps in the corridor at night."

@onready var interaction_area: Area3D = $InteractionArea

func _ready() -> void:
    if interaction_area:
        interaction_area.connect("body_entered", _on_body_entered)
        interaction_area.connect("body_exited", _on_body_exited)

func interact(player: Player) -> void:
    var hud = get_tree().get_first_node_in_group("hud")
    if hud:
        hud.show_note(note_title, note_text)
    # Play paper sound placeholder
    print("Note read: " + note_title)

func _on_body_entered(body: Node3D) -> void:
    var hud = get_tree().get_first_node_in_group("hud")
    if hud and body.is_in_group("player"):
        hud.show_interaction_prompt("Read Note")

func _on_body_exited(body: Node3D) -> void:
    var hud = get_tree().get_first_node_in_group("hud")
    if hud and body.is_in_group("player"):
        hud.hide_interaction_prompt()
