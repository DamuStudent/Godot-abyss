class_name BrewingSystem
extends RefCounted
## 制作流程的纯逻辑层，不依赖 UI。
## 管理：当前杯子、杯内液体/固体、渊粒与容量校验、基底记录。

## 当前杯子
var cup: CupResource
## 杯内总渊粒
var total_energy: float = 0.0
## 杯内液体实例
var liquids: Array[MaterialInstance] = []
## 杯内固体实例
var solids: Array[MaterialInstance] = []
## 已记录的基底材料 id（空表示尚未记录）
var base_material_id: String = ""
## 已记录的基底最高属性名（空表示尚未记录）
var base_property_name: String = ""
## 最近一次加入失败的原因（空表示成功）
var last_error: String = ""

## 选择杯子；更换杯子时清空杯内内容
func select_cup(new_cup: CupResource) -> void:
	cup = new_cup
	total_energy = 0.0
	liquids.clear()
	solids.clear()
	base_material_id = ""
	base_property_name = ""
	last_error = ""

## 是否已选择杯子
func has_cup() -> bool:
	return cup != null

## 加入液体材料，成功返回 true
func add_liquid(inst: MaterialInstance) -> bool:
	if not _can_add(inst):
		return false
	# 渊粒
	total_energy += inst.current_amount
	liquids.append(inst)
	_register_base(inst)
	return true

## 加入固体材料，成功返回 true
func add_solid(inst: MaterialInstance) -> bool:
	if not _can_add(inst):
		return false
	total_energy += inst.current_amount
	solids.append(inst)
	_register_base(inst)
	return true

## 校验：已选杯子、魔力不超承受、基底唯一（容量限制已按需求取消，可无限加入）
func _can_add(inst: MaterialInstance) -> bool:
	if cup == null:
		last_error = "尚未选择杯子"
		return false
	if get_total_magic() + MaterialLookup.attributes_of(inst).get("魔力", 0.0) > cup.magic_tolerance:
		last_error = "魔力超出杯子承受（%d）" % int(cup.magic_tolerance)
		return false
	if _has_tag(inst.material_data, "基底") and not base_material_id.is_empty() \
			and base_material_id != inst.material_data.material_id:
		last_error = "一杯饮品只能有一种基底"
		return false
	return true

## 记录基底：仅第一次，且材料必须带"基底"标签
func _register_base(inst: MaterialInstance) -> void:
	if not base_material_id.is_empty():
		return
	if not _has_tag(inst.material_data, "基底"):
		return
	var highest := _highest_property(inst)
	if not highest.is_empty():
		base_material_id = inst.material_data.material_id
		base_property_name = highest.keys()[0]

## 材料是否带指定标签（《深渊武库》的 MaterialData 只暴露 tags 数组，这里做一层包装）
func _has_tag(data: MaterialData, tag: String) -> bool:
	if data == null:
		return false
	return tag in data.tags

## 最高属性：返回 {属性名: 数值}，无属性时返回空字典
func _highest_property(inst: MaterialInstance) -> Dictionary:
	var attributes := MaterialLookup.attributes_of(inst)
	var best_name: String = ""
	var best_value: float = -INF
	for prop_name: String in attributes:
		var value: float = attributes[prop_name]
		if value > best_value:
			best_value = value
			best_name = prop_name
	if best_name.is_empty():
		return {}
	return {best_name: best_value}

## 剩余容量（渊粒）
func get_remaining_capacity() -> float:
	if cup == null:
		return 0.0
	return cup.capacity - total_energy

## 当前杯内总魔力（所有材料实例"魔力"属性之和）
func get_total_magic() -> float:
	var magic := 0.0
	for inst in liquids:
		magic += MaterialLookup.attributes_of(inst).get("魔力", 0.0)
	for inst in solids:
		magic += MaterialLookup.attributes_of(inst).get("魔力", 0.0)
	return magic
