extends "res://model_parts.gd"

const Proportions = preload("res://runner_proportions.gd")
const TRACK := Color("#ba854b")
const INK := Color("#ffdfad")
const NAMES := ["Aladdin", "Hercules", "Milo Thatch"]
const CODES := ["I_LOVE_ALADDIN", "I_LOVE_HERCULES", "I_LOVE_MILO_THATCH"]

var models: Array[Node3D] = []
var feet: Array[Array] = []
var scenery: Node3D


func build(backdrop: Node3D) -> void:
	for index in range(NAMES.size()):
		var model := Node3D.new()
		add_child(model)
		models.append(model)
		var boots: Array[Node3D] = []
		build_character(model, boots, index)
		feet.append(boots)
	build_scenery(backdrop)


func build_character(model: Node3D, boots: Array[Node3D], index: int) -> void:
	var skin := paint([Color("#bd8258"), Color("#d69d77"), Color("#dfa784")][index])
	var hair := paint([Color("#30262a"), Color("#a55a31"), Color("#5b4636")][index])
	var fabric := paint([Color("#65416c"), Color("#815039"), Color("#6c7b65")][index])
	var trousers := paint([Color("#d1be9a"), Color("#443842"), Color("#93806a")][index])
	var leather := paint(Color("#513b31"))
	var bronze := paint(Color("#c69251"))
	bronze.metallic = 0.26
	var eyes := paint(Color("#273443"))
	var light_eye := paint(Color("#e4dac4"))
	var broad := 1.10 if index == 1 else 1.0
	oval(model, Vector3(0.43 * broad, 0.53, 0.33), Vector3(0, 0.586, 0), fabric)
	oval(model, Vector3(0.39, 0.44, 0.373), Vector3(0, 1.062, 0.021), hair)
	oval(model, Vector3(0.343, 0.39, 0.31), Vector3(0, 1.033, -0.065), skin)
	oval(model, Vector3(0.06, 0.075, 0.055), Vector3(0, 1.011, -0.217), skin)
	oval(model, Vector3(0.051, 0.014, 0.023), Vector3(0, 0.98, -0.207), leather)
	var belt := taper(model, 0.193, 0.201, 0.058, Vector3(0, 0.443, 0), leather)
	belt.scale.z = 0.82
	oval(model, Vector3(0.081, 0.062, 0.034), Vector3(0, 0.442, -0.164), bronze)
	for side in [-1, 1]:
		oval(model, Vector3(0.058, 0.029, 0.026), Vector3(side * 0.064, 1.055, -0.205), light_eye)
		oval(model, Vector3(0.027, 0.027, 0.019), Vector3(side * 0.064, 1.055, -0.219), eyes)
		oval(model, Vector3(0.069, 0.095, 0.085), Vector3(side * 0.169, 1.024, -0.035), skin)
		oval(model, Vector3(0.143, 0.35, 0.17), Vector3(side * 0.248 * broad, 0.625, 0), fabric)
		oval(model, Vector3(0.112, 0.215, 0.13), Vector3(side * 0.269 * broad, 0.477, -0.015), skin)
		var boot := Node3D.new()
		model.add_child(boot)
		boot.position.x = side * 0.12
		oval(boot, Vector3(0.154, 0.37, 0.176), Vector3(0, 0.227, 0), trousers)
		oval(boot, Vector3(0.167, 0.123, 0.261), Vector3(0, 0.065, -0.044), leather)
		boots.append(boot)

	match index:
		0:
			var sash := taper(model, 0.205, 0.211, 0.088, Vector3(0, 0.485, 0), paint(Color("#a44e46")))
			sash.scale.z = 0.82
			var shirt := oval(model, Vector3(0.216, 0.34, 0.176),
				Vector3(0, 0.64, -0.111), paint(Color("#e1c4a0")))
			shirt.rotation.z = -0.13
			var cap := taper(model, 0.075, 0.103, 0.107, Vector3(-0.033, 1.247, 0.051),
				paint(Color("#a0494b")))
			cap.rotation.z = 0.22
			var fringe := oval(model, Vector3(0.273, 0.12, 0.20), Vector3(0.003, 1.167, -0.128), hair)
			fringe.rotation.z = -0.23
		1:
			var crest := oval(model, Vector3(0.30, 0.13, 0.29), Vector3(-0.047, 1.235, -0.05), hair)
			crest.rotation.z = 0.26
			var cape := oval(model, Vector3(0.50, 0.64, 0.11), Vector3(0, 0.536, 0.194),
				paint(Color("#526e8f")))
			cape.rotation.x = 0.19
			for side in [-1, 1]:
				oval(model, Vector3(0.168, 0.111, 0.212),
					Vector3(side * 0.214, 0.741, 0), bronze)
				oval(model, Vector3(0.104, 0.12, 0.133),
					Vector3(side * 0.27, 0.504, -0.011), bronze)
		2:
			var fringe := oval(model, Vector3(0.308, 0.134, 0.17),
				Vector3(-0.047, 1.194, -0.104), hair)
			fringe.rotation.z = 0.18
			var frame := TorusMesh.new()
			frame.inner_radius = 0.053
			frame.outer_radius = 0.062
			frame.ring_segments = 8
			frame.rings = 32
			for side in [-1, 1]:
				var lens_rim := place(model, frame, Vector3(side * 0.063, 1.05, -0.228), leather)
				lens_rim.rotation.x = PI * 0.5
			var bridge := taper(model, 0.006, 0.006, 0.039, Vector3(0, 1.05, -0.227), leather)
			bridge.rotation.z = PI * 0.5
			var satchel := oval(model, Vector3(0.244, 0.27, 0.19),
				Vector3(0.15, 0.52, 0.172), leather)
			satchel.rotation.z = -0.28
			oval(model, Vector3(0.17, 0.136, 0.10), Vector3(0.149, 0.565, 0.253), bronze)
	Proportions.fit(model)


func build_scenery(backdrop: Node3D) -> void:
	scenery = Node3D.new()
	backdrop.add_child(scenery)
	var sandstone := paint(Color("#a78362"))
	var roof := paint(Color("#c2a079"))
	var lamps := paint(Color("#ffcd7f"), true)
	var moon := paint(Color("#edd4ad"), true)
	oval(scenery, Vector3.ONE * 23.0, Vector3(27, 15, -93), moon)
	oval(scenery, Vector3(53, 11, 27), Vector3(24, -20, -49), sandstone)
	for index in range(6):
		var height := 5.0 + float(index % 3) * 2.5
		var at := Vector3(8.0 + 5.6 * index, -14.2, -45.0 - float(index % 2) * 5.0)
		taper(scenery, 0.56, 0.80, height, at + Vector3.UP * height * 0.5, sandstone)
		taper(scenery, 1.18, 1.18, 0.55, at + Vector3.UP * (height + 0.15), roof)
		oval(scenery, Vector3(0.48, 0.76, 0.48), at + Vector3.UP * (height + 0.47), lamps)


func show_character(active: bool, selected: int) -> void:
	visible = active
	scenery.visible = active
	for index in range(models.size()):
		models[index].visible = index == selected


func animate(stride: float, selected: int) -> void:
	Proportions.stride_pair(feet[selected], stride)
