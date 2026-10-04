extends Control

@onready var main_background: Node2D = $MainBackground

func _ready() -> void:
	main_background.spawn_player()
