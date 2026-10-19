class_name MaterialData
extends Resource

@export_category("基础信息")
## 材料id
@export var material_id: String = ""
## 材料名
@export var material_name: String = ""
## 材料变体名
@export var material_variant: String = ""
## 材料描述
@export_multiline var description: String = ""
## 材料产地
@export var origins: Array[String] = []
## 单份材料对应渊粒
@export var unit_amount: int = 100

@export_category("标签")
## 材料标签
@export var tags: Array[String] = []
## 材料隐藏标签
@export var hidden_tags: Array[String] = []

@export_category("物理属性")
## 密度
@export var density: float = 1.0
## 是否为固体材料
@export var is_solid: bool = false

@export_category("视觉")
## 液体材料的基础颜色,对应不同新鲜度阶段
@export var color_1: Color = Color.WHITE
@export var color_2: Color = Color.WHITE
@export var color_3: Color = Color.WHITE
@export var color_4: Color = Color.WHITE
@export var color_5: Color = Color.WHITE
## 液体材料颜色可能的偏移值，+-
@export var color_offset: Color = Color(0,0,0,0)
## 固体材料的可能的视觉贴图，第一个数字代表一种材料可以有三种不同形状的图片，第二个数字代表那种形状下的五个新鲜度
## 资源制作时填充图片从_1_1开始依次填充，可以为空，但至少_1_1 - _1_5需要填充完毕
@export var sprite_1_1: Texture2D
@export var sprite_1_2: Texture2D
@export var sprite_1_3: Texture2D
@export var sprite_1_4: Texture2D
@export var sprite_1_5: Texture2D

@export var sprite_2_1: Texture2D
@export var sprite_2_2: Texture2D
@export var sprite_2_3: Texture2D
@export var sprite_2_4: Texture2D
@export var sprite_2_5: Texture2D

@export var sprite_3_1: Texture2D
@export var sprite_3_2: Texture2D
@export var sprite_3_3: Texture2D
@export var sprite_3_4: Texture2D
@export var sprite_3_5: Texture2D

@export_category("新鲜度阶段")
## 材料新鲜度阶段持续时间，单位 n/天,数据库需有相关字段表示！！！
@export var freshness_stage_duration_days:int = 1

@export var very_fresh: FreshnessStage
@export var fresh: FreshnessStage
@export var normal: FreshnessStage
@export var not_fresh: FreshnessStage
@export var very_not_fresh: FreshnessStage
