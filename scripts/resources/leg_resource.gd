extends Resource
class_name LegResource

## 护腿资源
## 图标

@export var icon: Texture2D               						# 背包中的武器图标
@export var equip_texture_left_leg: Texture2D      				# 角色穿戴时 左腿 的静态贴图（可选）
@export var equip_texture_right_leg: Texture2D      			# 角色穿戴时 右腿 的静态贴图（可选）

@export var sprite_frames_left_leg: SpriteFrames   				# 可能的防具动画（可选）
@export var sprite_frames_right_leg: SpriteFrames   			# 可能的防具动画（可选）

## 装备位置调整

@export var left_leg_offset: Vector2 = Vector2(0.67,6.41)				# 左腿在角色的偏移（位置微调）
@export var right_leg_offset: Vector2 = Vector2(0.245,4.965)				# 右腿在角色的偏移（位置微调）

@export var left_leg_rotation_degress = 0.5
@export var right_leg_rotation_degress = 0.4

@export var scale: Vector2 = Vector2(8,8)

## 其他
@export var should_hide:bool = false
