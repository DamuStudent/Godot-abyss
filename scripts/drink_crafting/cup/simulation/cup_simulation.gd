class_name CupSimulation
extends Node2D
## 杯内模拟容器：管理液体/固体粒子、搅拌勺、杯壁与液面。
## 提供 add_liquid / add_solid / reset 供制作场景调用。

## 杯内空间包围盒（局部坐标）。
## 由当前杯子的轮廓推出，只用于渲染画布、液面推算和勺子活动范围，不代表杯型。
var bounds: Rect2 = Rect2()
## 当前杯子
var cup: CupResource
## 液体粒子系统
@onready var particles: LiquidParticles = $Particles
## 调试搅拌勺
@onready var stir_spoon: StirSpoon = $Spoon
## 当前液体总量（渊粒）
var total_liquid_energy: float = 0.0
## 当前液体加权密度（保留，后续液面表现可能使用）
var liquid_density: float = 1.0
## 各液体渊粒量（liquid_id -> energy）
var _liquid_energies: Dictionary = {}
## 各液体当前渲染色（liquid_id -> Color）
var _liquid_colors: Dictionary = {}

## 是否高亮显示碰撞区域（调试用，后续可关闭）
var show_collision_highlight: bool = true

func _draw() -> void:
	if not show_collision_highlight:
		return
	if cup == null or cup.outline.size() < 2:
		return
	# 杯壁轮廓：首尾之间的那条边是杯口，不画
	#draw_polyline(cup.outline, Color(0.3, 1.0, 0.6, 0.9), 2.0)
	# 包围盒（渲染画布 / 粗筛范围，仅作参考）
	#draw_rect(bounds, Color(0.3, 1.0, 0.6, 0.08), true)

func _physics_process(_delta: float) -> void:
	if cup == null:
		return
	# 这里没有“真实液面节点”。
	# liquid surface 是从液体粒子的堆积高度反推出的一个近似值，
	# 主要给粒子系统做“液面上方往下压”的软约束，以及让固体看起来像浮在液体里。
	#var surface_y := particles.compute_liquid_surface()
	#particles.surface_y = surface_y
	# 杯模拟层只负责把勺子的状态同步给粒子系统，真正的推开逻辑在 LiquidParticles 里。
	particles.stirrer_position = stir_spoon.position
	particles.stirrer_active = stir_spoon.selected

## 加入液体材料实例（按渊粒生成粒子，并更新加权密度）
func add_liquid(inst: MaterialInstance) -> void:
	var data := inst.material_data
	var lid := data.material_id
	var energy := inst.current_amount
	# 这里先维护“整杯液体的统计值”，再真正生成粒子。
	# 这些统计值目前主要用于后续扩展（比如液面表现、配方判定），
	# 粒子物理本身仍然以单粒子的 density 为准。
	var new_total := total_liquid_energy + energy
	if new_total > 0.0:
		liquid_density = (liquid_density * total_liquid_energy + data.density * energy) / new_total
	total_liquid_energy = new_total
	_liquid_energies[lid] = _liquid_energies.get(lid, 0.0) + energy
	# 液体颜色跟着新鲜度走（MaterialData.color_1..5），不再有硬编码色表
	var color := MaterialLookup.liquid_color(inst)
	_liquid_colors[lid] = color
	# 先刷新一次液面，让新液体大致从当前液面附近生成，而不是整个杯子随机灌满。这他妈的多半也是我从上往下灌液体时液体还没下去液面就已经自动刷新了的的bug
	#particles.surface_y = particles.compute_liquid_surface()
	particles.add_liquid(lid, color, data.density, energy)

## 加入固体材料实例（一个固体 = 一个固体粒子，从液面上方落入杯中）
func add_solid(inst: MaterialInstance) -> void:
	# 固体这里不是“独立系统”，而是往同一个粒子池里塞一个 is_solid=true 的特殊粒子。
	# 贴图按新鲜度取 sprite_1_{新鲜度}。
	particles.add_solid(
		inst.material_data.material_id,
		inst.material_data.density,
		MaterialLookup.solid_sprite(inst))

## 重置杯内（换杯/重做时调用）
func reset(new_cup: CupResource) -> void:
	cup = new_cup
	total_liquid_energy = 0.0
	liquid_density = 1.0
	_liquid_energies.clear()
	_liquid_colors.clear()
	_rebuild_collision()
	# 真正清空画面和粒子状态的工作交给粒子系统。
	particles.clear_all()
	queue_redraw()

## 从当前杯子的轮廓派生碰撞几何。
## 轮廓是开放折线，顶点顺序为「杯口左沿 → 沿杯壁绕到杯底 → 杯口右沿」；
## 相邻顶点之间是一段墙，首尾两点之间（杯口）不生成墙，所以杯子顶部保持敞开。
func _rebuild_collision() -> void:
	var starts := PackedVector2Array()
	var ends := PackedVector2Array()
	var normals := PackedVector2Array()

	if cup != null and cup.outline.size() >= 3:
		var pts := cup.outline
		var rect := Rect2(pts[0], Vector2.ZERO)
		for pt in pts:
			rect = rect.expand(pt)

		# 把轮廓概念上闭合（末点 → 首点即杯口）后按绕向判定法线朝向，
		# 这样作者无论顺时针还是逆时针描点，算出来的法线都指向杯内。
		var signed_area := 0.0
		for i in pts.size():
			var p0: Vector2 = pts[i]
			var p1: Vector2 = pts[(i + 1) % pts.size()]
			signed_area += p0.x * p1.y - p1.x * p0.y
		var flip := signed_area > 0.0

		# 最后一条边是杯口，跳过
		for i in pts.size() - 1:
			var a: Vector2 = pts[i]
			var b: Vector2 = pts[i + 1]
			var dir: Vector2 = (b - a).normalized()
			var n := Vector2(dir.y, -dir.x)
			if flip:
				n = -n
			starts.append(a)
			ends.append(b)
			normals.append(n)

		bounds = rect
	else:
		bounds = Rect2()

	particles.wall_start = starts
	particles.wall_end = ends
	particles.wall_normals = normals
	particles.set_area(bounds)

	# 勺子活动范围用包围盒就够，不必精确到轮廓
	stir_spoon.valid_area = bounds
	stir_spoon.position = bounds.position + Vector2(bounds.size.x * 0.7, bounds.size.y * 0.5)

## 当前主导液体颜色（渊粒最多的液体），用于液面底色
func get_dominant_color() -> Color:
	var best_id: String = ""
	var best_energy := -1.0
	for lid in _liquid_energies:
		if _liquid_energies[lid] > best_energy:
			best_energy = _liquid_energies[lid]
			best_id = lid
	if best_id.is_empty():
		return Color(0.30, 0.60, 0.90, 0.55)
	return _liquid_colors.get(best_id, Color(0.30, 0.60, 0.90, 0.55))
