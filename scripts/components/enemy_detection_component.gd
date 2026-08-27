class_name EnemyChaseComponent
extends Node

@onready var enemy = get_parent()

@export var speed: float = 120.0
@export var reacquire_interval: float = 0.5
@export var stop_distance: float = 150.0

var target: Node = null
var timer: float = 0.0


func init(_speed,_stop_distance):
	speed = _speed
	stop_distance = _stop_distance
	
#func _physics_process(delta: float) -> void:
	#_reacquire_target(delta)
	#_move_towards_target()



# 寻敌逻辑（每隔一段时间刷新）
func _reacquire_target() -> void:

	var player = get_tree().get_first_node_in_group("player")

	if is_instance_valid(player):
		target = player
	else:
		target = null


# 移动逻辑
func _move_towards_target() -> void:
	if target == null:
		return

	if not is_instance_valid(target):
		target = null
		return

	var to_target = target.global_position - enemy.global_position
	var distance = to_target.length()

	if distance <= stop_distance:
		enemy.velocity = Vector2.ZERO
		enemy.move_and_slide()
		return

	var direction = to_target / distance
	enemy.velocity = direction * speed
	enemy.move_and_slide()
