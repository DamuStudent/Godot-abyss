extends Node2D

@onready var label: Label = $Label

var position_tween: Tween
var scale_tween: Tween


func display_damage_text(final_damage:Dictionary) -> void:
	if final_damage.get("dodge",false):
		dodge_text()
		return
		
	if final_damage.get("is_dot",null):
		dot_damage_text(final_damage)
	else:
		if final_damage.get("is_player",false):
			player_damage_text(final_damage)
		else:
			normal_damage_text(final_damage)
		

## 对玩家造成普通伤害
func player_damage_text(final_damage:Dictionary):
	
	scale = Vector2.ZERO
	
	var total_damage = str(final_damage.get("total_damage",666))
	
	label.text = total_damage
	label.modulate = Color(0.337, 1.0, 1.0, 1.0)  
		
	position_tween = create_tween()
	scale_tween = create_tween()
	
	position_tween.tween_property(self,"global_position",global_position + Vector2.UP * 200,0.3).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	scale_tween.tween_property(self,"scale",Vector2.ONE * 8,0.15).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	scale_tween.tween_property(self,"scale",Vector2.ONE * 4,0.15).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	
	position_tween.tween_property(self,"global_position",global_position + Vector2.UP * 320,0.4).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	scale_tween.tween_property(self,"scale",Vector2.ZERO,0.4).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	
	position_tween.tween_callback(queue_free)
	

## 对敌人造成普通伤害
func normal_damage_text(final_damage:Dictionary):
	
	scale = Vector2.ZERO
	
	var total_damage = str(final_damage.get("total_damage",666))
	
	label.text = total_damage
	
	if final_damage.get("crit",false):
		label.modulate = Color(0.982, 0.0, 0.054, 1.0)  # 正红色
	else:
		label.modulate = Color(1, 1, 1, 1.0)  
		
	position_tween = create_tween()
	scale_tween = create_tween()
	
	position_tween.tween_property(self,"global_position",global_position + Vector2.UP * 200,0.3).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	scale_tween.tween_property(self,"scale",Vector2.ONE * 5,0.15).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	scale_tween.tween_property(self,"scale",Vector2.ONE * 3,0.15).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	
	position_tween.tween_property(self,"global_position",global_position + Vector2.UP * 320,0.4).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	scale_tween.tween_property(self,"scale",Vector2.ZERO,0.4).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	
	position_tween.tween_callback(queue_free)
	
## dot伤害
func dot_damage_text(final_damage: Dictionary):

	scale = Vector2.ZERO

	# DOT 一定只有一个元素（你已经规定好了）
	var breakdown: Dictionary = final_damage.get("damage_breakdown", {})

	var damage_type := ""
	var damage_value := 0.0

	for key in breakdown.keys():
		damage_type = key
		damage_value = breakdown[key]
		break


	# 显示数值
	label.text = str(damage_value)

	#print(damage_type)
	match damage_type:

		"fire": # 点燃
			label.modulate = Color(1.0, 0.45, 0.0, 1.0) # 橘红

		"physical": # 流血
			label.modulate = Color(0.6, 0.0, 0.0, 1.0) # 深红

		"poison": # 毒素
			label.modulate = Color(0.0, 0.6, 0.2, 1.0) # 暗绿

		_:
			label.modulate = Color.WHITE


	var start_offset := Vector2(
		randf_range(-10, 10),
		randf_range(-5, 5)
	)

	global_position += start_offset


	var dir := Vector2(
		randf_range(-1.0, 1.0),
		randf_range(-1.0, -0.3)
	).normalized()


	var distance := randf_range(60, 140) # 弹射距离
	var target_pos := global_position + dir * distance

	var tween := create_tween()

	# 位移：慢慢减速
	tween.tween_method(func(t):
		global_position = global_position.lerp(target_pos, t)
	, 0.0, 1.0, 0.8).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


	var scale_tween := create_tween()

	scale_tween.tween_property(self, "scale",
		Vector2.ONE * 2.5, 0.12
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	scale_tween.tween_property(self, "scale",
		Vector2.ONE * 1.6, 0.2
	)

	scale_tween.tween_property(self, "scale",
		Vector2.ZERO, 0.4
	)


	# =====================================================
	# 销毁
	# =====================================================
	tween.tween_callback(queue_free)

## 闪避
func dodge_text():
	
	scale = Vector2.ZERO
	
	label.text = "miss"
	label.modulate = Color(1, 1, 1, 1.0)  
		
	position_tween = create_tween()
	scale_tween = create_tween()
	
	position_tween.tween_property(self,"global_position",global_position + Vector2.UP * 200,0.3).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	scale_tween.tween_property(self,"scale",Vector2.ONE * 5,0.15).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	scale_tween.tween_property(self,"scale",Vector2.ONE * 3,0.15).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	
	position_tween.tween_property(self,"global_position",global_position + Vector2.UP * 320,0.4).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	scale_tween.tween_property(self,"scale",Vector2.ZERO,0.4).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	
	position_tween.tween_callback(queue_free)
