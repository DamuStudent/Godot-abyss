class_name RegionData
extends Resource

## 大区域里具体的材料采集区域模板
## 影响倍率的有：区域生态状态池，深渊活跃度



@export_category("基础信息")
## 区域名
@export var region_name: String = ""
## 区域id
@export var region_id: String = ""
## 所属大区
@export var parent_region_name: String = "腐草平原"
## 区域描述
@export_multiline var description: String = ""


@export_category("区域地图")
## 实际运行时的背景、地形资源
@export var map_texture: Texture2D

@export_category("探索参数")
## 一次探索时间
@export var time_limit: float = 180.0


@export_category("池")
## 区域基础材料池
@export var gathering_pool: Array[GatheringData] = []
## 区域怪物池
@export var enemy_pool: Array[EnemyData] = []
## 区域生态状态池
@export var ecology_state_pool: Array[EcologyState] = []
## 区域特殊事件池（局内
@export var special_event_pool: Array




@export_category("特殊配置")
## Boss或者特殊区域
@export var boss_pool: Array[EnemyData] = []
## 深渊活跃度规则
@export var activity_rule: ActivityRule
