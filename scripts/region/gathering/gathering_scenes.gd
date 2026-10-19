extends Node2D

var gathering_data: GatheringData = preload("res://resources/region/Gathering/ghost_grass.tres")
var gathering_scene: PackedScene = preload(
	"res://scenes/region/gathering/gathering_instance.tscn"
)


## 冗余系数
const SPAWN_SPACE_FACTOR := 2.0

## 已占用的位置
var occupied_rects: Array[Rect2] = []


func init_gathering(data: GatheringData) -> void:
	gathering_data = data


func _ready() -> void:
	spawn_gatherings()


## 返回检测范围半径
func calculate_spawn_radius() -> float:
	var total_area: float = (
		gathering_data.spawn_attempts
		* gathering_data.spawn_footprint.x
		* gathering_data.spawn_footprint.y
		* SPAWN_SPACE_FACTOR
	)

	return sqrt(total_area / PI)


## 生成所有采集物
func spawn_gatherings() -> void:
	if gathering_data == null:
		return

	var spawn_count: int = 0

	# 第一阶段：固定尝试次数
	for i in range(gathering_data.spawn_attempts):
		if try_spawn_gathering():
			spawn_count += 1

	# 第二阶段：补足最少生成数量
	var extra_attempts: int = 0
	var max_extra_attempts: int = gathering_data.min_spawn_count * 20

	while spawn_count < gathering_data.min_spawn_count:
		if extra_attempts >= max_extra_attempts:
			push_warning("采集物生成失败，未能达到最少生成数量")
			break

		extra_attempts += 1

		if try_spawn_gathering():
			spawn_count += 1


## 尝试生成单个采集物
func try_spawn_gathering() -> bool:
	var radius: float = calculate_spawn_radius()
	var footprint: Vector2 = gathering_data.spawn_footprint

	# 随机选择圆内位置
	var angle: float = randf_range(0.0, TAU)
	var distance: float = sqrt(randf()) * radius
	var spawn_position := Vector2.RIGHT.rotated(angle) * distance

	# 以采集物占位矩形的中心作为生成坐标
	var spawn_rect := Rect2(
		spawn_position - footprint / 2.0,
		footprint
	)

	# 检查是否与已有采集物重叠
	for occupied_rect in occupied_rects:
		if spawn_rect.intersects(occupied_rect):
			return false

	# 创建独立实例
	var gathering = gathering_scene.instantiate()
	gathering.init_byData(gathering_data)
	gathering.position = spawn_position
	add_child(gathering)

	occupied_rects.append(spawn_rect)
	return true
