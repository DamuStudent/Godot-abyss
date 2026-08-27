extends Node2D

@onready var player_spawn_point: Marker2D = $Node2D/PlayerSpawnPoint
@onready var point_light_2d: PointLight2D = $Node2D/PointLight2D


func spawn_player() -> void:
	#global_position = get_viewport_rect().size / 2
	var player_scene = preload("res://scenes/enemies/player/player.tscn")
	var player = player_scene.instantiate()
	player.global_position = player_spawn_point.global_position
	add_child(player)
	
	player.add_to_group("player")
	player.set_mode(1)


func _process(delta: float) -> void:
	var t = Time.get_ticks_msec() * 0.002
	point_light_2d.energy = 1.3 + sin(t) * 0.3
	# 微弱颜色波动（高级感）
	var c = Color(0.75, 0.3, 0.8)
	c.r += sin(t * 0.5) * 0.02
	point_light_2d.color = c
