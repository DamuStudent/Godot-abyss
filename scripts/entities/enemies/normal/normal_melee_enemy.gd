## 普通 近战 敌人
extends CharacterBody2D

signal enemy_die


@onready var floating_text_scene: PackedScene = preload("res://scenes/ui/floating_damage_text.tscn")

@onready var collision_shape: CollisionShape2D = $CollisionShape
@onready var hurt_box_shape: CollisionShape2D = $VisualContainer/HurtBox/HurtBoxShape
@onready var hurt_box: Area2D = $VisualContainer/HurtBox
@onready var hit_box: Area2D = $VisualContainer/HitBox
@onready var visual_container: Node2D = $VisualContainer
@onready var animation: AnimatedSprite2D = $VisualContainer/Animation

@onready var enemy_chase_component: EnemyChaseComponent = $EnemyChaseComponent
@onready var status_effect_component: StatusComponent = $StatusEffectComponent

## 普通近战敌人状态枚举
enum EnemyState {
	MOVE,
	ATTACK,
	DEAD
}

# 当前状态
var current_state: EnemyState = EnemyState.MOVE

var player:Node2D
var hit_targets:Array[Area2D] = []

var enemy_data:NormalMeleeEnemyData
var enemy_data_dic:Dictionary
var current_hp:float

# 各种抗性
var damage_resistances:Dictionary

# 敌人基础数据
#var enemy_data = {
	#"enemy_max_hp": 100,
	#"enemy_current_hp": 100,
	#"enemy_base_attack_power": 1,
	#"enemy_attack_speed": 2,
	#"enemy_critical_rate": 0,
	#"enemy_critical_damage": 1.5,
	#"enemy_base_defense": 0,
	#"enemy_dodge_rate": 0,
	#"enemy_move_speed": 120,
	#"enemy_attack_range": 150,
#}


func _ready() -> void:
	add_to_group("enemy")
	hurt_box.add_to_group("enemy_hurtbox")
	hit_box.monitoring = false
	player = get_tree().get_first_node_in_group("player")
	animation.sprite_frames = enemy_data.sprite_frames
	#animation.animation = enemy_data.default_animation
	animation.play(enemy_data.default_animation)
	# 初始化碰撞
	init_collision()
	# 初始化移动速度
	enemy_chase_component.init(enemy_data.move_speed,enemy_data.stop_distance)
	#enemy_chase_component.init(enemy_data["enemy_move_speed"],enemy_data["enemy_attack_range"])
	#animation.animation_finished.connect(_on_animation_finished)
	current_hp = enemy_data.max_hp
	animation.animation_finished.connect(_on_animation_finished)


func _physics_process(delta: float) -> void:
	update_state(delta)


## 初始化,在ready之前吧
func init(name: String) -> void:
	var path := "res://resources/enemy/normal_melee_enemy/%s.tres" % name
	var data: NormalMeleeEnemyData = load(path)
	if data == null:
		push_error("敌人数据加载失败：" + path)
		queue_free()
	enemy_data = data.duplicate(true)
	enemy_data_dic = data.to_dict()
	damage_resistances = data.return_damage_resistances().duplicate(true)

## 初始化各种碰撞大小
func init_collision() -> void:
	var body_shape := collision_shape.shape as CapsuleShape2D
	body_shape.radius = enemy_data.body_collision.x
	body_shape.height = enemy_data.body_collision.y

	var hurt_shape := hurt_box_shape.shape as CapsuleShape2D
	hurt_shape.radius = enemy_data.hurt_boxes.x
	hurt_shape.height = enemy_data.hurt_boxes.y

func _on_animation_finished():
	if animation.animation == &"die":
		queue_free()
		return
	elif animation.animation == &"attack":
		change_state(EnemyState.MOVE)
		#current_state = EnemyState.MOVE

## 状态机更新
func update_state(delta:float) -> void:
	if player:
		if player.global_position.x > global_position.x:		# 如果玩家处于敌人右边，则不翻转，如果处于左边，则翻转
			animation.flip_h = false
		else:
			animation.flip_h = true
	
	match current_state:
		EnemyState.MOVE:
			move_state(delta)

		EnemyState.ATTACK:
			attack_state()

		EnemyState.DEAD:
			dead_state()

# 移动状态
func move_state(delta:float) -> void:
	
	# 寻敌
	enemy_chase_component._reacquire_target()
	var target = enemy_chase_component.target


	if target == null:
		return
	
	enemy_chase_component._move_towards_target()
		
	var distance = global_position.distance_to(target.global_position)

	# 进入攻击范围后切换攻击状态
	if distance <= enemy_data.stop_distance:
		change_state(EnemyState.ATTACK)

# 攻击状态
func attack_state() -> void:

	# 停止移动
	pass

# 死亡状态
func dead_state() -> void:
	pass
	# 死亡后停止移动

# 状态切换
func change_state(new_state: EnemyState) -> void:

	# 避免重复切换
	if current_state == new_state:
		return

	current_state = new_state
	
	match new_state:
		EnemyState.MOVE:
			animation.play("move")
		EnemyState.ATTACK:
			animation.play("attack")
			attack_hit_start()
		EnemyState.DEAD:
			animation.play("die")
			DropManager.generate_drop(enemy_data_dic)

func attack_hit_start() -> void:
	hit_targets.clear()
	await get_tree().create_timer(enemy_data.attack_await).timeout
	hit_box.monitoring = true
	for area in hit_box.get_overlapping_areas():
		_on_hit_box_area_entered(area)
	
	
## 连接hitbox进入信号
func _on_hit_box_area_entered(area: Area2D) -> void:
	if area in hit_targets:
		return

	if area.is_in_group("player_hurtbox"):
		hit_targets.append(area)
		attack_target(area)
		hit_box.set_deferred("monitoring", false)
		
func attack_target(hurt_box: Area2D) -> void:
	var damage_profile = enemy_data_dic.get("damage_profile",{"physical":1.0})
	player.take_damage(build_damage_packet())

## 构建伤害包
func build_damage_packet() -> Dictionary:

	var packet := {}										
	var dodge := DamageManager.is_dodge(player.player_data_in_fight)
	
	packet["crit"] = false																# 普通近战小怪没有暴击效果
	packet["crit_multiplier"] = 1.0														# 暴击倍率
	packet["dodge"] = dodge																# 闪避

	# 各元素伤害
	packet["damage_types"] = DamageManager.build_damage_types(enemy_data_dic, enemy_data.damage_profile, false, packet["crit_multiplier"])

	# 异常状态实例
	packet["status_effects"] = DamageManager.build_status_effects(enemy_data_dic,player.player_data_in_fight)
	
	#print(packet)

	return packet


# 受到伤害，普通攻击和dot攻击都走这里
func take_damage(damage_packet:Dictionary):
	# 计算最终伤害
	var final_damage:Dictionary = DamageManager.resolve_damage_types(damage_packet,damage_resistances,self)

	# 显示伤害飘字
	damage_text(final_damage)

	# 处理异常状态
	if damage_packet.has("status_effects"):
		process_status_effects(
			damage_packet.get("status_effects", {})
		)

	# 扣除生命值
	current_hp -= final_damage["total_damage"]

	# 死亡检测
	if current_hp <= 0:
		change_state(EnemyState.DEAD)

# 创建伤害飘字
func damage_text(damage:Dictionary):

	var floating_text: Node2D = floating_text_scene.instantiate()
	get_parent().add_child(floating_text)
	floating_text.global_position = global_position + Vector2.UP * 16
	floating_text.display_damage_text(damage)

# 添加异常状态
func process_status_effects(status_effects:Array):
	status_effect_component.process_status_effects(status_effects)
