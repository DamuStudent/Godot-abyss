extends Node
## PlayerManager
## 信号

# 最终属性变化
signal final_stats_changed
# 玩家武器变化
signal player_weapon_id_change(player_weapon_id:int)			# 连接至 player.tscn ready()
# 玩家防具变化
signal player_helmet_id_change(player_helmet_id:int)
signal player_chest_id_change(player_chest_id:int)
signal player_leg_id_change(player_leg_id:int)

## 玩家基础信息
@export var player_level:int = 1

## 如果需要切换装备，则这里为起点
@export var player_weapon_id := 11:
	set(value):
		#if player_weapon_id == value:
			#return
		previous_weapon_id = player_weapon_id
		player_weapon_id = value
		emit_signal("player_weapon_id_change", value)
		
@export var player_helmet_id := -1:
	set(value):
		#if player_helmet_id == value:
			#return
		player_helmet_id = value
		emit_signal("player_helmet_id_change", value)
		
@export var player_chest_id := 1:
	set(value):
		#if player_chest_id == value:
			#return
		player_chest_id = value
		emit_signal("player_chest_id_change", value)
		
@export var player_leg_id := 2:
	set(value):
		#if player_leg_id == value:
			#return
		player_leg_id = value
		emit_signal("player_leg_id_change", value)

## id保护
var previous_weapon_id:int = 0


## 属性层（核心）
# 1. 玩家永久基础属性（升级 / 天赋 / 局外成长）
var base_stats = {
	# 生存属性
	"max_health": 100.0,					# 最大生命值
	"health_regeneration": 1.0,				# 每秒生命恢复
	"defense": 0.0,							# 基础防御力（用于减伤计算）
	"damage_reduction": 0.0,				# 最终减伤比例
	"max_barrier": 0.0,						# 最大护盾值
	"barrier_regeneration": 0.0,			# 每秒护盾恢复
	"dodge_chance": 0.0,						# 闪避率

	# 攻击属性
	"attack_power": 10.0,					# 攻击力（参与伤害计算）
	"attack_speed_multiplier": 0.0,			# 攻击速度倍率（最终攻速乘区）
	"critical_chance": 0.05,				# 暴击率（0.05 = 5%）
	"critical_damage": 1.5,					# 暴击伤害倍率（1.5 = 150%）
	"armor_penetration": 0.0,				# 护甲穿透（无视部分防御）
	"life_steal": 0.0,						# 生命偷取（按造成伤害回血）

	# 最终增伤
	"final_damage_multiplier": 0.0, 		# 伤害流程最终结算后增幅

	# 元素伤害增幅
	"physical_damage": 0.0,					# 物理伤害加成
	"fire_damage": 0.0,						# 火焰伤害加成
	"ice_damage": 0.0,						# 冰霜伤害加成
	"electric_damage": 0.0,					# 雷电伤害加成
	"poison_damage": 0.0,					# 毒素伤害加成
	"global_elements_damage": 0.0,			# 所有元素伤害加成

	# 持续伤害（DOT）
	"dot_damage": 0.0,						# 所有持续伤害加成
	"burn_dot_damage": 0.0,					# 点燃伤害加成
	"poison_dot_damage": 0.0,				# 中毒持续伤害加成
	"bleed_dot_damage": 0.0,				# 流血伤害加成

	# 异常状态概率
	"burn_chance": 1.0,						# 点燃概率
	"freeze_chance": 0.0,					# 冻结概率
	"shock_chance": 0.0,					# 感电概率
	"poison_chance": 1.0,					# 中毒概率
	"bleed_chance": 1.0,					# 流血概率
	
	"resistance_physical": 0.0,				# 物理抗性
	"resistance_fire": 0.0,					# 冰冻抗性
	"resistance_poison": 0.0,				# 中毒抗性
	"resistance_electric": 0.0,				# 雷电抗性
	"resistance_ice": 0.0,					# 冰冻抗性

	# 投射物属性
	"projectile_count": 0,					# 额外投射物数量
	"projectile_pierce": 0,					# 投射物可穿透敌人数
	"projectile_speed": 0.0,				# 投射物飞行速度

	# 子弹属性（不分近战和远程）																		# 后期需修改
	"aoe_size": 0.0,						# 大小加成
	"aoe_damage_multiplier": 0.0,			# 范围伤害加成

	# 召唤属性
	"summon_damage": 0.0,					# 召唤物伤害加成
	"summon_attack_speed": 0.0,				# 召唤物攻击速度加成

	# 杂项属性
	"luck": 0.0,							# 幸运值（影响掉落、暴击等）
	"cooldown_reduction": 0.0				# 冷却缩减
}
# 2. 武器属性层
var weapon_stats: Dictionary = {}
# 3. 具属性层
var armor_stats: Dictionary = {}
# 4. Buff属性层
var buff_stats: Dictionary = {}
# 5. 临时战斗属性层
var temporary_stats: Dictionary = {}
# 6. 最终属性（禁止外部直接修改）
var final_stats: Dictionary = {}


## 初始化
func _ready() -> void:
	# 后期的顺序应该是，从数据库获取玩家的基础属性，然后再重建最终属性，在玩家基础属性修改时直接让数据库同步修改就好了，且程序锁死不可关闭
	rebuild_final_stats()


## 核心：重建最终属性
func rebuild_final_stats():
	final_stats.clear()
	# 按顺序合并属性层
	merge_stat_layer(base_stats)		# 基础
	merge_stat_layer(weapon_stats)		# 武器
	merge_stat_layer(armor_stats)		# 防具
	merge_stat_layer(buff_stats)		# buff
	merge_stat_layer(temporary_stats)	# 临时战斗
	emit_signal("final_stats_changed")
	#print("\n\n\n玩家属性更新：\n")
	#for i in final_stats:
		#if final_stats.get(i) != 0:
			#print(str(i) + " " + str(final_stats.get(i)))


## 合并属性层
func merge_stat_layer(layer: Dictionary):
	for key in layer:
		# 如果最终属性不存在
		if !final_stats.has(key):		# 如果最终属性里没有这个新的属性，就新建
			final_stats[key] = 0
		final_stats[key] += layer[key]


## 设置武器属性层
func set_weapon_stats(new_weapon_stats: Dictionary):
	weapon_stats = new_weapon_stats.duplicate(true)
	rebuild_final_stats()
	#print_final_stats()


## 设置防具属性层
func set_armor_stats(new_armor_stats: Dictionary):
	armor_stats = new_armor_stats.duplicate(true)
	rebuild_final_stats()


## 添加BUFF属性
func add_buff_stat(stat_name: String, value):
	if !buff_stats.has(stat_name):
		buff_stats[stat_name] = 0
	buff_stats[stat_name] += value
	rebuild_final_stats()


## 移除BUFF属性
func remove_buff_stat(stat_name: String, value):
	if !buff_stats.has(stat_name):
		return
	buff_stats[stat_name] -= value
	if abs(buff_stats[stat_name]) <= 0.0001:		# 避免浮点残留
		buff_stats.erase(stat_name)
	rebuild_final_stats()


## 设置临时属性
func set_temporary_stat(stat_name: String, value):
	temporary_stats[stat_name] = value
	rebuild_final_stats()


## 清空临时属性
func clear_temporary_stats():
	temporary_stats.clear()
	rebuild_final_stats()


## 获取最终属性
func get_stat(stat_name: String):
	return final_stats.get(stat_name, 0)


## 获取最终属性字典（只读）
func get_final_stats() -> Dictionary:
	return final_stats.duplicate(true)

func get_final_resistance() -> Dictionary:
	var data:Dictionary = {
		"resistance_physical": get_stat("resistance_physical"),
		"resistance_fire": get_stat("resistance_fire"),
		"resistance_poison": get_stat("resistance_poison"),
		"resistance_electric": get_stat("resistance_electric"),
		"resistance_ice": get_stat("resistance_ice"),
		"defense": get_stat("defense"),
		"dodge_rate": get_stat("dodge_rate"),
	}
	return data

## 调试输出
func print_final_stats():
	print("======== 玩家最终属性 ========")
	for key in final_stats:
		print(key + " : " + str(final_stats[key]))
	print("=============================")
