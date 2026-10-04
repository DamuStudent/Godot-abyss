## 当实例化该节点时应初始化 小区域id 同时监听region_clicked信号
extends Control

signal region_clicked(region_id: String)

var region_id: String = ""

func init(id) -> void:
	region_id = id
	#print("红圈发射：", region_id)
	#print(get_signal_connection_list(&"gui_input"))


func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if region_id == "":
			print("区域id为空！无法打开区域详情弹窗")
			return
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			region_clicked.emit(region_id)
