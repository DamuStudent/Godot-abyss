extends Node
## 防具管理器

signal armor_changed
signal armor_stats_changed
signal armor_affixes_changed

# 当前装备ID
var current_armor_id := {
	"helmet": -1,				# 头部
	"chest": -1,				# 胸部
	"leg": -1					# 腿部
}

# 防具数据库数据
var armor_data := {
	"helmet": {},
	"chest": {},
	"leg": {}
}

# 防具词缀
var armor_affixes := {
	"helmet": [],
	"chest": [],
	"leg": []
}

# 防具特殊效果
var armor_special_effects := {
	"helmet": [],
	"chest": [],
	"leg": []
}

# 防具资源
var helmet_resource: HelmetResource = null
var chest_resource: ChestResource = null
var leg_resource: LegResource = null

# 属性层
var base_armor_stats := {
	"helmet": {},
	"chest": {},
	"leg": {}
}

var affix_stats := {
	"helmet": {},
	"chest": {},
	"leg": {}
}

var special_effect_stats := {
	"helmet": {},
	"chest": {},
	"leg": {}
}

# 最终防具属性
var final_armor_stats: Dictionary = {}



## 装备防具
## slot:
## helmet
## chest
## leg

## 初始化防具
func equip_armor(slot:String, armor_id:int):

	if current_armor_id[slot] == armor_id:			# 如果要初始化的防具和当前防具一样则直接返回
		return

	current_armor_id[slot] = armor_id

	load_armor_data(slot)
	load_armor_resource(slot)
	load_armor_affixes(slot)

	rebuild_armor_stats()

	emit_signal("armor_changed")



## 从数据库中加载防具数据
func load_armor_data(slot:String):

	var result = DatabaseManager.select_playerArmors_table_byId_bySlot(
		current_armor_id[slot],slot
	)

	if result.is_empty():
		push_error("ArmorManager: 防具不存在")
		return

	armor_data[slot] = result[0]



## 加载防具资源
func load_armor_resource(slot:String):

	var data = armor_data[slot]

	var armor_id = data.get("armor_id",-1)

	if armor_id == -1:										# 这里要改
		push_error("ArmorManager: armor_id 无效")
		return

	var resource_id = data.get("armor_resource","001")

	var path = ""

	match slot:

		"helmet":
			path = "res://resources/armors/helmet/helmet_%s.tres" % resource_id
			helmet_resource = load(path)

		"chest":
			path = "res://resources/armors/chest/chest_%s.tres" % resource_id
			chest_resource = load(path)

		"leg":
			path = "res://resources/armors/leg/leg_%s.tres" % resource_id
			leg_resource = load(path)

	if path == "":
		print("ERROR!!!!!!ArmorManager加载路径为空！")
		#print("ArmorManager:正在加载资源...资源路径：" + path)



## 加载防具词缀
func load_armor_affixes(slot:String):

	armor_affixes[slot].clear()

	var affix_json = armor_data[slot].get(
		"armor_affixes_json"
	)

	if affix_json == null:
		affix_json = "[]"

	var result = JSON.parse_string(
		str(affix_json)
	)

	armor_affixes[slot] = result if result != null else []



## 重建最终属性
func rebuild_armor_stats():

	final_armor_stats.clear()

	for slot in ["helmet","chest","leg"]:
		base_armor_stats[slot].clear()
		affix_stats[slot].clear()
		special_effect_stats[slot].clear()

		build_base_armor_stats(slot)
		build_affix_stats(slot)
		build_special_effect_stats(slot)

		merge_stat_layer(
			base_armor_stats[slot]
		)

		merge_stat_layer(
			affix_stats[slot]
		)

		merge_stat_layer(
			special_effect_stats[slot]
		)


		PlayerManager.set_armor_stats(
			final_armor_stats
		)

		emit_signal("armor_stats_changed")
	
	#print("ArmorManager:防具最终属性：" + str(final_armor_stats))

## 卸下某个部位

func set_none_armor(slot:String):

	current_armor_id[slot] = -1

	armor_data[slot].clear()
	armor_affixes[slot].clear()
	armor_special_effects[slot].clear()

	base_armor_stats[slot].clear()
	affix_stats[slot].clear()
	special_effect_stats[slot].clear()

	match slot:
		"helmet":
			helmet_resource = null
		"chest":
			chest_resource = null
		"leg":
			leg_resource = null

	rebuild_armor_stats()



## 卸下全部防具

func set_none_all_armor():

	for slot in ["helmet","chest","leg"]:
		current_armor_id[slot] = -1

		armor_data[slot].clear()
		armor_affixes[slot].clear()
		armor_special_effects[slot].clear()

		base_armor_stats[slot].clear()
		affix_stats[slot].clear()
		special_effect_stats[slot].clear()

	helmet_resource = null
	chest_resource = null
	leg_resource = null

	final_armor_stats.clear()

	PlayerManager.set_armor_stats({})

	emit_signal("armor_stats_changed")



## 基础属性层
func build_base_armor_stats(slot:String):

	var data = armor_data[slot]

	if data.is_empty():
		return

	add_stat(
		base_armor_stats[slot],
		"base_defense",
		data.get("armor_defense_value",0.0)
	)


## 词缀属性层
func build_affix_stats(slot:String):

	for affix in armor_affixes[slot]:
		var stat_name:String = affix.get(
			"stat",
			""
		)

		var value = affix.get(
			"value",
			0
		)

		add_stat(
			affix_stats[slot],
			stat_name,
			value
		)

	emit_signal("armor_affixes_changed")



## 特殊效果层

func build_special_effect_stats(slot:String):
	pass



## 合并属性层

func merge_stat_layer(layer:Dictionary):

	for key in layer:

		if !final_armor_stats.has(key):
			final_armor_stats[key] = 0

		final_armor_stats[key] += layer[key]



## 添加属性
func add_stat(
	target_dict:Dictionary,
	stat_name:String,
	value
):

	if value == 0:
		return

	if !target_dict.has(stat_name):
		target_dict[stat_name] = 0

	target_dict[stat_name] += value



## 获取单个属性

func get_armor_stat(stat_name:String):

	return final_armor_stats.get(
		stat_name,
		0
	)



## 获取最终属性

func get_final_armor_stats()->Dictionary:

	return final_armor_stats.duplicate(true)
