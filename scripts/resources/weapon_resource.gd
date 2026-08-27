class_name WeaponResource
extends Resource


## 武器显示相关

@export var icon: Texture2D               			# 背包中的武器图标
@export var equip_texture: Texture2D      			# 角色手持时的静态贴图（可选）
@export var sprite_frames: SpriteFrames   			# 武器动画（挥动/闪光等）


## 战斗表现相关

@export var projectile_scene: PackedScene 			# 子弹/投射物场景
@export var hit_effect: PackedScene       			# 命中敌人时的特效


## 装备位置调整

@export var offset: Vector2               			# 武器在角色手上的偏移（位置微调）
