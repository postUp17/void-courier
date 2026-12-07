extends Node3D

const BOOST_PAD := 0
const SPRING := 1
const GRIP := 2
const AIR_BRAKE := 3
const JUMP_LOCK := 4

const EFFECTS := [
	{"name": "Boost", "duration": 6.0, "speed": 1.28, "color": Color("#64f3d0")},
	{"name": "Spring", "duration": 3.8, "jump": 1.27, "color": Color("#b9f985")},
	{"name": "Grip", "duration": 4.0, "steering": 1.55, "color": Color("#8bdefa")},
	{"name": "Air Brake", "duration": 2.7, "speed": 0.67, "color": Color("#ff956b")},
	{"name": "Jump Lock", "duration": 1.45, "color": Color("#ff6eab")},
]

var kind := BOOST_PAD
var deck: StandardMaterial3D
var stripe: StandardMaterial3D


func _ready() -> void:
	var tint: Color = EFFECTS[kind]["color"]
	deck = pad_material(tint.darkened(0.60))
	stripe = pad_material(tint)


func pad_material(color: Color) -> StandardMaterial3D:
	var paint := StandardMaterial3D.new()
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.albedo_color = color
	return paint


static func length_for_kind(pad_kind: int) -> float:
	return 2.35 if pad_kind == BOOST_PAD else 1.40


func add_surface(face_transform: Transform3D, width: float, label_face: bool) -> void:
	var face := Node3D.new()
	add_child(face)
	face.transform = face_transform
	var pad_width := maxf(0.02, width - minf(0.14, width * 0.16))
	var deck_height := 0.32 if kind == BOOST_PAD else 0.18
	var deck_length := length_for_kind(kind)
	pad_box(face, Vector3(pad_width, deck_height, deck_length), Vector3(0, deck_height * 0.5 + 0.0015, 0), deck)
	for edge in [-1, 1]:
		pad_box(face, Vector3(pad_width, 0.010, 0.065), Vector3(0, deck_height + 0.007, edge * (deck_length * 0.5 - 0.09)), stripe)
	if kind == BOOST_PAD:
		if label_face:
			add_boost_arrows(face, pad_width, deck_height + 0.012)
		return
	for line in [-1, 0, 1]:
		pad_box(face, Vector3(pad_width * 0.62, 0.011, 0.075), Vector3(0, deck_height + 0.008, line * 0.22), stripe)
	if label_face:
		var stamp := Label3D.new()
		stamp.text = "%s %s" % ["+" if kind < AIR_BRAKE else "−", EFFECTS[kind]["name"]]
		stamp.modulate = stripe.albedo_color
		stamp.outline_modulate = Color("#111424")
		stamp.font_size = 42
		stamp.outline_size = 10
		stamp.pixel_size = 0.005
		stamp.position = Vector3(0, deck_height + 0.059, 0)
		stamp.rotation.x = -PI * 0.5
		face.add_child(stamp)


func add_boost_arrows(face: Node3D, width: float, arrow_height: float) -> void:
	var half_span := minf(0.65, width * 0.35)
	for depth in [-0.53, 0.0, 0.53]:
		var tip := Vector3(0, arrow_height, depth - 0.11)
		for side in [-1, 1]:
			var tail := Vector3(side * half_span, tip.y, depth + 0.11)
			var arm := tail - tip
			var stroke := pad_box(face, Vector3(0.095, 0.012, arm.length() + 0.035),
				(tip + tail) * 0.5, stripe)
			stroke.rotation.y = atan2(arm.x, arm.z)


func pad_box(parent: Node3D, size: Vector3, position_in_face: Vector3, paint: Material) -> MeshInstance3D:
	var item := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	item.mesh = mesh
	item.material_override = paint
	parent.add_child(item)
	item.position = position_in_face
	return item
