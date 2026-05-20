extends Node

# 武器品质枚举
enum WeaponRarity {
	COMMON = 1,
	RARE = 2,
	EPIC = 3,
	LEGENDARY = 4,
	MYTHIC = 5,
	MYTHIC_PLUS = 6
}

# 品质权重配置 (百分比)
const RARITY_WEIGHTS = {
	WeaponRarity.COMMON: 60.0,      # 60% 普通
	WeaponRarity.RARE: 25.0,        # 25% 稀有
	WeaponRarity.EPIC: 10.0,        # 10% 史诗
	WeaponRarity.LEGENDARY: 4.0,    # 4% 传说
	WeaponRarity.MYTHIC: 0.9,       # 0.9% 神话
	WeaponRarity.MYTHIC_PLUS: 0.1   # 0.1% 神话+
}

# 当前场景编号
var current_scene_id: String = "2"

## 信号：武器掉落
signal weapon_dropped(weapon_data: Dictionary, position: Vector2)

func _ready():
	# 连接敌人击败信号 (假设敌人节点会发出这个信号)
	# 实际项目中可能需要根据敌人父节点或分组来连接
	# var enemies = get_tree().get_nodes_in_group("enemies")
	# for enemy in enemies:
	#     enemy.defeated.connect(_on_enemy_defeated)
	pass

## 处理敌人被击败的信号				!!!未真正连接敌人!!!
func _on_enemy_defeated(enemy_position: Vector2):
	var weapon_data:Dictionary
	weapon_data = if_weapons_drop(enemy_position)
	if weapon_data:
		in_player_weapons(weapon_data)

## 对武器表获取到的数据进行处理，使其可存储至玩家武器表
func in_player_weapons(weapon_data:Dictionary):
	print("准备插入武器数据到玩家武器表，数据预处理中")
	weapon_data.erase("weapon_id")
	weapon_data.erase("weapon_drop_scenarios")
	weapon_data.erase("drop_position")
	weapon_data["weapon_level"] = PlayerManager.player_level		# 设置武器等级
	var affix_array = WeaponManager.generate_affixes(weapon_data.get("weapon_level"))
	for key in affix_array:
		weapon_data[key] = affix_array[key]
	weapon_data["weapon_attack_power"] = 5 + weapon_data.weapon_level / 2 + randi() % 2 - randi() % 2		# 根据武器等级设置基础攻击力
	#print(weapon_data)
	DatabaseManager.insert_playerWeapons_table(weapon_data)
	return


## 检查是否应该掉落 weapon ,返回空数组代表没有武器掉落
func if_weapons_drop(enemy_position: Vector2) -> Dictionary:
	# 10% 概率掉落武器
	if randf() <= 1.10:  # 10% 概率
		#print("10%的概率！掉落武器中！！！")
		var rarity = _determine_weapon_rarity()
		print("武器稀有度：%d"%rarity)
		var weapon_data = _get_random_weapon_by_rarity(rarity)
		#print(weapon_data)
		if weapon_data:
			# 添加一些额外的掉落信息 (如掉落位置)
			weapon_data["drop_position"] = enemy_position
			# 发出武器掉落信号
			emit_signal("weapon_dropped", weapon_data, enemy_position)
			return weapon_data
			
	return {}

## 根据权重确定武器品质
func _determine_weapon_rarity() -> int:
	var random_value = randf() * 100.0  # 0-100之间的随机数
	var cumulative_weight = 0.0
	
	for rarity in RARITY_WEIGHTS.keys():
		cumulative_weight += RARITY_WEIGHTS[rarity]
		if random_value <= cumulative_weight:
			return rarity
	
	# 默认返回普通 (理论上不会执行到这里)
	return WeaponRarity.COMMON

## 根据品质获取随机武器
func _get_random_weapon_by_rarity(rarity: int) -> Dictionary:
	# 查询数据库获取该品质的所有可掉落武器
	var can_drop:String = current_scene_id  # 可以添加额外的过滤条件，如玩家等级等
	var weapons = DatabaseManager.select_rarity_weapons_table(rarity, can_drop)
	
	if weapons.size() > 0:
		# 从数组中随机选择一个武器
		var random_index = randi() % weapons.size()
		return weapons[random_index]
	
	return {}  # 没有找到符合条件的武器

## 可选: 直接插入武器到玩家库存 (如果不需要通过信号处理)
func _insert_weapon_into_inventory(weapon_data: Dictionary):
	DatabaseManager.insert_player_weapon(weapon_data)
