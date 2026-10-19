## 详情页
extends Control
## 显示的数据：
## 区域名字
## 区域简介
## 区域可能出现的怪物
## 区域可能现的材料
##
## 当前区域等级（下拉框可选择）
## 深渊活跃度（百分号形式）
## 当前生态状态（目前先从数据库拿）


## 特殊事件概率 百分号形式
## 特殊事件概率倍率 （1.0倍）
## 敌人强度倍率 （1.0倍）
## boss出现概率（百分号）
## boss出现概率倍率（1.0倍）
##
## 材料采集区掉落概率
## 材料采集区掉落概率倍率
## 怪物材料掉落概率
## 怪物材料掉落概率倍率
## 怪物装备掉落概率
## 怪物装备掉落概率倍率
##


signal enter_region(
	final_pr: Dictionary,
	big_region_id: String,
	region_id: String,
	gathering_data: GatheringData
)

@onready var button: Button = $ColorRect2/Button
@onready var button_2: Button = $ColorRect2/Button2

## 数据注入，后续所有信息通过实例化资源获得
var big_region_id:String
var region_id:String

## 当前深渊活跃度
var current_activity:int



var region_data:RegionData
var gathering_data:GatheringData = null
## 基础概率和倍率
## 最终修正值会改这个
var base_probability_and_rate := {
	"region_level": 1,
	
	"enemy_material_drop_probability": 0.01,		# 敌人材料掉落概率，1%每个
	"enemy_equipment_drop_probability": 0.01,		# 敌人装备掉落概率，1%每个
	"material_point_drop_probability": 0.05,		# 材料收集点材料实例掉落概率，5%每个
	"enemy_spawn": 5.0,								# 敌人生成频率，5个/s
	"enemy_power_base_rate": 1.0,					# 敌人强度，1.0表示100%，即强度不变
	"special_event_probability": 0.05,				# 特殊事件概率，每分钟判定一次，5%概率
	"boss_probability": 0.01,						# Boss生成概率，基础概率1%
}
var final_probability_and_rate:Dictionary

## 最后累加的概率修正与倍率
@export var pr: ProbailityAndRate

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	button.pressed.connect(goto_region)
	button_2.pressed.connect(close_page)
	## 掉落管理器连信号
	
	enter_region.connect(DropManager._on_enter_region)
	
	
	
func open_page() -> void:
	match big_region_id:
		"01":
			print("res://resources/region/RotgrassPlains/region_%s.tres" % region_id)
			region_data = load("res://resources/region/RotgrassPlains/region_%s.tres" % region_id)
			if not region_data.gathering_pool.is_empty():			# 有些区域是纯战斗区域
				gathering_data = region_data.gathering_pool.pick_random()

	init_pr()
	pr_add(get_pr_by_activity())
	pr_add(get_pr_by_ecology())
	#pr_print()
	final_probability_and_rate = calculate_final_pr()

func close_page() -> void:
	self.visible = false

## 初始化最终pr
func init_pr():
	## 修正前的基础值
	pr = ProbailityAndRate.new()
	pr.enemy_material_drop_rate = 1
	pr.material_point_drop_rate = 1
	pr.enemy_spawn_rate = 1
	pr.enemy_power_rate = 1
	pr.special_event_probability_add = 0.00
	pr.special_event_rate = 1
	pr.boss_probability_add = 0.0
	pr.boss_rate = 1
	
## 最终pr累加
func pr_add(add_pr:ProbailityAndRate):
	pr.enemy_material_drop_rate += add_pr.enemy_material_drop_rate
	pr.material_point_drop_rate += add_pr.material_point_drop_rate
	pr.enemy_spawn_rate += add_pr.enemy_spawn_rate
	pr.enemy_power_rate += add_pr.enemy_power_rate
	pr.special_event_probability_add += add_pr.special_event_probability_add
	pr.special_event_rate += add_pr.special_event_rate
	pr.boss_probability_add += add_pr.boss_probability_add
	pr.boss_rate += add_pr.boss_rate

## 最终pr测试输出
func pr_print():
	print("=== pr 概率倍率 ===")
	print("enemy_material_drop_rate: ", pr.enemy_material_drop_rate)
	print("material_point_drop_rate: ", pr.material_point_drop_rate)
	print("enemy_spawn_rate: ", pr.enemy_spawn_rate)
	print("enemy_power_rate: ", pr.enemy_power_rate)
	print("special_event_probability_add: ", pr.special_event_probability_add)
	print("special_event_rate: ", pr.special_event_rate)
	print("boss_probability_add: ", pr.boss_probability_add)
	print("boss_rate: ", pr.boss_rate)

## 更新最终pr值
func calculate_final_pr() -> Dictionary:
	var result := base_probability_and_rate.duplicate()

	result["enemy_material_drop_probability"] *= pr.enemy_material_drop_rate
	result["material_point_drop_probability"] *= pr.material_point_drop_rate
	result["enemy_spawn"] *= pr.enemy_spawn_rate
	result["enemy_power_base_rate"] *= pr.enemy_power_rate

	result["special_event_probability"] += pr.special_event_probability_add
	result["special_event_probability"] *= pr.special_event_rate

	result["boss_probability"] += pr.boss_probability_add
	result["boss_probability"] *= pr.boss_rate

	return result

	
## 获取深渊活跃度中的 p_and_r
func get_pr_by_activity() -> ProbailityAndRate:
	var activity
	if region_data == null:
		print("区域详情页报错！！！region_data为空！")
		return ProbailityAndRate.new()
		
	if 0:
		pass
	else:
		var region_state = DatabaseManager.get_regionState_byId(region_id)
		activity = region_state[0].get("activity",0.5)
	
	var activity_stages:Array = region_data.activity_rule.stages
	for stage in activity_stages:
		if activity >= stage.min_activity and activity <= stage.max_activity:
			return stage.probability_and_rate
			
	return ProbailityAndRate.new()
	
## 获取生态状态的 p_and_r
func get_pr_by_ecology() -> ProbailityAndRate:
	## 检测是否第二天，是的话随机函数随机可出现生态
	## 更改或获取数据库中生态
	var ecology_state:EcologyState
	if 0:
		pass
	else:
		var region_state = DatabaseManager.get_regionState_byId(region_id)
		if !region_data:
			return ProbailityAndRate.new()
		var ecology_state_name = region_state[0].get("current_ecology_state","平静")
		ecology_state = load("res://resources/region/EcologyStates/%s.tres" % ecology_state_name)
	
	return ecology_state.probability_and_rate
	
	
## 关掉各种visiable，然后前往关卡
func goto_region() -> void:
	## RegionSelectPage 连接该信号
	enter_region.emit(final_probability_and_rate,big_region_id,region_id,gathering_data)

	#SceneManager.goto_region(big_region_id,region_id)
	
