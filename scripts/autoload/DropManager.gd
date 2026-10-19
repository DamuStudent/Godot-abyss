extends Node

# 关卡掉落配置
var region_loot_tables:Dictionary = {}
## 进入区域时从区域详情页拿pr这些
var pr:Dictionary = {}
var big_region_id:String = ""
var region_id:String = ""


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
var rarity_weights:Dictionary = {}

# 装备类型权重
var item_type_weights = {}


func _ready() -> void:
	#_load_region_loot_tables()
	pass


## 这里应该是region加载时发出region_change信号然后这里收到信号直接拿概率
# pr.region_level  						:   1
# pr.enemy_material_drop_probability	:   0.01
# pr.enemy_equipment_drop_probability	:   0.01
# pr.material_point_drop_probability	:   0.05
# pr.enemy_spawn 						:   4.0
# pr.enemy_power_base_rate				:   1.0
# pr.special_event_probability			:   0.1
# pr.boss_probability					:   0.01

func _on_enter_region(pr:Dictionary,big_region_id:String,region_id:String,gathering_data:GatheringData) -> void:
	self.pr = pr.duplicate(true)
	#self.pr["enemy_material_drop_probability"] = 1
	self.big_region_id = big_region_id
	self.region_id = region_id
	_load_region_loot_tables()


func _load_region_loot_tables() -> void:
	# 关卡掉落配置表
	rarity_weights = {
		Rarity.NORMAL:7000,			# 普通
		Rarity.RARE:2000,			# 稀有
		Rarity.EPIC:700,			# 史诗
		Rarity.LEGENDARY:250,		# 传说
		Rarity.MYTHIC:50,			# 神话
		Rarity.MYTHIC_PLUS:0		# 神话+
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
			"variance_min":1.1,
			"variance_max":1.3
		},
		Rarity.MYTHIC:{
			"variance_min":1.1,
			"variance_max":1.4
		},
		Rarity.MYTHIC_PLUS:{
			"variance_min":1.1,
			"variance_max":1.5
		}
	}

# 物品类型权重表
	item_type_weights = {
		"weapon":10,
		"armor":30,
		"ring":0,
		"amulet":0
	}


## 采集点采集物掉落方法
func gathering_drop(material:MaterialData) -> void:
	if material == null or material.material_id == "":
		return
	var chance = pr.get("material_point_drop_probability",0.05)
	if randf() <= chance:
		var material_id: String = material.material_id
		var item_data:Dictionary = {
			"material_name":material.material_name,
			"amount":1,			# 默认一份
			"freshness_stage":1,	# 默认最高新鲜度
		}
		
		# 在这里根据 material_id 查询数据库并加入物品
		ItemManager.add_item("material",item_data)
	
	


## 怪物死亡后掉落装备方法，怪物死亡时调用，需要传入当前关卡id
func generate_drop(enemy_data:Dictionary) -> bool:
	## 装备掉落判定
	if _should_drop_equipment(enemy_data):
		return drop_equipment()
	## 材料掉落判定
	if _should_drop_material(enemy_data):
		return drop_material(enemy_data)
		
	return false
	
	

## 判断本次死亡是否掉落装备
func _should_drop_equipment(enemy_data:Dictionary = {})->bool:

	var chance = pr.get("enemy_equipment_drop_probability",0.001)
	
	# Boss首杀必掉
	#if enemy_data.get("is_boss",false):
		#if enemy_data.get("first_kill",false):
			#return true
	# 怪物掉率倍率修正
	# chance *= enemy_data.get("loot_multiplier",1.0)

	return randf() <= chance

## 判断本次死亡是否掉落材料
func _should_drop_material(enemy_data:Dictionary = {})->bool:
	var chance = pr.get("enemy_material_drop_probability",0.001)
	#print(chance)
	return randf() <= chance

## 很呆装备掉落方法，只会返回true or false
func drop_equipment() -> bool:

	# 抽取品质
	var rarity = _roll_rarity(rarity_weights)

	# 抽取装备类型
	var item_type = _roll_item_type()

	var templates
	var template
	var item_data
	
	match item_type:
		"weapon":
			# 抽取装备模板,这里的template是从数据库拿的未初始化的数据
			templates = ItemManager.find_weapon_by_rarity_region_id(rarity,region_id)
			template = templates.pick_random()
			if !template:
				return false
			item_data = _set_weapon_template(template,rarity)
		"armor":
			templates = ItemManager.find_armor_by_rarity_region_id(rarity,region_id)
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
	
## 普通敌人死亡走这
func drop_material(enemy_data:Dictionary) -> bool:
	var material_drop_table: Array[MaterialData] = enemy_data["material_drop_table"]
	if material_drop_table.is_empty():
		return false

	var material: MaterialData = material_drop_table.pick_random()
	var material_id: String = material.material_id
	var item_data:Dictionary = {
		"material_name":material.material_name,
		"amount":1,			# 默认一份
		"freshness_stage":1,	# 默认最高新鲜度
	}
	
	# 在这里根据 material_id 查询数据库并加入物品
	ItemManager.add_item("material",item_data)
	
	return true

## 根据品质权重抽取品质
func _roll_rarity(weights:) -> int:
	#var total := 0
	#for value in weights.values():						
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
	template["weapon_base_attack_power"] = round(randf_range(d["variance_min"] * 10,d["variance_max"] * 10))			# 一级的武器都是品质权重乘以武器等级 * 10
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

	
