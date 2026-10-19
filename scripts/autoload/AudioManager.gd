extends Node

@onready var bgm: AudioStreamPlayer2D = $BGM
@onready var bgm_next: AudioStreamPlayer2D = $BGMNext
@onready var sfx: AudioStreamPlayer2D = $SFX
@onready var ui: AudioStreamPlayer2D = $UI

var current_bgm: AudioStreamPlayer2D
var next_bgm: AudioStreamPlayer2D
const BGM_FADE_TIME := 8.0

var main:AudioStream = preload("res://assets/sounds/bgm/main_theme_DEMO_2.mp3") 

var ui_hover: AudioStream = preload("res://assets/sounds/ui/button_hover_1.wav")
var ui_focus: AudioStream = preload("res://assets/sounds/ui/button_hover_1.wav")
var ui_click: AudioStream = preload("res://assets/sounds/ui/button_click_1.wav")


func _ready() -> void:
	## 自动连接 button 的音效
	get_tree().node_added.connect(_on_node_added)
	_connect_ui_nodes(get_tree().current_scene)
	
	
	## 自动设置当前bgm
	current_bgm = bgm
	next_bgm = bgm_next
	play_bgm(main)
	
## 初始化时递归查所有按钮
func _connect_ui_nodes(node: Node) -> void:
	if node is BaseButton:
		_connect_button(node)

	for child in node.get_children():
		_connect_ui_nodes(child)

## 节点进入场景树时检查是否是按钮
func _on_node_added(node: Node) -> void:
	if node is BaseButton:
		_connect_button(node)

## 节点是按钮时检查是否连接了
func _connect_button(button: BaseButton) -> void:
	if not button.mouse_entered.is_connected(_on_ui_hover):
		#print("_on_ui_hover")
		button.mouse_entered.connect(_on_ui_hover)
		
	if not button.focus_entered.is_connected(_on_ui_focus):
		#print("_on_ui_focus")
		button.focus_entered.connect(_on_ui_focus)

	if not button.pressed.is_connected(_on_ui_pressed):
		#print("_on_ui_pressed")
		button.pressed.connect(_on_ui_pressed)


func _on_ui_hover() -> void:
	play_ui_hover()


func _on_ui_focus() -> void:
	play_ui_focus()


func _on_ui_pressed() -> void:
	play_ui_click()
	
	
func play_ui_hover() -> void:
	ui.stream = ui_hover
	ui.volume_db = -8.0
	ui.pitch_scale = randf_range(0.5, 1.5)
	ui.play()

func play_ui_focus() -> void:
	ui.stream = ui_focus
	ui.volume_db = -8.0
	ui.pitch_scale = randf_range(0.9, 1.1)
	ui.play()


func play_ui_click() -> void:
	ui.stream = ui_click
	ui.pitch_scale = randf_range(0.5, 1.5)
	ui.play()


## 播放音乐
func play_bgm(stream: AudioStream) -> void:
	if current_bgm.stream == stream and current_bgm.playing:
		return

	# 当前没有音乐，直接淡入
	if not current_bgm.playing:
		current_bgm.stream = stream
		current_bgm.volume_linear = 0.0
		current_bgm.play()

		var tween := create_tween()
		tween.tween_property(
			current_bgm,
			"volume_linear",
			1.0,
			BGM_FADE_TIME
		).set_trans(Tween.TRANS_SINE)

		return

	# 当前有音乐，交叉淡入淡出
	next_bgm.stream = stream
	next_bgm.volume_linear = 0.0
	next_bgm.play()

	var tween := create_tween()
	tween.set_parallel()

	tween.tween_property(
		current_bgm,
		"volume_linear",
		0.0,
		BGM_FADE_TIME
	).set_trans(Tween.TRANS_SINE)

	tween.tween_property(
		next_bgm,
		"volume_linear",
		1.0,
		BGM_FADE_TIME
	).set_trans(Tween.TRANS_SINE)

	await tween.finished

	current_bgm.stop()
	current_bgm.volume_linear = 0.0

	var temp := current_bgm
	current_bgm = next_bgm
	next_bgm = temp

## 停止播放
func stop_bgm() -> void:
	current_bgm.stop()


## 暂停播放
func pause_bgm() -> void:
	current_bgm.stream_paused = true


## 恢复播放
func resume_bgm() -> void:
	current_bgm.stream_paused = false
