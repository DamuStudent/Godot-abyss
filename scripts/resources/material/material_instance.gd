class_name MaterialInstance
extends Resource

enum Freshness {
	FRESHEST,
	FRESH,
	NORMAL,
	STALE,
	ROTTEN
}

@export_category("实例信息")
## 材料实例唯一ID
@export var instance_id: int = 0
## 对应的材料静态数据
@export var material_data: MaterialData
## 当前材料数量（渊粒）
@export var current_amount: float = 0.0

@export_category("当前状态")
## 当前新鲜度阶段
@export var freshness_stage: Freshness = Freshness.NORMAL
## 是否为变体
@export var is_variant: bool = false
## 变体ID
@export var variant_id: String = ""

## 创建材料实例
static func create(data: MaterialData,id: int,amount: float = -1.0) -> MaterialInstance:
	var inst := MaterialInstance.new()
	inst.instance_id = id
	inst.material_data = data			
	inst.current_amount = amount if amount >= 0.0 else data.unit_amount
	return inst
