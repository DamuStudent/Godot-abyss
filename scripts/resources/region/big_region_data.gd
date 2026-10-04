class_name BigRegionData
extends Resource

## 材料采集区域模板

@export_category("基础信息")
## 区域名
@export var region_name: String = ""
## 区域id
@export var region_id: String = ""
## 区域描述
@export_multiline var description: String = ""


@export_category("探索参数")
## 一次探索时间
@export var time_limit: float = 180.0

## 推荐探索等级
@export var min_player_level: int = 1
@export var max_player_level: int = 100



@export_category("特殊配置")
## Boss或者特殊区域
@export var boss_pool: Array[EnemyData] = []
## 深渊活跃度规则
@export var activity_rule: ActivityRule
