class_name MaterialDB
extends RefCounted
## 材料数据库：持有全部静态材料定义。
## 材料本体是项目级资源，统一放在 res://resources/material/ 下，本类只负责按 id 索引。
## 为了不依赖 autoload，这里做成静态类，调用方式保持 MaterialDB.xxx 不变。
## 迁移期 id 清单先硬编码，后续改成从数据库遍历。

## 材料资源目录
const MATERIAL_DIR := "res://resources/material/"
## 需要加载的材料资源文件（文件名去掉后缀即为材料 id）
const MATERIAL_IDS := ["water", "ghost_grass", "slime_mucus"]

## id -> MaterialData
static var _materials: Dictionary = {}
static var _loaded := false


static func _ensure_loaded() -> void:
	if _loaded:
		return
	_loaded = true
	for id in MATERIAL_IDS:
		var data := load(MATERIAL_DIR + id + ".tres") as MaterialData
		if data == null:
			push_warning("材料资源加载失败：" + id)
			continue
		_materials[id] = data


## 按 id 获取材料定义，不存在返回 null
static func get_material(id: String) -> MaterialData:
	_ensure_loaded()
	return _materials.get(id)


## 获取全部材料定义
static func get_all() -> Dictionary:
	_ensure_loaded()
	return _materials
