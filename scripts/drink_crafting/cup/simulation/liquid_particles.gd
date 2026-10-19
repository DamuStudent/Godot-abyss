class_name LiquidParticles
extends Node2D
## 自写液体粒子模拟：
## 粒子对粒子短程交互（空间网格 + 隔帧降频）保证稳定与性能；
## 同液体轻微融合，异液体排斥 + 密度分层（重者沉、轻者浮）。
## 渲染由 LiquidRenderer 的 GPU 密度场负责，逐像素生成连片外形。

## 单粒子（液体或固体共用；固体粒子多 is_solid/angle/sprite 三个字段）
class Particle:
	var pos: Vector2 = Vector2.ZERO
	var vel: Vector2 = Vector2.ZERO
	var radius: float = 2.0
	var color: Color = Color.WHITE  ## 原始色（目标色计算基准，不被修改）
	var display_color: Color = Color.WHITE  ## 当前渲染色（融合时向目标色渐变）
	var fuse_from: Color = Color.WHITE  ## 本次融合起始色
	var born_ms: int = 0  ## 创建时刻（毫秒），用于区分"新加入的粒子"（保持自己颜色）
	var liquid_id: String = ""
	var density: float = 15.0  ## 所属液体的密度
	var is_solid: bool = false  ## true = 固体（幽光草等），不参与密度场渲染
	var angle: float = 0.0  ## 朝向角（弧度），固体粒子使用
	var sprite: Sprite2D = null  ## 固体粒子的视觉节点

	## 是否处于脱离液体主体的空中状态
	var airborne: bool = false
	## 已经处于空中状态的时间
	var airborne_time: float = 0.0
	## 当前附近的液体邻居数量（由 _interact 更新）
	var liquid_neighbors: int = 0
	
	## 第一次加入免疫时间
	var first_time: float = 0.0

## 粒子数组
var particles: Array[Particle] = []

## 杯内包围盒（局部坐标）。
## 只用于渲染画布与液面推算，不再代表杯子形状；真实碰撞形状是下面的杯壁线段。
var bounds: Rect2 = Rect2()

## 杯壁线段：wall_start[i] → wall_end[i] 是第 i 段墙（杯子轮廓去掉"杯口"那条边），
## wall_normals[i] 是这段墙指向杯内的法线。
## 粒子被墙的内法线推回，杯口没有墙，所以顶部天然保持敞开。
var wall_start: PackedVector2Array = PackedVector2Array()
var wall_end: PackedVector2Array = PackedVector2Array()
var wall_normals: PackedVector2Array = PackedVector2Array()

## 液面 y（局部坐标），每帧由外部更新
var surface_y: float = 0.0

## 搅拌勺位置与激活状态（由 CupSimulation 每帧同步）
var stirrer_position: Vector2 = Vector2.ZERO
var stirrer_active: bool = false

## 搅拌勺头对粒子的推开半径
const STIRRER_PUSH_RADIUS := 21.0

## 重力
const GRAVITY := 600.0
## 抛飞粒子的额外向下加速度 不修改原本液体物理参数，只对已经确认脱离液体主体的粒子生效。
const AIRBORNE_DOWN_FORCE := 1800.0
## 判断进入抛飞状态时，附近最多允许有多少个液体邻居。 0~1 表示基本已经脱离主体。
const AIRBORNE_NEIGHBOR_THRESHOLD := 1
## 判断重新回到液体状态时，需要达到的液体邻居数量。 特意高于进入阈值，形成滞回，避免边缘粒子反复切换状态。
const LAND_NEIGHBOR_THRESHOLD := 3
## 判断粒子开始向上运动的最低速度。 防止液体内部轻微向上振荡被误认为抛飞。
const AIRBORNE_UPWARD_SPEED := 30.0
## 粒子至少保持这个时间的 airborne 状态。 防止刚脱离主体后下一帧又碰到粒子导致状态闪烁。
const MIN_AIRBORNE_TIME := 0.50
## 空间网格 cell 大小（须 ≥ 最大粒子交互距离）
const INTERACT_RADIUS := 24.0
## 交互降频：每 N 帧执行一次粒子对交互
const INTERACT_EVERY_FRAMES := 2
## 粒子最大速度：防止交互力叠加导致粒子乱飞
const MAX_SPEED := 3000.0

var _frame_count := 0
var _grid: Dictionary = {}  # Vector2i -> Array[Particle]

## 密度场渲染器（把粒子数据交给 GPU 逐像素生成液体外形），场景里是本节点的子节点
@onready var _liquid_renderer: LiquidRenderer = $Renderer

## 设置杯内包围盒（换杯 / 杯型尺寸变化时由 CupSimulation 调用），
## 顺带把渲染画布同步过去，避免粒子系统和渲染器各存一份尺寸。
func set_area(area: Rect2) -> void:
	bounds = area
	if _liquid_renderer != null:
		_liquid_renderer.set_area(area)

func _physics_process(delta: float) -> void:
	if particles.is_empty():
		return

	_frame_count += 1
	var do_interact := _frame_count % INTERACT_EVERY_FRAMES == 0

	if do_interact:
		_build_grid()

	for p in particles:
		_update_particle(p, delta)
		_push_from_stirrer(p)

		p.first_time += delta
		if p.first_time < 1.0:
			p.vel += Vector2(0,10)
		if do_interact and p.first_time >= 1.0:
			_interact(p, delta)

		## 墙约束放到这一帧最后：勺子推开、粒子互推造成的位移都在这之后修正，
		## 否则被挤压的粒子会在帧末停留在杯壁外，下一帧继续往外跑。
		_constrain(p)

		if p.is_solid:
			_update_solid_visual(p, delta)

	if do_interact:
		_liquid_renderer.update_field()

## 加入一份液体：每 10 渊粒生成 1 粒子。
func add_liquid(liquid_id: String, color: Color, density: float, energy: float) -> void:
	var count := maxi(int(energy / 10.0), 5)

	for i in count:
		await get_tree().create_timer(0.1).timeout
		var p := Particle.new()

		## 测试：从杯子上方固定位置加入
		p.pos = Vector2(106, 28)

		p.vel = Vector2(
			randf_range(-30.0, 30.0),
			randf_range(-10.0, 30.0)
		)

		p.radius = randf_range(12.0, 18.0)
		p.color = color
		p.display_color = color
		p.fuse_from = color
		p.born_ms = Time.get_ticks_msec()
		p.liquid_id = liquid_id
		p.density = density

		particles.append(p)

## 加入一个固体材料（贴图由 MaterialData 按新鲜度提供）
func add_solid(liquid_id: String, density: float, texture: Texture2D) -> void:
	var p := Particle.new()

	p.pos = bounds.position + Vector2(bounds.size.x * 0.3, 8.0)
	p.vel = Vector2(randf_range(-20.0, 20.0), randf_range(10.0, 60.0))
	p.radius = 14.0
	p.liquid_id = liquid_id
	p.density = density
	p.is_solid = true

	p.sprite = Sprite2D.new()
	p.sprite.texture = texture
	p.sprite.position = p.pos

	add_child(p.sprite)
	particles.append(p)

## 固体粒子朝向：软趋近速度方向 + 水面轻微晃动
func _update_solid_visual(p, delta: float) -> void:
	var target := 0.0

	if p.vel.length() > 10.0:
		target = p.vel.angle()

	p.angle = lerp_angle(p.angle, target, 4.0 * delta)
	p.angle += sin(Time.get_ticks_msec() * 0.006 + p.pos.x) * 0.06

	if p.sprite != null:
		p.sprite.position = p.pos
		p.sprite.rotation = p.angle
		p.sprite.flip_h = absf(wrapf(p.angle, -PI, PI)) > PI / 2.0

## 测量粒子堆的实际表面作为液面
func compute_liquid_surface() -> float:
	if particles.is_empty():
		return bounds.end.y

	var ys: Array[float] = []

	for p in particles:
		if p.is_solid:
			continue
		ys.append(p.pos.y)

	if ys.is_empty():
		return bounds.end.y

	ys.sort()

	var idx := clampi(
		int(ys.size() * 0.1) - 1,
		0,
		ys.size() - 1
	)

	return clampf(
		ys[idx],
		bounds.position.y + 8.0,
		bounds.end.y
	)

## 清空全部粒子
func clear_all() -> void:
	for p in particles:
		if p.sprite != null:
			p.sprite.queue_free()

	particles.clear()

	if _liquid_renderer != null:
		_liquid_renderer.clear_field()
		_liquid_renderer.reset_fusion()

## 单个粒子：重力、阻尼、抛飞额外重力、静摩擦
func _update_particle(p, delta: float) -> void:
	## 基础重力
	p.vel += Vector2(0, GRAVITY) * delta

	## 抛飞状态：额外向下加速度
	## 这不会改变普通液体粒子的运动。
	
	if p.airborne:
		p.airborne_time += delta
		p.vel.y += AIRBORNE_DOWN_FORCE * delta

	## 阻尼
	p.vel *= 1.0 - 4.0 * delta

	## 限速
	p.vel = p.vel.limit_length(MAX_SPEED)

	## 静摩擦
	if p.vel.length() < 1.0:
		p.vel = Vector2.ZERO

	## 位置积分
	p.pos += p.vel * delta

## 粒子与杯壁约束。
##
## 每段墙按「半平面」处理：只要粒子正对着这段墙，就沿墙的内法线推回。
## 内法线永远指向杯内，所以哪怕粒子被挤压或一帧跳过了墙面，也会被推回杯内——
## 这正是"漏出"的根因：之前按最近点径向推，方向由粒子位置决定，
## 一旦粒子跑到墙外侧，径向推力就变成朝外，越推越漏。
##
## 粒子处于某段墙的端点之外（杯口附近、拐角处）时改用端点圆判定，
## 避免墙的延长线把杯口上方的粒子无端吸住。
func _constrain(p) -> void:
	var r2: float = p.radius * p.radius

	for i in wall_start.size():
		var a: Vector2 = wall_start[i]
		var ab: Vector2 = wall_end[i] - a
		var n: Vector2 = wall_normals[i]

		## 粒子在这段墙上的投影位置（0~1 表示正对着墙身，之外表示在端点外侧）
		var t: float = (p.pos - a).dot(ab) / maxf(ab.length_squared(), 0.0001)

		if t >= 0.0 and t <= 1.0:
			var sd: float = (p.pos - a).dot(n)

			if sd >= p.radius:
				continue

			## 推回杯内（sd 为负说明已经穿到墙外，这里也会把它拉回来）
			p.pos += n * (p.radius - sd)

			var vn: float = p.vel.dot(n)

			if vn < 0.0:
				p.vel -= n * vn * 1.4
		else:
			var edge: Vector2 = a if t < 0.0 else wall_end[i]
			var diff: Vector2 = p.pos - edge
			var d2: float = diff.length_squared()

			if d2 >= r2 or d2 < 0.0001:
				continue

			var dist: float = sqrt(d2)
			var dir: Vector2 = diff / dist

			p.pos = edge + dir * p.radius

			var vn2: float = p.vel.dot(dir)

			if vn2 < 0.0:
				p.vel -= dir * vn2 * 1.4

## 搅拌勺：选中时推开粒子
func _push_from_stirrer(p) -> void:
	if not stirrer_active:
		return

	var sdiff: Vector2 = p.pos - stirrer_position
	var sdist: float = sdiff.length()
	var smin: float = p.radius + STIRRER_PUSH_RADIUS

	if sdist < smin and sdist > 0.01:
		var sdir: Vector2 = sdiff / sdist
		var spush: float = smin - sdist

		p.pos = stirrer_position + sdir * smin
		p.vel += sdir * spush * 20.0

## 粒子对粒子交互
##
## 同时在这里判断粒子是否脱离液体主体。
##
## airborne 的判定逻辑：
##
## 进入 airborne：
## 1. 附近液体邻居很少
## 2. 当前粒子明显向上运动
##
## 离开 airborne：
## 1. 至少已经空中一段时间
## 2. 重新接触足够多的液体邻居
##
## 使用不同的进入/离开阈值形成滞回，防止状态抖动。
func _interact(p, delta: float) -> void:
	var cell: Vector2i = _cell_of(p.pos)
	var force: Vector2 = Vector2.ZERO

	## 当前附近液体邻居数量
	var neighbor_count := 0

	for x in range(cell.x - 1, cell.x + 2):
		for y in range(cell.y - 1, cell.y + 2):
			var arr = _grid.get(Vector2i(x, y))

			if arr == null:
				continue

			for other in arr:
				if other == p:
					continue

				## 固体不计入“液体主体”邻居。
				## 它们仍然正常参与物理排斥。
				if not other.is_solid:
					var neighbor_diff: Vector2 = p.pos - other.pos
					var neighbor_dist2: float = neighbor_diff.length_squared()
					var neighbor_min_dist: float = p.radius + other.radius

					## 只要处于实际交互距离，就认为是液体邻居。
					if neighbor_dist2 < neighbor_min_dist * neighbor_min_dist * 1.5:
						neighbor_count += 1

				var diff: Vector2 = p.pos - other.pos
				var dist2: float = diff.length_squared()

				## 0.95：几乎接触即触发排斥
				var min_dist: float = (p.radius + other.radius) * 0.95

				if dist2 >= min_dist * min_dist or dist2 < 0.0001:
					continue

				var dist := sqrt(dist2)
				var dir: Vector2 = diff / dist
				var push: float = min_dist - dist

				## 重叠比例 0~1
				var ratio: float = push / min_dist

				## 当前使用统一排斥力
				force += dir * push * ratio * 8.0

				## 密度分层
				var dens_diff: float = p.density - other.density
				force += Vector2(
					0,
					dens_diff * push * ratio * 20.0
				)

	## 保存邻居数量，方便调试或其他系统使用
	p.liquid_neighbors = neighbor_count

	## ============================================================
	## 抛飞状态判定
	## ============================================================

	if not p.is_solid:
		if not p.airborne:
			## 尚未抛飞：
			## 必须同时满足：
			## ① 周围几乎没有液体粒子
			## ② 明显向上运动
			if (
				neighbor_count <= AIRBORNE_NEIGHBOR_THRESHOLD
				and p.vel.y < -AIRBORNE_UPWARD_SPEED
			):
				p.airborne = true
				p.airborne_time = 0.0

		else:
			## 已经确认抛飞后，不因为速度变成 0 而退出。
			## 必须重新接触液体主体才结束 airborne。
			if (
				p.airborne_time >= MIN_AIRBORNE_TIME
				and neighbor_count >= LAND_NEIGHBOR_THRESHOLD
			):
				p.airborne = false
				p.airborne_time = 0.0

	## ============================================================
	## 应用粒子交互力
	## ============================================================

	p.vel += force * 50.0 * delta
	p.vel = p.vel.limit_length(MAX_SPEED)

## 构建空间网格（cell -> 粒子数组）
func _build_grid() -> void:
	_grid.clear()

	for p in particles:
		var key := _cell_of(p.pos)

		if not _grid.has(key):
			_grid[key] = []

		_grid[key].append(p)

func _cell_of(pos: Vector2) -> Vector2i:
	return Vector2i(
		floori(pos.x / INTERACT_RADIUS),
		floori(pos.y / INTERACT_RADIUS)
	)
