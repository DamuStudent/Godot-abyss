extends Node
## 游戏初始化与全局生命周期管理


## 最小自动保存时间，单位每秒
const AUTO_SAVE_INTERVAL := 60.0

var _auto_save_timer := 0.0


func _ready() -> void:
	# 初始化数据库
	initialize_database()
	# 初始化游戏
	initialize_game()

func _process(delta: float) -> void:
	_auto_save_timer += delta

	if _auto_save_timer >= AUTO_SAVE_INTERVAL:
		_auto_save_timer = 0.0
		save_game_time()

## 数据库初始化
func initialize_database() -> void:
	DatabaseManager._init_basic_weapon()			# 初始化玩家拳头
	DatabaseManager._init_basic_region()			# 初始化区域当前数据
	DatabaseManager._init_basic_game_time()			# 初始化游戏时间

## 游戏初始化
func initialize_game() -> void:
	var result = DatabaseManager.select_game_time()
	TimeManager.set_game_time(result[0].get("day",1),result[0].get("game_minutes",0))

## 保存游戏时间
func save_game_time() -> void:
	DatabaseManager.save_game_time(
		TimeManager.day,
		TimeManager.game_minutes
	)


## 正常退出前进行最后一次保存
func quit_game() -> void:
	save_game_time()
	get_tree().quit()

## 退出信号
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		quit_game()
