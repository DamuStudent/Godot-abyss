extends CharacterBody2D
class_name Player

## 信号
@onready var 左腿目标: Marker2D = $视觉容器/IK/左腿目标
@onready var 右腿目标: Marker2D = $视觉容器/IK/右腿目标
@onready var 左手目标: Marker2D = $视觉容器/IK/左手目标
@onready var 左手默认目标: Marker2D = $视觉容器/IK/左手默认目标
@onready var 右手目标: Marker2D = $视觉容器/IK/右手目标
@onready var 头目标: Marker2D = $视觉容器/IK/头目标
@onready var 身体目标: Marker2D = $视觉容器/IK/身体目标
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var 视觉容器: Node2D = $视觉容器
@onready var 左臂中心: Marker2D = $视觉容器/IK/左臂中心
@onready var 右臂中心: Marker2D = $视觉容器/IK/右臂中心
@onready var 左手: Bone2D = $视觉容器/Skeleton2D/胯部/身体/左臂/左手
@onready var find_enemy: Area2D = $FindEnemy
@onready var find_enemy_timer: Timer = $FindEnemyTimer

# 移动参数
const MAX_SPEED: float = 400.0          # 最大移动速度（像素/秒）
const ACCELERATION: float = 500.0       # 加速度（像素/秒²，调低避免过冲）
const DECELERATION: float = 50.0        # 减速度（像素/秒²，调高更灵敏）
const LEFTRADIUS: float = 47			# 半径
const RIGHTRADIUS: float = 45

# 找到的敌人数组
var enemies_in_range: Array[CharacterBody2D] = []  # 存储检测到的敌人
var nearest_enemy: CharacterBody2D = null  # 最近的敌人

# 攻击相关变量
var weapon_instance: Weapon
var can_attack_length:int = 500
var left_hand_rotation_state:Dictionary = {
	"start_angle": 0.0,      # 起始角度（弧度）
	"current_angle": 0.0,    # 当前角度（弧度）
	"duration": 0.5,         # 旋转一圈的时间（秒）
	"elapsed_time": 0.0,     # 已过去的时间
	"is_rotating": false     # 是否正在旋转
}
var can_move:bool = true			# 是否可以移动
var can_find_enemies:bool = true	# 是否可以寻找敌人，如果不能寻找敌人，直接把最近敌人一直设为空


# 输入方向
var input_vector: Vector2 = Vector2.ZERO

func _ready() -> void:
	
	PlayerManager.player_weapon_id_change.connect(add_weapon_to_hand)
	
	add_weapon_to_hand(PlayerManager.player_weapon_id)
	animation_player.play("idle")
	
	## 设置寻找敌人计时器
	find_enemy_timer.wait_time = 1.0
	find_enemy_timer.timeout.connect(_on_find_enemy_timer_timeout)
	find_enemy_timer.start()
	find_enemy.body_entered.connect(_on_enemy_entered)
	find_enemy.body_exited.connect(_on_enemy_exited)
	

## 方法1：添加新的武器，如果有旧武器则删掉
func add_weapon_to_hand(weapon_id: int):
	
	for child in 左手.get_children():
		if child.is_in_group("weapon"):		# 检查节点是否属于 "weapon" 组
			child.queue_free()				# 删除

	weapon_instance = WeaponManager.spawn_weapon_instance(weapon_id,左手,左手.position)
	if not weapon_instance:
		print(get_scene_file_path()+"：武器实例为空")
		return
	# 将武器添加到手部子节点
	左手.add_child(weapon_instance)
	# 调整武器位置（根据手部动画偏移）
	weapon_instance.position.x = 311
	weapon_instance.position.y = -55
	weapon_instance.rotation_degrees = 90
	
	if 左手.has_node("Weapon"):
		print(get_scene_file_path()+"： 武器获取正常！")
	else:
		printerr(get_scene_file_path()+"：未获取到武器！")

## 方法2：监听所有的输入事件
func _input(event: InputEvent):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			#print("可否攻击： %s" % weapon_instance.can_attack)
			pass

## 方法3：每帧判断左手动画调用
func _process(delta: float):
	if left_hand_rotation_state.is_rotating:
		update_left_hand_rotation(delta)

## 方法4：每物理帧调用，更新各骨骼IK点
func _physics_process(delta: float) -> void:
	var mouse_position: Vector2 = get_global_mouse_position()			# 鼠标位置

	if(nearest_enemy):		# 头目标朝向
		update_head_and_hand_ik(nearest_enemy.global_position)
	else:
		update_head_and_hand_ik(mouse_position)
	
	if(!nearest_enemy):		# 视觉容器朝向
		视觉容器.scale.x = 0.25 if mouse_position.x > 视觉容器.global_position.x else -0.25
	else:
		视觉容器.scale.x = 0.25 if nearest_enemy.global_position.x > 视觉容器.global_position.x else -0.25

	if(nearest_enemy):
		if(global_position.distance_to(nearest_enemy.global_position) < can_attack_length):
			if(weapon_instance.can_attack):
				weapon_instance.attack(nearest_enemy.global_position)
				start_left_hand_rotation()
		elif(global_position.distance_to(nearest_enemy.global_position) < can_attack_length*1.2):
			左手目标.global_position = 左手默认目标.global_position
	else:
		左手目标.global_position = 左手默认目标.global_position

	input_vector.x = Input.get_action_strength("right") - Input.get_action_strength("left")		# 输入方向（范围 [-1, 1]）
	input_vector.y = Input.get_action_strength("down") - Input.get_action_strength("up")
	input_vector = input_vector.normalized()  						# 确保对角线移动速度不变

	if can_move:
		if input_vector.length() > 0:
			move(delta)
			animation_player.play("run")  # 播放移动动画（腿部 IK 由动画驱动）
		else:
			idle(delta)
			animation_player.play("idle")  # 播放闲置动画
	else:
		idle(delta)
		animation_player.play("idle")  # 播放闲置动画
		


## 方法5： 更新头部和手部 IK 目标点（始终指向鼠标）
func update_head_and_hand_ik(target_pos: Vector2) -> void:
	var left_center_pos = 左臂中心.global_position
	var left_target_pos = calculate_hand_ik_target(left_center_pos, target_pos, LEFTRADIUS)
	var right_center_pos = 右臂中心.global_position
	var right_target_pos = calculate_hand_ik_target(right_center_pos, target_pos, RIGHTRADIUS)

	头目标.global_position = target_pos
	#左手目标.global_position = left_target_pos  
	#右手目标.global_position = right_target_pos 

## 方法6：移动速度计算与应用
func move(delta: float) -> void:
	var target_velocity = input_vector * MAX_SPEED			# 计算目标速度（根据输入方向 * 最大速度）
	var smooth_factor = 1.0 - exp(-ACCELERATION * delta)  	# 指数平滑（替代 lerp）
	velocity = velocity.lerp(target_velocity, smooth_factor)
	move_and_slide()
	
## 方法7：闲置速度计算与应用
func idle(delta: float) -> void:
	var smooth_factor = 1.0 - exp(-ACCELERATION * delta)  	
	smooth_factor = 1.0 - exp(-DECELERATION * delta)
	velocity = velocity.lerp(Vector2.ZERO, smooth_factor)	
	move_and_slide()

# 寻找最近敌人方法


## 方法8： 敌人进入检测范围
func _on_enemy_entered(body: Node):
	#print("有东西进入检测范围")
	if body.is_in_group("enemy"):  # 确保是敌人
		enemies_in_range.append(body)
		_update_nearest_enemy()  # 立即更新最近敌人（可选）

## 方法9： 敌人离开检测范围
func _on_enemy_exited(body: Node):
	if body in enemies_in_range:
		enemies_in_range.erase(body)
		_update_nearest_enemy()  # 立即更新最近敌人（可选）

## 方法10： 每秒更新最近敌人（由 FindEnemyTimer 触发）
func _on_find_enemy_timer_timeout():
	_update_nearest_enemy()

## 方法11： 计算最近敌人
func _update_nearest_enemy():
	# 如果禁止寻找敌人，则最近敌人直接设为null
	if !can_find_enemies:
		nearest_enemy = null
		return
	# 如果敌人数组为空，则不需要排序，直接返回空
	if enemies_in_range.is_empty():
		nearest_enemy = null
		return
		
	enemies_in_range.sort_custom(func(a, b):
		return global_position.distance_to(a.global_position)<\
			global_position.distance_to(b.global_position)
	)
	nearest_enemy = enemies_in_range[0]

## 方法13： 打印最近敌人信息（调试用）
	#if nearest_enemy:
		#print("最近敌人位置: ", nearest_enemy.global_position, 
		#" 距离: ", global_position.distance_to(nearest_enemy.global_position))

## 方法14： 给定 a 位置和 b 位置，计算 目标点位置，使其位于以 b 为圆心、固定半径的圆上，并且位于指向 a 的直线上
func calculate_hand_ik_target(b: Vector2, a: Vector2, radius: float) -> Vector2:
	var direction: Vector2 = (a - b).normalized()
	return b + direction * radius

## 方法15： 计算从 left_arm_center 指向 enemy 的射线与圆的交点（起始点）
func calculate_start_point(left_arm_center: Vector2, enemy_pos: Vector2, radius: float) -> Vector2:
	var direction = (enemy_pos - left_arm_center).normalized()
	return left_arm_center + direction * radius  # 射线与圆的交点（即起始点）

## 方法16： 计算向量 angle（弧度，范围 [-π, π]）
func vector_to_angle(vec: Vector2) -> float:
	return vec.angle()  # Godot 内置方法，返回弧度

## 方法17： 设置 是否正在旋转 为 true ，初始化旋转相关变量
func start_left_hand_rotation():
	if not nearest_enemy:
		return

	var left_arm_center = 左臂中心.global_position
	var enemy_pos = nearest_enemy.global_position
	var radius = can_attack_length  # 旋转半径

	# 计算起始点（射线与圆的交点）
	var start_point = calculate_start_point(left_arm_center, enemy_pos, radius)

	# 计算起始角度（弧度）
	left_hand_rotation_state.start_angle = vector_to_angle(start_point - left_arm_center)
	left_hand_rotation_state.current_angle = left_hand_rotation_state.start_angle
	left_hand_rotation_state.elapsed_time = 0.0
	left_hand_rotation_state.is_rotating = true

## 方法18： 旋转左手动画
func update_left_hand_rotation(delta: float):
	var left_arm_center = 左臂中心.global_position
	var radius = can_attack_length

	left_hand_rotation_state.elapsed_time += delta

	# 如果旋转完成，停止
	if left_hand_rotation_state.elapsed_time >= left_hand_rotation_state.duration:
		#print(left_hand_rotation_state.elapsed_time)
		left_hand_rotation_state.is_rotating = false
		return

	# 计算进度（使用缓动函数平滑过渡）
	var progress = left_hand_rotation_state.elapsed_time / left_hand_rotation_state.duration
	progress = ease(progress, 3.0)  # 3.0 是缓动强度（值越大，开始/结束越慢）

	# 根据角色朝向决定旋转方向（顺时针/逆时针）—— 修改点2
	var rotation_direction = 1.0 if 视觉容器.scale.x > 0 else -1.0
	var full_rotation = TAU * rotation_direction  # TAU = 2π（一圈）

	# 计算当前角度（平滑旋转）
	var current_angle = left_hand_rotation_state.start_angle + full_rotation * progress

	# 更新状态（记录当前角度，用于其他逻辑）
	left_hand_rotation_state.current_angle = current_angle

	# 计算圆上的新位置（直接应用角度）
	var offset = Vector2.from_angle(current_angle) * radius
	左手目标.global_position = left_arm_center + offset


func set_camera_enabled(enabled: bool):
	$Camera2D.enabled = enabled
