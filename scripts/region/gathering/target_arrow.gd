
extends CanvasLayer

@onready var arrow: AnimatedSprite2D = $Arrow

var target: Node2D

const SCREEN_MARGIN := 48.0

func set_target(node: Node2D) -> void:
	target = node
	arrow.visible = is_instance_valid(target)

func clear_target() -> void:
	target = null
	arrow.visible = false


func _process(_delta: float) -> void:
	if not is_instance_valid(target):
		arrow.visible = false
		return

	var screen_size := get_viewport().get_visible_rect().size
	var center := screen_size / 2.0

	# 将目标世界坐标转换为屏幕坐标
	var target_screen_pos: Vector2 = get_viewport().get_canvas_transform() * target.global_position

	# 目标在屏幕内时隐藏箭头
	if Rect2(Vector2.ZERO, screen_size).has_point(target_screen_pos):
		arrow.visible = false
		return

	arrow.visible = true

	var direction := target_screen_pos - center
	if direction.is_zero_approx():
		return

	# 计算屏幕边缘位置
	var half_screen := center - Vector2.ONE * SCREEN_MARGIN
	var scale_x := half_screen.x / maxf(absf(direction.x), 0.001)
	var scale_y := half_screen.y / maxf(absf(direction.y), 0.001)
	var edge_scale := minf(scale_x, scale_y)

	arrow.position = center + direction * edge_scale

	# 箭头默认朝上
	arrow.rotation = direction.angle() + PI / 2.0
