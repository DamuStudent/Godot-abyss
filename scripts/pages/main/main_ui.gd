extends Control

@onready var left_side_menu: Control = $LeftSideMenu		# 左侧抽屉	
@onready var overlay: ColorRect = $Overlay					# 遮罩
@onready var left_button: Button = $LeftButton				# 按钮
@onready var main_background: Node2D = $"../../MainBackground"
@onready var current_time: Label = $CurrentTime

const MENU_WIDTH = 420

var is_left_open:bool = false
var tween

var menu_offset := 0.0


func _ready():
	left_side_menu.position.x = -MENU_WIDTH
	left_side_menu.position.y = 0
	overlay.visible = false
	overlay.modulate.a = 0.0
	
	# 初始化时间
	TimeManager.time_changed.connect(_on_time_changed)
	_on_time_changed()

	

func toggle_left_menu():
	if tween:
		tween.kill()
		
	tween = create_tween()					# 创建tween动画
	tween.set_parallel(true)					# 设置tween动画并行播放
	tween.set_trans(Tween.TRANS_CUBIC)		
	tween.set_ease(Tween.EASE_OUT)

	if !is_left_open:
		overlay.visible = true
		tween.tween_property(self, "position:x", MENU_WIDTH, 0.35)
		tween.tween_property(overlay, "modulate:a", 1, 0.35)
		tween.tween_property(main_background, "global_position:x", MENU_WIDTH/4, 0.35)
		tween.tween_property(main_background, "scale", Vector2.ONE*1.05, 0.35)
	else:
		tween.tween_property(self, "position:x", 0, 0.35)
		tween.tween_property(overlay, "modulate:a", 0.0, 0.3)
		tween.tween_property(main_background, "global_position:x", 0, 0.35)
		tween.tween_property(main_background, "scale", Vector2.ONE, 0.35)
		tween.finished.connect(func():
			overlay.visible = false
		)
	is_left_open = !is_left_open

# 点击遮罩关闭
func _on_overlay_gui_input(event):
	if event is InputEventMouseButton and event.pressed:
		if is_left_open:
			toggle_left_menu()

## 时间变化
func _on_time_changed() -> void:
	current_time.text = TimeManager.get_current_time()



# 按钮点击
func _on_left_button_pressed() -> void:
	toggle_left_menu()
