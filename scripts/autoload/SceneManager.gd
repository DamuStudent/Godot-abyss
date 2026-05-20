extends Node

func change_scene(scene_path: String):
	get_tree().change_scene_to_file(
		scene_path
	)
	
func goto_main():
	get_tree().change_scene_to_file(
		"res://scenes/pages/main/main.tscn"
	)
