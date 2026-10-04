class_name RegionTemplate
extends Node2D

@onready var player_spawn_point: Marker2D = $PlayerSpawnPoint
@onready var game_play: Node2D = $GamePlay
@onready var enemy_spawner: Node = $Manager/EnemySpawner
@onready var enemy_container: Node2D = $GamePlay/EnemyContainer


## 参数注入
var pr:Dictionary
var big_region_id:String
var region_id:String

## 区域数据
var region_data:RegionData

func _ready() -> void:
	game_play.init()
	enemy_spawner.init(enemy_container)
	print("正在初始化采集区域，区域id为:"+region_id)
	match big_region_id:
		"01":
			region_data = load("res://resources/region/RotgrassPlains/region_%s.tres" % region_id)
	
	for i in pr:
		print("pr."+ i + "   :   " + str(pr[i]))		
		
