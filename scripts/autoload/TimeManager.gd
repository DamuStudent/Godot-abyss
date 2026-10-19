extends Node

## 现实 1 秒对应游戏 1 分钟
const REAL_SECONDS_PER_GAME_MINUTE := 1.0
## 一天共有 1440 个游戏分钟 即 24 个现实分钟
const GAME_MINUTES_PER_DAY := 24 * 60
## UI 每 10 个游戏分钟更新一次
const TIME_UPDATE_INTERVAL := 10

## 当前游戏天数
var day: int = 1
## 当前游戏时间，单位为游戏分钟
## 例如 480.0 = 08:00
var game_minutes: float = 0.0
## 是否正在运行游戏时间
var is_running: bool = true

## 上一次发送 time_changed 时的显示分钟
var _last_display_minutes: int = 0

## 每经过 10 个游戏分钟触发一次
signal time_changed

## 游戏跨天时触发
signal day_changed(day: int)


func _process(delta: float) -> void:
	if not is_running:
		return

	# 根据现实时间推进游戏时间
	game_minutes += delta / REAL_SECONDS_PER_GAME_MINUTE

	# 判断是否跨天
	if game_minutes >= GAME_MINUTES_PER_DAY:
		game_minutes -= GAME_MINUTES_PER_DAY
		day += 1

		# 新的一天从 00:00 开始
		_last_display_minutes = 0

		day_changed.emit(day)
		time_changed.emit()
		return

	# 获取当前应该显示的时间
	var current_display_minutes := get_display_minutes(game_minutes)

	# 只有显示时间发生变化时才通知 UI
	if current_display_minutes != _last_display_minutes:
		_last_display_minutes = current_display_minutes
		time_changed.emit()


## 获取当前游戏时间
## 返回格式：HH:MM
## 例如：08:00、08:10、08:20
func get_current_time() -> String:
	var display_minutes := get_display_minutes(game_minutes)

	var hours := display_minutes / 60
	var minutes := display_minutes % 60

	return "%02d:%02d" % [hours, minutes]


## 获取经过 10 分钟取整后的游戏分钟
## 例如：
## 127 -> 120
## 129 -> 120
## 130 -> 130
func get_display_minutes(minutes: float) -> int:
	var total_minutes := int(minutes)

	return total_minutes / TIME_UPDATE_INTERVAL * TIME_UPDATE_INTERVAL


## 获取当前游戏小时
## 例如 08:30 -> 8
func get_current_hour() -> int:
	return get_display_minutes(game_minutes) / 60


## 获取当前显示分钟
## 例如 08:30 -> 30
func get_current_minute() -> int:
	return get_display_minutes(game_minutes) % 60


## 获取当前游戏日期
func get_current_day() -> int:
	return day


## 暂停游戏时间
func pause_time() -> void:
	is_running = false


## 恢复游戏时间
func resume_time() -> void:
	is_running = true


## 设置游戏时间
## 主要用于读取存档后恢复时间
func set_game_time(new_day: int, new_game_minutes: float) -> void:
	day = new_day
	game_minutes = new_game_minutes

	# 防止读取到超过一天的异常数据
	if game_minutes >= GAME_MINUTES_PER_DAY:
		game_minutes = fmod(game_minutes, GAME_MINUTES_PER_DAY)

	# 同步当前显示时间
	_last_display_minutes = get_display_minutes(game_minutes)

	# 通知所有 UI 更新时间
	time_changed.emit()
	day_changed.emit(day)
