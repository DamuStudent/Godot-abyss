class_name ProbailityAndRate
extends Resource

## rate 倍率，累加
## probability 概率，累加


## 怪物的材料掉落倍率
@export var enemy_material_drop_rate: float = 0.0
## 采集地的材料掉落倍率
@export var material_point_drop_rate: float = 0.0
## 敌人生成频率倍率
@export var enemy_spawn_rate: float = 0.0
## 敌人强度倍率
@export var enemy_power_rate: float = 0.0
## 特殊事件概率修正，特殊事件每进入区域1分钟迎来一次判定
@export var special_event_probability_add: float = 0.0
## 特殊事件概率倍率
@export var special_event_rate: float = 0.0
## boss出现的概率修正，boss出现在关卡结束时判定
@export var boss_probability_add: float = 0.0
## boss出现倍率
@export var boss_rate: float = 0.0
