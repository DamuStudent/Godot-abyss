extends Camera2D
## 玩家死亡后，目标失效，相机会停留在最后的位置；
## 玩家重生后，再调用 follow() 绑定新玩家。


var target: Node2D

func _process(_delta: float) -> void:
	if is_instance_valid(target):
		global_position = target.global_position

func follow(node: Node2D) -> void:
	target = node
