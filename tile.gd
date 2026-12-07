extends Node3D

var fragile := false
var trapdoor := false
var high_barrier := false
var pickup: Node3D
var countdown_drop := false
var single_crack := false
var warning_left := 0.12
var triggered := false
var falling := false
var surface: StandardMaterial3D
var crumble_finish: ShaderMaterial
var crumble_panels: Array[MeshInstance3D] = []
const FRAGMENT_COUNT := 14

var shards: Array[MeshInstance3D] = []
var fracture_sites := PackedVector2Array()
var shard_velocities := PackedVector3Array()
var shard_spins := PackedVector3Array()
var fracture_rng := RandomNumberGenerator.new()
var crumble_time := 0.0
var footsteps := 0
var outward := Vector3.DOWN
var drop_distance := 0.0
var fall_speed := 0.0


func arm() -> void:
	if fragile and not triggered:
		triggered = true
		if trapdoor:
			surface.albedo_color = Color("#ffce7c")


func step_on_crumbling_slab(seconds: float) -> void:
	if falling:
		return
	footsteps += 1
	if not triggered:
		crumble_time = seconds
		warning_left = seconds
		arm()
	update_crumble_warning()


func update_crumble_warning() -> void:
	var elapsed := 1.0 - clampf(warning_left / crumble_time, 0.0, 1.0)
	var damage := clampf(float(footsteps) * 0.15 + elapsed * 0.52, 0.0, 1.0)
	crumble_finish.set_shader_parameter("crack_progress", damage)
	crumble_finish.set_shader_parameter("warning_flash", elapsed * 0.48)


func prepare_fracture() -> void:
	if not fracture_sites.is_empty():
		return
	fracture_rng.seed = hash(position)
	for index in range(FRAGMENT_COUNT):
		# Scatter uneven centers across the slab, including a few close pairs.
		fracture_sites.append(Vector2(fracture_rng.randf_range(0.03, 0.97),
			fracture_rng.randf_range(0.03, 0.97)))
	crumble_finish.set_shader_parameter("fracture_sites", fracture_sites)


func fragment_region(site: Vector2) -> PackedVector2Array:
	var region := PackedVector2Array([Vector2.ZERO, Vector2.RIGHT, Vector2.ONE, Vector2.DOWN])
	for neighbor in fracture_sites:
		if neighbor == site:
			continue
		var normal := neighbor - site
		var midpoint := (site + neighbor) * 0.5
		var clipped := PackedVector2Array()
		for edge in range(region.size()):
			var start := region[edge]
			var end := region[(edge + 1) % region.size()]
			var start_distance := (start - midpoint).dot(normal)
			var end_distance := (end - midpoint).dot(normal)
			if start_distance <= 0.0:
				clipped.append(start)
			if (start_distance < 0.0 and end_distance > 0.0) or (start_distance > 0.0 and end_distance < 0.0):
				clipped.append(start.lerp(end, start_distance / (start_distance - end_distance)))
		region = clipped
	return region


func shard_mesh(region: PackedVector2Array, size: Vector3, center: Vector2) -> ArrayMesh:
	var geometry := SurfaceTool.new()
	geometry.begin(Mesh.PRIMITIVE_TRIANGLES)
	var top := PackedVector3Array()
	var bottom := PackedVector3Array()
	for corner in region:
		var offset := (corner - center) * Vector2(size.x, size.z) * 0.995
		top.append(Vector3(offset.x, size.y * 0.5, offset.y))
		bottom.append(Vector3(offset.x * 0.92, -size.y * 0.5, offset.y * 0.92))
	geometry.set_smooth_group(-1)
	for index in range(1, top.size() - 1):
		geometry.add_triangle_fan(PackedVector3Array([top[0], top[index], top[index + 1]]))
		geometry.add_triangle_fan(PackedVector3Array([bottom[0], bottom[index + 1], bottom[index]]))
	for index in range(top.size()):
		var next := (index + 1) % top.size()
		geometry.add_triangle_fan(PackedVector3Array([top[index], bottom[index], bottom[next], top[next]]))
	geometry.generate_normals()
	return geometry.commit()


func break_into_shards() -> void:
	var shard_surface := surface.duplicate() as StandardMaterial3D
	shard_surface.albedo_color = crumble_finish.get_shader_parameter("ceramic")
	shard_surface.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
	shard_surface.roughness = 0.92
	for panel in crumble_panels:
		panel.hide()
		var size: Vector3 = panel.mesh.size
		for site in fracture_sites:
			var region := fragment_region(site)
			if region.size() < 3:
				continue
			var center := Vector2.ZERO
			for corner in region:
				center += corner
			center /= float(region.size())
			var piece := MeshInstance3D.new()
			piece.mesh = shard_mesh(region, size, center)
			piece.material_override = shard_surface
			panel.get_parent().add_child(piece)
			var offset := center - Vector2(0.5, 0.5)
			piece.position = panel.position + Vector3(offset.x * size.x, 0.0, offset.y * size.z)
			shards.append(piece)
			shard_velocities.append(Vector3(offset.x * 3.5, -fracture_rng.randf_range(0.1, 3.0),
				offset.y * 3.5))
			shard_spins.append(Vector3(fracture_rng.randf_range(-5.0, 5.0),
				fracture_rng.randf_range(-3.0, 3.0), fracture_rng.randf_range(-5.0, 5.0)))


func advance(delta: float) -> void:
	if not triggered:
		return
	if not falling:
		warning_left -= delta
		if crumble_finish != null:
			update_crumble_warning()
		else:
			var flash := absf(sin(warning_left * 45.0))
			surface.emission_energy_multiplier = 1.4 + 2.5 * flash
		if warning_left <= 0.0:
			falling = true
			fall_speed = 4.0
			if crumble_finish != null:
				break_into_shards()
		return
	fall_speed += 44.0 * delta
	drop_distance += fall_speed * delta
	position += outward * fall_speed * delta
	rotate_object_local(Vector3.RIGHT, delta * 1.8)
	for index in range(shards.size()):
		var piece := shards[index]
		piece.position += shard_velocities[index] * delta
		piece.rotation += shard_spins[index] * delta
	if drop_distance > 12.0:
		visible = false
