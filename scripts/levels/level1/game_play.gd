extends Node2D

@onready var player_spawn_point: Marker2D = $PlayerSpawnPoint

func init():
	var player_scene = preload("res://scenes/enemies/player/player.tscn")
	var player = player_scene.instantiate()
	player.scale = Vector2(0.5, 0.5)
	player.global_position = player_spawn_point.global_position
	
	add_child(player)
	
	player.add_to_group("player")
	player.can_move = true
	player.set_camera_enabled(true)
	


func _process(delta: float) -> void:
	pass
