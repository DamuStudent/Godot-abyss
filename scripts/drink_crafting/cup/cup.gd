class_name Cup
extends Node2D
## 杯子场景的根节点：把「杯子视觉」和「杯内模拟」捆成一个可复用的整体。
##
## 移动杯子只需要改本节点的 position：轮廓、杯壁法线、粒子全部活在本节点的局部空间里，
## 整体刚性平移即可，不需要逐帧更新坐标，也不需要重算任何法线。
## 以后若要「晃动/惯性」，把本节点的局部加速度当伪力喂给 Particles；
## 若要「倾斜杯身」，则局部重力方向也要跟着转（目前没做）。

## 杯内视觉（半透明杯腔）：画在液体之下，会被粒子盖住
@onready var inside_view: CupInsideView = $CupInsideView
## 杯壁视觉（杯壁描边）：画在液体之上，用来遮住粒子
@onready var wall_view: CupWallView = $CupWallView
## 杯内模拟（粒子 / 渲染 / 搅拌勺）
@onready var sim: CupSimulation = $Sim

## 当前杯子定义
var cup_data: CupResource

## 换杯：按 CupResource 的轮廓重设杯内碰撞，并把两层视觉对齐到同一套局部坐标
func setup(res: CupResource) -> void:
	cup_data = res
	if res == null:
		return
	# 先让模拟算出轮廓包围盒，两层视觉再照抄，避免两边各算一次（现在就是靠这个消掉手填偏移的）
	sim.reset(res)
	# 杯内图左上角对齐杯子局部原点；杯壁图再按 cup_wall_offset 左移 / 上移
	inside_view.position = sim.bounds.position
	wall_view.position = sim.bounds.position
	inside_view.set_cup_sprite(res.cup_inside_sprite)
	wall_view.set_cup_sprite(res.cup_wall_sprite, res.cup_wall_offset)

## 加入液体材料实例（流体表现交给杯内模拟，业务数据由 BrewingSystem 管）
func add_liquid(inst: MaterialInstance) -> void:
	sim.add_liquid(inst)

## 加入固体材料实例
func add_solid(inst: MaterialInstance) -> void:
	sim.add_solid(inst)
