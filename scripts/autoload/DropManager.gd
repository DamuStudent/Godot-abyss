extends Node

# 关卡掉落配置
var stage_loot_tables:Dictionary = {}

# 品质配置
var rarity_data:Dictionary = {}
enum Rarity {
	ZERO,					# 起始位为 0 
	NORMAL,
	RARE,
	EPIC,
	LEGENDARY,
	MYTHIC,
	MYTHIC_PLUS
}

# 装备类型权重
var item_type_weights = {}


func _ready() -> void:
	_load_stage_loot_tables()

func _load_stage_loot_tables() -> void:
	# 关卡掉落配置表
	stage_loot_tables = {
		"stage_1":{
			# 掉落装备概率（0.1%）
			"drop_chance":0.5,

			# 品质权重
			"rarity_weights":{
				Rarity.NORMAL:7000,			# 普通
				Rarity.RARE:2000,			# 稀有
				Rarity.EPIC:700,			# 史诗
				Rarity.LEGENDARY:250,		# 传说
				Rarity.MYTHIC:50,			# 神话
				Rarity.MYTHIC_PLUS:0		# 神话+
			}
		}
	}

	# 品质配置
	rarity_data = {
		Rarity.NORMAL:{
			"variance_min":0.8,
			"variance_max":1.0
		},
		Rarity.RARE:{
			"variance_min":1.0,
			"variance_max":1.1
		},
		Rarity.EPIC:{
			"variance_min":1.1,
			"variance_max":1.2
		},
		Rarity.LEGENDARY:{
			"variance_min":1.2,
			"variance_max":1.3
		},
		Rarity.MYTHIC:{
			"variance_min":1.3,
			"variance_max":1.4
		},
		Rarity.MYTHIC_PLUS:{
			"variance_min":1.4,
			"variance_max":1.5
		}
	}

# 物品类型权重表
	item_type_weights = {
		"weapon":0,
		"armor":100,
		"ring":0,
		"amulet":0
	}


# 怪物死亡后掉落装备方法，怪物死亡时调用，需要传入当前关卡id
func generate_drop(stage_id:String,enemy_data:Dictionary) -> bool:
	# 未通过掉落判定
	if !_should_drop(stage_id,enemy_data):
		return false

	# 获取关卡掉落配置
	var stage_data = stage_loot_tables.get(stage_id)

	if stage_data == null:
		return false

	# 抽取品质
	var rarity = _roll_rarity(stage_data["rarity_weights"])
	print(rarity)

	# 抽取装备类型
	var item_type = _roll_item_type()

	var templates
	var template
	var item_data
	
	match item_type:
		"weapon":
			# 抽取装备模板,这里的template是从数据库拿的未初始化的数据
			templates = ItemManager.find_weapon_by_rarity_stage_id(rarity,stage_id)
			template = templates.pick_random()
			if !template:
				return false
			item_data = _set_weapon_template(template,rarity)
		"armor":
			templates = ItemManager.find_armor_by_rarity_stage_id(rarity,stage_id)
			template = templates.pick_random()
			if !template:
				return false
			item_data = _set_armor_template(template,rarity)
		_:
			return false


	# 初始化
	#item_data = _set_template(template,rarity)
	
	ItemManager.add_item(item_type,item_data)
	
	return true

## 判断本次死亡是否掉落装备
func _should_drop(stage_id:String,enemy_data:Dictionary)->bool:
	var stage_data = stage_loot_tables.get(stage_id)

	if stage_data == null:
		return false

	# Boss首杀必掉
	if enemy_data.get("is_boss",false):
		if enemy_data.get("first_kill",false):
			return true

	var chance = stage_data.get("drop_chance",0.001)

	# 怪物掉率倍率修正
	chance *= enemy_data.get("loot_multiplier",1.0)

	return randf() <= chance



## 根据品质权重抽取品质
func _roll_rarity(weights:Dictionary) -> int:
	

	#for value in weights.values():						开发时直接返回普通
		#total += value
#
		#var roll = randi_range(1,total)
		#var current = 0
#
		#for rarity in weights:
			#current += weights[rarity]
			#if roll <= current:
				#return rarity

	return Rarity.LEGENDARY
	


## 根据权重抽取装备类型
func _roll_item_type()->String:
	var total = 0

	for value in item_type_weights.values():
		total += value

	var roll = randi_range(1,total)
	var current = 0

	for item_type in item_type_weights:
		current += item_type_weights[item_type]

		if roll <= current:
			return item_type

	return "weapon"
	
	
func _set_weapon_template(template:Dictionary,rarity:int) -> Dictionary:
	template["weapon_level"] = 1
	var d = rarity_data.get(rarity)
	if d == null:
		d = rarity_data[Rarity.NORMAL]
	template["weapon_base_attack_power"] = round(randf_range(d["variance_min"] * 10,d["variance_max"] * 10))			# 一级的武器都是品质权重乘以基础攻击力10
	template["weapon_affixes_json"] = "[]"
	template.erase("weapon_drop_scenarios")
	template.erase("weapon_id")
	return template
	


func _set_armor_template(template:Dictionary,rarity:int) -> Dictionary:
	template["armor_level"] = 1
	var d = rarity_data.get(rarity)
	if d == null:
		d = rarity_data[Rarity.NORMAL]
	template["armor_defense_value"] = round(randf_range(d["variance_min"] * 3,d["variance_max"] * 3))			# 一级的防具都是品质权重乘以基础防御力 3
	template["armor_affixes_json"] = "[]"
	template.erase("armor_drop_scenarios")
	template.erase("armor_id")
	return template

	
