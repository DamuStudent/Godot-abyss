class_name StirSpoon
extends Node2D
## 调试用搅拌勺：鼠标左键（在杯内）选中并跟随，右键取消；选中时推开液体粒子。
## 使用 _input 在 GUI 拦截前接收事件，保证不被 Control 挡掉。

## 是否被选中（跟随鼠标）
var selected := false
## 勺头半径（也是推开粒子的半径）
var head_radius := 21.0
## 允许选中的区域（杯内，父节点局部坐标），由 CupSimulation 设置
var valid_area: Rect2 = Rect2()

func _process(_delta: float) -> void:
	if selected:
		# 跟随鼠标（父节点为杯内坐标系，转为局部坐标）
		var parent := get_parent()
		if parent:
			position = parent.to_local(get_global_mouse_position())
		else:
			position = get_global_mouse_position()

func _input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton):
		return
	var mb := event as InputEventMouseButton
	if not mb.pressed:
		return
	var parent := get_parent()
	var local_pos: Vector2 = parent.to_local(get_global_mouse_position()) if parent else get_global_mouse_position()
	if mb.button_index == MOUSE_BUTTON_LEFT:
		# 仅在杯内点击才选中
		if valid_area.has_point(local_pos):
			selected = true
			position = local_pos
			queue_redraw()
	elif mb.button_index == MOUSE_BUTTON_RIGHT:
		selected = false
		queue_redraw()

func _draw() -> void:
	# 勺柄（向上延伸）
	draw_rect(Rect2(-3.0, -70.0, 6.0, 70.0 - head_radius), Color(0.62, 0.55, 0.45))
	# 勺头
	draw_circle(Vector2.ZERO, head_radius, Color(0.92, 0.87, 0.72))
	draw_arc(Vector2.ZERO, head_radius, 0.0, TAU, 24, Color(0.35, 0.32, 0.28), 2.0)
	# 选中标记（黄色外环）
	if selected:
		draw_arc(Vector2.ZERO, head_radius + 4.0, 0.0, TAU, 24, Color(1.0, 0.9, 0.4), 2.0)
