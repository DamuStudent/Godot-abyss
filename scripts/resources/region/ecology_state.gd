## 生态状态
class_name EcologyState
extends Resource


@export_category("基础信息")
## 状态唯一ID
@export var state_id: String = ""
## 状态名称
@export var state_name: String = ""
## 玩家看到的描述
@export_multiline var description: String = ""


@export_category("触发条件")
## 触发权重，谨慎修改吧
## 数值越高越容易出现
@export_range(0, 100) var trigger_weight: int = 10
## 最低深渊活跃度要求\n
## 例如 0.6 代表活跃度60%以上才可能出现
@export_range(0.0, 1.0) var min_activity: float = 0.0
## 最高深渊活跃度要求
@export_range(0.0, 1.0) var max_activity: float = 0.0


@export_category("感官表现")
## 事件开始时播放的场景
## 例如:
## 黑雾
## 光潮
## 裂缝
@export var start_visual_scene: PackedScene
## 持续存在的环境效果
## 例如:
## 粒子
## 天气
## 后景变化
@export var environment_visual_scene: PackedScene
## 开始事件音效
@export var start_sound: AudioStream
## 循环环境音
@export var loop_sound: AudioStream


@export_category("事件效果")
## 概率与倍率
@export var probability_and_rate: ProbailityAndRate
