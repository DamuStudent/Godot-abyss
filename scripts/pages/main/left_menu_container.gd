extends Control

@onready var scroll_menu: Control = $LeftScorllMenu



# 焦点中心Y
const FOCUS_Y = 440.0
# 每个按钮间隔 按钮大小：200，间隔：100
const STEP = 300.0
# 滚动动画时间
const SCROLL_DURATION = 0.25
var buttons = []
var current_scroll := 0.0
var scroll_max := -440.0
var scroll_min := 440.0
var tween


func _ready():
	# 设置滚动轴初始位置
	scroll_menu.position.y = 540 - 100
	current_scroll = scroll_menu.position.y
	# 获取所有按钮
	buttons = scroll_menu.get_children()
	# 自动排列按钮
	for i in buttons.size():
		var button = buttons[i]
		button.position.y = i * STEP
	scroll_max += (buttons.size() - 1) * STEP
	


func _process(delta):
	update_buttons_focus()


# 更新按钮焦点状态
func update_buttons_focus():
	for button in buttons:
		var distance = abs(
			button.global_position.y - FOCUS_Y
		)
		button.update_focus_state(distance)

# 向下滚动
func scroll_down():
	#print("向下")
	if current_scroll - STEP >= -scroll_max:
		current_scroll -= STEP
	move_scroll()

# 向上滚动
func scroll_up():
	#print("向上")
	if current_scroll + STEP <= scroll_min:
		current_scroll += STEP
	move_scroll()

# Tween滚动
func move_scroll():
	if tween:
		tween.kill()
	tween = create_tween()
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(
		scroll_menu,
		"position:y",
		current_scroll,
		SCROLL_DURATION
	)



func _on_up_button_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		scroll_up() 


func _on_down_button_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		scroll_down() 
