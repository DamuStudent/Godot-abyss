# scripts/damage_strategies/ranged_strategy.gd
extends DamageStrategy

func calculate_damage(target_stats: Dictionary) -> Dictionary:
	#var base_damage = weapon_data.get("base_damage", 5.0)
	#var dexterity_multiplier = attacker_stats.get("dexterity", 1.0)

	# 距离衰减（距离越远，伤害越低）
	#var distance = target_stats.get("distance", 0.0)
	#var distance_penalty = clamp(1.0 - (distance / 200.0), 0.5, 1.0)  # 200 距离时伤害减半

	# 暴击计算（假设 weapon_data 有 "critical_rate" 字段）
	#var is_critical = randf() < weapon_data.get("critical_rate", 0.1)  # 10% 基础暴击率
	#var critical_multiplier = weapon_data.get("critical_multiplier", 2.0)

	# 计算最终伤害
	#var damage = base_damage * dexterity_multiplier * distance_penalty
	#damage *= critical_multiplier if is_critical else 1.0

	return {}
