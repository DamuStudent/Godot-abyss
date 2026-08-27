extends Node2D

@onready var player_spawn_point: Marker2D = $PlayerSpawnPoint
@onready var game_play: Node2D = $GamePlay
@onready var enemy_spawner: Node = $Manager/EnemySpawner
@onready var enemy_container: Node2D = $GamePlay/EnemyContainer


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	game_play.init()
	enemy_spawner.init(enemy_container)
