extends "res://model_parts.gd"

const TRACK := Color("#c56091")
const INK := Color("#ffd8eb")
const COMET_BUNNY := 2
const NAMES := ["Moogie", "Velvet Moogie", "Comet Puff"]

var models: Array[Node3D] = []
var scenery: Node3D


func build(backdrop: Node3D) -> void:
	for variety in range(NAMES.size()):
		var model := Node3D.new()
		add_child(model)
		models.append(model)
		if variety == COMET_BUNNY:
			build_comet_bunny(model)
		else:
			build_monster(model, variety == 1)
	scenery = Node3D.new()
	backdrop.add_child(scenery)
	var dusk := paint(Color("#765285"))
	var berry := paint(Color("#bd678b"))
	var glow := paint(Color("#fcbac8"), true)
	oval(scenery, Vector3.ONE * 24.0, Vector3(28, 16, -92), glow)
	oval(scenery, Vector3(52, 14, 43), Vector3(24, -19, -64), dusk)
	for index in range(11):
		var point := Vector3(6.0 + index * 3.5, -11.5, -50.0 - (index % 4) * 5.0)
		var stalk := oval(scenery, Vector3(1.7, 5.4 + (index % 3) * 1.9, 1.8), point, berry)
		stalk.rotation.z = sin(float(index)) * 0.45
		oval(scenery, Vector3.ONE * 0.45, point + Vector3.UP * (2.6 + index % 3), glow)


func build_monster(model: Node3D, velvet: bool) -> void:
	var plush := paint(Color("#d96c9d") if velvet else Color("#ec8aab"))
	var ear := paint(Color("#bd5083") if velvet else Color("#cc608a"))
	var cream := paint(Color("#f5ceba"))
	var dark := paint(Color("#432a4a"))
	var highlight := paint(Color("#ffeff6"), true)
	var rose_gold := paint(Color("#dba582"))
	rose_gold.metallic = 0.32
	rose_gold.roughness = 0.34
	var gem := paint(Color("#dfadff") if velvet else Color("#fbebaf"), true)
	oval(model, Vector3(0.93, 1.12, 0.73), Vector3(0, 0.62, 0), plush)
	oval(model, Vector3(0.63, 0.58, 0.24), Vector3(0, 0.46, -0.268), cream)
	for side in [-1, 1]:
		var floppy := oval(model, Vector3(0.19, 0.53, 0.20),
			Vector3(side * 0.425, 0.757, 0.014), plush)
		floppy.rotation.z = side * 0.62
		var inner := oval(model, Vector3(0.09, 0.34, 0.091),
			Vector3(side * 0.459, 0.738, -0.07), ear)
		inner.rotation.z = side * 0.62
		oval(model, Vector3(0.116, 0.132, 0.066), Vector3(side * 0.181, 0.876, -0.292), dark)
		oval(model, Vector3.ONE * 0.037, Vector3(side * 0.181 - 0.011, 0.901, -0.324), highlight)
		oval(model, Vector3(0.22, 0.16, 0.26), Vector3(side * 0.249, 0.102, -0.014), ear)
		oval(model, Vector3(0.056, 0.062, 0.033),
			Vector3(side * 0.162, 0.603, -0.368), rose_gold)
		var smile_edge := oval(model, Vector3(0.034, 0.013, 0.015),
			Vector3(side * 0.022, 0.744, -0.364), dark)
		smile_edge.rotation.z = side * 0.48
	oval(model, Vector3(0.031, 0.013, 0.015), Vector3(0, 0.739, -0.367), dark)
	oval(model, Vector3(0.134, 0.133, 0.056), Vector3(0, 0.589, -0.393), rose_gold)
	oval(model, Vector3(0.086, 0.091, 0.041), Vector3(0, 0.593, -0.426), gem)
	var tail := oval(model, Vector3(0.25, 0.28, 0.32), Vector3(0, 0.355, 0.342), ear)
	tail.rotation.x = -0.52


func build_comet_bunny(model: Node3D) -> void:
	var plush := paint(Color("#f48fb4"))
	var boots := paint(Color("#c72647"))
	var muzzle := paint(Color("#ffd9df"))
	var ink := paint(Color("#422446"))
	var freckles := paint(Color("#fff1bb"), true)
	oval(model, Vector3(1.02, 0.98, 0.85), Vector3(0, 0.61, 0), plush)
	oval(model, Vector3(0.41, 0.26, 0.18), Vector3(0, 0.51, -0.376), muzzle)
	oval(model, Vector3(0.095, 0.032, 0.035), Vector3(0, 0.51, -0.464), ink)
	for side in [-1, 1]:
		oval(model, Vector3(0.086, 0.086, 0.05), Vector3(side * 0.17, 0.72, -0.388), ink)
		oval(model, Vector3(0.25, 0.17, 0.32), Vector3(side * 0.22, 0.10, -0.055), boots)
	for index in range(3):
		oval(model, Vector3.ONE * 0.053, Vector3(0.13 + index * 0.079, 0.88 - index * 0.063, 0.33), freckles)
	oval(model, Vector3(0.22, 0.23, 0.26), Vector3(0.0, 0.37, 0.40), plush)


func show_monster(active: bool, selected: int) -> void:
	visible = active
	scenery.visible = active
	for index in range(models.size()):
		models[index].visible = index == selected


func animate(stride: float, grounded: bool) -> void:
	var squash := absf(stride) * 0.065 if grounded else -0.073
	scale = Vector3(1.0 + squash * 0.69, 1.0 - squash, 1.0 + squash * 0.69)
