class_name LiquidRenderer
extends Node2D
## 液体 GPU 密度场渲染（B 方案：无 CPU 密度纹理）。
## 当前做法是：CPU 只负责把“粒子的位置/半径/颜色”传给 shader，
## 真正的液体连片外形在 GPU 上逐像素现算。
## 这样 CPU 不用再自己画密度贴图，性能瓶颈从“逐像素写纹理”挪走了。

## 引用粒子模拟（读取粒子数据）：本节点在场景里就是 LiquidParticles 的子节点，直接取父节点
@onready var sim: Node = get_parent()
## 杯内区域（粒子模拟的局部坐标）
var bounds: Rect2 = Rect2()

## 像素块边长（世界像素数）：越大液体边缘越粗、密度计算越省
const SAMPLE_PX := 2.0
## 粒子数组上限（uniform 数组固定长度；超过上限的粒子不参与渲染，物理照常）
const MAX_PARTICLES := 512

var sprite: Sprite2D
## 液体 shader 材质（注意：不能用 material 名，与 Node2D 原生属性冲突）
var shader_material: ShaderMaterial
## 液体 id -> 通道索引（0=R, 1=G, 2=B, 3=A）
var channel_map := {}
## 各通道液体的原始颜色（仅用于目标色加权计算，不被修改）
var channel_colors: Array = [Color(0, 0, 0, 0), Color(0, 0, 0, 0), Color(0, 0, 0, 0), Color(0, 0, 0, 0)]

## 引擎自动调用：Shader + Sprite 初始化
func _ready() -> void:
	_initialize()

## 初始化：创建 Shader + 1x1 纹理 Sprite 覆盖杯内区域
func _initialize() -> void:
	shader_material = ShaderMaterial.new()
	var shader := Shader.new()
	shader.code = """
shader_type canvas_item;
const int MAX_PARTICLES = 512;
uniform float threshold : hint_range(0.0, 1.0) = 0.35;
uniform vec2 u_bounds_pos;
uniform vec2 u_bounds_size;
uniform vec2 u_grid;   // 块状化网格数（每格 SAMPLE_PX 世界像素）
uniform int u_count;
uniform vec4 u_particles[MAX_PARTICLES];  // xy=位置, z=影响半径, w=液体通道
uniform vec4 u_pcolors[MAX_PARTICLES];    // 每个粒子的当前渲染色（粒子级融合）

void fragment() {
	// 块状化采样：同一像素块内取同一点，保持像素风硬块
	vec2 block = (floor(UV * u_grid) + 0.5) / u_grid;
	vec2 world = u_bounds_pos + block * u_bounds_size;

	// 这里一口气做两件事：
	// 1. dens 累加所有粒子的影响，决定“这个像素是不是液体内部”；
	// 2. best_v 记录影响最大的那个粒子，用它的颜色给这个像素上色。
	// 所以形状是“整体连成一片”的，但颜色仍然可以保留“粒子级差异”。
	float dens = 0.0;
	float best_v = -1.0;
	vec3 col = vec3(1.0);
	for (int i = 0; i < MAX_PARTICLES; i++) {
		if (i >= u_count) break;
		vec4 pp = u_particles[i];
		vec2 d = world - pp.xy;
		float r = pp.z;
		float d2 = dot(d, d);
		if (d2 > r * r) continue;
		float v = (1.0 - sqrt(d2) / r) * 1.5;  // 密度强度 1.5，与旧方案一致
		dens += v;
		if (v > best_v) {
			best_v = v;
			col = u_pcolors[i].rgb;
		}
	}
	float alpha = step(threshold, dens);
	if (alpha <= 0.001) {
		discard;
	}
	COLOR = vec4(col, alpha);
}
"""
	shader_material.shader = shader
	shader_material.set_shader_parameter("u_count", 0)
	shader_material.set_shader_parameter("u_particles", PackedVector4Array())
	# 1x1 白色纹理 Sprite 放大到杯内区域（shader 只用 UV 定位，不用纹理内容）
	var img := Image.create(1, 1, false, Image.FORMAT_RGBA8)
	img.fill(Color.WHITE)
	sprite = Sprite2D.new()
	sprite.texture = ImageTexture.create_from_image(img)
	sprite.centered = false
	sprite.material = shader_material
	add_child(sprite)
	# 画布范围统一走 set_area，换杯时复用同一段逻辑
	set_area(bounds)

## 更新画布覆盖范围（换杯 / 杯型尺寸变化时调用）。
## 只重设 shader 的定位参数与 sprite 变换，不改 shader 逻辑。
func set_area(area: Rect2) -> void:
	bounds = area
	if shader_material == null:
		return
	shader_material.set_shader_parameter("u_bounds_pos", bounds.position)
	shader_material.set_shader_parameter("u_bounds_size", bounds.size)
	shader_material.set_shader_parameter("u_grid", Vector2(
		maxi(ceili(bounds.size.x / SAMPLE_PX), 1),
		maxi(ceili(bounds.size.y / SAMPLE_PX), 1)))
	if sprite != null:
		sprite.position = bounds.position
		sprite.scale = bounds.size

## 每帧：把粒子位置/半径/颜色打包成数组上传给 shader（替代原 CPU 密度纹理写入）
func update_field() -> void:
	# 初始化未完成时跳过（防御，避免空指针）
	if shader_material == null or sim == null:
		return
	var arr := PackedVector4Array()
	var col_arr := PackedVector4Array()
	var cnt := 0
	for p in sim.particles:
		if p.is_solid:
			continue  # 固体粒子不参与密度场，视觉由独立 Sprite2D 负责
		if cnt >= MAX_PARTICLES:
			break
		var ch := _ensure_channel(p.liquid_id, p.color)
		# 影响半径放大 1.2 倍（粒子间桥接），与旧方案一致
		arr.append(Vector4(p.pos.x, p.pos.y, p.radius * 1.2, float(ch)))
		# shader uniform 数组不能直接塞 Color，这里显式拆成 vec4。
		col_arr.append(Vector4(p.display_color.r, p.display_color.g, p.display_color.b, p.display_color.a))
		cnt += 1
	shader_material.set_shader_parameter("u_count", cnt)
	shader_material.set_shader_parameter("u_particles", arr)
	shader_material.set_shader_parameter("u_pcolors", col_arr)
	# 颜色融合放在这里更新，是因为渲染器天然最关心“当前该显示什么颜色”。
	_update_fusion()

## ---- 液体颜色融合（粒子级） ----
## 多种液体同时存在时，每个液体粒子在 FUSE_DURATION 秒内从"融合起始色"向整杯
## 加权平均目标色渐变。重新加入液体时，新加入的粒子保持自己的原始颜色参与融合，
## 老粒子从当前显示色平滑续接 → 新旧粒子颜色共存、慢慢中和
## （符合"新加入的液体保持自己的颜色，然后慢慢融合"）。
const FUSE_DURATION := 20.0
var _fuse_start_ms := 0
var _fuse_sig := ""  # 触发融合时的"通道:数量"签名（通道或粒子数变化即重新融合）
var _last_counts := {}  # 通道 -> 上次统计的粒子数
var _fuse_target: Color = Color(1, 1, 1, 1)  # 当前目标色（整杯按粒子数加权平均）

func _update_fusion() -> void:
	# 统计各通道粒子数（仅液体粒子）
	var counts := {}
	for p in sim.particles:
		if p.is_solid:
			continue
		var ch := _ensure_channel(p.liquid_id, p.color)
		counts[ch] = counts.get(ch, 0) + 1
	# 签名 = 通道:数量 排序后拼接，任何变化都会重新开始融合
	var pairs: Array[String] = []
	for ch in counts:
		pairs.append("%d:%d" % [ch, counts[ch]])
	pairs.sort()
	var sig := "|".join(pairs)
	if sig != _fuse_sig:
		_fuse_sig = sig
		var prev_start := _fuse_start_ms
		_fuse_start_ms = Time.get_ticks_msec()
		# 新目标色 = 整杯所有液体按数量加权的平均色。
		# 这不是“按体积采样”的真实解法，但作为原型的观感已经够稳定、够便宜。
		var target := Color(0, 0, 0, 1)
		var total := 0
		for ch in counts:
			var n: int = counts[ch]
			total += n
			target += channel_colors[ch] * n
		if total > 0:
			target /= total
		_fuse_target = target
		# 这是这套方案最关键的地方：
		# 新加入的粒子从“自己的原色”开始，
		# 已经在杯里的老粒子从“自己当前显示色”继续。
		# 所以你会看到：新水还是蓝的、旧水已经偏混合色，两者短时间共存。
		for p in sim.particles:
			if p.is_solid:
				continue
			if p.born_ms > prev_start:
				p.fuse_from = p.color
			else:
				p.fuse_from = p.display_color
		_last_counts = counts.duplicate()
	if counts.size() < 2:
		# 杯里只有一种液体时，不需要融合，直接恢复成自己的原色。
		for p in sim.particles:
			if p.is_solid:
				continue
			p.display_color = p.color
		return
	# 融合进度（用时间戳，不依赖调用频率）
	var t := clampf((Time.get_ticks_msec() - _fuse_start_ms) / (FUSE_DURATION * 1000.0), 0.0, 1.0)
	# 每个粒子独立 lerp，所以“同一液体里的新旧粒子”可以暂时显示不同颜色。
	for p in sim.particles:
		if p.is_solid:
			continue
		p.display_color = p.fuse_from.lerp(_fuse_target, t)

## 清空密度场（粒子清空时调用）。
## 不这样做的话，shader 会保留上一次的 u_count，继续绘制已移除的粒子。
func clear_field() -> void:
	if shader_material == null:
		return
	shader_material.set_shader_parameter("u_count", 0)
	shader_material.set_shader_parameter("u_particles", PackedVector4Array())
	shader_material.set_shader_parameter("u_pcolors", PackedVector4Array())

## 重置融合（清空粒子/换杯时调用）：恢复各液体原始颜色
func reset_fusion() -> void:
	_fuse_start_ms = 0
	_fuse_sig = ""
	_last_counts = {}
	_fuse_target = Color(1, 1, 1, 1)
	for p in sim.particles:
		if p.is_solid:
			continue
		p.display_color = p.color
		p.fuse_from = p.color

## 为液体分配通道（RGBA 最多 4 种），并记录其原始颜色（用于目标色加权）
func _ensure_channel(lid: String, color: Color) -> int:
	if channel_map.has(lid):
		return channel_map[lid]
	var ch := channel_map.size()
	if ch > 3:
		# 这里的 w 分量目前只是“给不同液体留一个轻量标识”，不是核心渲染依据。
		# 现阶段项目里液体种类远少于 4，所以直接复用即可。
		ch = 0
	channel_map[lid] = ch
	channel_colors[ch] = color
	return ch
