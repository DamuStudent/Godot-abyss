class_name NormalMeleeEnemyData
extends EnemyData

# ==============================
# 基础信息
# ==============================

## 敌人的唯一标识，用于代码、数据库等识别
@export var enemy_id: String
## 敌人显示名称
@export var display_name: String
## 敌人描述
@export_multiline var description: String


# ==============================
# 视觉表现
# ==============================

## 敌人的动画帧资源
## NormalEnemy 会将它赋值给 AnimatedSprite2D
@export var sprite_frames: SpriteFrames
## 初始播放的动画
@export var default_animation: StringName = &"idle"
## 敌人的显示缩放
@export var scale: Vector2 = Vector2.ONE


# ==============================
# 基础属性
# ==============================

## 最大生命值
@export var max_hp: int = 100
## 基础攻击力
@export var attack_power: int = 10
## 移动速度
@export var move_speed: float = 120.0
## 防御力
@export var defense: float = 0.0
## 闪避率
@export var dodge_chance: float = 0.0

# ==============================
# 元素抗性
# ==============================

## 物理抗性
@export_range(-1.0, 1.0) var resistance_physical: float = -1.0
## 火属性抗性
@export_range(-1.0, 1.0) var resistance_fire: float = 0.0
## 毒属性抗性
@export_range(-1.0, 1.0) var resistance_poison: float = 0.0
## 电属性抗性
@export_range(-1.0, 1.0) var resistance_electric: float = 0.0
## 冰属性抗性
@export_range(-1.0, 1.0) var resistance_ice: float = 0.0


# ==============================
# 碰撞配置
# ==============================

## 敌人身体的碰撞配置
@export var body_collision: Vector2 = Vector2(42,84)
## 受击区域配置
## 第一个值是胶囊的圆的半径，第二个值是胶囊的高度
@export var hurt_boxes: Vector2 = Vector2(42,84)
## 攻击区域配置
## 第一个值是胶囊的圆的半径，第二个值是胶囊的高度
@export var hit_boxes: Vector2

# ==============================
# 战斗
# ==============================

## 敌人的攻击数据
## 不同元素伤害表达式
@export var damage_profile: Dictionary[String,float]
## 停止的距离
@export var stop_distance: float = 150
## 攻击前摇
@export var attack_await: float = 0.3


# ==============================
# AI
# ==============================

## 敌人的行为类型
## 例如：追击、远程、被动等
@export var ai_type: int


# ==============================
# 掉落
# ==============================

## 敌人死亡后的材料掉落表
## 材料数组，应该只有可以掉落的普通材料，然后区域系统分配一个变异几率
@export var material_drop_table: Array[MaterialData]

## 返回伤害抗性
func return_damage_resistances() -> Dictionary:
	return {
		"resistance_physical": resistance_physical,
		"resistance_fire": resistance_fire,
		"resistance_poison": resistance_poison,
		"resistance_electric": resistance_electric,
		"resistance_ice": resistance_ice,
		"defense": defense,
		"dodge_chance": dodge_chance
	}



func to_dict() -> Dictionary:
	return {
		"enemy_id": enemy_id,
		"display_name": display_name,
		"description": description,
		"default_animation": default_animation,
		"scale": scale,
		"max_hp": max_hp,
		"attack_power":attack_power,
		"move_speed": move_speed,
		"defense": defense,
		"dodge_chance": dodge_chance,
		"resistance_physical": resistance_physical,
		"resistance_fire": resistance_fire,
		"resistance_poison": resistance_poison,
		"resistance_electric": resistance_electric,
		"resistance_ice": resistance_ice,
		"body_collision": body_collision,
		"hurt_boxes": hurt_boxes,
		"hit_boxes": hit_boxes,
		"damage_profile": damage_profile,
		"ai_type": ai_type,
		"material_drop_table": material_drop_table
	}
