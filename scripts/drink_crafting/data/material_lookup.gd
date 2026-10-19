class_name MaterialLookup
extends RefCounted
## 材料数据的「按新鲜度取值」辅助层。
##
## 《深渊武库》的 MaterialData 把属性、液体颜色、固体贴图都按 5 个新鲜度阶段分开存
## （属性在 FreshnessStage 上，颜色是 color_1..5，贴图是 sprite_{形状}_{新鲜度}），
## 但它是武库自己的脚本，不提供按 freshness 取值的接口，所以统一收在这里，
## 免得各个消费方各自 match 一遍枚举、写歪了还互相看不出来。

## 新鲜度枚举 → 资源里的序号（1~5，1 为最新鲜）
static func stage_index(inst: MaterialInstance) -> int:
	return clampi(int(inst.freshness_stage) + 1, 1, 5)

## 材料实例当前新鲜度对应的阶段数据，缺失返回 null
static func stage_of(inst: MaterialInstance) -> FreshnessStage:
	var data := inst.material_data
	if data == null:
		return null
	match inst.freshness_stage:
		MaterialInstance.Freshness.FRESHEST:
			return data.very_fresh
		MaterialInstance.Freshness.FRESH:
			return data.fresh
		MaterialInstance.Freshness.NORMAL:
			return data.normal
		MaterialInstance.Freshness.NOTFRESHE:
			return data.not_fresh
		MaterialInstance.Freshness.VERYNOTFRESHE:
			return data.very_not_fresh
	return null

## 当前新鲜度的属性表（香味 / 魔力 / 活性…），无数据返回空字典
static func attributes_of(inst: MaterialInstance) -> Dictionary:
	var stage := stage_of(inst)
	if stage == null:
		return {}
	return stage.attributes

## 液体在当前新鲜度下的颜色
static func liquid_color(inst: MaterialInstance) -> Color:
	var data := inst.material_data
	if data == null:
		return Color.WHITE
	return data.get("color_%d" % stage_index(inst))

## 固体在当前新鲜度下的贴图。
## shape 为形状序号（1~3，资源里现在只画了形状 1，其余预留），默认取形状 1。
static func solid_sprite(inst: MaterialInstance, shape: int = 1) -> Texture2D:
	var data := inst.material_data
	if data == null:
		return null
	return data.get("sprite_%d_%d" % [clampi(shape, 1, 3), stage_index(inst)])
