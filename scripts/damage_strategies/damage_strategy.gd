class_name DamageStrategy extends Object

# 其他伤害策略所需，伪数据
var result:Dictionary = {												
		"final_damage": 1.0,
		"follow_up_damage":0.0,
		"is_critical": false,
		"is_follow_up": false,
		"is_dodged": false,
	}


# 创建伤害包
func build_damage_packet(
	attacker_stats: Dictionary,		# 攻击者属性（玩家）
	target_stats: Dictionary,		# 目标属性（敌人）
	damage_profile: Dictionary		# 武器伤害表达式
) -> Dictionary:

	var packet := {}

	# 是否暴击
	var crit := is_critical(attacker_stats)

	packet["crit"] = crit									# 是否暴击
	packet["crit_multiplier"] = attacker_stats.get(
		"critical_damage",
		1.5
	)														# 暴击倍率

	# 各元素伤害
	packet["damage_types"] = build_damage_types(
		attacker_stats,
		damage_profile,
		crit,
		packet["crit_multiplier"]
	)

	# DOT伤害
	packet["dot"] = build_dot(attacker_stats)

	# 异常状态触发概率
	packet["status_chance"] = build_status_chance(
		attacker_stats
	)

	return packet


# 构建元素伤害
func build_damage_types(
	attacker_stats: Dictionary,		# 攻击者属性
	damage_profile: Dictionary,		# 武器伤害表达式
	crit: bool,						# 是否暴击
	crit_multiplier: float			# 暴击倍率
) -> Dictionary:

	var damage_types := {}

	# 玩家攻击力
	var attack_power := attacker_stats.get(
		"attack_power",
		0.0
	)

	# 遍历伤害表达式
	for damage_type in damage_profile:

		# 当前元素占比
		var ratio := damage_profile[damage_type]

		# 基础伤害
		var damage := attack_power * ratio

		# 元素增伤
		damage *= get_damage_multiplier(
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
			return 1.0 \
				+ attacker_stats.get(
					"physical_damage",
					0.0
				)					# 物理伤害增幅

		"fire":
			return 1.0 \
				+ attacker_stats.get(
					"fire_damage",
					0.0
				)					# 火焰伤害增幅
				+ attacker_stats.get(
					"global_elements_damage",
					0.0
				)					# 全局元素增伤

		"ice":
			return 1.0 \
				+ attacker_stats.get(
					"ice_damage",
					0.0
				)
				+ attacker_stats.get(
					"global_elements_damage",
					0.0
				)

		"lightning":
			return 1.0 \
				+ attacker_stats.get(
					"lightning_damage",
					0.0
				)
				+ attacker_stats.get(
					"global_elements_damage",
					0.0
				)

		"poison":
			return 1.0 \
				+ attacker_stats.get(
					"poison_damage",
					0.0
				)
				+ attacker_stats.get(
					"global_elements_damage",
					0.0
				)

	return 1.0


# 构建持续伤害（DOT）
func build_dot(
	attacker_stats: Dictionary		# 攻击者属性
) -> Dictionary:

	return {

		"burn": attacker_stats.get(
			"burn_damage",
			0.0
		),								# 点燃持续伤害

		"poison": attacker_stats.get(
			"poison_dot_damage",
			0.0
		),								# 中毒持续伤害

		"bleed": attacker_stats.get(
			"bleed_damage",
			0.0
		)								# 流血持续伤害
	}


# 构建异常状态概率
func build_status_chance(
	attacker_stats: Dictionary		# 攻击者属性
) -> Dictionary:

	return {

		"burn": attacker_stats.get(
			"burn_chance",
			0.0
		),								# 点燃概率

		"freeze": attacker_stats.get(
			"freeze_chance",
			0.0
		),								# 冻结概率

		"shock": attacker_stats.get(
			"shock_chance",
			0.0
		),								# 感电概率

		"poison": attacker_stats.get(
			"poison_chance",
			0.0
		),								# 中毒概率

		"bleed": attacker_stats.get(
			"bleed_chance",
			0.0
		)								# 流血概率
	}


# 判断是否暴击
func is_critical(
	attacker_stats: Dictionary		# 攻击者属性
) -> bool:

	return randf() < attacker_stats.get(
		"critical_chance",
		0.05
	)									# 暴击率
