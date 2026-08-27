extends Resource
class_name HelmetResource

## 头盔资源
## 图标

@export var icon: Texture2D               						# 背包中的武器图标
@export var equip_texture_head: Texture2D      					# 角色穿戴时 身体 的静态贴图（可选）

@export var sprite_frames_head: SpriteFrames   					# 可能的防具动画（可选）

## 装备位置调整

@export var head_offset: Vector2 = Vector2(0,-31.73) 			# 胸甲在角色的偏移（位置微调）
@export var head_rotation_degrees: float = -17.3

@export var scale: Vector2 = Vector2(8,8)

## 其他
@export var should_hide:bool = false
