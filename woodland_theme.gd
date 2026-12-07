extends "res://model_parts.gd"

const Proportions = preload("res://runner_proportions.gd")

const FOREST_TRACK := Color("#438754")
const FOREST_INK := Color("#d2ebac")

var ranger: Node3D
var spellcaster: Node3D
var ranger_feet: Array[Node3D] = []
var spellcaster_feet: Array[Node3D] = []
var scenery: Node3D
var ink: StandardMaterial3D


func build(backdrop: Node3D) -> void:
	ink = paint(FOREST_INK, true)
	ranger = Node3D.new()
	spellcaster = Node3D.new()
	add_child(ranger)
	add_child(spellcaster)
	build_character(ranger, ranger_feet, false)
	build_character(spellcaster, spellcaster_feet, true)
	build_scenery(backdrop)


func build_character(character: Node3D, boots: Array[Node3D], royal: bool) -> void:
	var fabric := paint(Color("#8595b9") if royal else Color("#537b43"))
	var lining := paint(Color("#4d5275") if royal else Color("#354e35"))
	var trim := paint(Color("#dcb474") if royal else Color("#c68f57"))
	var skin := paint(Color("#c98b68") if royal else Color("#bc8161"))
	var hair := paint(Color("#c59a65") if royal else Color("#bd8d43"))
	var boot_leather := paint(Color("#423645") if royal else Color("#523a37"))
	var eyes := paint(Color("#242734") if royal else Color("#335a7b"))
	var eye_light := paint(Color("#e4d6c2"))

	var coat := taper(character, 0.21, 0.30, 0.51, Vector3(0, 0.53, 0), fabric)
	coat.scale.z = 0.78
	var hem := taper(character, 0.29, 0.30, 0.032, Vector3(0, 0.29, 0), trim)
	hem.scale.z = 0.78
	var belt := taper(character, 0.235, 0.245, 0.072, Vector3(0, 0.50, 0), lining)
	belt.scale.z = 0.82
	oval(character, Vector3(0.095, 0.066, 0.043), Vector3(0, 0.506, -0.212), trim)
	oval(character, Vector3(0.47, 0.20, 0.38), Vector3(0, 0.76, 0.01), lining)
	oval(character, Vector3(0.48, 0.51, 0.45), Vector3(0, 1.045, 0.032), hair)
	oval(character, Vector3(0.40, 0.42, 0.36), Vector3(0, 1.041, -0.062), skin)
	oval(character, Vector3(0.066, 0.078, 0.066), Vector3(0, 1.021, -0.236), skin)
	oval(character, Vector3(0.066, 0.014, 0.023), Vector3(0, 0.995, -0.234),
		paint(Color("#824b4b") if royal else Color("#7e5146")))
	for side in [-1, 1]:
		oval(character, Vector3(0.065, 0.031, 0.035), Vector3(side * 0.08, 1.074, -0.220), eye_light)
		oval(character, Vector3(0.032, 0.027, 0.022), Vector3(side * 0.08, 1.074, -0.236), eyes)
		oval(character, Vector3(0.089, 0.12, 0.10), Vector3(side * 0.169, 1.018, -0.11), skin)
		oval(character, Vector3(0.17, 0.37, 0.21), Vector3(side * 0.29, 0.64, 0.005), fabric)
		oval(character, Vector3(0.11, 0.15, 0.15), Vector3(side * 0.31, 0.45, -0.025), skin)
		var boot := Node3D.new()
		character.add_child(boot)
		boot.position.x = side * 0.128
		oval(boot, Vector3(0.17, 0.30, 0.19), Vector3(0, 0.207, 0), boot_leather)
		oval(boot, Vector3(0.19, 0.14, 0.29), Vector3(0, 0.075, -0.038), boot_leather)
		boots.append(boot)
	if royal:
		var silk := paint(Color("#cdc0cf"))
		var sapphire := paint(Color("#82abc8"), true)
		var cape := oval(character, Vector3(0.53, 0.57, 0.13), Vector3(0, 0.56, 0.19), lining)
		cape.rotation.x = 0.13
		oval(character, Vector3(0.28, 0.44, 0.087), Vector3(0, 0.545, -0.179), silk)
		oval(character, Vector3(0.39, 0.09, 0.34), Vector3(0, 1.213, -0.035), trim)
		oval(character, Vector3(0.075, 0.107, 0.066), Vector3(0, 1.235, -0.201), sapphire)
		oval(character, Vector3(0.35, 0.11, 0.25), Vector3(0.032, 1.167, -0.103), hair)
		for side in [-1, 1]:
			oval(character, Vector3(0.065, 0.13, 0.079),
				Vector3(side * 0.191, 1.0, -0.13), trim)
			oval(character, Vector3(0.075, 0.046, 0.035),
				Vector3(side * 0.149, 0.767, -0.179), sapphire)
		for link in range(5):
			var layer := float(link)
			var bead := oval(character, Vector3(0.17 - layer * 0.018, 0.16, 0.16 - layer * 0.013),
				Vector3(0.137 + sin(layer * 2.3) * 0.024, 1.0 - layer * 0.095, 0.18 + layer * 0.01), hair)
			bead.rotation.z = 0.31 * cos(layer * 2.3)
		var staff := Node3D.new()
		character.add_child(staff)
		staff.position = Vector3(0.38, 0.58, -0.013)
		staff.rotation.z = -0.19
		taper(staff, 0.021, 0.026, 0.97, Vector3.ZERO, boot_leather)
		oval(staff, Vector3.ONE * 0.155, Vector3(0, 0.51, 0), trim)
		oval(staff, Vector3.ONE * 0.106, Vector3(0, 0.568, 0), ink)
	else:
		build_ranger_gear(character, fabric, lining, hair, trim)
	Proportions.fit(character)


func build_ranger_gear(character: Node3D, fabric: Material, lining: Material,
		hair: Material, trim: Material) -> void:
	var leather := paint(Color("#654737"))
	var cloth_edge := paint(Color("#789354"))
	var hair_light := paint(Color("#dcb05e"))

	var hood := oval(character, Vector3(0.47, 0.39, 0.41), Vector3(0, 1.143, 0.122), lining)
	hood.rotation.x = -0.29
	var hood_tail := oval(character, Vector3(0.29, 0.28, 0.32),
		Vector3(0.018, 1.093, 0.256), fabric)
	hood_tail.rotation.x = 0.31
	oval(character, Vector3(0.40, 0.138, 0.29), Vector3(0, 1.245, 0.006), cloth_edge)
	var fringe := oval(character, Vector3(0.31, 0.105, 0.22),
		Vector3(-0.058, 1.187, -0.146), hair_light)
	fringe.rotation.z = -0.23
	for side in [-1, 1]:
		var lock := oval(character, Vector3(0.087, 0.21, 0.142),
			Vector3(side * 0.164, 1.120, -0.118), hair)
		lock.rotation.z = -side * 0.30
		oval(character, Vector3(0.154, 0.103, 0.187),
			Vector3(side * 0.293, 0.51, 0.003), leather)

	var mantle := oval(character, Vector3(0.53, 0.16, 0.34),
		Vector3(0.021, 0.773, 0.018), lining)
	mantle.rotation.z = -0.10
	oval(character, Vector3(0.082, 0.068, 0.042), Vector3(0.18, 0.757, -0.134), trim)
	for face in [-1, 1]:
		var strap := taper(character, 0.026, 0.026, 0.45,
			Vector3(0.025, 0.62, face * 0.205), leather)
		strap.rotation.z = face * -0.65

	var shield := Node3D.new()
	character.add_child(shield)
	shield.position = Vector3(0.055, 0.65, 0.266)
	shield.rotation_degrees = Vector3(-9.0, -14.0, 13.0)
	var shield_steel := paint(Color("#a9b7bd"))
	shield_steel.metallic = 0.34
	shield_steel.roughness = 0.37
	oval(shield, Vector3(0.57, 0.64, 0.14), Vector3.ZERO, shield_steel)
	oval(shield, Vector3(0.496, 0.558, 0.12), Vector3(0, 0, 0.041), leather)
	for side in [-1, 1]:
		var leaf := oval(shield, Vector3(0.102, 0.205, 0.020),
			Vector3(side * 0.045, 0.009, 0.103), cloth_edge)
		leaf.rotation.z = -side * 0.58
		oval(shield, Vector3.ONE * 0.039, Vector3(side * 0.174, 0.109, 0.093), trim)
	var stem := taper(shield, 0.009, 0.012, 0.19, Vector3(0, -0.047, 0.119), trim)
	stem.rotation.z = -0.11

	var sword := Node3D.new()
	character.add_child(sword)
	sword.position = Vector3(-0.38, 0.37, -0.05)
	sword.rotation.z = 0.49
	var blade := taper(sword, 0.006, 0.055, 0.59, Vector3(0, 0.48, 0), shield_steel)
	blade.scale.z = 0.40
	var fuller := taper(sword, 0.005, 0.021, 0.42, Vector3(0, 0.427, -0.013), ink)
	fuller.scale.z = 0.3
	oval(sword, Vector3(0.214, 0.041, 0.066), Vector3(0, 0.154, 0), trim)
	taper(sword, 0.027, 0.03, 0.16, Vector3(0, 0.058, 0), lining)
	oval(sword, Vector3.ONE * 0.076, Vector3(0, -0.035, 0), trim)

func build_scenery(backdrop: Node3D) -> void:
	scenery = Node3D.new()
	backdrop.add_child(scenery)
	var moon := paint(Color("#ceddb6"), true)
	oval(scenery, Vector3.ONE * 25.0, Vector3(28, 18, -92), moon)
	var ground := paint(Color("#253d41"))
	oval(scenery, Vector3(59, 14, 48), Vector3(22, -20, -63), ground)
	oval(scenery, Vector3(61, 22, 51), Vector3(-32, -23, -88), ground)
	var tree := paint(Color("#344c46"))
	var bark := paint(Color("#5f4d47"))
	var random := RandomNumberGenerator.new()
	random.seed = 6702
	for index in range(27):
		var position := Vector3(random.randf_range(-41, 47), -14.5, random.randf_range(-83, -47))
		var height := random.randf_range(3.8, 10.3)
		taper(scenery, 0.18, 0.32, height * 0.82, position + Vector3.UP * height * 0.37, bark)
		for layer in range(3):
			var tier := height * (0.37 + layer * 0.22)
			taper(scenery, 0.035, height * (0.25 - 0.056 * layer), height * 0.44,
				position + Vector3.UP * tier, tree)
	for index in range(18):
		var point := Vector3(random.randf_range(-44, 48), random.randf_range(-8, 16),
			random.randf_range(-115, -22))
		oval(scenery, Vector3.ONE * random.randf_range(0.12, 0.23), point, ink)


func show_character(active: bool, royal: bool) -> void:
	visible = active
	scenery.visible = active
	ranger.visible = not royal
	spellcaster.visible = royal


func animate(stride: float) -> void:
	Proportions.stride_pair(ranger_feet, stride)
	Proportions.stride_pair(spellcaster_feet, stride)
