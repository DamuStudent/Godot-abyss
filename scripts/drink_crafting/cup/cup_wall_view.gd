class_name CupWallView
extends Control
## 杯子视觉·杯壁层：画 CupResource.cup_wall_sprite（杯壁描边）。
##
## 层序说明：本节点排在 Sim 之后，所以画在液体粒子之上——杯壁能遮住液体，
## 做出「液体装在玻璃里」的效果。杯腔底色另由 CupInsideView 排在 Sim 之前负责。
##
## 两张图分开导出、左上角不重合，所以额外用 cup_wall_offset 对齐：
## x 为杯壁图向左偏移的像素数，y 为向上偏移的像素数，基准是杯内图的左上角。

## 当前杯壁图片
var cup_sprite: Texture2D
## 杯壁图相对杯内图左上角的偏移（x 左移、y 上移）
var wall_offset: Vector2 = Vector2.ZERO

## 换杯时由 Cup.setup() 调用
func set_cup_sprite(texture: Texture2D, offset: Vector2) -> void:
	cup_sprite = texture
	wall_offset = offset
	queue_redraw()

func _draw() -> void:
	if cup_sprite == null:
		return
	# -position 抵消节点自身偏移（与杯内层共用同一套对齐基准），
	# 再 -wall_offset 把杯壁图往左上挪，使两张图落在同一套杯子局部坐标里。
	draw_texture(cup_sprite, -position - wall_offset)
