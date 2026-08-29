## 背包 - 页面切换中物品随机漂浮代码
extends Node2D

var speed := 10.0
var float_height := 5.0
var start_y := 0.0
var time_offset := 0.0


func _ready():
	start_y=position.y
	time_offset=randf()*10


func _process(delta):

	position.y += sin(
		Time.get_ticks_msec()/500.0+
		time_offset
	)*0.05

	rotation += sin(
		Time.get_ticks_msec()/1000.0+
		time_offset
	)*0.001
