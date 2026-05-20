extends Node2D

@onready var player_spawn_point: Marker2D = $PlayerSpawnPoint
@onready var button: Button = $Button

var weapon_change_bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var player_scene = preload("res://scenes/enemies/player/player.tscn")
	var player = player_scene.instantiate()
	player.global_position = player_spawn_point.global_position
	add_child(player)
	
	# 测试
	button.connect("button_down",_on_button_down)

func _on_button_down() -> void:
	#DropManager._on_enemy_defeated(Vector2.ZERO)
	#DatabaseManager.select_playerWeapons_table_byId(9)
	#DatabaseManager.select_rarity_weapons_table(2,"1")
	#PlayerManager.player_stats_print()
	SceneManager.goto_main()
	pass

# Called every frame. 'delta' is the elapsed time since the previous frame.
#func _process(delta: float) -> void:
	#pass


## 切换武器实验按钮
func _on_button_2_button_down() -> void:
	if !weapon_change_bool:
		PlayerManager.player_weapon_id = 9
		weapon_change_bool = !weapon_change_bool
	else:
		PlayerManager.player_weapon_id = 8
		weapon_change_bool = !weapon_change_bool
