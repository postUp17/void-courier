extends RefCounted

const HIP := 0.43
const SHOULDERS := 0.86
const LEG_SCALE := 1.73
const TORSO_SCALE := 1.31
const HEAD_SCALE := 0.66
const HEAD_WIDTH := 0.82


static func height(original: float) -> float:
	if original <= HIP:
		return original * LEG_SCALE
	if original <= SHOULDERS:
		return HIP * LEG_SCALE + (original - HIP) * TORSO_SCALE
	return HIP * LEG_SCALE + (SHOULDERS - HIP) * TORSO_SCALE + (original - SHOULDERS) * HEAD_SCALE


static func fit(model: Node3D) -> void:
	for part in model.get_children():
		if not part is Node3D or part.has_meta("fitted"):
			continue
		var original_y: float = part.position.y
		if part is MeshInstance3D:
			var vertical_scale := LEG_SCALE if original_y <= HIP else TORSO_SCALE
			var width := 0.92
			if original_y > SHOULDERS:
				vertical_scale = HEAD_SCALE
				width = HEAD_WIDTH
			part.scale *= Vector3(width, vertical_scale, width)
			part.position.x *= width
			part.position.z *= width
		elif is_zero_approx(original_y):
			fit(part)
		part.position.y = height(original_y)


static func stride_pair(boots: Array[Node3D], stride: float) -> void:
	for index in range(2):
		var swing := stride if index == 0 else -stride
		boots[index].position.z = swing * 0.15
		boots[index].position.y = maxf(0.0, swing * 0.07)
		boots[index].rotation.x = swing * 0.18
