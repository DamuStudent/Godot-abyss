## 背包 - 格子
extends TextureRect

signal slot_pressed(data,resource)

@onready var item_icon: TextureRect = $ItemIcon
## 弹窗
const EQUIP_DIALOG_SCENE = preload("res://scenes/pages/inventory_pages/EquipDialog.tscn")

## 格子类型，1 代表 武器格子，2 代表 防具格子，3 代表 饰品格子，4 代表 材料格子，5 代表 其他格子，0 作为初始化占位符
var type:int = 0	
## 格子接收的数据字典
var data:Dictionary = {}
## 可能从 Slot.data 中获取的资源
var resource = null

func _ready() -> void:
	#print(type)
	match type:
		1:
			load_weapon_resource()
		2:
			load_armor_resource()
			
		
	_refresh_ui()

## 加载武器资源
func load_weapon_resource():
	resource = null

	var weapon_id = data.get("weapon_id", -1)
	if weapon_id == -1:
		push_error("slot(背包格子).gd:weapon_id 无效")
		return

	var resource_id = data.get("weapon_resource","001")
	if resource_id == null:
		resource_id = "001"

	var path = "res://resources/weapons/weapon_%s.tres" % resource_id
	#print(path)

	resource = load(path)

	if resource == null:
		push_error("Slot(背包格子).gd:武器资源加载失败：" + path)


## 加载防具资源
func load_armor_resource():
	resource = null

	var armor_id = data.get("armor_id", -1)
	var armor_slot = data.get("armor_slot", "")
	if armor_id == -1:
		push_error("slot(背包格子).gd:armor_id 无效")
		return
	if armor_slot == "":
		push_error("slot(背包格子).gd:armor_slot 无效")
		return

	var resource_id = data.get("armor_resource","000")
	if resource_id == null:
		resource_id = "000"

	var path = "res://resources/armors/%s/%s_%s.tres" % [armor_slot,armor_slot,resource_id]
	#print(path)

	resource = load(path)

	if resource == null:
		push_error("Slot(背包格子).gd:防具资源加载失败：" + path)


func _refresh_ui() -> void:
	if data.is_empty():
		return

	if resource.icon:
		item_icon.texture = resource.icon


## 鼠标交互
func _gui_input(event:InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			slot_pressed.emit(data,resource)
			
	if event is InputEventMouseButton:
		if event.button_index==MOUSE_BUTTON_RIGHT and event.pressed:
			_show_equip_dialog()
			
func _show_equip_dialog():
	for dialog in get_tree().get_nodes_in_group("dialog_1"):			# 删上一个被打开的对话窗口
		dialog.queue_free()
	var equip_dialog_scene = EQUIP_DIALOG_SCENE.instantiate()
	equip_dialog_scene.type = type
		
	match type:
		1:
			equip_dialog_scene.id = data["weapon_id"]
		2:
			equip_dialog_scene.id = data["armor_id"]
			equip_dialog_scene.slot = data.get("armor_slot")
			
	
	get_tree().current_scene.add_child(equip_dialog_scene)
	equip_dialog_scene.global_position = get_global_mouse_position()
