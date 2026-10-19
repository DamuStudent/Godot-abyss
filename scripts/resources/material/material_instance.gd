class_name MaterialInstance
extends Resource

## 枚举里第一个是0，但是数据库中代表FRESHEST的是1
enum Freshness {
	FRESHEST,
	FRESH,
	NORMAL,
	NOTFRESHE,
	VERYNOTFRESHE
}

@export_category("实例信息")
## 材料实例唯一ID
@export var instance_id: int = 0
## 对应的材料静态数据
@export var material_data: MaterialData
## 当前材料数量（渊粒）
@export var current_amount: float = 0.0

## 这种材料的所有实例的属性合可能不会写在这里，而是通过饮品制作系统伪计算

@export_category("当前状态")
## 当前新鲜度阶段
@export var freshness_stage: Freshness = Freshness.FRESHEST
## 是否为变体
@export var is_variant: bool = false
## 变体ID
@export var variant_id: String = ""

## 创建材料实例
## 应该从数据库里拿当前新鲜度啊
static func create(data: MaterialData,id: int,amount: float = -1.0,freshness_stage:int = 1) -> MaterialInstance:
	var inst := MaterialInstance.new()
	inst.instance_id = id
	inst.material_data = data			
	inst.current_amount = amount if amount >= 0.0 else data.unit_amount
	## 直接暂时先写个默认值占位，全部材料默认最新鲜
	inst.freshness_stage = freshness_stage - 1
	return inst
