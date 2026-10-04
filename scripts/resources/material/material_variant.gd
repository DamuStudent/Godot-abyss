class_name MaterialVariant
extends Resource

## 变体名称
@export var variant_name: String = ""
## 变体描述
@export_multiline var description: String = ""
## 额外标签
@export var tags: Array[String] = []
## 属性变化
@export var attribute_modifiers: Dictionary = {}
## 特殊属性
@export var special_attributes: Dictionary = {}
## 特殊机制
@export var special_effects: Array[String] = []
## 变体专属贴图
@export var sprite: Texture2D
