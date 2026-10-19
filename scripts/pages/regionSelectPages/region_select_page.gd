extends Control

signal enter_region(
	final_pr: Dictionary,
	big_region_id: String,
	region_id: String,
	gathering_data: GatheringData
)

@onready var region_detail: Control = $RegionDetail

func _ready() -> void:
	region_detail.enter_region.connect(_on_region_detail_enter_region)

func _on_region_detail_enter_region(final_pr: Dictionary,big_region_id: String,region_id: String,gathering_data:GatheringData) -> void:
	enter_region.emit(final_pr,big_region_id,region_id,gathering_data)
