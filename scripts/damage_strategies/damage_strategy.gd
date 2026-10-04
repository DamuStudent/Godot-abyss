class_name DamageStrategy extends Object
## 可能的伤害包格式 be like:
#{
	#"crit": true,
	#"crit_multiplier": 1.5,
	#"damage_types": {
		#"physical": 150.0
	#},
	#"status_effects": [
		#{
			#"type":"bleed",
			#"duration":5.0,
			#"tick_interval":1.0,
			#"damage_type":"physical",
			#"damage_per_tick":20.0,
			#"stackable":true,
			#"max_stack":5
		#}
	#]
#}

## 创建伤害包
func build_damage_packet(
	attacker_stats: Dictionary,				# 攻击者属性（玩家）
	target_stats: Dictionary,				# 目标属性（敌人）
	weapon_damage_profile: Dictionary		# 武器伤害表达式
) -> Dictionary:

	var packet := {}
	var crit := DamageManager.is_critical(attacker_stats)												# 暴击变量，要传递给各元素伤害的
	var dodge := DamageManager.is_dodge(target_stats)
	
	packet["crit"] = crit																# 是否暴击
	packet["dodge"] = dodge
	packet["crit_multiplier"] = attacker_stats.get("critical_damage",1.5)				# 暴击倍率

	# 各元素伤害
	packet["damage_types"] = DamageManager.build_damage_types(attacker_stats, weapon_damage_profile, crit, packet["crit_multiplier"])

	# 异常状态实例
	packet["status_effects"] = DamageManager.build_status_effects(attacker_stats,target_stats)
	
	#print(packet)

	return packet
