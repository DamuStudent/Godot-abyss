extends Node2D

@onready var player_spawn_point: Marker2D = $PlayerSpawnPoint
@onready var player_camera: Camera2D = $PlayerCamera

var player

func player_init():
	var player_scene = preload("res://scenes/entities/player/player.tscn")
	player = player_scene.instantiate()
	player.scale = Vector2(0.5, 0.5)
	player.global_position = player_spawn_point.global_position

	add_child(player)


	player.add_to_group("player")
	player.can_move = true
	player_camera.follow(player)
	

	

func gathering_init(gathering_data:GatheringData):
	
	
	if gathering_data == null:
		return
	
	var gathering_area_scene = preload("res://scenes/region/gathering/gathering_area.tscn")
	var gathering_area = gathering_area_scene.instantiate()
	
	# 注入采集物数据
	gathering_area.init_gathering(gathering_data)

	# 添加到 Gameplay 下
	self.add_child(gathering_area)

	# 在当前区域内随机选择一个圆形分布位置，radius:500 为方便调试的值
	
	#var radius: float = 20000.0
	var radius: float = 500.0
	var angle: float = randf_range(0.0, TAU)
	var distance: float = sqrt(randf()) * radius

	var random_position: Vector2 = Vector2.RIGHT.rotated(angle) * distance
	gathering_area.position = random_position
	
	
	## 箭头
	
	var target_arrow_scene = preload("res://scenes/region/gathering/target_arrow.tscn")
	var target_arrow = target_arrow_scene.instantiate()
	
	self.add_child(target_arrow)
	target_arrow.set_target(gathering_area)
	
