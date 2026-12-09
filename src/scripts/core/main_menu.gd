
extends Control


func _on_open_game_button_pressed() -> void:
	get_tree().change_scene_to_file("res://src/scenes/main/main.tscn")


func _on_open_level_loader_button_pressed() -> void:
	get_tree().change_scene_to_file("res://src/scenes/level_loader/level_loader.tscn")
