extends Node

signal weapon_changed
signal weapon_stats_changed
signal weapon_affixes_changed

var current_weapon_id:int = -1
var weapon_attack_speed:float = 0
var weapon_data:Dictionary = {}					# 传进来的武器数据
var weapon_damage_profile:Dictionary = {}		# 武器伤害表达式（元素伤害权重）
var weapon_damage_script = null					# 武器伤害策略
var weapon_affixes:Array = []					# 武器词缀
var weapon_special_effects:Array = []			# 武器特殊效果
var weapon_resource: WeaponResource = null

# 属性层
var base_weapon_stats:Dictionary = {}			# 武器基本属性
var affix_stats:Dictionary = {}					# 词缀基本属性
var special_effect_stats:Dictionary = {}		# 特殊效果属性

# 最终武器属性
var final_weapon_stats:Dictionary = {}

## 方法1：实例化武器节点（并初始化属性）
func spawn_weapon_instance(new_weapon_id: int, parent: Node2D, position: Vector2) -> Node2D:
	#if(new_weapon_id == self.current_weapon_id):		# 如果新换的武器id和现在的武器id一样，则返回
		#return
	
	equip_weapon(new_weapon_id)
	
	var weapon_scene = preload("res://scenes/weapon/weapon.tscn")  # 武器预制体
	var weapon_instance = weapon_scene.instantiate()
	# 处理武器的图片，图片的位置，武器的攻击子弹，武器的击中特效
	var sprite = weapon_instance.get_node("Weapon_Img") as Sprite2D
	if sprite:
		sprite.texture = weapon_resource.equip_texture
	return weapon_instance


## 初始化新武器数据
func equip_weapon(weapon_id:int):
	# 即便当前武器id和要换的武器id相同也应该刷新一下
	current_weapon_id = weapon_id
	var t:bool
	t = load_weapon_data()				# 加载武器数据
	if !t:
		return false
	weapon_attack_speed = weapon_data.get("weapon_attack_speed",1.0)
	t = load_weapon_resource()			# 加载武器资源
	if !t:
		return false
	load_damage_script()			# 加载伤害策略，方便武器攻击时调用
	load_weapon_damage_profile()	# 加载武器伤害表达式
	load_weapon_affixes()			# 加载武器词缀
	rebuild_weapon_stats()			# 构建武器属性
	
	emit_signal("weapon_changed")	# 触发信号

func load_weapon_data() -> bool:
	var result = DatabaseManager.select_playerWeapons_table_byId(current_weapon_id)
	if result.is_empty():
		push_error("WeaponManager:武器不存在")
		return false
	weapon_data = result[0]
	return true

## 加载武器资源
func load_weapon_resource() -> bool:
	weapon_resource = null

	## 如出现故障，则切换为拳头
	var weapon_id = weapon_data.get("weapon_id", 1)
	var resource_id = weapon_data.get("weapon_resource","000")

	var path = "res://resources/weapons/weapon_%s.tres" % resource_id
	# print("WeaponManager:正在加载武器资源...资源路径：" + path)

	weapon_resource = load(path)

	if weapon_resource == null:
		push_error("WeaponManager:武器资源加载失败：" + path)
		return false
	
	return true

func load_damage_script():
	weapon_damage_script = null
	if !weapon_data.has("weapon_damage_strategy"):							# ！ 数据库字段
		return
	var script = load(
		weapon_data["weapon_damage_strategy"]
	)
	if script:
		weapon_damage_script = Node.new()
		weapon_damage_script.set_script(script)

func load_weapon_affixes():
	weapon_affixes.clear()
	var affix_json = weapon_data.get("weapon_affixes_json")
	if affix_json == null:
		affix_json = "[]"

	var result = JSON.parse_string(str(affix_json))
	weapon_affixes = result if result != null else []

func load_weapon_damage_profile():
	var profile_json = weapon_data.get("weapon_damage_profile")
	var result = JSON.parse_string(str(profile_json))
	weapon_damage_profile = result if result != null else {}
	#print(weapon_damage_profile)


## 构建最终属性
func rebuild_weapon_stats():
	base_weapon_stats.clear()
	affix_stats.clear()
	special_effect_stats.clear()
	final_weapon_stats.clear()

	build_base_weapon_stats()
	build_affix_stats()
	build_special_effect_stats()

	merge_stat_layer(base_weapon_stats)
	merge_stat_layer(affix_stats)
	merge_stat_layer(special_effect_stats)

	# print("WeaponManager:武器最终属性：\n" + str(final_weapon_stats))
	PlayerManager.set_weapon_stats(
		final_weapon_stats
	)

	emit_signal("weapon_stats_changed")
	
## 设置空手状态
func set_none_weapon():
	base_weapon_stats.clear()
	affix_stats.clear()
	special_effect_stats.clear()
	final_weapon_stats.clear()
	current_weapon_id = -1
	PlayerManager.set_weapon_stats({})
	emit_signal("weapon_stats_changed")

# 构建基础属性层
func build_base_weapon_stats():
	add_stat(base_weapon_stats,"attack_power",weapon_data.get("weapon_base_attack_power", 0.0))					# 数据库字段！
	#add_stat(base_weapon_stats,"weapon_unique_stat",weapon_data.get("weapon_unique_stat", 0.0))				# 需要更好的算法

# 构建词缀属性层
func build_affix_stats():
	for affix in weapon_affixes:
		var stat_name:String = affix.get("stat","")
		var value = affix.get("value",0)
		add_stat(affix_stats,stat_name,value)
	emit_signal("weapon_affixes_changed")

# 特殊效果层
func build_special_effect_stats():
	pass

# 词缀属性添加到最终属性上
func merge_stat_layer(layer:Dictionary):
	for key in layer:
		if !final_weapon_stats.has(key):
			final_weapon_stats[key] = 0
		final_weapon_stats[key] += layer[key]

# 单一属性添加至最终属性上
func add_stat(target_dict:Dictionary,stat_name:String,value):
	if value == 0:
		return
	if !target_dict.has(stat_name):
		target_dict[stat_name] = 0
	target_dict[stat_name] += value





func get_weapon_stat(stat_name:String):
	return final_weapon_stats.get(stat_name, 0)


func get_final_weapon_stats() -> Dictionary:
	return final_weapon_stats.duplicate(true)
	
	
	
# 伪词缀
#[
	#{
		#"id": "attack_power_flat",
		#"name": "攻击力+",
		#"stat": "base_attack_power",
		#"type": "flat",
		#"tier": 2,
		#"value": 12
	#},
	#{
		#"id": "attack_speed_up",
		#"name": "攻速提升",
		#"stat": "attack_speed",
		#"type": "percent",
		#"tier": 1,
		#"value": 0.08
	#},
	#{
		#"id": "fire_damage_flat",
		#"name": "火焰伤害+",
		#"stat": "fire_damage",
		#"type": "flat",
		#"tier": 3,
		#"value": 18
	#},
	#{
		#"id": "crit_chance",
		#"name": "暴击率",
		#"stat": "critical_chance",
		#"type": "percent",
		#"tier": 2,
		#"value": 0.06
	#},
	#{
		#"id": "burn_chance",
		#"name": "点燃概率",
		#"stat": "burn_chance",
		#"type": "percent",
		#"tier": 1,
		#"value": 0.10
	#},
	#{
		#"id": "projectile_count",
		#"name": "额外投射物",
		#"stat": "projectile_count",
		#"type": "integer",
		#"tier": 2,
		#"value": 1
	#}
#]
