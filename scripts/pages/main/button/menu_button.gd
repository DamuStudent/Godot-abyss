extends Control


@export var target_scene := ""

@export var idle_texture: Texture2D
@export var focus_sprite_frames: SpriteFrames

# 焦点区域半径
@export var focus_range := 300.0

# 完全聚焦距离
@export var focus_threshold := 60.0

@onready var idle_texture_rect: TextureRect = $IdleTexture
@onready var focus_animation: AnimatedSprite2D = $FocusAnimation
@onready var border_animation: AnimatedSprite2D = $BorderAnimation


func _ready():
	border_animation.visible = false
	# 设置默认图片
	if idle_texture:
		idle_texture_rect.texture = idle_texture
	# 设置动画资源
	if focus_sprite_frames:
		focus_animation.sprite_frames = focus_sprite_frames
	# 初始隐藏动画
	#focus_animation.visible = false
	# 初始暗化
	modulate = Color(0.5, 0.5, 0.5)


# 由 LeftMenuContainer 调用
func update_focus_state(distance: float):
	# 计算焦点权重
	var weight = clamp(
		1.0 - distance / focus_range,
		0.0,
		1.0
	)
	# =========================
	# 缩放
	# =========================
	var target_scale = lerp(1.0, 1.2, weight)
	scale = Vector2.ONE * target_scale
	# =========================
	# 亮度
	# =========================
	var brightness = lerp(0.5, 1.0, weight)
	modulate = Color(
		brightness,
		brightness,
		brightness
	)
	# =========================
	# 焦点动画
	# =========================
	if distance <= focus_threshold:
		if !focus_animation.visible:
			focus_animation.visible = true
			focus_animation.frame = 0
			focus_animation.play("focus")
		if !border_animation.is_playing():
			border_animation.visible = true
			border_animation.play("default")
	else:
		focus_animation.visible = false
		border_animation.visible = false
		border_animation.stop()

## 信号接受：自身的鼠标检测
func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			#print(target_scene)
			SceneManager.change_scene(
				target_scene
			)
