extends "res://model_parts.gd"

const Proportions = preload("res://runner_proportions.gd")
const TRACK := Color("#63a342")
const INK := Color("#aef79c")
const FORMS := ["Ben 10", "XLR8", "Alien X"]

var forms: Array[Node3D] = []
var feet: Array[Array] = []
var scenery: Node3D


func build(backdrop: Node3D) -> void:
	for index in range(FORMS.size()):
		var model := Node3D.new()
		add_child(model)
		forms.append(model)
		var boots: Array[Node3D] = []
		build_form(model, boots, index)
		feet.append(boots)
	build_scenery(backdrop)


func build_form(model: Node3D, boots: Array[Node3D], form: int) -> void:
	var deep := paint(Color("#202936"))
	var mint := paint(INK, true)
	var silver := paint(Color("#e6fafa"), true)
	var blue := paint(Color("#42c5df"), true)
	var armor := paint(Color("#354b64"))
	var green := paint(Color("#73a35e"))
	var skin := paint(Color("#c58e69"))
	var hair := paint(Color("#4f352b"))
	var dark_star := ShaderMaterial.new()
	dark_star.shader = preload("res://star_skin.gdshader")

	var suit: Material = green if form == 0 else armor
	if form == 2:
		suit = dark_star
	oval(model, Vector3(0.46, 0.57, 0.34), Vector3(0, 0.595, 0), suit)
	oval(model, Vector3(0.35, 0.17, 0.31), Vector3(0, 0.405, 0), deep if form < 2 else suit)
	for side in [-1, 1]:
		oval(model, Vector3(0.16, 0.32, 0.16), Vector3(side * 0.245, 0.688, 0), suit)
		oval(model, Vector3(0.133, 0.24, 0.146), Vector3(side * 0.293, 0.49, 0), suit if form > 0 else skin)
		oval(model, Vector3(0.112, 0.11, 0.12), Vector3(side * 0.302, 0.384, -0.018),
			suit if form > 0 else skin)
		var boot := Node3D.new()
		model.add_child(boot)
		boot.position.x = side * 0.124
		oval(boot, Vector3(0.15, 0.38, 0.15), Vector3(0, 0.24, 0), deep if form != 2 else suit)
		oval(boot, Vector3(0.16, 0.16, 0.245), Vector3(0, 0.087, -0.025), deep)
		if form == 1:
			oval(boot, Vector3(0.125, 0.055, 0.235), Vector3(0, 0.037, -0.029), blue)
		boots.append(boot)

	match form:
		0:
			oval(model, Vector3(0.39, 0.46, 0.36), Vector3(0, 1.058, 0.013), hair)
			oval(model, Vector3(0.35, 0.36, 0.31), Vector3(0, 1.036, -0.07), skin)
			var fringe := oval(model, Vector3(0.32, 0.13, 0.22), Vector3(0.018, 1.184, -0.123), hair)
			fringe.rotation.z = 0.25
			oval(model, Vector3(0.047, 0.063, 0.060), Vector3(0, 1.025, -0.221), skin)
			for side in [-1, 1]:
				oval(model, Vector3(0.048, 0.028, 0.027), Vector3(side * 0.071, 1.058, -0.21), deep)
			oval(model, Vector3(0.14, 0.12, 0.14), Vector3(-0.305, 0.435, 0.023), deep)
			oval(model, Vector3(0.083, 0.086, 0.036), Vector3(-0.31, 0.441, -0.072), mint)
		1:
			oval(model, Vector3(0.396, 0.30, 0.54), Vector3(0, 1.015, -0.012), armor)
			oval(model, Vector3(0.332, 0.129, 0.34), Vector3(0, 1.013, -0.196), deep)
			oval(model, Vector3(0.305, 0.048, 0.32), Vector3(0, 1.031, -0.232), blue)
			var crest := oval(model, Vector3(0.118, 0.18, 0.40), Vector3(0, 1.17, 0.109), armor)
			crest.rotation.x = 0.40
			var tail := taper(model, 0.016, 0.076, 0.63, Vector3(0, 0.423, 0.302), armor)
			tail.rotation.x = -1.24
		2:
			oval(model, Vector3(0.33, 0.45, 0.30), Vector3(0, 1.071, -0.021), dark_star)
			for side in [-1, 1]:
				oval(model, Vector3(0.069, 0.037, 0.037),
					Vector3(side * 0.079, 1.064, -0.164), silver)
				var prong := taper(model, 0.005, 0.052, 0.18,
					Vector3(side * 0.104, 1.298, 0.004), dark_star)
				prong.rotation.z = -side * 0.24
			oval(model, Vector3(0.083, 0.083, 0.045), Vector3(0, 0.701, -0.174), silver)
	Proportions.fit(model)


func build_scenery(backdrop: Node3D) -> void:
	scenery = Node3D.new()
	backdrop.add_child(scenery)
	var bulkhead := paint(Color("#33485a"))
	var glass := paint(Color("#7ac99c"), true)
	var moon := paint(Color("#84a477"))
	oval(scenery, Vector3(24, 24, 24), Vector3(24, 13, -92), moon)
	for tower in range(7):
		var site := Vector3(10.0 + 5.3 * tower, -13.0, -38.0 - float(tower % 3) * 8.0)
		var height := 4.5 + float((3 * tower) % 7)
		taper(scenery, 1.65, 2.1, height, site + Vector3.UP * height * 0.5, bulkhead)
		taper(scenery, 1.24, 1.58, 1.3, site + Vector3.UP * (height + 0.65), bulkhead)
		taper(scenery, 1.64, 1.67, 0.18, site + Vector3.UP * (height - 0.65), glass)
		for beacon in range(3):
			oval(scenery, Vector3.ONE * 0.29, site + Vector3(0, 1.1 + beacon * 1.10, 1.94), glass)


func set_form(active: bool, selected: int) -> void:
	visible = active
	scenery.visible = active
	for index in range(forms.size()):
		forms[index].visible = index == selected


func animate(stride: float, selected: int) -> void:
	Proportions.stride_pair(feet[selected], stride)
