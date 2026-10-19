extends Node

var database : SQLite


func _ready() -> void:
	database = SQLite.new()
	database.path = "res://database/data.db"
	if not database.open_db():
		printerr("数据库无法打开！ ERROR")
		return
		



## 数据库测试
func test() ->void:
	print(database.get_method_list())




## =========================
## 初始化区
## =========================




## 新建玩家武器表,
#func create_playerWeapons_table() -> void: 
	#print("创建玩家拥有武器表中...")
	#var table = {
		## 武器 id
		#"weapon_id": {
		#"data_type": "INTEGER",  # SQLite 中整数类型通常用 INTEGER
		#"primary_key": true,
		#"not_null": true,
		#"auto_increment": true  # SQLite 中是 AUTOINCREMENT
		#},
		## 武器 等级
		#"weapon_level": {
			#"data_type": "INTEGER",  
			#"not_null": true
		#},
		## 武器 名字
		#"weapon_name": {
			#"data_type": "TEXT",
			#"not_null": true
		#},
		## 武器 类型
		#"weapon_type": {
			#"data_type": "TEXT",
			#"not_null": true
		#},
		## 武器 流派
		#"weapon_school": {
			#"data_type": "TEXT",  # 对于数组，SQLite 中通常存储为 JSON 字符串
			#"not_null": true  # 如果允许为空
		#},
		## 武器 稀有度
		#"weapon_rarity":{
			#"data_type": "INTEGER",
			#"not_null": true	
		#},
		## 武器 攻击动画
		#"weapon_animation": {
			#"data_type": "TEXT",
			#"not_null": true
		#},
		## 武器 特殊效果
		#"weapon_special_effect": {
			#"data_type": "TEXT",
			#"not_null": false				# 武器可能有特殊效果
		#},
		## 武器 特殊效果描述
		#"weapon_special_effect_text": {
			#"data_type": "TEXT",
			#"not_null": false
		#},
		## 武器 伤害表达式   --   策略模式路径
		#"weapon_calculate_final_damage":{
			#"data_type": "TEXT",
			#"not_null": false
		#},
		## 武器 伤害表达式描述
		#"weapon_calculate_final_damage_text":{
			#"data_type": "TEXT",
			#"not_null": false
		#},
		## 武器 图片
		#"weapon_img": {
			#"data_type": "BLOB",
			#"not_null": false					# 开发阶段，不强制要求图片
		#},
		## 武器 攻击速度
		#"weapon_attack_speed": {
			#"data_type": "REAL",  # SQLite 中浮点数用 REAL
			#"not_null": true
		#},
		## 武器 基础伤害
		#"weapon_attack_power": {
			#"data_type": "REAL",  # SQLite 中浮点数用 REAL
			#"not_null": true
		#}
	#}
	#database.create_table("playerWeapons", table)


## 基础武器（拳头）初始化
func _init_basic_weapon() -> void:
	var result = database.select_rows("playerWeapons", "weapon_id = 1", ["*"])
	#print("result:   ",result)
	if  result.is_empty():
		var data = {
		"weapon_id":1,
		"weapon_level":1,
		"weapon_name":"拳头",
		"weapon_type":"近战",
		"weapon_rarity":-1,
		"weapon_description":"这是你的拳头，显而易见",
		"weapon_damage_strategy":"res://scripts/damage_strategies/damage_strategy.gd",
		"weapon_calculate_damage_text":"每次攻击造成 攻击力 的 30% 的物理伤害",
		"weapon_attack_speed":1.0,
		"weapon_base_attack_power":5.0,
		"weapon_affixes_json":"[]",
		#"weapon_unique_stats":null,
		"weapon_damage_profile":
			"{
				\"physical\": 1.0
			}",
		"weapon_resource":"000",
		}
		var success = database.insert_row("playerWeapons",data)
		if success:
			print("DatabaseManager:拳头初始化成功")
		else:
			print(database.error_message)


## 区域 运行数据初始化
func _init_basic_region() -> void:
	var region = preload("res://resources/region/RotgrassPlains/region_001.tres")
	var result = database.select_rows("regionState","region_id = \"%s\"" % region.region_id,["*"])
	if result.is_empty():
		var data = {
			"region_id": region.region_id,
			"unlocked": 1 if region.region_id == "001" else 0,
			"activity": 0.25,
			"today_exploration_count": 0,
			"current_ecology_state": "平静"
		}
		var success = database.insert_row("regionState",data)

		if success:
			print("DatabaseManager:", region.region_name, "初始化成功")
		else:
			print(database.error_message)

## 游戏时间 初始化
func _init_basic_game_time() -> void:
	var sql = "SELECT * FROM gameTime"
	var result = database.query(sql)
	
	if !database.query_result:
		var data = {
			"id": 1,
			"day": 1,
			"game_minutes": 0.0
		}
		var success = database.insert_row("gameTime",data)

		if success:
			print("DatabaseManager: 初始化游戏时间成功")
		else:
			print(database.error_message)






## =========================
## 游戏时间区
## =========================
	
func save_game_time(day:int,game_minutes) -> void:
	# 保存游戏时间
	var sql := """
		UPDATE gameTime
		SET day = ?, game_minutes = ?
		WHERE id = 1
	"""

	var success = database.query_with_bindings(sql, [day, game_minutes])
	
	if success:
		print("DatabaseManager: 保存当前游戏时间成功")
	else:
		print(database.error_message)
	
func select_game_time() -> Array:
	var sql:= """
		SELECT * FROM gameTime
	"""
	var success = database.query(sql)
	if success:
		print("DatabaseManager: 获取当前游戏时间成功")
		return database.query_result
	else:
		print(database.error_message)
		return []
	
	

## =========================
## 区域区
## =========================

func get_regionState_byId(region_id:String):
	var sql:String
	var bindings:Array
	if region_id:
		sql = "SELECT * FROM regionState WHERE region_id = ? "
		bindings = [region_id]
		database.query_with_bindings(sql,bindings)
		#print(database.query_result)
	return database.query_result










## =========================
## 武器区
## =========================


## 为玩家武器表插入数据
func insert_playerWeapons_table(weapon_data:Dictionary) -> void:
	if !weapon_data:
		return
		
	#print("DatabaseManager:获取的武器数据\n",weapon_data)
	 #伪造数据：
	#var data = {
		#"weapon_level": weapon_data.weapon_level,  # 武器等级（整数）
		#"weapon_name": weapon_data.weapon_name,
		#"weapon_type": weapon_data.weapon_type,
		#"weapon_school": weapon_data.weapon_school,
		#"weapon_rarity": weapon_data.weapon_rarity,
		#"weapon_animation": weapon_data.weapon_animation,
		#"weapon_special_effect": weapon_data.weapon_special_effect,
		#"weapon_special_effect_text": weapon_data.weapon_special_effect_text,  # 特殊效果描述（文本）
		#"weapon_calculate_final_damage": weapon_data.weapon_calculate_final_damage,  # 伤害表达式（文本，如 "attack_power * 1.5"）
		#"weapon_calculate_final_damage_text": weapon_data.weapon_calculate_final_damage_text,  # 伤害表达式描述（文本）
		#"weapon_img": null,  # 图片（BLOB，开发阶段设为 null）
		#"weapon_attack_speed": 0.8,  # 攻击速度（REAL，浮点数）
		#"weapon_attack_power": 25.5,  # 基础伤害（REAL，浮点数）
		#}
	#var success = database.insert_row("playerWeapons", data)
	#print(success)
	var success = database.insert_row("playerWeapons", weapon_data)
	if success:
		print("DatabaseManager:为玩家武器表插入数据成功")
	else:
		print(database.error_message)
	#print("DatabaseManager:为玩家武器表插入数据",success)

## 获取所有玩家武器表中的数据
func select_playerWeapons_all() -> Array:
	var sql:String
	sql = "SELECT * FROM playerWeapons"
	database.query(sql)
	#print(database.query_result)
	return database.query_result

## 分页获取玩家武器
func select_playerWeapons_page(page:int,page_size:int = 12) -> Array:
	var offset:int = (page - 1) * page_size

	var sql:String = """
	SELECT *
	FROM playerWeapons
	ORDER BY weapon_id 
	LIMIT ? OFFSET ?
	"""

	database.query_with_bindings(sql,[page_size,offset])
	return database.query_result

## 获取玩家武器总数
func get_playerWeapons_count() -> int:
	var sql:String = """
	SELECT COUNT(*) AS total
	FROM playerWeapons
	"""

	database.query(sql)

	if database.query_result.is_empty():
		return 0

	return database.query_result[0]["total"]

## 根据 id 获取玩家武器表中武器数据
func select_playerWeapons_table_byId(weapon_id:int) -> Array:
	var sql:String
	var bindings:Array
	if weapon_id:
		sql = "SELECT * FROM playerWeapons WHERE weapon_id = ? "
		bindings = [weapon_id]
		database.query_with_bindings(sql,bindings)
		#print(database.query_result)
	return database.query_result

## 在武器表中查询稀有度为 rarity 同时掉落场景为 canDrop 的武器
# 普通：1  稀有：2  史诗：3  传说：4  神话：5  神话+：6
# 必须包含rarity形参，canDrop可选，返回符合条件的所有武器数据数组
func select_weapons_table(rarity:int,canDrop:String = "") -> Array:
	# 查询参数直接写死，查询条件用参数化查询
	var sql:String
	var bindings:Array
	if canDrop != "":
		sql = "SELECT * FROM weapons WHERE weapon_rarity = ? 
		 AND ( 
			 ',' || weapon_drop_scenarios || ',' LIKE '%,' || ? || ',%'  
			 OR ',' || weapon_drop_scenarios || ',' LIKE ? || ',%'
			 OR ',' || weapon_drop_scenarios || ',' LIKE '%,' || ? 
			 OR weapon_drop_scenarios = ?  
		 )
		"
		bindings = [rarity,canDrop,canDrop,canDrop,canDrop]
	else:
		sql = "SELECT * FROM weapons WHERE weapon_rarity = ?"
		bindings = [rarity]
	var result = database.query_with_bindings(sql,bindings)
	#print(database.query_result)
	return database.query_result




## =========================
## 防具区
## =========================


## 根据 id 获取玩家武器表中防具数据
func select_playerArmors_table_byId_bySlot(armor_id:int,armor_slot:String) -> Array:
	var sql:String
	var bindings:Array
	if armor_id:
		sql = "SELECT * FROM playerArmors WHERE armor_id = ? AND armor_slot = ?"
		bindings = [armor_id,armor_slot]
		database.query_with_bindings(sql,bindings)
		#print(database.query_result)
	return database.query_result

## 在防具表中查询稀有度为 rarity 同时掉落场景为 canDrop 的防具
# 普通：1  稀有：2  史诗：3  传说：4  神话：5  神话+：6
# 必须包含rarity形参，canDrop可选，返回符合条件的所有武器数据数组
func select_armors_table(rarity:int,canDrop:String = "") -> Array:
	# 查询参数直接写死，查询条件用参数化查询
	var sql:String
	var bindings:Array
	if canDrop != "":
		sql = "SELECT * FROM armors WHERE armor_rarity = ? 
		 AND ( 
			 ',' || armor_drop_scenarios || ',' LIKE '%,' || ? || ',%'  
			 OR ',' || armor_drop_scenarios || ',' LIKE ? || ',%'
			 OR ',' || armor_drop_scenarios || ',' LIKE '%,' || ? 
			 OR armor_drop_scenarios = ?  
		 )
		"
		bindings = [rarity,canDrop,canDrop,canDrop,canDrop]
	else:
		sql = "SELECT * FROM armors WHERE armor_rarity = ?"
		bindings = [rarity]
	var result = database.query_with_bindings(sql,bindings)
	#print(database.query_result)
	return database.query_result



	## 从 UI 控件获取数据（注意字段名与数据库表匹配）
	#var data = {
		#"weapon_name": 武器名.text,  									# 对应表中的 weapon_name
		#"weapon_type": 武器类型.text,	  								# 对应表中的 weapon_type
		#"weapon_school": 武器流派.text,								# 对应表中的 weapon_school（JSON 格式，如 "["fire","ice"]"）
		#"weapon_animation": 武器动画名.text,  						# 对应表中的 weapon_animation
		#"weapon_minimum_rarity":武器最低稀有度.text,
		#"weapon_drop_scenarios":武器可掉落场景.text,
		#"weapon_special_effect": 武器特殊效果.text, 	 				# 对应表中的 weapon_special_effect
		#"weapon_special_effect_text": 武器特殊效果描述.text,			# 对应表中的 weapon_special_effect_text
		#"weapon_attack_speed": float(武器攻击速度.text),				# 对应表中的 weapon_attack_speed（REAL 类型）
		#"weapon_calculate_final_damage": 武器伤害表达式.text,			# 对应表中的 weapon_calculate_final_damage
		#"weapon_calculate_final_damage_text": 武器伤害表达式描述.text,	# 对应表中的 weapon_calculate_final_damage_text
	#}
#
	## 调用数据库插入方法（ database 是 SQLite 实例）
	#var success = database.insert_row("weapons", data)
	#if success:
		#print("武器数据插入成功！")
	#else:
		#print("错误：武器数据插入失败！")
#
#
	## 搜索数据
#func _on_select_data_button_down() -> void:
	## 查询参数直接写死，查询条件用参数化查询
	#var sql = "SELECT weapon_id,
		#weapon_name,
		#weapon_type,
		#weapon_school,
		#weapon_animation,
		#weapon_minimum_rarity,
		#weapon_drop_scenarios,
		#weapon_special_effect,
		#weapon_special_effect_text,
		#weapon_calculate_final_damage,
		#weapon_calculate_final_damage_text,
		#weapon_attack_speed FROM weapons WHERE weapon_name = ?"
	#var bindings:Array = [武器名.text]
	#var result = database.query_with_bindings(sql,bindings)
	#if result:
		#print(database.query_result)
	#else:
		#print("未搜索到武器名为%s的匹配结果" % 武器名.text)
#
	## print(database.select_rows("weapons","weapon_name = '"+武器名.text+"'",["weapon_id","weapon_name","weapon_type","weapon_school","weapon_animation","weapon_special_effect","weapon_special_effect_text","weapon_calculate_final_damage","weapon_calculate_final_damage_text","weapon_attack_speed"]))
#
#
## 修改数据
#func _on_update_data_button_down() -> void:
	  ## 1. 检查武器ID是否为空（必填）
	#if 武器id.text.is_empty():
		#print("错误：武器ID不能为空！")
		#return
	#
	## 2. 构建更新字段和参数（仅非空字段）
	#var update_fields: Array = []  # 存储需要更新的字段名（如 "weapon_name = ?"）
	#var bindings: Array = []       # 存储对应的参数值
	#
	## 辅助函数：安全添加字段（避免重复添加武器ID到 bindings）
	#var add_field = func(field_name: String, value):
		#update_fields.append(field_name + " = ?")
		#bindings.append(value)
#
	## 遍历所有可更新字段（跳过武器ID，因为它用于 WHERE 条件）
	#if not 武器名.text.is_empty():
		#add_field.call("weapon_name", 武器名.text)
	#if not 武器类型.text.is_empty():
		#add_field.call("weapon_type", 武器类型.text)
	#if not 武器流派.text.is_empty():
		#add_field.call("weapon_school", 武器流派.text)
	#if not 武器动画名.text.is_empty():
		#add_field.call("weapon_animation", 武器动画名.text)
	#if not 武器特殊效果.text.is_empty():
		#add_field.call("weapon_special_effect", 武器特殊效果.text)
	#if not 武器特殊效果描述.text.is_empty():
		#add_field.call("weapon_special_effect_text", 武器特殊效果描述.text)
	#if not 武器攻击速度.text.is_empty():
		#add_field.call("weapon_attack_speed", float(武器攻击速度.text))  # REAL 类型
	#if not 武器伤害表达式.text.is_empty():
		#add_field.call("weapon_calculate_final_damage", 武器伤害表达式.text)
	#if not 武器伤害表达式描述.text.is_empty():
		#add_field.call("weapon_calculate_final_damage_text", 武器伤害表达式描述.text)
	#
	## 3. 如果没有字段需要更新，直接返回
	#if update_fields.is_empty():
		#print("提示：没有需要更新的字段！")
		#return
	#
	## 4. 构建最终 SQL 语句
	#var weapon_id = int(武器id.text)  # 武器ID应为整数
	#var sql = "UPDATE weapons SET %s WHERE weapon_id = ?" % ", ".join(update_fields)
	#bindings.append(weapon_id)  # 将武器ID添加到参数末尾（用于 WHERE 条件）
	#
	## 5. 执行更新
	#var result = database.query_with_bindings(sql, bindings)  # 或使用 database.execute(sql, bindings)
	#if result:  # 根据插件实际返回值调整判断（部分插件返回受影响行数）
		#print(database.query_result)  
		## 如果是自定义插件，可能需要用 database.execute_write() 或检查返回值类型
		## 示例（如果插件返回受影响行数）: 
		##   if result > 0: print("更新成功！")
	#else:
		#print("错误：武器数据更新失败！请检查武器ID是否存在。")
	#
## 删除数据
#func _on_delete_data_button_down() -> void:
	#var sql = "DELETE FROM weapons WHERE weapon_id = ?"
	#var bindings:Array = [武器id.text]
	#var a = database.query_with_bindings(sql,bindings)
	#print(database.query_result)
#
## 自定义搜索数据
#func _on_custon_select_button_down() -> void:
	#database.query("
	#select weapons.id,weapons.name from weapons
	#join playerInfo on playerInfo.id = weapons.playerInfoid
	#where damage > ?
	#")
	##print(database.query_result)
	#pass
	##for i in database.query_result:
		##print(i)
#
## 根据 图片名 上传图片到 武器名
#func _on_store_image_button_down() -> void:
	#var imageUrl = "res://assets/art/weapon/%s.png" % 图片名.text
	#if !ResourceLoader.exists(imageUrl):
		#print("没有%s.png！" % 图片名.text)
		#return
	#var image := load(imageUrl)
	#texture_rect.texture = image
	#var pba = image.get_image().save_png_to_buffer()
	#database.update_rows("weapons","weapon_name = '" + 武器名.text + "'",{"weapon_img" : pba})
#
#func _on_load_image_button_down() -> void:
	#database.select_rows("weapons","weapon_name = '生锈的菜刀'",["*"])
	#for i in database.query_result:
		#var image = Image.new()
		#image.load_png_from_buffer(i.weapon_img)
		#var texture = ImageTexture.create_from_image(image)
		#texture_rect.texture = texture

## 为玩家防具表插入数据
func insert_playerArmors_table(armor_data:Dictionary) -> void:
	if !armor_data:
		return
	var success = database.insert_row("playerArmors", armor_data)
	if success:
		print("DatabaseManager:为玩家防具表插入数据成功")
	else:
		print(database.error_message)
	#print("DatabaseManager:为玩家武器表插入数据",success)


## 分页获取玩家防具
func select_playerArmors_page(page:int,page_size:int = 12) -> Array:
	var offset:int = (page - 1) * page_size

	var sql:String = """
	SELECT *
	FROM playerArmors
	ORDER BY armor_id DESC
	LIMIT ? OFFSET ?
	"""

	database.query_with_bindings(sql,[page_size,offset])
	return database.query_result

## 获取玩家防具总数
func get_playerArmors_count() -> int:
	var sql:String = """
	SELECT COUNT(*) AS total
	FROM playerArmors
	"""

	database.query(sql)

	if database.query_result.is_empty():
		return 0

	return database.query_result[0]["total"]


## =========================
## 材料区
## =========================

## 根据 material_name 与 freshness_stage 添加一条新的实例记录或者修改现有的记录
## 材料名
## 添加的总数
## freshness_stage 从 1-5 代表从非常新鲜到非常不新鲜，数字越大越不新鲜，默认最新鲜
func add_or_update_playerMaterials(material_name:String,add_amount:int,freshness_stage:int = 1,variant:String = ""):
	## 首先判断 playerMaterials 表里有没有新鲜度一致，名字一致的记录
	var sql := """
	SELECT * 
	FROM playerMaterials 
	WHERE material_name = ? 
	AND freshness_stage = ? 
	AND variant = ?; 
	"""
	var bindings = [material_name,freshness_stage,variant]
	var success = database.query_with_bindings(sql,bindings)
	if !success:
		print(database.error_message)
	## 如果有该新鲜度阶段的相同材料，则修改材料amount记录
	if database.query_result != []:
		update_playerMaterials_table(material_name,add_amount,freshness_stage,variant)
	## 如果没有该新鲜度阶段的相同材料，则添加新材料记录
	else:
		insert_playerMaterials_table(material_name,add_amount,freshness_stage,variant)
	

## 为玩家材料表插入数据
func insert_playerMaterials_table(material_name:String,add_amount:int,freshness_stage:int = 1,variant:String = ""):
	var data = {
		"material_name":material_name,
		"amount":add_amount,
		"freshness_stage":freshness_stage,
		"variant":variant,
	}
	var success = database.insert_row("playerMaterials", data)
	if success:
		print("DatabaseManager:为玩家材料表插入数据成功")
	else:
		print(database.error_message)


## 根据材料名和新鲜度修改玩家材料表 amount 数据
func update_playerMaterials_table(material_name:String,add_amount:int,freshness_stage:int = 1,variant:String = ""):
	var sql = """
	UPDATE playerMaterials 
	SET amount = amount + ? 
	WHERE material_name = ? 
	AND freshness_stage = ? 
	AND variant = ?; 
	"""
	var bindings = [add_amount,material_name,freshness_stage,variant]
	var success = database.query_with_bindings(sql,bindings)
	if !success:
		print(database.error_message)
