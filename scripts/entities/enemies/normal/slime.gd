



## 该资源已弃用





extends CharacterBody2D

@onready var floating_text_scene: PackedScene = preload("res://scenes/ui/floating_damage_text.tscn")

@onready var hurt_box: Area2D = $Node2D/HurtBox

@onready var status_effect_component: StatusComponent = $StatusEffectComponent
@onready var enemy_chase_component: EnemyChaseComponent = $EnemyChaseComponent
@onready var animation_player: AnimationPlayer = $Node2D/AnimationPlayer
@onready var sprite: Sprite2D = $Node2D/Sprite2D




# 敌人状态枚举
enum EnemyState {
	MOVE,
	ATTACK,
	DEAD
}

# 当前状态
var current_state: EnemyState = EnemyState.MOVE

var player:Node2D

# 元素抗性
var damage_resistances:Dictionary = {
	"physical": 0.0,
	"fire": 0.0,
	"ice": 0.0,
	"lightning": 0.0,
	"poison": 0.0
}

# 敌人基础数据
var enemy_data = {
	"enemy_name": "Slime",
	"enemy_id": 1,
	"enemy_attack_type":"melee",
	"enemy_type":"normal",
	"enemy_level": 1,
	"enemy_max_hp": 100,
	"enemy_current_hp": 100,
	"enemy_base_attack_power": 1,
	"enemy_attack_speed": 2,
	"enemy_critical_rate": 0,
	"enemy_critical_damage": 1.5,
	"enemy_base_defense": 0,
	"enemy_dodge_rate": 0,
	"enemy_move_speed": 120,
	"enemy_attack_range": 150,
}


func _ready() -> void:
	add_to_group("enemy")
	hurt_box.add_to_group("enemy_hurtbox")
	player = get_tree().get_first_node_in_group("player")

	# 初始化移动速度
	enemy_chase_component.init(enemy_data["enemy_move_speed"],enemy_data["enemy_attack_range"])
	animation_player.animation_finished.connect(_on_animation_finished)

func _physics_process(delta: float) -> void:
	update_state(delta)

func _on_animation_finished(anim_name):
	if anim_name == "die":
		queue_free()
	if anim_name == "attack":
		current_state = EnemyState.MOVE

# 状态机更新
func update_state(delta:float) -> void:
	if player:
		if player.global_position.x > global_position.x:		# 如果玩家处于敌人右边，则不翻转，如果处于左边，则翻转
			sprite.flip_h = false
		else:
			sprite.flip_h = true
	match current_state:
		EnemyState.MOVE:
			move_state(delta)

		EnemyState.ATTACK:
			attack_state()

		EnemyState.DEAD:
			dead_state()

# 移动状态
func move_state(delta:float) -> void:
	animation_player.play("move")
	
	# 寻敌
	enemy_chase_component._reacquire_target()
	var target = enemy_chase_component.target


	if target == null:
		return
	
	enemy_chase_component._move_towards_target()
		
	var distance = global_position.distance_to(target.global_position)

	# 进入攻击范围后切换攻击状态
	if distance <= enemy_data["enemy_attack_range"]:
		change_state(EnemyState.ATTACK)

# 攻击状态
func attack_state() -> void:

	# 停止移动
	animation_player.play("attack")

	pass

# 死亡状态
func dead_state() -> void:

	# 死亡后停止移动
	animation_player.play("die")
	pass

# 状态切换
func change_state(new_state: EnemyState) -> void:

	# 避免重复切换
	if current_state == new_state:
		return

	current_state = new_state

# 受到伤害
func take_damage(damage_packet:Dictionary):

	# 计算最终伤害
	var final_damage:Dictionary = DamageManager.resolve_damage_types(
		damage_packet,
		damage_resistances,
		self
	)

	# 显示伤害飘字
	damage_text(final_damage)

	# 处理异常状态
	if damage_packet.has("status_effects"):
		process_status_effects(
			damage_packet.get("status_effects", {})
		)

	# 扣除生命值
	enemy_data["enemy_current_hp"] -= final_damage["total_damage"]

	# 死亡检测
	if enemy_data["enemy_current_hp"] <= 0:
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
