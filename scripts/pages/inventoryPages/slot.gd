extends TextureRect

signal slot_pressed(weapon_data,weapon_resource)

@onready var item_icon: TextureRect = $ItemIcon
const EQUIP_DIALOG_SCENE = preload("res://scenes/pages/InventoryPages/EquipDialog.tscn")

var weapon_data:Dictionary = {}
var weapon_resource:WeaponResource = null

func _ready() -> void:
	load_weapon_resource()
	_refresh_ui()

# 加载武器资源
func load_weapon_resource():
	weapon_resource = null

	var weapon_id = weapon_data.get("weapon_id", -1)
	if weapon_id == -1:
		push_error("slot(背包格子).gd:weapon_id 无效")
		return

	var resource_id = weapon_data.get("weapon_resource","001")
	if resource_id == null:
		resource_id = "001"

	var path = "res://resources/weapons/weapon_%s.tres" % resource_id
	print(path)

	weapon_resource = load(path)

	if weapon_resource == null:
		push_error("lot(背包格子).gd:武器资源加载失败：" + path)

func _refresh_ui() -> void:
	if weapon_data.is_empty():
		return

	item_icon.texture = weapon_resource.icon


## 鼠标交互
func _gui_input(event:InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			slot_pressed.emit(weapon_data,weapon_resource)
			
	if event is InputEventMouseButton:
		if event.button_index==MOUSE_BUTTON_RIGHT and event.pressed:
			_show_equip_dialog()
			
func _show_equip_dialog():
	for dialog in get_tree().get_nodes_in_group("dialog_1"):			# 删多余的对话窗口
		dialog.queue_free()
	var equip_dialog_scene = EQUIP_DIALOG_SCENE.instantiate()
	equip_dialog_scene.weapon_id = weapon_data["weapon_id"]
	get_tree().current_scene.add_child(equip_dialog_scene)
	equip_dialog_scene.global_position = get_global_mouse_position()
