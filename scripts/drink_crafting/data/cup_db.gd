class_name CupDB
extends RefCounted
## 杯子数据库：持有全部杯子定义。
## 杯子本体是项目级资源，统一放在 res://resources/cup/ 下，本类只负责按 id 索引。
## 为了不依赖 autoload，这里做成静态类，调用方式保持 CupDB.xxx 不变。

## 杯子资源目录
const CUP_DIR := "res://resources/cup/"
## 需要加载的杯子资源文件（文件名去掉后缀即为杯子 id）
const CUP_FILES := ["rect_cup.tres", "round_cup.tres", "triangle_cup.tres"]

## id -> CupResource
static var _cups: Dictionary = {}
static var _loaded := false


static func _ensure_loaded() -> void:
	if _loaded:
		return
	_loaded = true
	for file_name in CUP_FILES:
		var cup := load(CUP_DIR + file_name) as CupResource
		if cup == null:
			push_warning("杯子资源加载失败：" + file_name)
			continue
		_cups[file_name.get_basename()] = cup


## 按 id 获取杯子定义，不存在返回 null
static func get_cup(id: String) -> CupResource:
	_ensure_loaded()
	return _cups.get(id)


## 获取全部杯子定义
static func get_all() -> Dictionary:
	_ensure_loaded()
	return _cups
