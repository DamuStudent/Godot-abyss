extends Control

const SELF_ID := "01"

var regions_id:Array[String] = [
	"001"
]

## 这个按钮应通过mark2d节点动态生成在地图上
## 我想着有一个小区域id数组
## 然后里面的每一个id对应一个真实存在的mark2d节点
## 然后随机一个id，然后根据它对应的mark2d节点的坐标生成红圈按钮，并传入id参数
@onready var button: Control = $RegionPointButton

## 详情页弹窗
@onready var region_detail: Control = $"../../RegionDetail"

func _ready() -> void:
	## 临时
	button.region_clicked.connect(_on_region_clicked)
	button.init(regions_id[0])
	
	region_detail.visible = false
	

func _on_region_clicked(region_id)->void:
	region_detail.visible = true
	region_detail.region_id = region_id
	region_detail.big_region_id = SELF_ID
	region_detail.open_page()
