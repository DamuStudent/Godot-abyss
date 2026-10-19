class_name GatheringData
extends Resource
## 掉落概率，变体概率全部由 region 控制

## 对应的材料静态数据
@export var material_data: MaterialData

## 默认新鲜度为最新鲜
@export var freshness_stage: int = 1
## 最大生命值，一次攻击强制受伤 1 点
@export var max_hp: int = 5

## 采集物的生成占位尺寸，矩形检测框，单位为像素
@export var spawn_footprint: Vector2 = Vector2(42,42)
## 受击区域配置
## 第一个值是胶囊的圆的半径，第二个值是胶囊的高度
@export var hurt_boxes: Vector2 = Vector2(42,84)

## 尝试生成次数
@export var spawn_attempts: int = 300
## 最少生成个数
@export var min_spawn_count: int = 100

## 采集物的动画帧资源
## gathering_instance 会将它赋值给 AnimatedSprite2D
@export var sprite_frames: SpriteFrames
## 初始播放的动画
@export var default_animation: StringName = &"idle"
## 采集物的显示缩放
@export var scale: Vector2 = Vector2.ONE
