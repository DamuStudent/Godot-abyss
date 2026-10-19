extends Node2D
## 饮品制作场景：杯子选择、液体输入、材料格子、搅拌勺。
## 杯子本体是 scenes/drink_crafting/cup.tscn 的实例，本脚本不再手工拼 View / Sim。
## 业务逻辑全部委托给 BrewingSystem，本脚本只负责显示与交互。

## 制作流程逻辑层（纯数据，不碰节点）
var system := BrewingSystem.new()

## 场景里的杯子实例
@onready var cup: Cup = $Cup

## 节点引用
var cup_info_label: Label
var energy_label: Label
var magic_label: Label
var base_label: Label
var message_label: Label

## 常见液体入口
const LIQUID_IDS := ["water", "slime_mucus"]

## 材料实例自增 id
var _instance_seq: int = 0

func _ready() -> void:
	_build_ui()
	#_select_cup("triangle_cup")
	_select_cup("rect_cup")
	#_select_cup("round_cup")

## 构建全部 UI（全代码布局，便于快速迭代）
func _build_ui() -> void:
	# 背景（不拦截鼠标事件，否则搅拌勺等非 UI 输入收不到）
	var bg := ColorRect.new()
	bg.color = Color(0.08, 0.08, 0.12)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)

	# 顶部：标题 + 杯子选择
	var top_bar := HBoxContainer.new()
	top_bar.position = Vector2(16, 12)
	top_bar.add_theme_constant_override("separation", 12)
	add_child(top_bar)
	_add_label(top_bar, "制作台", 28)
	_add_label(top_bar, "选择杯子:", 16)
	for cup_id in CupDB.get_all().keys():
		var btn := Button.new()
		btn.text = CupDB.get_cup(cup_id).name
		btn.pressed.connect(_select_cup.bind(cup_id))
		_apply_font(btn)
		top_bar.add_child(btn)

	# 左侧：材料格子 + 工具栏
	var left_panel := VBoxContainer.new()
	left_panel.position = Vector2(16, 70)
	left_panel.add_theme_constant_override("separation", 8)
	add_child(left_panel)
	_add_label(left_panel, "材料", 20)
	for mid in MaterialDB.get_all().keys():
		var data := MaterialDB.get_material(mid)
		var btn := Button.new()
		var tag := "固体" if data.is_solid else "液体"
		btn.text = "%s  %s (%d渊粒)" % [data.material_name, tag, data.unit_amount]
		btn.custom_minimum_size = Vector2(170, 40)
		btn.pressed.connect(_on_material_pressed.bind(mid))
		_apply_font(btn)
		left_panel.add_child(btn)
	_add_label(left_panel, "工具栏", 20)
	var spoon_btn := Button.new()
	spoon_btn.text = "搅拌勺（后续阶段开放）"
	spoon_btn.disabled = true
	spoon_btn.custom_minimum_size = Vector2(170, 40)
	_apply_font(spoon_btn)
	left_panel.add_child(spoon_btn)

	# 上方：液体输入区
	var liquid_bar := HBoxContainer.new()
	liquid_bar.position = Vector2(380, 70)
	liquid_bar.add_theme_constant_override("separation", 8)
	add_child(liquid_bar)
	_add_label(liquid_bar, "液体输入:", 16)
	for mid in LIQUID_IDS:
		var data := MaterialDB.get_material(mid)
		var btn := Button.new()
		btn.text = "加" + data.material_name
		btn.pressed.connect(_on_material_pressed.bind(mid))
		_apply_font(btn)
		liquid_bar.add_child(btn)

	# 杯子信息
	cup_info_label = _add_label(self, "", 18)
	cup_info_label.position = Vector2(380, 480)
	energy_label = _add_label(self, "", 18)
	energy_label.position = Vector2(380, 510)
	magic_label = _add_label(self, "", 18)
	magic_label.position = Vector2(380, 540)
	base_label = _add_label(self, "", 18)
	base_label.position = Vector2(380, 570)

	# 底部提示
	message_label = _add_label(self, "", 16)
	message_label.position = Vector2(16, 600)

## 选择杯子并重置制作
func _select_cup(cup_id: String) -> void:
	var cup_res := CupDB.get_cup(cup_id)
	if cup_res == null:
		return
	system.select_cup(cup_res)
	cup.setup(cup_res)
	_show_message("已选择: " + cup_res.name)
	_refresh()



## 点击材料按钮：液体加入液体，其余加入固体
func _on_material_pressed(material_id: String) -> void:
	var data := MaterialDB.get_material(material_id)
	if data == null:
		return
	var inst := MaterialInstance.create(data, _next_instance_id())
	var ok: bool
	if not data.is_solid:
		ok = system.add_liquid(inst)
	else:
		ok = system.add_solid(inst)
	if ok:
		_show_message("已加入: " + data.material_name)
		if not data.is_solid:
			cup.add_liquid(inst)
		else:
			cup.add_solid(inst)
	else:
		_show_message("加入失败：" + system.last_error)
	_refresh()

## 材料实例自增 id（《深渊武库》的 MaterialInstance.create 需要显式传入）
func _next_instance_id() -> int:
	_instance_seq += 1
	return _instance_seq

## 刷新全部显示
func _refresh() -> void:
	if system.cup == null:
		return
	cup_info_label.text = "%s  容量:%d  魔力承受:%d" % [
		system.cup.name, int(system.cup.capacity), int(system.cup.magic_tolerance)]
	energy_label.text = "渊粒: %d / %d" % [int(system.total_energy), int(system.cup.capacity)]
	magic_label.text = "魔力: %d / %d" % [int(system.get_total_magic()), int(system.cup.magic_tolerance)]
	if system.base_material_id.is_empty():
		base_label.text = "基底: 未记录"
	else:
		var base_data := MaterialDB.get_material(system.base_material_id)
		base_label.text = "基底: %s（属性 %s）" % [base_data.material_name, system.base_property_name]

## 底部提示信息
func _show_message(text: String) -> void:
	message_label.text = text

## 创建带中文系统字体的标签
func _add_label(parent: Node, text: String, font_size: int = 16) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	_apply_font(label)
	parent.add_child(label)
	return label

## 为控件应用支持中文的字体（Windows 系统字体兜底）
func _apply_font(control: Control) -> void:
	var font := SystemFont.new()
	font.font_names = PackedStringArray(["Microsoft YaHei UI", "Microsoft YaHei", "SimHei", "Noto Sans CJK SC"])
	control.add_theme_font_override("font", font)
