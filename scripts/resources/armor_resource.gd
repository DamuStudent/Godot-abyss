extends Resource
class_name ArmorResource

## 图标

@export var icon: Texture2D               			# 背包中的武器图标
@export var equip_texture: Texture2D      			# 角色穿戴时的静态贴图（可选）
@export var sprite_frames: SpriteFrames   			# 可能的防具动画（可选）


## 装备位置调整

@export var offset: Vector2               			# 武器在角色手上的偏移（位置微调）
