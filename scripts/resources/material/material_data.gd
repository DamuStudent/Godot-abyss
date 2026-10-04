class_name MaterialData
extends Resource

@export_category("基础信息")
## 材料id
@export var material_id: String = ""
## 材料名
@export var material_name: String = ""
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
## 液体材料的基础颜色
@export var color: Color = Color.WHITE
## 固体材料的视觉贴图
@export var sprite: Texture2D


@export_category("新鲜度阶段")
@export var freshest: FreshnessStage
@export var fresh: FreshnessStage
@export var normal: FreshnessStage
@export var stale: FreshnessStage
@export var rotten: FreshnessStage
