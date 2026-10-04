extends Node

@export var enemy_pools:Array[PackedScene]
@export var spawn_interval:float = 1.0
@export var spawn_radius:float = 600.0
@export var max_enemies:int = 50

var enemy_container:Node2D
var player:Node2D

var timer:float = 0.0

func init(_enemy_container):
	player = get_tree().get_first_node_in_group("player")
	enemy_container = _enemy_container

func _process(delta:float) -> void:
	if player == null:
		player = get_tree().get_first_node_in_group("player")
		return

	timer += delta
	if timer < spawn_interval:
		return

	timer = 0.0
	_spawn()


func _spawn() -> void:
	if enemy_container.get_child_count() >= max_enemies:
		return

	if enemy_pools.is_empty():
		return

	var scene:PackedScene = enemy_pools.pick_random()
	var enemy:Node2D = scene.instantiate()
	enemy.init("Slime")
	enemy.global_position = _get_spawn_pos()
	enemy_container.add_child(enemy)


func _get_spawn_pos() -> Vector2:
	var angle := randf() * TAU
	return player.global_position + Vector2(cos(angle), sin(angle)) * spawn_radius
