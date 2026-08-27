extends Resource
class_name ChestResource

## 胸甲资源
## 图标

@export var icon: Texture2D               						# 背包中的武器图标
@export var equip_texture_body: Texture2D      					# 角色穿戴时 身体 的静态贴图（可选）
@export var equip_texture_left_arm_1: Texture2D      			# 角色穿戴时 左臂 的静态贴图（可选）
@export var equip_texture_left_arm_2: Texture2D      			# 角色穿戴时 左手 的静态贴图（可选）
@export var equip_texture_right_arm_1: Texture2D      			# 角色穿戴时 右臂 的静态贴图（可选）
@export var equip_texture_right_arm_2: Texture2D      			# 角色穿戴时 右手 的静态贴图（可选）

@export var sprite_frames_body: SpriteFrames   					# 可能的防具动画（可选）
@export var sprite_frames_left_arm_1: SpriteFrames   			# 可能的防具动画（可选）
@export var sprite_frames_left_arm_2: SpriteFrames   			# 可能的防具动画（可选）
@export var sprite_frames_right_arm_1: SpriteFrames   			# 可能的防具动画（可选）
@export var sprite_frames_right_arm_2: SpriteFrames   			# 可能的防具动画（可选）

## 装备位置调整

@export var body_offset: Vector2 = Vector2(0,-12.205) 					# 胸甲在角色的偏移（位置微调）
@export var leftarm_1_offset: Vector2 = Vector2(-5.7,5.5)				# 左臂在角色的偏移（位置微调）
@export var leftarm_2_offset: Vector2 = Vector2(-1.98,6.23)				# 左手在角色的偏移（位置微调）
@export var rightarm_1_offset: Vector2 = Vector2(7.62,6.99)				# 右臂在角色的偏移（位置微调）
@export var rightarm_2_offset: Vector2 = Vector2(4.585,5.735)			# 右手在角色的偏移（位置微调）

@export var leftarm_1_rotation_degress = -17.3
@export var leftarm_2_rotation_degress = 18.6
@export var rightarm_1_rotation_degress = -17.3
@export var rightarm_2_rotation_degress = -40.9


@export var scale: Vector2 = Vector2(8,8)

## 其他
@export var should_hide:bool = false
