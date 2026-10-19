extends Resource
class_name CupResource
## 杯子的静态定义。

## 杯子显示名
@export var name: String = ""
## 容量（渊粒）
@export var capacity: float = 0.0
## 魔力承受上限
@export var magic_tolerance: float = 0.0
## 杯壁轮廓（杯子局部坐标的开放折线，顶点顺序：杯口左沿 → 沿杯壁绕到杯底 → 杯口右沿）。
## 首尾两点之间那条虚拟边视为杯口，杯子保持开口，不参与碰撞。
@export var outline: PackedVector2Array = PackedVector2Array()

## 可容纳基底份数

## 杯壁图片
@export var cup_wall_sprite: Texture2D
## 杯内图片
@export var cup_inside_sprite: Texture2D
## 杯壁偏移,x表示杯壁图片向左偏移多少像素，y表示向上偏移多少像素
@export var cup_wall_offset: Vector2 = Vector2.ZERO
