extends Node2D

@onready var player_spawn_point: Marker2D = $PlayerSpawnPoint
@onready var button: Button = $VBoxContainer/Button

var weapon_change_bool = false
var helmet_change_bool = false
var chest_change_bool = false
var leg_change_bool = false
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var player_scene = preload("res://scenes/entities/player/player.tscn")
	var player = player_scene.instantiate()
	player.global_position = player_spawn_point.global_position
	add_child(player)
	
	# 测试
	button.connect("button_down",_on_button_down)

func _on_button_down() -> void:
	#PlayerManager.player_helmet_id = 4
	
	#DropManager.generate_drop("stage_1",{})				# 掉落物品测试
	#ItemManager.find_armor_by_rarity_stage_id(1,"-1")		# 查找防具测试
	#DropManager._roll_template("weapon",1,"stage_1")
	#DatabaseManager.test()
	#DatabaseManager.select_playerWeapons_table_byId(9)
	#DatabaseManager.select_rarity_weapons_table(2,"1")
	#PlayerManager.player_stats_print()
	SceneManager.goto_main()							# 回主场景
	pass

# Called every frame. 'delta' is the elapsed time since the previous frame.
#func _process(delta: float) -> void:
	#pass


## 切换武器实验按钮
func _on_button_2_button_down() -> void:
	if !weapon_change_bool:
		PlayerManager.player_weapon_id = 15
		weapon_change_bool = !weapon_change_bool
	else:
		PlayerManager.player_weapon_id = 12
		weapon_change_bool = !weapon_change_bool


func _on_button_3_button_down() -> void:
	if !helmet_change_bool:
		PlayerManager.player_helmet_id = 4
		helmet_change_bool = !helmet_change_bool
	else:
		PlayerManager.player_helmet_id = -1
		helmet_change_bool = !helmet_change_bool


func _on_button_4_button_down() -> void:
	if !chest_change_bool:
		PlayerManager.player_chest_id = 5
		chest_change_bool = !chest_change_bool
	else:
		PlayerManager.player_chest_id = -1
		chest_change_bool = !chest_change_bool


func _on_button_5_button_down() -> void:
	if !leg_change_bool:
		PlayerManager.player_leg_id = 6
		leg_change_bool = !leg_change_bool
	else:
		PlayerManager.player_leg_id = -1
		leg_change_bool = !leg_change_bool
