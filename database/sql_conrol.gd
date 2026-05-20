extends Control

var database : SQLite
@onready var texture_rect: TextureRect = $Node2D/TextureRect
@onready var 武器id: TextEdit = $Node2D/武器id
@onready var 武器名: TextEdit = $Node2D/武器名
@onready var 武器类型: TextEdit = $Node2D/武器类型
@onready var 武器流派: TextEdit = $Node2D/武器流派
@onready var 武器最低稀有度: TextEdit = $Node2D/武器最低稀有度
@onready var 武器可掉落场景: TextEdit = $Node2D/武器可掉落场景
@onready var 武器动画名: TextEdit = $Node2D/武器动画名
@onready var 武器特殊效果: TextEdit = $Node2D/武器特殊效果
@onready var 武器特殊效果描述: TextEdit = $Node2D/武器特殊效果描述
@onready var 武器攻击速度: TextEdit = $Node2D/武器攻击速度
@onready var 武器伤害表达式: TextEdit = $Node2D/武器伤害表达式
@onready var 武器伤害表达式描述: TextEdit = $Node2D/武器伤害表达式描述
@onready var 图片名: TextEdit = $Node2D/图片名
@onready var custon_select: Button = $CustonSelect


func _ready() -> void:
	custon_select.disabled = true
	database = SQLite.new()
	database.path = "res://database/data.db"
	if not database.open_db():
		printerr("数据库无法打开！ ERROR")
		return


# 新建表
func _on_create_table_button_down() -> void: 
	#DatabaseManager.create_playerWeapons_table()
	#create_weapons_table()
	pass
	
# 插入数据
func _on_insert_data_button_down() -> void:
	
	# 确保所有必填字段不为空（可选：添加验证逻辑）
	if 武器名.text.is_empty():
		print("错误：武器名称不能为空！")
		return
	if 武器类型.text.is_empty():
		print("错误：武器类型不能为空！")
		return
	if 武器攻击速度.text.is_empty():
		print("错误：攻击速度不能为空！")
		return

	# 从 UI 控件获取数据（注意字段名与数据库表匹配）
	var data = {
		"weapon_name": 武器名.text,  								# 对应表中的 weapon_name
		"weapon_type": 武器类型.text,	  								# 对应表中的 weapon_type
		"weapon_school": 武器流派.text,								# 对应表中的 weapon_school（JSON 格式，如 "["fire","ice"]"）
		"weapon_animation": 武器动画名.text,  						# 对应表中的 weapon_animation
		"weapon_rarity":武器最低稀有度.text,
		"weapon_drop_scenarios":武器可掉落场景.text,
		"weapon_special_effect": 武器特殊效果.text, 	 				# 对应表中的 weapon_special_effect
		"weapon_special_effect_text": 武器特殊效果描述.text,			# 对应表中的 weapon_special_effect_text
		"weapon_attack_speed": float(武器攻击速度.text),				# 对应表中的 weapon_attack_speed（REAL 类型）
		"weapon_calculate_final_damage": 武器伤害表达式.text,			# 对应表中的 weapon_calculate_final_damage
		"weapon_calculate_final_damage_text": 武器伤害表达式描述.text,	# 对应表中的 weapon_calculate_final_damage_text
	}

	# 调用数据库插入方法（ database 是 SQLite 实例）
	var success = database.insert_row("weapons", data)
	if success:
		print("武器数据插入成功！")
	else:
		print("错误：武器数据插入失败！")


	# 搜索数据

func _on_select_data_button_down() -> void:
	# 查询参数直接写死，查询条件用参数化查询
	var sql = "SELECT weapon_id,
		weapon_name,
		weapon_type,
		weapon_school,
		weapon_animation,
		weapon_rarity,
		weapon_drop_scenarios,
		weapon_special_effect,
		weapon_special_effect_text,
		weapon_calculate_final_damage,
		weapon_calculate_final_damage_text,
		weapon_attack_speed FROM weapons WHERE weapon_name = ?"
	var bindings:Array = [武器名.text]
	var result = database.query_with_bindings(sql,bindings)
	if result:
		print(database.query_result)
	else:
		print("未搜索到武器名为%s的匹配结果" % 武器名.text)

	# print(database.select_rows("weapons","weapon_name = '"+武器名.text+"'",["weapon_id","weapon_name","weapon_type","weapon_school","weapon_animation","weapon_special_effect","weapon_special_effect_text","weapon_calculate_final_damage","weapon_calculate_final_damage_text","weapon_attack_speed"]))


# 修改数据
func _on_update_data_button_down() -> void:
	  # 1. 检查武器ID是否为空（必填）
	if 武器id.text.is_empty():
		print("错误：武器ID不能为空！")
		return
	
	# 2. 构建更新字段和参数（仅非空字段）
	var update_fields: Array = []  # 存储需要更新的字段名（如 "weapon_name = ?"）
	var bindings: Array = []       # 存储对应的参数值
	
	# 辅助函数：安全添加字段（避免重复添加武器ID到 bindings）
	var add_field = func(field_name: String, value):
		update_fields.append(field_name + " = ?")
		bindings.append(value)

	# 遍历所有可更新字段（跳过武器ID，因为它用于 WHERE 条件）
	if not 武器名.text.is_empty():
		add_field.call("weapon_name", 武器名.text)
	if not 武器类型.text.is_empty():
		add_field.call("weapon_type", 武器类型.text)
	if not 武器流派.text.is_empty():
		add_field.call("weapon_school", 武器流派.text)
	if not 武器动画名.text.is_empty():
		add_field.call("weapon_animation", 武器动画名.text)
	if not 武器特殊效果.text.is_empty():
		add_field.call("weapon_special_effect", 武器特殊效果.text)
	if not 武器特殊效果描述.text.is_empty():
		add_field.call("weapon_special_effect_text", 武器特殊效果描述.text)
	if not 武器攻击速度.text.is_empty():
		add_field.call("weapon_attack_speed", float(武器攻击速度.text))  # REAL 类型
	if not 武器伤害表达式.text.is_empty():
		add_field.call("weapon_calculate_final_damage", 武器伤害表达式.text)
	if not 武器伤害表达式描述.text.is_empty():
		add_field.call("weapon_calculate_final_damage_text", 武器伤害表达式描述.text)
	
	# 3. 如果没有字段需要更新，直接返回
	if update_fields.is_empty():
		print("提示：没有需要更新的字段！")
		return
	
	# 4. 构建最终 SQL 语句
	var weapon_id = int(武器id.text)  # 武器ID应为整数
	var sql = "UPDATE weapons SET %s WHERE weapon_id = ?" % ", ".join(update_fields)
	bindings.append(weapon_id)  # 将武器ID添加到参数末尾（用于 WHERE 条件）
	
	# 5. 执行更新
	var result = database.query_with_bindings(sql, bindings)  # 或使用 database.execute(sql, bindings)
	if result:  # 根据插件实际返回值调整判断（部分插件返回受影响行数）
		print(database.query_result)  
		# 如果是自定义插件，可能需要用 database.execute_write() 或检查返回值类型
		# 示例（如果插件返回受影响行数）: 
		#   if result > 0: print("更新成功！")
	else:
		print("错误：武器数据更新失败！请检查武器ID是否存在。")
	
# 删除数据
func _on_delete_data_button_down() -> void:
	var sql = "DELETE FROM weapons WHERE weapon_id = ?"
	var bindings:Array = [武器id.text]
	var a = database.query_with_bindings(sql,bindings)
	print(database.query_result)

# 自定义搜索数据
func _on_custon_select_button_down() -> void:
	database.query("
	select weapons.id,weapons.name from weapons
	join playerInfo on playerInfo.id = weapons.playerInfoid
	where damage > ?
	")
	#print(database.query_result)
	pass
	#for i in database.query_result:
		#print(i)

# 根据 图片名 上传图片到 武器名
func _on_store_image_button_down() -> void:
	var imageUrl = "res://assets/art/weapon/%s.png" % 图片名.text
	if !ResourceLoader.exists(imageUrl):
		print("没有%s.png！" % 图片名.text)
		return
	var image := load(imageUrl)
	texture_rect.texture = image
	var pba = image.get_image().save_png_to_buffer()
	database.update_rows("weapons","weapon_name = '" + 武器名.text + "'",{"weapon_img" : pba})

func _on_load_image_button_down() -> void:
	database.select_rows("weapons","weapon_name = '"+武器名.text+"'",["*"])
	for i in database.query_result:
		var image = Image.new()
		image.load_png_from_buffer(i.weapon_img)
		var texture = ImageTexture.create_from_image(image)
		texture_rect.texture = texture
	
	

func create_weapons_table() -> void:
	print("创建武器表")
	var table = {
		"weapon_id": {
		"data_type": "INTEGER",  # SQLite 中整数类型通常用 INTEGER
		"primary_key": true,
		"not_null": true,
		"auto_increment": true  # SQLite 中是 AUTOINCREMENT
		},
		"weapon_name": {
			"data_type": "TEXT",
			"not_null": true
		},
		"weapon_type": {
			"data_type": "TEXT",
			"not_null": true
		},
		"weapon_school": {
			"data_type": "TEXT",  # 对于数组，SQLite 中通常存储为 JSON 字符串
			"not_null": false  # 如果允许为空
		},
		"weapon_rarity":{
			"data_type": "INTEGER",
			"not_null": true	
		},
		"weapon_drop_scenarios":{
			"data_type": "TEXT",
			"not_null": true	
		},
		"weapon_animation": {
			"data_type": "TEXT",
			"not_null": false
		},
		"weapon_special_effect": {
			"data_type": "TEXT",
			"not_null": false
		},
		"weapon_special_effect_text": {
			"data_type": "TEXT",
			"not_null": false
		},
		"weapon_calculate_final_damage":{
			"data_type": "TEXT",
			"not_null": false
		},
		"weapon_calculate_final_damage_text":{
			"data_type": "TEXT",
			"not_null": false
		},
		"weapon_img": {
			"data_type": "BLOB",
			"not_null": false
		},
		"weapon_attack_speed": {
			"data_type": "REAL",  # SQLite 中浮点数用 REAL
			"not_null": true
		}
	}
	database.create_table("weapons", table)
