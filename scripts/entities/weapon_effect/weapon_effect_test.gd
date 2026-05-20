extends Node2D

@onready var animation_player: AnimationPlayer = $AnimationPlayer


var weapon_special_effect:Node			# 伤害策略
var attacker_stats:Dictionary
var hit_enemies: Array = [] 

func _ready() -> void:
	self.z_index = 100
	animation_player.play("slash")


func init(_weapon_special_effect: Node, start_pos: Vector2, target_pos: Vector2, _attacker_stats:Dictionary) -> void:
	weapon_special_effect = _weapon_special_effect
	attacker_stats = _attacker_stats
	global_position = start_pos
	# 计算剑气方向（朝目标点）
	if(start_pos.x > target_pos.x):
		scale.y *= -1
	var direction = (target_pos - start_pos).normalized()
	var angle = direction.angle() 
	rotation= angle
	

func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	self.queue_free()


func _on_area_2d_area_entered(area: Area2D) -> void:
	var enemy
	if area.is_in_group("enemy_hurtbox"):
		enemy = area.get_parent()
	else:
		print("攻击box检测这并不是可攻击的对象，确定这是你想要的？")
		return

	var damage_data:Dictionary = weapon_special_effect.calculate_damage(enemy.enemy_data,attacker_stats)

	enemy.take_damage(damage_data)
