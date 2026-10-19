extends Node2D
## 剑气脚本

@onready var animation_player: AnimationPlayer = $AnimationPlayer


var weapon_special_effect:Node			# 伤害策略
var attacker_stats:Dictionary			# 玩家属性
var damage_profile:Dictionary			# 武器伤害表达式
var hit_enemies: Array = [] 

func _ready() -> void:
	self.z_index = 100
	animation_player.play("slash")


func init(_weapon_special_effect: Node, start_pos: Vector2, target_pos: Vector2, _attacker_stats:Dictionary, _damage_profile:Dictionary) -> void:
	weapon_special_effect = _weapon_special_effect
	attacker_stats = _attacker_stats
	damage_profile = _damage_profile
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
		enemy = area.get_parent().get_parent()
	elif area.is_in_group("gathering_hurtbox"):
		enemy = area.get_parent().get_parent()
		enemy.take_damage()
		return
	else:
		print("攻击box检测这并不是可攻击的对象，确定这是你想要的？")
		return

	var damage_packet = weapon_special_effect.build_damage_packet(
		attacker_stats,
		enemy.enemy_data_dic,	# 目标属性（敌人）
		damage_profile			# 武器伤害表达式
	)

	enemy.take_damage(damage_packet)
	return
