extends Control
# 背包 - 装备对话框

@onready var equip_button: Button = $Background/VBoxContainer/EquipButton
@onready var close_button: Button = $Background/VBoxContainer/CloseButton

var weapon_id:int=-1

func _ready() -> void:
	add_to_group("dialog_1")


## 装备
func _on_equip_button_pressed() -> void:
	PlayerManager.player_weapon_id = weapon_id
	queue_free()

## 关闭
func _on_close_button_pressed() -> void:
	queue_free()
