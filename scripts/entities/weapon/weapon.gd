extends Node2D
## 武器节点层
# 被武器全局单例实例化，接受武器全局单例的数据
class_name Weapon

@onready var weapon_id: int = 0
@onready var weapon_img: Sprite2D = $Weapon_Img
@onready var attack_timer: Timer = $AttackTimer
#@onready var collision_shape_2d: CollisionShape2D = $Melee_1/CollisionShape2D

# 测试剑气
const SlashScene = preload("res://scenes/weapon/weapon_effect/weapon_effect_test.tscn")

var attack_speed := 0.0				# 攻击间隔，几次每秒
var can_attack: bool = true # 是否可以攻击（受AttackTimer控制）
var damage_profile: Dictionary = {}

func _ready():
	self.add_to_group("weapon")				# player筛查手上的武器节点
	attack_timer.timeout.connect(_on_attack_timer_timeout)
	damage_profile = WeaponManager.weapon_damage_profile
	attack_speed = 1/(WeaponManager.weapon_attack_speed * (1 + PlayerManager.get_stat("attack_speed_multiplier")))
	attack_timer.wait_time = attack_speed
	attack_timer.one_shot = true
	pass

## 方法1：向最近敌人攻击
func attack(nearest_enemy_dir:Vector2):
	if not can_attack:		# 其实在玩家节点已经判断过了，这是二重保险
		return
	var weapon_effect = WeaponManager.weapon_resource.projectile_scene.instantiate()
	var attacker_stats:Dictionary = PlayerManager.get_final_stats()
	weapon_effect.init(
		WeaponManager.weapon_damage_script,  	# 伤害策略
		global_position,						# 剑气生成位置
		nearest_enemy_dir,						# 敌人所在位置
		attacker_stats,							# 攻击者属性
		damage_profile,							# 伤害表达式（元素权重）
	)
	get_tree().current_scene.add_child(weapon_effect) 
	can_attack = false
	attack_timer.start()
	
## 信号1：攻击间隔计时器
func _on_attack_timer_timeout():
	can_attack = true
