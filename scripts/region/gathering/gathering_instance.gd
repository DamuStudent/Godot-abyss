extends Area2D

@onready var animation: AnimatedSprite2D = $VisualContainer/Animation
@onready var hurt_box: Area2D = $VisualContainer/HurtBox


enum GatheringState {
	IDLE,
	HURT,
	DEAD
}

# 当前状态
var current_state: GatheringState = GatheringState.IDLE

var gathering_data: GatheringData

var player:Node2D
var current_hp:float


func _ready() -> void:
	## 用于 player 寻敌
	add_to_group("gathering")
	## hurtbox的组用于玩家的伤害判定
	hurt_box.add_to_group("gathering_hurtbox")
	player = get_tree().get_first_node_in_group("player")
	animation.sprite_frames = gathering_data.sprite_frames
	#animation.animation = gathering_data.default_animation
	animation.play(gathering_data.default_animation)
	current_hp = gathering_data.max_hp
	animation.animation_finished.connect(_on_animation_finished)


func _physics_process(delta: float) -> void:
	update_state(delta)


## 初始化,在ready之前调用！！！
func init_byname(name: String) -> void:
	var path := "res://resources/region/Gathering/%s.tres" % name
	var data: GatheringData = load(path)
	if data == null:
		push_error("采集物数据加载失败：" + path)
		queue_free()
	gathering_data = data.duplicate(true)
	
func init_byData(_gathering_data:GatheringData) -> void:
	gathering_data = _gathering_data


func _on_animation_finished():
	match animation.animation:
		"hurt":
			if current_state == GatheringState.HURT:
				change_state(GatheringState.IDLE)

		"die":
			if current_state == GatheringState.DEAD:
				queue_free()

## 状态机更新
func update_state(delta:float) -> void:
	
	match current_state:
		GatheringState.IDLE:
			idle_state(delta)

		GatheringState.HURT:
			hurt_state()

		GatheringState.DEAD:
			dead_state()

# idle状态
func idle_state(delta:float) -> void:
	pass
	# 可能后续会出现一些什么随机切换动画什么的

# 受伤状态
func hurt_state() -> void:
	pass

# 死亡状态
func dead_state() -> void:
	pass
	# 死亡后停止移动

# 状态切换
func change_state(new_state: GatheringState) -> void:

	# 避免重复切换
	if current_state == new_state:
		return

	current_state = new_state
	
	match new_state:
		GatheringState.IDLE:
			animation.play("idle")
		GatheringState.HURT:
			animation.play("hurt")
		GatheringState.DEAD:
			animation.play("die")
			DropManager.gathering_drop(gathering_data.material_data)
			

	
	
# 受到伤害，普通攻击和dot攻击都走这里
func take_damage():
	# 计算最终伤害
	var final_damage = 1

	# 扣除生命值
	current_hp -= final_damage

	# 死亡检测
	if current_hp <= 0:
		change_state(GatheringState.DEAD)
	else:
		change_state(GatheringState.HURT)
