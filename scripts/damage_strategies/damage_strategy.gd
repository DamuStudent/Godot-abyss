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
	attacker_stats: Dictionary,		# 攻击者属性（玩家）
	target_stats: Dictionary,		# 目标属性（敌人）
	weapon_damage_profile: Dictionary		# 武器伤害表达式
) -> Dictionary:

	var packet := {}
	var crit := is_critical(attacker_stats)												# 暴击变量，要传递给各元素伤害的
	
	packet["crit"] = crit																# 是否暴击
	packet["crit_multiplier"] = attacker_stats.get("critical_damage",1.5)				# 暴击倍率

	# 各元素伤害
	packet["damage_types"] = build_damage_types(attacker_stats, weapon_damage_profile, crit, packet["crit_multiplier"])

	# 异常状态实例
	packet["status_effects"] = build_status_effects(attacker_stats,target_stats)

	return packet


# 构建元素伤害
func build_damage_types(
	attacker_stats: Dictionary,		# 攻击者属性
	weapon_damage_profile: Dictionary,		# 武器伤害表达式
	crit: bool,						# 是否暴击
	crit_multiplier: float			# 暴击倍率
) -> Dictionary:

	var damage_types := {}

	# 玩家攻击力
	var attack_power:float = attacker_stats.get(
		"attack_power",
		0.0
	)

	# 遍历伤害表达式
	for damage_type in weapon_damage_profile:
		var ratio:float = weapon_damage_profile[damage_type]		# 当前元素占比
		var damage := attack_power * ratio					# 根据武器伤害表达式 算出来的 某一元素的伤害的基础伤害
		damage *= get_damage_multiplier(					# 元素增伤
			attacker_stats,
			damage_type
		)
		# 暴击增伤
		if crit:
			damage *= crit_multiplier
		damage_types[damage_type] = damage
	return damage_types


# 获取元素伤害增幅
func get_damage_multiplier(
	attacker_stats: Dictionary,		# 攻击者属性
	damage_type: String				# 当前伤害类型
) -> float:
	match damage_type:
		"physical":
			return (
				1.0 
				+ attacker_stats.get(
					"physical_damage",
					0.0
				)					# 物理伤害增幅
			)

		"fire":
			return (
				1.0 
				+ attacker_stats.get(
					"fire_damage",
					0.0
				)					# 火焰伤害增幅
				+ attacker_stats.get("global_elements_damage",0.0)					# 全局元素增伤
			) 

		"ice":
			return (
				1.0 
				+ attacker_stats.get(
					"ice_damage",
					0.0
				)
				+ attacker_stats.get(
					"global_elements_damage",
					0.0
				)
			)

		"lightning":
			return (
				1.0 
				+ attacker_stats.get(
					"lightning_damage",
					0.0
				)
				+ attacker_stats.get(
					"global_elements_damage",
					0.0
				)
			)

		"poison":
			return (
				1.0 
				+ attacker_stats.get(
					"poison_damage",
					0.0
				)
				+ attacker_stats.get(
					"global_elements_damage",
					0.0
				)
			)

	return 1.0


# 构建异常状态实例
func build_status_effects(
	attacker_stats:Dictionary,
	target_stats:Dictionary
) -> Array:

	var effects:Array = []

	# boss异常抗性
	var status_multiplier := 1.0

	if target_stats.get("enemy_type","") == "boss":
		status_multiplier = 0.5

	# 尝试附加各种异常状态
	try_add_burn(effects, attacker_stats, status_multiplier)
	try_add_freeze(effects, attacker_stats, status_multiplier)
	try_add_shock(effects, attacker_stats, status_multiplier)
	try_add_poison(effects, attacker_stats, status_multiplier)
	try_add_bleed(effects, attacker_stats, status_multiplier)

	return effects

## 异常状态可拥有属性
#    "type"					# 异常类型
#    "duration"				# 持续时间
#    "tick_interval"		# DOT 触发间隔
#    "damage_type"			# DOT 伤害类型
#    "damage_per_tick"		# 每次tick造成的伤害
#    "stackable"			# 是否可叠层
#    "max_stack"			# 最大叠层数量
#    "refresh_duration"		# 是否刷新持续时间
#    "slow_ratio"			# 减速倍率
#    "final_damage_taken"	# 最终承伤倍率（易伤）

# 尝试附加点燃
func try_add_burn(
	effects:Array,
	attacker_stats:Dictionary,
	status_multiplier:float
) -> void:
	# 点燃概率
	var chance = attacker_stats.get("burn_chance",0.0) * status_multiplier
	# 未触发
	if randf() > chance:
		return
	# 创建点燃实例
	var damage_per_tick:float = attacker_stats.get("attack_power",0.0) * 0.5
	damage_per_tick *= 1 + attacker_stats.get("fire_damage",0.0)
	damage_per_tick *= 1 + attacker_stats.get("burn_dot_damage",0.0)
	damage_per_tick *= 1 + attacker_stats.get("dot_damage",0.0)
	var burn_effect := {
		"type":"burn",					# 异常类型
		"duration":5.0,					# 持续时间
		"tick_interval":1.0,			# 每秒触发一次
		"damage_type":"fire",			# 火焰伤害
										# 每秒造成攻击力50%的伤害
		"damage_per_tick":damage_per_tick,
		"stackable":false,				# 不可叠层
		"refresh_duration":true			# 再次点燃刷新时间
	}
	effects.append(burn_effect)


# 尝试附加冻结
func try_add_freeze(
	effects:Array,
	attacker_stats:Dictionary,
	status_multiplier:float
) -> void:
	# 冻结概率
	var chance = attacker_stats.get("freeze_chance",0.0) * status_multiplier
	# 未触发
	if randf() > chance:
		return
	# 创建冻结实例
	var freeze_effect := {
		"type":"freeze",				# 异常类型
		"duration":5.0,					# 持续时间
		"slow_ratio":0.3,				# 移速降低30%
		"stackable":false,				# 不可叠层
		"refresh_duration":true			# 重复冻结刷新持续时间
	}
	effects.append(freeze_effect)


# 尝试附加感电
func try_add_shock(
	effects:Array,
	attacker_stats:Dictionary,
	status_multiplier:float
) -> void:
	# 感电概率
	var chance = attacker_stats.get("shock_chance",0.0) * status_multiplier
	# 未触发
	if randf() > chance:
		return
	# 创建感电实例
	var shock_effect := {
		"type":"shock",					# 异常类型
		"duration":3.0,					# 持续时间
		"final_damage_taken":1.2,		# 最终伤害提高20%
		"stackable":false,				# 不可叠层
		"refresh_duration":true			# 重复感电刷新持续时间
	}
	effects.append(shock_effect)


# 尝试附加中毒
func try_add_poison(
	effects:Array,
	attacker_stats:Dictionary,
	status_multiplier:float
) -> void:
	# 中毒概率
	var chance = attacker_stats.get("poison_chance",0.0) * status_multiplier
	# 未触发
	if randf() > chance:
		return
	# 创建中毒实例
	var damage_per_tick:float = attacker_stats.get("attack_power",0.0) * 0.05
	damage_per_tick *= 1 + attacker_stats.get("poison_damage",0.0)
	damage_per_tick *= 1 + attacker_stats.get("poison_dot_damage",0.0)
	damage_per_tick *= 1 + attacker_stats.get("dot_damage",0.0)
	var poison_effect := {
		"type":"poison",				# 异常类型
		"duration":5.0,					# 持续5秒
		"tick_interval":1.0,			# 每秒触发一次
		"damage_type":"poison",			# 毒素伤害
										# 每秒造成攻击力5%的伤害
		"damage_per_tick":damage_per_tick,
		"stackable":true,				# 可无限叠层
		"max_stack":9999,				# 无限层
		"refresh_duration":true			# 重复感电刷新持续时间
	}
	effects.append(poison_effect)


# 尝试附加流血
func try_add_bleed(
	effects:Array,
	attacker_stats:Dictionary,
	status_multiplier:float
) -> void:
	# 流血概率
	var chance = attacker_stats.get("bleed_chance",0.0) * status_multiplier
	# 未触发
	if randf() > chance:
		return
	# 创建流血实例
	var damage_per_tick:float = attacker_stats.get("attack_power",0.0) * 0.2
	damage_per_tick *= 1 + attacker_stats.get("physical_damage",0.0)
	damage_per_tick *= 1 + attacker_stats.get("bleed_dot_damage",0.0)
	damage_per_tick *= 1 + attacker_stats.get("dot_damage",0.0)
	var bleed_effect := {
		"type":"bleed",					# 异常类型
		"duration":5.0,					# 持续5秒
		"tick_interval":1.0,			# 每秒触发一次
		"damage_type":"physical",		# 物理伤害
										# 每秒造成攻击力20%的伤害
		"damage_per_tick":damage_per_tick,
		"stackable":true,				# 可叠层
		"max_stack":5,					# 最多5层
		"refresh_duration":true			# 重复感电刷新持续时间
	}
	effects.append(bleed_effect)

# 判断是否暴击
func is_critical(
	attacker_stats: Dictionary		# 攻击者属性
) -> bool:
	return randf() < attacker_stats.get(
		"critical_chance",
		0.05
	)									# 暴击率
