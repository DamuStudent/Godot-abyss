extends Control
## 背包页面脚本

enum InventoryPage{
	WEAPON,			# 武器
	ARMOR,			# 防具
	ACCESSORY,		# 饰品
	MATERIAL,		# 材料
	OTHER			# 其他
}

const NORMAL_Y := 0.0
const SELECT_Y := 10.0
const TWEEN_TIME := 0.15

const ACID_UP_Y := 35.0
const ACID_DOWN_Y := 1000.0
const ACID_TIME := 1.0


@onready var texture_button_1: TextureButton = $TopBar/Buttons/Control/TextureButton1
@onready var texture_button_2: TextureButton = $TopBar/Buttons/Control2/TextureButton1
@onready var texture_button_3: TextureButton = $TopBar/Buttons/Control3/TextureButton1
@onready var texture_button_4: TextureButton = $TopBar/Buttons/Control4/TextureButton1
@onready var texture_button_5: TextureButton = $TopBar/Buttons/Control5/TextureButton1

@onready var page_container: Control = $Pages/Content
@onready var acid_transition: Control = $Pages/AcidTransition
@onready var animated_001: AnimatedSprite2D = $Pages/AnimatedSprite2D			# 胃壁痉挛


## 页面导入
var weapon_page = preload("res://scenes/pages/inventory_pages/WeaponPage.tscn")
var armor_page = preload("res://scenes/pages/inventory_pages/ArmorPage.tscn")


var page_buttons:Array[TextureButton]

var current_page_id:int = InventoryPage.WEAPON
var current_page:Control = null

var is_changing_page:bool = false



func _ready() -> void:

	page_buttons = [
		texture_button_1,
		texture_button_2,
		texture_button_3,
		texture_button_4,
		texture_button_5
	]


	texture_button_1.pressed.connect(_on_page_button_pressed.bind(0))
	texture_button_2.pressed.connect(_on_page_button_pressed.bind(1))
	texture_button_3.pressed.connect(_on_page_button_pressed.bind(2))
	texture_button_4.pressed.connect(_on_page_button_pressed.bind(3))
	texture_button_5.pressed.connect(_on_page_button_pressed.bind(4))

	# 当前选中按钮的位置初始化
	page_buttons[current_page_id].position.y = SELECT_Y

	# 加载当前页面
	load_page(InventoryPage.WEAPON)



## 点击页面按钮
func _on_page_button_pressed(page_id:int):
	for dialog in get_tree().get_nodes_in_group("dialog_1"):			# 删上一个被打开的对话窗口
		dialog.queue_free()

	if is_changing_page:
		return
	if current_page_id == page_id:
		return

	# 按钮动画
	switch_button(page_id)

	# 页面切换动画 + 页面切换逻辑
	await change_page(page_id)



## 页面切换动画 + 页面切换逻辑
func change_page(page_id:int):

	is_changing_page = true
	animated_001.play("default")
	# 胃酸上涨
	await acid_up()

	# 删除旧页面
	if current_page:
		current_page.queue_free()
		current_page = null


	# 加载新页面
	load_page(page_id)

	# 液体淹没后的停顿
	await get_tree().create_timer(0.25).timeout
	
	
	# 胃酸下降
	await acid_down()
	current_page_id = page_id
	is_changing_page = false
	animated_001.pause()


## 加载页面

func load_page(page_id:int):

	match page_id:

		InventoryPage.WEAPON:
			current_page = weapon_page.instantiate()

		InventoryPage.ARMOR:
			current_page = armor_page.instantiate()

		InventoryPage.ACCESSORY:
			pass
			
		InventoryPage.MATERIAL:
			pass

		InventoryPage.OTHER:
			pass


	if current_page:
		page_container.add_child(current_page)



## 胃酸上涨
func acid_up():

	var tween=create_tween()

	tween.set_trans(Tween.TRANS_QUAD)
	tween.set_ease(Tween.EASE_IN)

	tween.tween_property(
		acid_transition,
		"position:y",
		ACID_UP_Y,
		ACID_TIME
	)

	await tween.finished



## 胃酸下降
func acid_down():

	var tween=create_tween()

	tween.set_trans(Tween.TRANS_QUAD)
	tween.set_ease(Tween.EASE_IN)

	tween.tween_property(
		acid_transition,
		"position:y",
		ACID_DOWN_Y,
		ACID_TIME
	)

	await tween.finished



## 顶部按钮动画
func switch_button(page_id:int):
	# 当前按钮收回
	create_tween()\
	.set_trans(Tween.TRANS_BACK)\
	.set_ease(Tween.EASE_OUT)\
	.tween_property(
		page_buttons[current_page_id],
		"position:y",
		NORMAL_Y,
		TWEEN_TIME
	)

	# 新按钮伸出
	create_tween()\
	.set_trans(Tween.TRANS_BACK)\
	.set_ease(Tween.EASE_OUT)\
	.tween_property(
		page_buttons[page_id],
		"position:y",
		SELECT_Y,
		TWEEN_TIME
	)



## 返回主界面
func _on_back_to_main_pressed() -> void:
	SceneManager.goto_main()
