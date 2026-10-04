extends Control

var player_scene = preload("res://scenes/entities/player/player.tscn")
const SLOT_SCENE = preload("res://scenes/pages/inventory_pages/Slot.tscn")
const PAGE_SIZE:int = 12

# 左侧物品栏页
@onready var item_grid: GridContainer = $Content/LeftPanel/MarginContainer/ItemGrid
@onready var prev_button: Button = $Content/LeftPanel/HBoxContainer/PrevButton
@onready var next_button: Button = $Content/LeftPanel/HBoxContainer/NextButton
@onready var page_label: Label = $Content/LeftPanel/HBoxContainer/PageLabel
@onready var page_input: LineEdit = $Content/LeftPanel/HBoxContainer/MarginContainer/HBoxContainer/PageInput
@onready var confirm_button: Button = $Content/LeftPanel/HBoxContainer/ConfirmButton

# 中间玩家预览页
@onready var viewport: SubViewport = $Content/CenterPanel/SubViewport
@onready var spawn_point: Marker2D = $Content/CenterPanel/SubViewport/PreviewWorld/SpawnPoint

# 右侧详情页
@onready var weapon_name: Label = $Content/RightPanel/ScrollContainer/RightContent/WeaponName
@onready var weapon_rarity: Label = $Content/RightPanel/ScrollContainer/RightContent/WeaponRarity
@onready var weapon_image: TextureRect = $Content/RightPanel/ScrollContainer/RightContent/WeaponImage
@onready var weapon_type_value: Label = $Content/RightPanel/ScrollContainer/RightContent/WeaponType/WeaponTypeValue
@onready var weapon_description_value: Label = $Content/RightPanel/ScrollContainer/RightContent/WeaponDescription/WeaponDescriptionValue
@onready var weapon_attack_speed_value: Label = $Content/RightPanel/ScrollContainer/RightContent/WeaponAttackSpeed/WeaponAttackSpeedValue
@onready var weapon_attack_power_value: Label = $Content/RightPanel/ScrollContainer/RightContent/WeaponAttackPower/WeaponAttackPowerValue

const PAGE_TYPE = 1

var current_page:int = 1			# 当前页
var total_pages:int = 1				# 总页数
var current_selected_slot = null	# 焦点

func _ready() -> void:
	_spawn_preview_player()	# 生成玩家预览模型
	_connect_signals()	# 信号
	_load_page()		# 加载当前页面
	page_input.text_submitted.connect(func(text):print("收到 text_submitted：", text))


func _spawn_preview_player():
	var player = player_scene.instantiate()
	viewport.get_node("PreviewWorld").add_child(player)
	player.global_position = spawn_point.global_position
	player.scale = Vector2(1.5, 1.5)
	player.set_mode(Player.Mode.PREVIEW)

# 连接信号
func _connect_signals() -> void:
	prev_button.pressed.connect(_on_prev_button_pressed)
	next_button.pressed.connect(_on_next_button_pressed)
	confirm_button.pressed.connect(try_jump_to_page)
	page_input.text_submitted.connect(try_jump_to_page)

## 加载当前的武器页
func _load_page() -> void:
	var total_count:int = _get_weapon_count()
	total_pages = maxi(1,ceili(float(total_count) / PAGE_SIZE))

	var offset:int = (current_page - 1) * PAGE_SIZE

	var result:Array = DatabaseManager.select_playerWeapons_page(current_page,PAGE_SIZE)

	_refresh_grid(result)
	_refresh_page_bar()

## 刷新格子
func _refresh_grid(weapon_list:Array) -> void:
	for child in item_grid.get_children():
		child.queue_free()


	for weapon_data in weapon_list:
		var slot = SLOT_SCENE.instantiate()

		slot.type = PAGE_TYPE
		slot.data = weapon_data

		slot.slot_pressed.connect(_on_slot_pressed)		# 鼠标左键

		item_grid.add_child(slot)

# 刷新分页器
func _refresh_page_bar() -> void:
	page_label.text = "第 %d 页 / 共 %d 页" % [current_page,total_pages]

	prev_button.disabled = current_page <= 1
	next_button.disabled = current_page >= total_pages

# 获取武器总数
func _get_weapon_count() -> int:
	
	var result = DatabaseManager.get_playerWeapons_count()
	#print(result)
	if !result:
		return 0

	return result

# 上一页
func _on_prev_button_pressed() -> void:
	if current_page <= 1:
		return

	current_page -= 1
	_load_page()

# 下一页
func _on_next_button_pressed() -> void:
	if current_page >= total_pages:
		return

	current_page += 1
	_load_page()
	
## 根据具体数字跳转
func try_jump_to_page() -> void:
	if not page_input.text.is_valid_int():
		page_input.clear()
		return

	var target_page:int = int(page_input.text)

	if target_page >= 1 and target_page <= total_pages:
		current_page = target_page
		page_input.clear()
		_load_page()
	else:
		page_input.clear()


# 鼠标左键点击格子
func _on_slot_pressed(weapon_data:Dictionary,weapon_resource:WeaponResource) -> void:
	#print(weapon_data["weapon_name"])
	weapon_name.text = weapon_data["weapon_name"]
	match weapon_data["weapon_rarity"]:
		-1:
			weapon_rarity.text = "(特殊)"
		1:
			weapon_rarity.text = "(普通)"
		2:
			weapon_rarity.text = "(稀有)"
		3:
			weapon_rarity.text = "(史诗)"
		4:
			weapon_rarity.text = "(传说)"
		5:
			weapon_rarity.text = "(神话)"
		6:
			weapon_rarity.text = "(神话+)"
		_:
			weapon_rarity.text = "未知错误"

	weapon_image.texture = weapon_resource.icon
	weapon_type_value.text = weapon_data.get("weapon_type","未知错误")
	weapon_description_value.text = weapon_data.get("weapon_description","未知错误")
	weapon_attack_speed_value.text = str(weapon_data.get("weapon_base_attack_power","未知错误")) + " 次/秒"
	weapon_attack_power_value.text = str(weapon_data.get("weapon_base_attack_power","未知错误"))
