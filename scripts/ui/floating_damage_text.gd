extends Node2D

@onready var label: Label = $Label

var position_tween: Tween
var scale_tween: Tween


func display_damage_text(damage_data:Dictionary) -> void:
	
	scale = Vector2.ZERO
	
	var d = str(int(damage_data["final_damage"]))
	var f = str(int(damage_data["follow_up_damage"]))
	label.text = d
	
	if damage_data["is_follow_up"]:
		label.text = d + "+" + f
		label.modulate = Color(0.953, 0.428, 0.0, 1.0)  # 正红色
	if damage_data["is_critical"]:
		label.modulate = Color(0.982, 0.0, 0.054, 1.0)  # 正红色
	elif !damage_data["is_follow_up"]:
		label.modulate = Color(1, 1, 1, 1.0)  
		
	
		
	position_tween = create_tween()
	scale_tween = create_tween()
	
	position_tween.tween_property(self,"global_position",global_position + Vector2.UP * 200,0.3).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	scale_tween.tween_property(self,"scale",Vector2.ONE * 5,0.15).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	scale_tween.tween_property(self,"scale",Vector2.ONE * 3,0.15).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	
	position_tween.tween_property(self,"global_position",global_position + Vector2.UP * 320,0.4).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	scale_tween.tween_property(self,"scale",Vector2.ZERO,0.4).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	
	position_tween.tween_callback(queue_free)
