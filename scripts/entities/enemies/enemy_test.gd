extends CharacterBody2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var status_effect_component: StatusComponent = $StatusEffectComponent
@onready var hurt_box: Area2D = $Node2D/HurtBox

## 伤害飘字
@export var floating_text_scene: PackedScene = preload("res://scenes/ui/floating_damage_text.tscn")

## 敌人属性
# 定义一个敌人的属性字典（示例：普通史莱姆）
var enemy_data = {
	# 基础属性
	"enemy_name": "Test",                 # 敌人名称
	#"enemy_id": 1,                        # 敌人唯一 ID		由 敌人工厂 动态生成
	#"enemy_level": 1,                     # 敌人等级
	#"enemy_max_hp": 100,                  # 最大生命值
	#"enemy_current_hp": 100,              # 当前生命值
	#"enemy_max_mp": 50,                   # 最大魔法值（可选）
	#"enemy_current_mp": 50,               # 当前魔法值（可选）
	#"enemy_exp_reward": 20,               # 击败后获得的经验值
	#"enemy_gold_reward": 10,              # 击败后获得的金币

	# 攻击属性
	"enemy_base_attack_power": 0,         # 基础攻击力
	"enemy_attack_speed": 1,              # 攻击速度（次/秒）
	"enemy_critical_rate": 0,             # 暴击率（0-1）
	"enemy_critical_damage": 1.5,         # 暴击伤害（150% = 1.5 倍）

	# 防御属性
	"enemy_base_defense": 0,              # 基础防御力
	"enemy_dodge_rate": 0,                # 闪避率（0-1）
	"enemy_resistance_fire": 0,           # 火属性抗性（0 = 无抗性，负数 = 弱点）
	"enemy_resistance_ice": 0,            # 冰属性抗性
	"enemy_resistance_lightning": 0,      # 雷属性抗性

	# 移动与行为
	"enemy_move_speed": 0,                # 移动速度（像素/秒）
	"enemy_attack_range": 100,            # 攻击范围（像素）
	"enemy_is_melee": true,               # 是否近战（false = 远程）

	# 特殊状态（可选）
	"enemy_is_boss": false,               # 是否是 BOSS
	"enemy_has_shield": false,            # 是否有护盾
	"enemy_shield_amount": 0,             # 护盾值（如果有）
	"enemy_status_immunities": [],        # 免疫的状态（如 ["poison", "stun"]）
}

var damage_resistances:Dictionary = {
	"physical": 0.0,		# 物理抗性
	"fire": 0.0,			# 火焰抗性
	"ice": 0.0,				# 冰霜抗性
	"lightning": 0.0,		# 雷电抗性
	"poison": 0.0			# 毒素抗性
}

func _ready() -> void:
	self.add_to_group("enemy")
	hurt_box.add_to_group("enemy_hurtbox")
	

func _physics_process(delta: float) -> void:
	pass


func take_damage(damage_packet:Dictionary):
	animation_player.speed_scale = 2
	animation_player.play("take_damage")
	
	var final_damage:Dictionary = DamageManager.resolve_damage_types(damage_packet,damage_resistances,self)			# 返回伤害和抗性作用后的最终伤害
	
	damage_text(final_damage) 							# 初步处理后的伤害包，带有是否暴击和最终伤害（用于伤害飘字染色）
	
	if(damage_packet.has("status_effects")):
		#print(damage_packet)
		process_status_effects(damage_packet.get("status_effects",{}))				# 处理异常状态
	
	
## 伤害飘字
func damage_text(damage:Dictionary):
	var floating_text: Node2D = floating_text_scene.instantiate()
	self.get_parent().add_child(floating_text)
	floating_text.global_position = global_position + Vector2.UP * 16
	floating_text.display_damage_text(damage)  # 传入伤害值
	#print("")
	
	
## 异常状态 添加
func process_status_effects(status_effects:Array):
	status_effect_component.process_status_effects(status_effects)

	
func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	if anim_name == "take_damage":
		animation_player.speed_scale = 1
		animation_player.play("RESET")
	
