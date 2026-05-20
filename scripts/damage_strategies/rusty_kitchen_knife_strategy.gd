# scripts/damage_strategies/melee_strategy.gd
extends DamageStrategy

## 生锈的菜刀的伤害策略
func calculate_damage(enemy_data: Dictionary) -> Dictionary:
	## result归零
	#set_result_ZERO()
	#
	## 判断敌人是否闪避
	#if if_dodge_rate(enemy_data["enemy_dodge_rate"]):
		#return result
		#
	## 计算基础攻击力（考虑百分比加成和最终增伤）
	#result["final_damage"] = player_stats["base_attack_power"] * (1.0 + player_stats["attack_percentage"])		# 攻击力 = 基础攻击 * （1 + 攻击百分比）
#
	#result["final_damage"] = result["final_damage"] * 1.0
#
	## 判断是否暴击
	#result["final_damage"] = set_critical_chance(result["final_damage"])
		#
	## 判断是否追击（如果暴击了，那就是追击暴击）
	#result["follow_up_damage"] = set_follow_up_chance(result["final_damage"])
#
	## 计算敌人防御后伤害
	#result["final_damage"] = set_damage_after_defense(result["final_damage"],enemy_data["enemy_base_defense"])
	#
	## 计算最终增伤
	#result["final_damage"] = set_final_damage(result["final_damage"])
	#
	#
	#if result["final_damage"] < 0:
		#print("你在搞啥？为什么伤害是特么负数")
		#
	return result
