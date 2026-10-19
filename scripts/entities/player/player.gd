extends CharacterBody2D
class_name Player

# 伤害飘字
@onready var floating_text_scene: PackedScene = preload("res://scenes/ui/floating_damage_text.tscn")
# 异常状态
@onready var status_effect_component: StatusComponent = $StatusEffectComponent
@onready var hurt_box: Area2D = $HurtBox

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
@onready var find_enemy: Area2D = $FindEnemy
@onready var find_enemy_timer: Timer = $FindEnemyTimer

@onready var 左手: Bone2D = $视觉容器/Skeleton2D/胯部/身体/左臂/左手


@onready var 头: Sprite2D = $视觉容器/Skeleton2D/胯部/身体/头/头
@onready var 身体: Sprite2D = $视觉容器/Skeleton2D/胯部/身体/身体
@onready var 右臂1: Sprite2D = $视觉容器/Skeleton2D/胯部/身体/右臂/右臂1
@onready var 右臂2: Sprite2D = $视觉容器/Skeleton2D/胯部/身体/右臂/右手/右臂2
@onready var 左臂1: Sprite2D = $视觉容器/Skeleton2D/胯部/身体/左臂/左臂1
@onready var 左臂2: Sprite2D = $视觉容器/Skeleton2D/胯部/身体/左臂/左手/左臂2
@onready var 右腿: Sprite2D = $视觉容器/Skeleton2D/胯部/右腿/右腿
@onready var 左腿: Sprite2D = $视觉容器/Skeleton2D/胯部/左腿/左腿


@onready var 头盔容器: Node2D = $视觉容器/Skeleton2D/胯部/身体/头/helmet
@onready var 身体容器: Node2D = $视觉容器/Skeleton2D/胯部/身体/body
@onready var 右臂1容器: Node2D = $视觉容器/Skeleton2D/胯部/身体/右臂/right_arm_1
@onready var 右臂2容器: Node2D = $视觉容器/Skeleton2D/胯部/身体/右臂/右手/right_arm_2
@onready var 左臂1容器: Node2D = $视觉容器/Skeleton2D/胯部/身体/左臂/left_arm_1
@onready var 左臂2容器: Node2D = $视觉容器/Skeleton2D/胯部/身体/左臂/左手/left_arm_2
@onready var 右腿容器: Node2D = $视觉容器/Skeleton2D/胯部/右腿/right_leg
@onready var 左腿容器: Node2D = $视觉容器/Skeleton2D/胯部/左腿/left_leg


# 移动参数
const MAX_SPEED: float = 200.0          # 最大移动速度（像素/秒）
const ACCELERATION: float = 30.0       # 加速度（像素/秒²，调低避免过冲）
const DECELERATION: float = 50.0        # 减速度（像素/秒²，调高更灵敏）
const LEFTRADIUS: float = 47			# 半径
const RIGHTRADIUS: float = 45

# 找到的敌人数组
var enemies_in_range: Array = []  # 存储检测到的敌人
var nearest_enemy = null  # 最近的敌人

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

enum Mode {
	GAME,
	PREVIEW,
}

var mode:Mode = Mode.GAME

# 输入方向
var input_vector: Vector2 = Vector2.ZERO

# 战斗数据：
var player_data_in_fight:Dictionary



func _ready() -> void:
	init_fight_data()					# 初始化玩家战斗数据
	PlayerManager.final_stats_changed.connect(_on_final_stats_changed)

	PlayerManager.player_weapon_id_change.connect(add_weapon_to_hand)
	PlayerManager.player_helmet_id_change.connect(add_helmet)
	PlayerManager.player_chest_id_change.connect(add_chest)
	PlayerManager.player_leg_id_change.connect(add_leg)
	
	add_weapon_to_hand(PlayerManager.player_weapon_id)
	add_helmet(PlayerManager.player_helmet_id)
	add_chest(PlayerManager.player_chest_id)
	add_leg(PlayerManager.player_leg_id)
	
	hurt_box.add_to_group("player_hurtbox")
	
	
	animation_player.play("idle")
	
	
	
	## 设置寻找敌人计时器
	find_enemy_timer.wait_time = 0.1
	find_enemy_timer.timeout.connect(_on_find_enemy_timer_timeout)
	find_enemy_timer.start()
	find_enemy.body_entered.connect(_on_enemy_entered)
	find_enemy.body_exited.connect(_on_enemy_exited)
	find_enemy.area_entered.connect(_on_enemy_entered)
	find_enemy.area_exited.connect(_on_enemy_exited)
	#pass
	
## 设置玩家模式
func set_mode(new_mode:Mode) -> void:
	mode = new_mode

	match mode:
		Mode.GAME:
			can_move = true
			can_find_enemies = true
			set_process(true)
			set_physics_process(true)
			#set_camera_enabled(true) 玩家相机已废弃

		Mode.PREVIEW:
			can_move = false
			can_find_enemies = false
			#set_process_input(false)
			#set_physics_process(false)
			#set_camera_enabled(false)
		#
		#Mode.NOWEAPON:
			#can_move = true
			#can_find_enemies = false
			#set_process(true)
			#set_physics_process(true)
			#set_camera_enabled(true)


## 初始化玩家属性
func init_fight_data() -> void:
	player_data_in_fight = PlayerManager.get_final_stats()
	player_data_in_fight["current_health"] = player_data_in_fight["max_health"]
	player_data_in_fight["current_barrier"] = player_data_in_fight["max_barrier"]

## 更新玩家属性
func _on_final_stats_changed() -> void:
	var data = PlayerManager.get_final_stats()
	for key in data:
		player_data_in_fight[key] = data[key]
	player_data_in_fight["current_health"] = min(player_data_in_fight["current_health"],player_data_in_fight["max_health"])
	player_data_in_fight["current_barrier"] = min(player_data_in_fight["current_barrier"],player_data_in_fight["max_barrier"])

## 添加新的武器，如果有旧武器则删掉
func add_weapon_to_hand(weapon_id: int):
	for child in 左手.get_children():
		if child.is_in_group("weapon"):		# 检查节点是否属于 "weapon" 组
			child.queue_free()				# 删除

	weapon_instance = WeaponManager.spawn_weapon_instance(weapon_id,左臂2,左臂2.position)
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

func add_helmet(helmet_id:int):
	#print(helmet_id)
	for child in 头盔容器.get_children():
		child.queue_free()
		
	if helmet_id == -1:
		头.visible = true
		return
		
	ArmorManager.equip_armor("helmet",helmet_id)
	var resource = ArmorManager.helmet_resource
	if resource == null:
		printerr("player实例报错：未正确加载头盔资源")
		return
		
	if resource.sprite_frames_head:
		var anim := AnimatedSprite2D.new()
		anim.sprite_frames = resource.sprite_frames_head
		
		anim.offset = resource.head_offset
		anim.rotation_degrees = resource.head_rotation_degrees
		anim.scale = resource.scale
		anim.play("anim_1") 			# 或 play()，如果默认动画就叫 default
			
		头盔容器.add_child(anim)
	elif resource.equip_texture_head:
		var sprite := Sprite2D.new()
		sprite.texture = resource.equip_texture_head

		sprite.offset = resource.head_offset
		sprite.rotation_degrees = resource.head_rotation_degrees
		sprite.scale = resource.scale

		头盔容器.add_child(sprite)
		
	
	if resource.should_hide:
		头.visible = false
	else:
		头.visible = true

func add_chest(chest_id:int):
	# 清空所有胸甲节点
	for child in 身体容器.get_children():
		child.queue_free()
	for child in 左臂1容器.get_children():
		child.queue_free()
	for child in 左臂2容器.get_children():
		child.queue_free()
	for child in 右臂1容器.get_children():
		child.queue_free()
	for child in 右臂2容器.get_children():
		child.queue_free()

	if chest_id == -1:
		身体.visible = true
		左臂1.visible = true
		左臂2.visible = true
		右臂1.visible = true
		右臂2.visible = true
		return

	ArmorManager.equip_armor("chest", chest_id)

	var resource:ChestResource = ArmorManager.chest_resource
	if resource == null:
		printerr("player实例报错：未正确加载胸甲资源")
		return

	_add_armor_part(
		身体容器,
		resource.sprite_frames_body,
		resource.equip_texture_body,
		resource.body_offset,
		0,
		resource.scale
	)

	_add_armor_part(
		左臂1容器,
		resource.sprite_frames_left_arm_1,
		resource.equip_texture_left_arm_1,
		resource.leftarm_1_offset,
		resource.leftarm_1_rotation_degress,
		resource.scale
	)

	_add_armor_part(
		左臂2容器,
		resource.sprite_frames_left_arm_2,
		resource.equip_texture_left_arm_2,
		resource.leftarm_2_offset,
		resource.leftarm_2_rotation_degress,
		resource.scale
	)

	_add_armor_part(
		右臂1容器,
		resource.sprite_frames_right_arm_1,
		resource.equip_texture_right_arm_1,
		resource.rightarm_1_offset,
		resource.rightarm_1_rotation_degress,
		resource.scale
	)

	_add_armor_part(
		右臂2容器,
		resource.sprite_frames_right_arm_2,
		resource.equip_texture_right_arm_2,
		resource.rightarm_2_offset,
		resource.rightarm_2_rotation_degress,
		resource.scale
	)

	if resource.should_hide:
		身体.visible = false
		左臂1.visible = false
		左臂2.visible = false
		右臂1.visible = false
		右臂2.visible = false
	else:
		身体.visible = true
		左臂1.visible = true
		左臂2.visible = true
		右臂1.visible = true
		右臂2.visible = true

func add_leg(leg_id:int):
# 清空所有护腿节点
	for child in 左腿容器.get_children():
		child.queue_free()
	for child in 右腿容器.get_children():
		child.queue_free()

	if leg_id == -1:
		左腿.visible = true
		右腿.visible = true
		return

	ArmorManager.equip_armor("leg", leg_id)

	var resource:LegResource = ArmorManager.leg_resource
	if resource == null:
		printerr("player实例报错：未正确加载护腿资源")
		return

	_add_armor_part(
		左腿容器,
		resource.sprite_frames_left_leg,
		resource.equip_texture_left_leg,
		resource.left_leg_offset,
		resource.left_leg_rotation_degress,
		resource.scale
	)

	_add_armor_part(
		右腿容器,
		resource.sprite_frames_right_leg,
		resource.equip_texture_right_leg,
		resource.right_leg_offset,
		resource.right_leg_rotation_degress,
		resource.scale
	)

	if resource.should_hide:
		左腿.visible = false
		右腿.visible = false
	else:
		左腿.visible = true
		右腿.visible = true

## 辅助方法
func _add_armor_part(container: Node,sprite_frames: SpriteFrames,texture: Texture2D,offset: Vector2,rotation: float,scale: Vector2):
	for child in container.get_children():
		child.queue_free()

	if sprite_frames:
		var anim := AnimatedSprite2D.new()
		anim.sprite_frames = sprite_frames
		anim.offset = offset
		anim.rotation_degrees = rotation
		anim.scale = scale
		anim.play("anim_1")
		container.add_child(anim)

	elif texture:
		var sprite := Sprite2D.new()
		sprite.texture = texture
		sprite.offset = offset
		sprite.rotation_degrees = rotation
		sprite.scale = scale
		container.add_child(sprite)

## 受到伤害
func take_damage(damage_packet:Dictionary):
	# 计算最终伤害
	var final_damage:Dictionary = DamageManager.resolve_damage_types(damage_packet,PlayerManager.get_final_resistance(),self)
	# 显示伤害飘字
	damage_text(final_damage)
	# 处理异常状态
	if damage_packet.has("status_effects"):
		process_status_effects(damage_packet.get("status_effects", {}))
	# 扣除生命值
	player_data_in_fight["current_health"] -= final_damage["total_damage"]
	# 死亡检测
	if player_data_in_fight["current_health"] <= 0:
		die()


## 异常状态添加
func process_status_effects(status_effects:Array):
	status_effect_component.process_status_effects(status_effects)


## 创建伤害飘字方法
func damage_text(damage:Dictionary):
	var floating_text: Node2D = floating_text_scene.instantiate()
	get_parent().add_child(floating_text)
	floating_text.global_position = global_position + Vector2.UP * 16
	damage["is_player"] = true
	floating_text.display_damage_text(damage)


## 死亡方法
func die():
	set_process(false)
	set_physics_process(false)
	animation_player.play("die")
	await get_tree().create_timer(1.0).timeout
	queue_free()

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
			else:
				左手目标.global_position = 左手默认目标.global_position
		else:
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


## 方法8： 敌人进入检测范围
func _on_enemy_entered(body):
	#print(body.name)
	if body.is_in_group("enemy") or body.is_in_group("gathering"):  # 确保是敌人
		enemies_in_range.append(body)
		_update_nearest_enemy()  # 立即更新最近敌人（可选）

## 方法9： 敌人离开检测范围
func _on_enemy_exited(body):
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
