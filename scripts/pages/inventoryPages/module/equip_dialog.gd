## 背包 - 装备对话框
extends Control


@onready var equip_button: Button = $Background/VBoxContainer/EquipButton
@onready var close_button: Button = $Background/VBoxContainer/CloseButton

var id:int = -1
var type:int = 0
var slot:String = ""

func _ready() -> void:
	add_to_group("dialog_1")


## 装备
func _on_equip_button_1_pressed() -> void:
	match type:
		0:
			printerr("背包格子右键对话框 type 为0！！！")
			queue_free()
			return
		1:
			ItemManager.use_weapon(id)
			queue_free()
		2:
			ItemManager.use_armor(id,slot)
			queue_free()
			
## 卸下
func _on_equip_button_2_pressed() -> void:
	match type:
		0:
			printerr("背包格子右键对话框 type 为0！！！")
			queue_free()
			return
		1:
			ItemManager.remove_weapon()
			queue_free()
		2:
			ItemManager.remove_armor(slot)
			queue_free()
			


## 关闭
func _on_close_button_pressed() -> void:
	queue_free()
