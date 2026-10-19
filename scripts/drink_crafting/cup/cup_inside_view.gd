class_name CupInsideView
extends Control
## 杯子视觉·杯内层：画 CupResource.cup_inside_sprite（半透明的杯腔底色）。
##
## 层序说明：本节点排在 Sim 之前，所以液体粒子画在它上面——杯腔会被粒子盖住，
## 符合「杯内是半透明、被液体遮住」的表现。杯壁另由 CupWallView 排在 Sim 之后负责。

## 当前杯内图片
var cup_sprite: Texture2D

## 换杯时由 Cup.setup() 调用
func set_cup_sprite(texture: Texture2D) -> void:
	cup_sprite = texture
	queue_redraw()

func _draw() -> void:
	if cup_sprite == null:
		return
	# 约定：本图左上角 = 杯子局部坐标原点。而本节点的 position 被 Cup.setup()
	# 设成了内腔包围盒的左上角，所以整体往回偏 -position 把这段偏移抵消掉。
	# 于是图片像素坐标与 outline 坐标是同一套，1:1 不缩放。
	draw_texture(cup_sprite, -position)
	self_modulate = Color(1, 1, 1, 0.2)
