extends Node2D

@onready var player_spawn_point: Marker2D = $Shop/Player1/PlayerSpawnPoint
@onready var player_fly_point: Marker2D = $Shop/Player2/PlayerFlyPoint
@onready var canvas_layer: CanvasLayer = $"../CanvasLayer"
@onready var player_1: Node2D = $Shop/Player1
@onready var player_2: Node2D = $Shop/Player2
@onready var ui: CanvasLayer = $"../UI"
@onready var effect_red_light: PointLight2D = $Shop/特效

const RAGDOLL_SCENE = preload("res://scenes/entities/player/player_ragdoll.tscn")

func _ready() -> void:
	effect_red_light.visible = false


func spawn_player() -> void:
	#global_position = get_viewport_rect().size / 2
	var player_scene = preload("res://scenes/entities/player/player.tscn")
	var player = player_scene.instantiate()
	player.global_position = player_spawn_point.global_position
	player_1.add_child(player)
	
	player.add_to_group("player")
	player.set_mode(1)




# 直面深渊吧孩子！
func _on_button_2_pressed() -> void:
	#_on_enter_region({},"","")
	var region_select_page_scenes = load("res://scenes/pages/region_select_pages/RegionSelectPage.tscn")
	var region_select_page = region_select_page_scenes.instantiate()
	
	canvas_layer.add_child(region_select_page)
	region_select_page.enter_region.connect(_on_enter_region)


func _on_enter_region(final_pr:Dictionary,big_region_id:String,region_id:String,gathering_data:GatheringData) -> void:
	for child in canvas_layer.get_children():
		child.queue_free()
	ui.visible = false
	await get_tree().create_timer(1.0).timeout ## 转场
	var player = get_tree().get_first_node_in_group("player")

	var tween = create_tween()
	tween.tween_property(
		player,
		"global_position",
		player.global_position + Vector2(0, 250),
		1.5
	)
	await tween.finished
	create_ragdoll()
	await get_tree().create_timer(2.0).timeout ## 掉下去
	
	effect_red_light.visible = true
	effect_red_light.energy = 0.0
	tween = create_tween()
	
	# 第一阶段：快速亮起
	var tween_in = create_tween()
	tween_in.set_parallel()
	tween_in.tween_property(effect_red_light, "energy", 4.0, 0.2)
	tween_in.tween_property(effect_red_light, "scale", Vector2(8, 8), 0.2)

	await tween_in.finished

	# 第二阶段：慢慢熄灭
	var tween_out = create_tween()
	tween_out.set_parallel()
	tween_out.tween_property(effect_red_light, "energy", 0.0, 2.0)
	tween_out.tween_property(effect_red_light, "scale", Vector2(7, 7), 2.0)

	await tween_out.finished

	effect_red_light.visible = false
	
	await get_tree().create_timer(1.0).timeout ## 转场
	
	SceneManager.goto_region(final_pr,big_region_id,region_id,gathering_data)
	
	
## 创造布娃娃
func create_ragdoll() -> void:
	var ragdoll = RAGDOLL_SCENE.instantiate()
	#ragdoll.scale *= Vector2(-1,1)
	player_2.add_child(ragdoll)

	# 在 PointLight2D 的位置生成
	#ragdoll.scale = Vector2(0.25,0.25)
	ragdoll.global_position = player_fly_point.global_position

	# 给所有身体部件向右上方的初速度
	for body in ragdoll.get_children():
		if body is RigidBody2D:
			body.linear_velocity = Vector2(600, -600)

	# 给躯干旋转
	var torso: RigidBody2D = ragdoll.get_node("头")
	torso.angular_velocity = 25.0
	
