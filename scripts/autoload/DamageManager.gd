extends Node


func _ready() -> void:
	pass 

# 处理元素伤害结算
static func resolve_damage_types(
	damage_packet: Dictionary,		# 伤害包中的元素伤害
	resistances: Dictionary,		# 敌人元素抗性
	enemy
) -> Dictionary:
	var result := {
		"crit": damage_packet.get("crit",false),
		"is_dot": damage_packet.get("is_dot",false),
		"total_damage": 0.0,		# 最终总伤害
		"damage_breakdown": {}		# 各元素最终伤害
	}
	# 遍历所有伤害类型
	var damage_types = damage_packet.get("damage_types",{})
	for damage_type in damage_types:
		# 原始伤害
		var base_damage: float = damage_types[damage_type]
		# 获取对应抗性
		var resistance: float = resistances.get(
			damage_type,
			0.0
		)
		# 抗性限制（防止极端数值）
		resistance = clamp(resistance, -1.0, 0.9)
		# 计算最终伤害
		var final_damage := base_damage * (1.0 - resistance)
		# 防止负数
		final_damage = max(final_damage, 0.0)
		# 保存元素最终伤害
		result["damage_breakdown"][damage_type] = final_damage
		# 累加总伤害
		result["total_damage"] += final_damage
		
	# 感电
	if enemy.status_effect_component.get_effect_stack("shock")!= 0:
		result["total_damage"] *= 1.2
		
	# 敌人防御
	
		
	return result



func _process(delta: float) -> void:
	pass
