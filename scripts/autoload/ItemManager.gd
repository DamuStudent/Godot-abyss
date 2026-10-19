extends Node
## 物品管理

# 背包缓存（运行时数据）
var items: Dictionary = {
	"weapon": [],   # 武器列表
	"equip": [],    # 装备
	"material": [], # 材料
	"currency": {}  # 金币/钻石
}


## 添加物品入口（掉落/拾取统一走这里）
func add_item(item_type: String, item_data: Dictionary) -> void:
	match item_type:
		"weapon":
			DatabaseManager.insert_playerWeapons_table(item_data)
		"armor":
			DatabaseManager.insert_playerArmors_table(item_data)
		"material":
			DatabaseManager.add_or_update_playerMaterials(
				item_data.get("material_name",""),
				item_data.get("amount",0),
				item_data.get("freshness_stage",1)
			)
		"currency":
			pass
	

## 删除物品
func remove_item(item_type: String, item_data: Dictionary) -> void:
	pass


## 获取某类物品
func get_items(item_type: String) -> Array:
	return items.get(item_type, [])


## 装备逻辑入口（以后接战斗系统）
## 选择武器
func use_weapon(id: int) -> void:
	# 这里先只做逻辑占位
	PlayerManager.player_weapon_id = id

## 卸下武器
func remove_weapon() -> void:
	# 这里先只做逻辑占位
	PlayerManager.player_weapon_id = 1

## 穿戴防具
func use_armor(id:int,slot:String) -> void:
	match slot:
		"helmet":
			PlayerManager.player_helmet_id = id
		"chest":
			PlayerManager.player_chest_id = id
		"leg":
			PlayerManager.player_leg_id = id

## 卸下防具
func remove_armor(slot:String) -> void:
	match slot:
		"helmet":
			PlayerManager.player_helmet_id = -1
		"chest":
			PlayerManager.player_chest_id = -1
		"leg":
			PlayerManager.player_leg_id = -1

# 金币/钻石处理
func _add_currency(data: Dictionary) -> void:
	# 示例：{"gold": 10}
	pass


# 查询所有武器
func find_all_weapon() -> Array:
	return DatabaseManager.select_playerWeapons_all();

# 查询单个武器（按ID）
func find_weapon_by_id(id: int) -> Dictionary:
	return {}


## 寻找武器模板，需要 稀有度，场景id
func find_weapon_by_rarity_region_id(rarity:int,region_id:String) -> Array:
	if rarity < 1:
		return []
	var p:Array
	print("ItemManager:正在通过 稀有度 区域id 递归查找  weapon")
	p = DatabaseManager.select_weapons_table(rarity,region_id)
	if p.is_empty():
		return find_weapon_by_rarity_region_id(rarity - 1,region_id)
	else:
		return p
		

## 寻找防具模板，需要 稀有度，场景id
func find_armor_by_rarity_region_id(rarity:int,region_id:String) -> Array:
	if rarity < 1:
		return []
	var p:Array
	print("ItemManager:正在通过 稀有度 区域id 查找  armor")
	p = DatabaseManager.select_armors_table(rarity,region_id)
	if p.is_empty():
		return find_armor_by_rarity_region_id(rarity - 1,region_id)
	else:
		return p
		
		
		
## 材料

## 添加材料
func add_material(instance: MaterialInstance) -> void:
	items["material"].append(instance)
