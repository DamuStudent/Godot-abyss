extends Node2D
## sprite精灵图只受了2倍scale

@onready var 头: Sprite2D = $头/头
@onready var 左臂1: Sprite2D = $左臂/左臂1
@onready var 左臂2: Sprite2D = $左手/左臂2
@onready var 右臂1: Sprite2D = $右臂/右臂1
@onready var 右臂2: Sprite2D = $右手/右臂2
@onready var 左腿: Sprite2D = $左腿/左腿
@onready var 右腿: Sprite2D = $右腿/右腿
@onready var 身体: Sprite2D = $身体/身体

@onready var 头盔容器: Node2D = $头/头盔容器
@onready var 左臂1容器: Node2D = $左臂/左臂1容器
@onready var 左臂2容器: Node2D = $左手/左臂2容器
@onready var 右臂1容器: Node2D = $右臂/右臂1容器
@onready var 右臂2容器: Node2D = $右手/右臂2容器
@onready var 左腿容器: Node2D = $左腿/左腿容器
@onready var 右腿容器: Node2D = $右腿/右腿容器
@onready var 身体容器: Node2D = $身体/身体容器


const SCALE := 4

func _ready() -> void:
	add_helmet(PlayerManager.player_helmet_id)
	add_chest(PlayerManager.player_chest_id)
	add_leg(PlayerManager.player_leg_id)



func add_helmet(helmet_id:int):
	#print(helmet_id)
	for child in 头盔容器.get_children():
		child.queue_free()
		
	if helmet_id == -1:
		头.visible = true
		return
		
	ArmorManager.equip_armor("helmet",helmet_id)
	var resource = ArmorManager.helmet_resource
	if resource == null:
		printerr("player布娃娃实例报错：未正确加载头盔资源")
		return
		
	if resource.sprite_frames_head:
		var anim := AnimatedSprite2D.new()
		anim.sprite_frames = resource.sprite_frames_head
		
		anim.offset = resource.head_offset
		anim.rotation_degrees = resource.head_rotation_degrees
		anim.scale = resource.scale / SCALE
		anim.play("anim_1") 			# 或 play()，如果默认动画就叫 default
			
		头盔容器.add_child(anim)
	elif resource.equip_texture_head:
		var sprite := Sprite2D.new()
		sprite.texture = resource.equip_texture_head

		sprite.offset = resource.head_offset
		sprite.rotation_degrees = resource.head_rotation_degrees
		sprite.scale = resource.scale / SCALE

		头盔容器.add_child(sprite)
		
	
	if resource.should_hide:
		头.visible = false
	else:
		头.visible = true
		

func add_chest(chest_id:int):
	# 清空所有胸甲节点
	for child in 身体容器.get_children():
		child.queue_free()
	for child in 左臂1容器.get_children():
		child.queue_free()
	for child in 左臂2容器.get_children():
		child.queue_free()
	for child in 右臂1容器.get_children():
		child.queue_free()
	for child in 右臂2容器.get_children():
		child.queue_free()

	if chest_id == -1:
		身体.visible = true
		左臂1.visible = true
		左臂2.visible = true
		右臂1.visible = true
		右臂2.visible = true
		return

	ArmorManager.equip_armor("chest", chest_id)

	var resource:ChestResource = ArmorManager.chest_resource
	if resource == null:
		printerr("player布娃娃实例报错：未正确加载胸甲资源")
		return

	_add_armor_part(
		身体容器,
		resource.sprite_frames_body,
		resource.equip_texture_body,
		resource.body_offset,
		0,
		resource.scale
	)

	_add_armor_part(
		左臂1容器,
		resource.sprite_frames_left_arm_1,
		resource.equip_texture_left_arm_1,
		resource.leftarm_1_offset,
		resource.leftarm_1_rotation_degress,
		resource.scale
	)

	_add_armor_part(
		左臂2容器,
		resource.sprite_frames_left_arm_2,
		resource.equip_texture_left_arm_2,
		resource.leftarm_2_offset,
		resource.leftarm_2_rotation_degress,
		resource.scale
	)

	_add_armor_part(
		右臂1容器,
		resource.sprite_frames_right_arm_1,
		resource.equip_texture_right_arm_1,
		resource.rightarm_1_offset,
		resource.rightarm_1_rotation_degress,
		resource.scale
	)

	_add_armor_part(
		右臂2容器,
		resource.sprite_frames_right_arm_2,
		resource.equip_texture_right_arm_2,
		resource.rightarm_2_offset,
		resource.rightarm_2_rotation_degress,
		resource.scale
	)

	if resource.should_hide:
		身体.visible = false
		左臂1.visible = false
		左臂2.visible = false
		右臂1.visible = false
		右臂2.visible = false


func add_leg(leg_id:int):
# 清空所有护腿节点
	for child in 左腿容器.get_children():
		child.queue_free()
	for child in 右腿容器.get_children():
		child.queue_free()

	if leg_id == -1:
		左腿.visible = true
		右腿.visible = true
		return

	ArmorManager.equip_armor("leg", leg_id)

	var resource:LegResource = ArmorManager.leg_resource
	if resource == null:
		printerr("player布娃娃实例报错：未正确加载护腿资源")
		return

	_add_armor_part(
		左腿容器,
		resource.sprite_frames_left_leg,
		resource.equip_texture_left_leg,
		resource.left_leg_offset,
		resource.left_leg_rotation_degress,
		resource.scale
	)

	_add_armor_part(
		右腿容器,
		resource.sprite_frames_right_leg,
		resource.equip_texture_right_leg,
		resource.right_leg_offset,
		resource.right_leg_rotation_degress,
		resource.scale
	)

	if resource.should_hide:
		左腿.visible = false
		右腿.visible = false

## 辅助方法
func _add_armor_part(container: Node,sprite_frames: SpriteFrames,texture: Texture2D,offset: Vector2,rotation: float,scale: Vector2):
	for child in container.get_children():
		child.queue_free()

	if sprite_frames:
		var anim := AnimatedSprite2D.new()
		anim.sprite_frames = sprite_frames
		anim.offset = offset
		anim.rotation_degrees = rotation
		anim.scale = scale / SCALE
		anim.play("anim_1")
		container.add_child(anim)

	elif texture:
		var sprite := Sprite2D.new()
		sprite.texture = texture
		sprite.offset = offset
		sprite.rotation_degrees = rotation
		sprite.scale = scale / SCALE
		container.add_child(sprite)
