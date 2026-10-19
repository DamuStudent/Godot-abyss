extends Node

## 主页中抽屉方法
func change_scene(scene_path: String):
	get_tree().change_scene_to_file(
		scene_path
	)


## 前往小区域方法
func goto_region(pr:Dictionary,big_region_id:String,region_id:String,gathering_data:GatheringData):
	var resource_path:String = ""
	var region_template = load("res://scenes/region/region_template.tscn")
	match big_region_id:
		"01":
			resource_path = "res://resources/region/RotgrassPlains/region_%s.tres" % region_id
			get_tree().change_scene_to_file("res://scenes/region/region_scenes.tscn")
			await get_tree().scene_changed
			var region = region_template.instantiate()
			region.big_region_id = "01"
			region.region_id = region_id
			region.pr = pr
			region.gathering_data = gathering_data
			var region_scenes = get_tree().current_scene
			region_scenes.add_child(region)
	
	
	
## 前往主页方法
func goto_main():
	get_tree().change_scene_to_file(
		"res://scenes/pages/main/main.tscn"
	)
