class_name StatusComponent
extends Node

@onready var enemy = get_parent()

var active_effects:Array = []

var update_interval:float = 0.1
var update_timer:float = 0.0


func _physics_process(delta: float) -> void:
	update_timer += delta
	if update_timer < update_interval:
		return
	update_status_effects(update_timer)
	update_timer = 0.0


## 外部异常添加函数
func process_status_effects(effects:Array) -> void:
	if effects.is_empty():
		return
	for effect in effects:
		add_status_effect(effect)


## 添加异常
func add_status_effect(new_effect:Dictionary) -> void:
	# 是否免疫
	if enemy.enemy_data_dic.get("enemy_status_immunities", []).has(new_effect["type"]):
		return

	for effect in active_effects:
		if effect["type"] == new_effect["type"]:
			if effect.get("stackable", false):
				effect["stack"] += 1
				var max_stack = effect.get("max_stack", 1)
				effect["stack"] = min(effect["stack"], max_stack)

			if effect.get("refresh_duration", false):
				effect["remaining_time"] = effect["duration"]
			return

	# 如果异常库里没有匹配则新建
	var effect_instance = new_effect.duplicate(true)
	effect_instance["remaining_time"] = effect_instance["duration"]
	effect_instance["elapsed"] = 0.0
	effect_instance["stack"] = 1
	active_effects.append(effect_instance)
	on_effect_apply(effect_instance)


## 每0.1秒更新一次异常状态
func update_status_effects(delta: float) -> void:
	for effect in active_effects.duplicate():
		effect["remaining_time"] -= delta
		effect["elapsed"] += delta

		if effect.has("tick_interval"):
			while effect["elapsed"] >= effect["tick_interval"]:
				effect["elapsed"] -= effect["tick_interval"]
				trigger_dot(effect)

		if effect["remaining_time"] <= 0:
			remove_status_effect(effect)

## 结算一次异常伤害
func trigger_dot(effect: Dictionary) -> void:
	var damage_packet = {
		"damage_types": {
			effect["damage_type"]: effect["damage_per_tick"] * effect["stack"]
		},
		"is_dot": true
	}
	enemy.take_damage(damage_packet)


func on_effect_apply(effect: Dictionary) -> void:
	match effect["type"]:
		"freeze":
			if !effect.has("original_speed"):
				effect["original_speed"] = enemy.enemy_data["enemy_move_speed"]
			enemy.enemy_data["enemy_move_speed"] *= (1.0 - effect.get("slow_ratio", 0.0))


func remove_status_effect(effect: Dictionary) -> void:
	on_effect_remove(effect)
	active_effects.erase(effect)


func on_effect_remove(effect: Dictionary) -> void:
	match effect["type"]:
		"freeze":
			if effect.has("original_speed"):
				enemy.enemy_data["enemy_move_speed"] = effect["original_speed"]


## 某一异常状态的层数
func get_effect_stack(effect_type: String) -> int:
	for effect in active_effects:
		if effect["type"] == effect_type:
			return effect.get("stack", 1)
	return 0


func has_effect(effect_type: String) -> bool:
	for effect in active_effects:
		if effect["type"] == effect_type:
			return true
	return false
