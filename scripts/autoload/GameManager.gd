extends Node
## 游戏初始化

func _ready() -> void:
	initialize_database()


func initialize_database():
	DatabaseManager._init_basic_weapon()			# 初始化玩家拳头
	DatabaseManager._init_basic_region()
