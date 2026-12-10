extends Node3D

const Tile = preload("res://tile.gd")
const Woodland = preload("res://woodland_theme.gd")
const Alien = preload("res://alien_theme.gd")
const Storybook = preload("res://storybook_theme.gd")
const CourseLayouts = preload("res://course_layouts.gd")
const Moogie = preload("res://moogie_theme.gd")
const ChallengeEvents = preload("res://challenge_events.gd")
const PowerPickup = preload("res://power_pickup.gd")
const TunnelShape = preload("res://tunnel_shape.gd")
const Proportions = preload("res://runner_proportions.gd")
const PANEL_THICKNESS := 0.115
const DEPTH := 4.0
const LEVEL_ROWS := 24
const SAFE_ROWS := 4
const LEVEL_LENGTH := DEPTH * LEVEL_ROWS
const LEVEL_ANNOUNCEMENT_LEAD := 6.0
const LEVEL_ANNOUNCEMENT_TRAIL := 8.0
const GRAVITY := 24.0
const JUMP := 9.0
const UNLOCK_INTERVAL := 10
const ROSTER_FILE := "user://couriers.cfg"
const STARS_CODE := "I_LOVE_STAR_WARS"
const WOODLAND_CODE := "I_LOVE_ZELDA"
const ALIEN_CODE := "I_LOVE_BEN_10"
const KIRBY_CODE := "I_LOVE_KIRBY"
const MOOGIE_CODE := "I_LOVE_MOOGIE"
const SPEED_COURIER := 1
const KITE_COURIER := 2
const SPEED_GAP_ROW := 12
const KITE_WALL_ROWS := [8, 16]
const KITE_WALL_HEIGHT := 2.48
const POWER_ANIMATION_TIME := 0.82
const POWER_TRACK_COLORS := [
	Color("#37b8c6"), Color("#9a73e5"), Color("#5b86bd"), Color("#cb6ca4"), Color("#4fac8a"),
]
const DEFAULT_TRACK := Color("#2865e6")
const STARS_TRACK := Color("#576578")
const STAR_INK := Color("#ffe3a3")
const COURIERS := [
	["Relay", "Balanced", 1.0, 1.0, 1.0, "#e2edff"],
	["Speed", "Rides 45% faster", 1.45, 1.0, 1.0, "#ffb25e"],
	["Kite", "Jumps over twice as high", 1.0, 1.55, 1.0, "#a598ff"],
	["Anchor", "Stronger gravity for quicker landings", 1.0, 1.20, 1.30, "#71dfba"],
	["Comet", "Runs faster and jumps higher", 1.12, 1.15, 1.0, "#ff837d"],
	["Drift", "Stays in the air longer", 1.0, 1.0, 0.76, "#8ad1ff"],
]
const PRACTICE_LENGTH := 88.0
const TRAP_ROW := LEVEL_ROWS - SAFE_ROWS - 1
const COUNTDOWN_ROW := 11
const COUNTDOWN_START := 13.0

enum State { READY, RUNNING, REWARD, SKILL_REQUIRED, PAUSED }
enum Mode { ENDLESS, PRACTICE, TROLL = 5, RAGE = 9 }
enum VisualTheme { NORMAL, OUTER_SECTOR, WOODLAND, ALIEN, STORYBOOK, MOOGIE }

var state := State.READY
var track: Node3D
var runner: Node3D
var robot: Node3D
var courier_gear: Node3D
var feet: Array[Node3D] = []
var space_backdrop: Node3D
var last_crumble_step := -1
var last_ground_tile: Tile
var crumble_chain := 0
var camera: Camera3D
var rows: Dictionary = {}
var next_row := 0
var first_row := 0
var active_map_id := 0
var queued_map_id := 0
var safe_lane := 0
var rng := RandomNumberGenerator.new()
var steering_shove := 0.0
var steering_velocity := 0.0
var angle := 0.0
var camera_angle := 0.0
var runner_bank := 0.0
var height := 0.0
var vertical_speed := 0.0
var grounded := true
var jump_buffer := 0.0
var distance := 0.0
var level := 1
var suppress_level_intro := false
var practice := false
var challenge_mode := 0
var best_level := 0
var best_distance := 0
var record_toast_left := 0.0
var trap_alert_left := 0.0
var event_level := 0
var tool_award_left := 0.0
var tool_award_message := ""
var followup_row := -1
var followup_survivors: Array[int] = []
var challenge_rng := RandomNumberGenerator.new()
var challenge_decks: Dictionary = {}
var last_challenge_draw: Dictionary = {}
var challenge_effect: Dictionary = {}
var challenge_effect_end := 0.0
var challenge_effect_left := 0.0
var delayed_jump_left := -1.0
var challenge_roll := 0.0
var challenge_event_index := -1
var danger_click: AudioStreamPlayer
var best_label: Label
var unlocked_courier := 0
var current_courier := 0
var speed_earned := false
var kite_earned := false
var active_power: Array = COURIERS[0]
var courier_picker: OptionButton
var mode_picker: OptionButton
var level_label: Label
var level_banner: Label
var tutorial_label: Label
var start_screen: Control
var pause_button: Button
var pause_screen: ColorRect
var resume_button: Button
var pause_characters: HBoxContainer
var locked_portrait: Texture2D
var overlay: CenterContainer
var title_label: Label
var detail_label: Label
var play_button: Button
var equip_button: Button
var original_button: Button
var visual_theme := VisualTheme.NORMAL
var stars_enabled: bool:
	get:
		return visual_theme == VisualTheme.OUTER_SECTOR
var woodland_enabled: bool:
	get:
		return visual_theme == VisualTheme.WOODLAND
var woodland: Woodland
var alien: Alien
var storybook: Storybook
var moogie: Moogie
var moogie_character := 0
var moogie_picker: OptionButton
var storybook_character := 0
var storybook_picker: OptionButton
var alien_form := 0
var alien_button: Button
var map_label: Label
var pickup_hud: Label
var pickup_rng := RandomNumberGenerator.new()
var pending_pickup_rows: Array[int] = []
var active_pickup := -1
var pickup_time_left := 0.0
var pickup_end_distance := INF
var royal_character := false
var woodland_button: Button
var settings_panel: PopupPanel
var code_input: LineEdit
var code_feedback: Label
var normal_theme_button: Button
var menu_stars: Control
var orbital_scene: Node3D
var orbital_ship: Node3D
var battle_station: MeshInstance3D
var twin_sun_scene: Node3D
var fortress_scene: Node3D
var sector_signal: StandardMaterial3D
var patrol_ship: Node3D
var orbit_time := 0.0
var scene_environment: Environment
var rim_light: DirectionalLight3D
var runner_shadow: MeshInstance3D
var standard_planet: MeshInstance3D
var standard_suit: Node3D
var anakin_model: Node3D
var anakin_free_arm: Node3D
var vader_model: Node3D
var anakin_feet: Array[Node3D] = []
var vader_feet: Array[Node3D] = []
var dark_side := false
var dark_side_button: Button
var sector_metal: StandardMaterial3D
var sector_music: AudioStreamPlayer
var menu_heading: Label
var menu_shade: Gradient
var launch_button: Button
var panel_style: StyleBoxFlat
var star_shape: ArrayMesh
var star_material: StandardMaterial3D
var sky_star_material: StandardMaterial3D
var solid: StandardMaterial3D
var theme_track_color := DEFAULT_TRACK
var power_effect: Node3D
var power_glow: StandardMaterial3D
var panel_finish: ShaderMaterial
var fractured_finish: ShaderMaterial
var tunnel_shape := TunnelShape.new()
var theme_decor: Array[StandardMaterial3D] = []
var outline_finish: ShaderMaterial
var power_animation_left := 0.0
var dark: StandardMaterial3D
var teal: StandardMaterial3D
var gold: StandardMaterial3D
var courier_paint: StandardMaterial3D


func _ready() -> void:
	challenge_rng.randomize()
	solid = material(DEFAULT_TRACK)
	solid.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	build_arcade_materials()
	dark = material(Color("#151d42"))
	teal = material(Color("#65efff"), true)
	gold = material(Color("#ffb45c"), true)
	courier_paint = material(Color("#e2edff"))
	load_roster()
	build_theme_star()
	build_space()
	build_danger_sound()
	build_runner()
	build_hud()
	apply_visual_theme()
	reset_run()


func build_arcade_materials() -> void:
	panel_finish = ShaderMaterial.new()
	panel_finish.shader = preload("res://course_finish.gdshader")
	fractured_finish = panel_finish.duplicate() as ShaderMaterial
	fractured_finish.set_shader_parameter("fractured", true)
	outline_finish = ShaderMaterial.new()
	outline_finish.shader = preload("res://character_outline.gdshader")
	for color in [Color("#497bd3"), Color("#91a5bb"), Color("#8eae63"),
			Color("#9bf49a"), Color("#d9a866"), Color("#e48cb8")]:
		var decoration := material(color)
		decoration.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		theme_decor.append(decoration)


func add_crack_face(mesh: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3,
		normal: Vector3) -> void:
	for vertex in [a, b, c, a, c, d]:
		mesh.set_normal(normal)
		mesh.add_vertex(vertex)


func outline_character(root: Node3D) -> void:
	for child in root.get_children():
		if child is MeshInstance3D:
			var body_mesh := child as MeshInstance3D
			var paint := body_mesh.material_override as StandardMaterial3D
			var size := body_mesh.mesh.get_aabb().size * body_mesh.scale.abs()
			if paint != null and paint.cull_mode != BaseMaterial3D.CULL_DISABLED and size[size.max_axis_index()] > 0.18 and size[size.min_axis_index()] > 0.055:
				body_mesh.material_overlay = outline_finish
		if child is Node3D:
			outline_character(child)


func material(color: Color, glow := false) -> StandardMaterial3D:
	var result := StandardMaterial3D.new()
	result.albedo_color = color
	result.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
	result.specular_mode = BaseMaterial3D.SPECULAR_TOON
	result.emission_enabled = glow
	result.emission = color
	return result


func box(parent: Node3D, size: Vector3, at: Vector3, paint: Material) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var item := MeshInstance3D.new()
	item.mesh = mesh
	item.material_override = paint
	parent.add_child(item)
	item.position = at
	return item


func rounded(parent: Node3D, size: Vector3, at: Vector3, paint: Material) -> MeshInstance3D:
	var globe := SphereMesh.new()
	globe.radius = 0.5
	globe.height = 1.0
	globe.radial_segments = 20
	globe.rings = 12
	var item := MeshInstance3D.new()
	item.mesh = globe
	item.material_override = paint
	parent.add_child(item)
	item.position = at
	item.scale = size
	return item


func build_space() -> void:
	var environment := WorldEnvironment.new()
	environment.environment = Environment.new()
	scene_environment = environment.environment
	environment.environment.background_mode = Environment.BG_COLOR
	environment.environment.background_color = Color("#04060f")
	environment.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.environment.ambient_light_color = Color("#e2ddf0")
	environment.environment.ambient_light_energy = 0.65
	add_child(environment)

	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-55, -30, 0)
	light.light_color = Color("#edf1ff")
	light.light_energy = 1.1
	add_child(light)

	rim_light = DirectionalLight3D.new()
	rim_light.rotation_degrees = Vector3(-20, 148, 0)
	rim_light.light_color = Color("#9ec4ff")
	rim_light.light_energy = 0.68
	add_child(rim_light)

	space_backdrop = Node3D.new()
	add_child(space_backdrop)
	var rng := RandomNumberGenerator.new()
	rng.seed = 9307
	var star_mesh := SphereMesh.new()
	star_mesh.radius = 0.066
	star_mesh.height = 0.132
	star_mesh.radial_segments = 6
	star_mesh.rings = 3
	sky_star_material = material(Color("#b3b9cc"), true)
	star_mesh.material = sky_star_material
	var stars := MultiMesh.new()
	stars.transform_format = MultiMesh.TRANSFORM_3D
	stars.mesh = star_mesh
	stars.instance_count = 2900
	for i in range(stars.instance_count):
		var scale_factor := rng.randf_range(0.45, 2.0)
		var direction := rng.randf_range(0.0, TAU)
		var radius := rng.randf_range(12.0, 100.0)
		var point := Vector3(cos(direction) * radius, sin(direction) * radius,
			rng.randf_range(-180, 30))
		stars.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * scale_factor), point))
	var field := MultiMeshInstance3D.new()
	field.multimesh = stars
	space_backdrop.add_child(field)

	standard_planet = MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 20.0
	sphere.height = 40.0
	standard_planet.mesh = sphere
	standard_planet.material_override = material(Color("#a47e6b"))
	standard_planet.position = Vector3(41, 15, -142)
	space_backdrop.add_child(standard_planet)
	build_orbital_scene()

	camera = Camera3D.new()
	camera.fov = 57
	camera.far = 250
	add_child(camera)
	camera.current = true


func build_orbital_scene() -> void:
	orbital_scene = Node3D.new()
	space_backdrop.add_child(orbital_scene)

	battle_station = MeshInstance3D.new()
	var globe := SphereMesh.new()
	globe.radius = 22.0
	globe.height = 44.0
	globe.radial_segments = 112
	globe.rings = 72
	battle_station.mesh = globe
	var plating := ShaderMaterial.new()
	plating.shader = preload("res://battle_station.gdshader")
	battle_station.material_override = plating
	orbital_scene.add_child(battle_station)


	orbital_ship = Node3D.new()
	var ship := orbital_ship
	orbital_scene.add_child(ship)
	ship.position = Vector3(15, -3, -37)
	ship.rotation_degrees = Vector3(-9, -27, 12)
	var hull := material(Color("#9c9c9d"))
	hull.metallic = 0.42
	hull.roughness = 0.39
	sector_metal = material(Color("#36343d"))
	sector_metal.metallic = 0.28
	var engine_glow := material(Color("#66d9e9"), true)
	rounded(ship, Vector3(6.35, 1.60, 13.6), Vector3.ZERO, hull)
	rounded(ship, Vector3(4.2, 1.35, 7.4), Vector3(0, 0.69, -0.7), sector_metal)
	rounded(ship, Vector3(3.2, 1.1, 4.0), Vector3(0, 1.37, -1.3), hull)
	rounded(ship, Vector3(2.1, 0.55, 2.10), Vector3(0, 1.87, -1.21), sector_metal)
	box(ship, Vector3(2.35, 0.21, 0.12), Vector3(0, 1.64, 0.05), engine_glow)
	for side in [-1, 1]:
		rounded(ship, Vector3(1.58, 0.72, 9.0), Vector3(side * 2.75, 0, 0.7), hull)
		rounded(ship, Vector3(1.55, 1.12, 3.4), Vector3(side * 2.2, -0.20, 5.1), sector_metal)
		rounded(ship, Vector3(0.88, 0.60, 0.18), Vector3(side * 2.2, -0.20, 6.63), engine_glow)
		rounded(ship, Vector3(0.44, 0.28, 0.23), Vector3(side * 2.2, -0.20, 6.73), star_material)
		for window in range(6):
			box(ship, Vector3(0.08, 0.10, 0.23),
				Vector3(side * 3.21, 0.13, -1.45 + 0.63 * window), star_material)
	box(ship, Vector3(0.10, 0.92, 0.10), Vector3(0, 2.35, -2.1), hull)

	build_sector_locations()


func build_sector_locations() -> void:
	twin_sun_scene = Node3D.new()
	fortress_scene = Node3D.new()
	orbital_scene.add_child(twin_sun_scene)
	orbital_scene.add_child(fortress_scene)
	sector_signal = material(Color("#fff0b8"), true)
	sector_signal.emission_energy_multiplier = 0.6

	var pale_sun := material(Color("#fff0bf"))
	pale_sun.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var amber_sun := material(Color("#f59550"))
	amber_sun.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rounded(twin_sun_scene, Vector3.ONE * 18.0, Vector3(31, 13, -114), pale_sun)
	rounded(twin_sun_scene, Vector3.ONE * 11.5, Vector3(50, 7, -120), amber_sun)
	for dune in range(4):
		var sand := Color("#70483e").lightened(float(dune) * 0.09)
		var ridge := rounded_orbit_dune(Vector3(21 + dune * 12, -27 + dune * 2.3, -93 - dune * 13), sand)
		ridge.rotation.z = deg_to_rad(8.0 - dune * 4.0)

	var stronghold := Node3D.new()
	fortress_scene.add_child(stronghold)
	stronghold.position = Vector3(37, -13.0, -69)
	stronghold.rotation_degrees = Vector3(0, -23, -7)
	var steel := material(Color("#32323e"))
	steel.metallic = 0.28
	var armor := material(Color("#534d55"))
	var crimson := material(Color("#f44350"), true)
	box(stronghold, Vector3(17, 2.4, 12), Vector3.ZERO, steel)
	box(stronghold, Vector3(10, 5, 8), Vector3(0, 3.6, -0.2), armor)
	box(stronghold, Vector3(7, 0.8, 0.16), Vector3(0, 1.1, 6.03), crimson)
	for side in [-1, 1]:
		box(stronghold, Vector3(3.0, 13, 4), Vector3(side * 6.1, 5.2, -0.4), steel)
		box(stronghold, Vector3(0.18, 6, 0.12), Vector3(side * 6.1, 4.7, 1.66), crimson)
		for window in range(5):
			box(stronghold, Vector3(0.37, 0.16, 0.18),
				Vector3(side * (0.70 + window * 0.8), 4.9, 3.91), star_material)

	patrol_ship = Node3D.new()
	fortress_scene.add_child(patrol_ship)
	var drive := material(Color("#a4cbff"), true)
	rounded(patrol_ship, Vector3(1.15, 0.82, 2.0), Vector3.ZERO, armor)
	for side in [-1, 1]:
		var wing := box(patrol_ship, Vector3(0.16, 2.22, 1.41), Vector3(side * 0.92, 0, 0), steel)
		wing.rotation.z = side * -0.18
		box(patrol_ship, Vector3(0.28, 0.18, 0.13), Vector3(side * 0.38, 0, 0.89), drive)


func rounded_orbit_dune(position_in_scene: Vector3, color: Color) -> MeshInstance3D:
	var dune := MeshInstance3D.new()
	dune.mesh = SphereMesh.new()
	dune.material_override = material(color)
	twin_sun_scene.add_child(dune)
	dune.position = position_in_scene
	dune.scale = Vector3(92, 18, 39)
	return dune


func metal_boot(parent: Node3D, x: float, shell: Material) -> Node3D:
	var boot := Node3D.new()
	parent.add_child(boot)
	boot.position.x = x
	rounded(boot, Vector3(0.23, 0.36, 0.23), Vector3(0, 0.22, 0), shell)
	rounded(boot, Vector3(0.25, 0.17, 0.35), Vector3(0, 0.085, -0.055), sector_metal)
	return boot


func build_sector_characters() -> void:
	anakin_model = Node3D.new()
	robot.add_child(anakin_model)
	var leather := material(Color("#30221f"))
	var cloth := material(Color("#584033"))
	var skin := material(Color("#d9a382"))
	var hair := material(Color("#513627"))
	var eyes := material(Color("#40556a"))
	var eye_white := material(Color("#d6c3af"))
	var lip := material(Color("#9d624e"))
	var tunic_trim := material(Color("#493329"))
	rounded(anakin_model, Vector3(0.61, 0.64, 0.43), Vector3(0, 0.59, 0), cloth)
	rounded(anakin_model, Vector3(0.49, 0.55, 0.42), Vector3(0, 1.08, 0.084), hair)
	rounded(anakin_model, Vector3(0.420, 0.38, 0.36), Vector3(0, 1.088, -0.087), skin)
	rounded(anakin_model, Vector3(0.343, 0.22, 0.31), Vector3(0, 0.986, -0.110), skin)
	rounded(anakin_model, Vector3(0.114, 0.014, 0.024), Vector3(0, 0.985, -0.264), lip)
	for side in [-1, 1]:
		rounded(anakin_model, Vector3(0.072, 0.115, 0.086), Vector3(side * 0.199, 1.07, -0.086), skin)
	rounded(anakin_model, Vector3(0.065, 0.095, 0.071), Vector3(0, 1.04, -0.266), skin)
	rounded(anakin_model, Vector3(0.39, 0.15, 0.29), Vector3(-0.046, 1.231, -0.105), hair)
	rounded(anakin_model, Vector3(0.17, 0.25, 0.20), Vector3(-0.161, 1.155, -0.117), hair)
	var hair_highlight := material(Color("#785239"))
	for lock_index in range(5):
		var offset := float(lock_index) - 2.0
		var lock := rounded(anakin_model, Vector3(0.135, 0.34 - absf(offset) * 0.032, 0.16),
			Vector3(offset * 0.079, 0.994 + absf(offset) * 0.025, 0.222 - absf(offset) * 0.025),
			hair_highlight if lock_index % 2 == 0 else hair)
		lock.rotation.z = -0.26 + offset * 0.19
	var scar := material(Color("#9d5b48"))
	var scar_mark := rounded(anakin_model, Vector3(0.015, 0.107, 0.022), Vector3(-0.121, 1.114, -0.242), scar)
	scar_mark.rotation.z = -0.22
	var glove := material(Color("#211b19"))
	rounded(anakin_model, Vector3(0.31, 0.097, 0.29), Vector3(0.011, 1.273, -0.028), hair_highlight)
	rounded(anakin_model, Vector3(0.122, 0.153, 0.126), Vector3(0.191, 1.169, -0.055), hair)
	rounded(anakin_model, Vector3(0.53, 0.10, 0.453), Vector3(0, 0.435, 0), leather)
	box(anakin_model, Vector3(0.15, 0.057, 0.028), Vector3(0, 0.44, -0.233), sector_metal)
	for side in [-1, 1]:
		rounded(anakin_model, Vector3(0.069, 0.026, 0.022),
			Vector3(side * 0.084, 1.095, -0.254), eye_white)
		rounded(anakin_model, Vector3(0.026, 0.025, 0.015),
			Vector3(side * 0.084, 1.095, -0.265), eyes)
		var brow := box(anakin_model, Vector3(0.071, 0.016, 0.027),
			Vector3(side * 0.087, 1.12, -0.252), hair)
		brow.rotation.z = side * 0.16
		var arm := Node3D.new()
		anakin_model.add_child(arm)
		arm.position = Vector3(side * 0.29, 0.76, 0)
		if side == -1:
			anakin_free_arm = arm
		rounded(arm, Vector3(0.19, 0.29, 0.21),
			Vector3(side * 0.031, -0.13, 0), cloth)
		rounded(arm, Vector3(0.15, 0.20, 0.18),
			Vector3(side * 0.055, -0.25, -0.04), tunic_trim)
		rounded(arm, Vector3(0.135, 0.14, 0.14),
			Vector3(side * 0.065, -0.35, -0.062), skin if side == -1 else glove)
		for face in [-1, 1]:
			var lapel := box(anakin_model, Vector3(0.128, 0.38, 0.045),
				Vector3(side * 0.103, 0.632, face * 0.207), leather)
			lapel.rotation.z = -side * 0.27
		for face in [-1, 1]:
			var tabard := box(anakin_model, Vector3(0.137, 0.30, 0.038),
				Vector3(side * 0.123, 0.331, face * 0.204), leather)
			tabard.rotation.z = side * 0.14
			tabard.rotation.x = face * 0.12
		anakin_feet.append(metal_boot(anakin_model, side * 0.151, leather))
	add_costume_saber(anakin_model, Color("#439dff"))

	vader_model = Node3D.new()
	robot.add_child(vader_model)
	var shell := material(Color("#302e37"))
	shell.roughness = 0.28
	shell.metallic = 0.22
	var mask := material(Color("#17171e"))
	var lenses := material(Color("#55515b"))
	lenses.roughness = 0.18
	lenses.metallic = 0.28
	var cape := material(Color("#222128"))
	cape.cull_mode = BaseMaterial3D.CULL_DISABLED
	rounded(vader_model, Vector3(0.64, 0.64, 0.46), Vector3(0, 0.59, 0), mask)
	rounded(vader_model, Vector3(0.69, 0.22, 0.45), Vector3(0, 0.772, 0), shell)
	rounded(vader_model, Vector3(0.55, 0.48, 0.51), Vector3(0, 1.125, 0.004), shell)
	var skirt := CylinderMesh.new()
	skirt.top_radius = 0.223
	skirt.bottom_radius = 0.318
	skirt.height = 0.245
	skirt.radial_segments = 24
	var helmet_skirt := MeshInstance3D.new()
	helmet_skirt.mesh = skirt
	helmet_skirt.material_override = shell
	vader_model.add_child(helmet_skirt)
	helmet_skirt.position = Vector3(0, 0.989, 0.018)
	helmet_skirt.scale.z = 0.73
	rounded(vader_model, Vector3(0.44, 0.24, 0.26), Vector3(0, 1.055, -0.166), mask)
	rounded(vader_model, Vector3(0.13, 0.17, 0.15), Vector3(0, 1.001, -0.293), shell)
	for slit in range(-1, 2):
		box(vader_model, Vector3(0.014, 0.06, 0.012),
			Vector3(slit * 0.029, 0.986, -0.365), mask)
	box(vader_model, Vector3(0.235, 0.166, 0.042), Vector3(0, 0.645, -0.23), shell)
	for button in range(3):
		var lamp := material(Color("#fe6c62") if button == 0 else Color("#8fdadc"), true)
		box(vader_model, Vector3(0.033, 0.031, 0.015),
			Vector3((button - 1) * 0.058, 0.656, -0.257), lamp)
	for side in [-1, 1]:
		var eye := box(vader_model, Vector3(0.127, 0.049, 0.032),
			Vector3(side * 0.107, 1.103, -0.279), lenses)
		eye.rotation.z = side * -0.17
		var cheek := box(vader_model, Vector3(0.068, 0.139, 0.079),
			Vector3(side * 0.117, 1.008, -0.257), shell)
		cheek.rotation.z = side * -0.43
		rounded(vader_model, Vector3(0.21, 0.42, 0.24),
			Vector3(side * 0.33, 0.61, 0), shell)
		rounded(vader_model, Vector3(0.17, 0.17, 0.17),
			Vector3(side * 0.35, 0.416, -0.015), mask)
		vader_feet.append(metal_boot(vader_model, side * 0.157, shell))
	var cape_mesh := SurfaceTool.new()
	cape_mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	var left_shoulder := Vector3(-0.31, 0.80, 0.16)
	var right_shoulder := Vector3(0.31, 0.80, 0.16)
	var left_hem := Vector3(-0.40, 0.075, 0.39)
	var right_hem := Vector3(0.40, 0.075, 0.39)
	var cape_fold := Vector3(0, 0.075, 0.48)
	for vertex in [left_shoulder, left_hem, cape_fold, left_shoulder, cape_fold, right_shoulder,
		right_shoulder, cape_fold, right_hem]:
		cape_mesh.add_vertex(Vector3(vertex.x, Proportions.height(vertex.y), vertex.z))
	cape_mesh.generate_normals()
	var cloth_mesh := MeshInstance3D.new()
	cloth_mesh.mesh = cape_mesh.commit()
	cloth_mesh.material_override = cape
	cloth_mesh.set_meta("fitted", true)
	vader_model.add_child(cloth_mesh)
	add_costume_saber(vader_model, Color("#ff515c"))

	Proportions.fit(anakin_model)
	Proportions.fit(vader_model)


func add_costume_saber(character: Node3D, color: Color) -> void:
	var hilt := Node3D.new()
	character.add_child(hilt)
	hilt.position = Vector3(0.44, 0.40, -0.025)
	hilt.rotation.z = -0.64
	rounded(hilt, Vector3(0.065, 0.2, 0.065), Vector3.ZERO, sector_metal)
	var blade := material(color.lightened(0.78), true)
	blade.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	blade.emission_energy_multiplier = 1.6
	rounded(hilt, Vector3(0.036, 0.78, 0.036), Vector3(0, 0.47, 0), blade)
	var aura := ShaderMaterial.new()
	aura.shader = preload("res://saber_halo.gdshader")
	aura.set_shader_parameter("blade_color", color)
	rounded(hilt, Vector3(0.108, 0.86, 0.108), Vector3(0, 0.47, 0), aura)


func build_runner() -> void:
	runner = Node3D.new()
	add_child(runner)

	runner_shadow = MeshInstance3D.new()
	var shadow_mesh := PlaneMesh.new()
	shadow_mesh.size = Vector2(1.02, 0.81)
	var shadow_material := ShaderMaterial.new()
	shadow_material.shader = preload("res://contact_shadow.gdshader")
	runner_shadow.mesh = shadow_mesh
	runner_shadow.material_override = shadow_material
	runner.add_child(runner_shadow)
	build_power_effect()

	robot = Node3D.new()
	runner.add_child(robot)
	standard_suit = Node3D.new()
	robot.add_child(standard_suit)
	var trim := material(Color("#383741"))
	var visor := material(Color("#a86933"))
	visor.metallic = 0.23
	visor.roughness = 0.24
	var suit_lights := material(Color("#fce2aa"), true)
	var suit_seam := material(Color("#6e747c"))
	suit_seam.roughness = 0.72
	rounded(standard_suit, Vector3(0.64, 0.65, 0.49), Vector3(0, 0.58, 0), courier_paint)
	rounded(standard_suit, Vector3(0.61, 0.18, 0.51), Vector3(0, 0.83, -0.01), trim)
	rounded(standard_suit, Vector3(0.66, 0.54, 0.58), Vector3(0, 1.06, -0.03), courier_paint)
	rounded(standard_suit, Vector3(0.55, 0.34, 0.28), Vector3(0, 1.08, -0.25), trim)
	rounded(standard_suit, Vector3(0.49, 0.28, 0.26), Vector3(0, 1.09, -0.268), visor)
	rounded(standard_suit, Vector3(0.58, 0.60, 0.29), Vector3(0, 0.58, 0.235), trim)
	box(standard_suit, Vector3(0.32, 0.32, 0.095), Vector3(0, 0.59, 0.365), trim)
	for vent in range(3):
		box(standard_suit, Vector3(0.22, 0.019, 0.018), Vector3(0, 0.52 + vent * 0.045, 0.418), suit_seam)
	for side in [-1, 1]:
		rounded(standard_suit, Vector3(0.12, 0.115, 0.041), Vector3(side * 0.19, 0.72, -0.21), suit_seam)
	for side in [-1, 1]:
		rounded(standard_suit, Vector3(0.20, 0.43, 0.22), Vector3(side * 0.33, 0.60, 0), courier_paint)
		rounded(standard_suit, Vector3(0.19, 0.15, 0.20), Vector3(side * 0.35, 0.42, -0.02), trim)
		rounded(standard_suit, Vector3(0.218, 0.059, 0.211),
			Vector3(side * 0.342, 0.48, -0.006), suit_seam)
		rounded(standard_suit, Vector3(0.12, 0.37, 0.15), Vector3(side * 0.18, 0.60, 0.37), courier_paint)
		rounded(standard_suit, Vector3(0.14, 0.20, 0.18), Vector3(side * 0.29, 1.05, 0), trim)
		var boot := Node3D.new()
		standard_suit.add_child(boot)
		boot.position.x = side * 0.15
		rounded(boot, Vector3(0.22, 0.35, 0.24), Vector3(0, 0.23, 0), courier_paint)
		rounded(boot, Vector3(0.23, 0.16, 0.32), Vector3(0, 0.085, -0.045), trim)
		rounded(boot, Vector3(0.162, 0.128, 0.083), Vector3(0, 0.25, -0.102), suit_seam)
		feet.append(boot)
	box(standard_suit, Vector3(0.13, 0.047, 0.026), Vector3(0, 0.67, 0.387), suit_lights)
	box(standard_suit, Vector3(0.025, 0.24, 0.025), Vector3(0.22, 1.34, 0.08), trim)
	rounded(standard_suit, Vector3.ONE * 0.06, Vector3(0.22, 1.47, 0.08), suit_lights)

	Proportions.fit(standard_suit)
	build_sector_characters()
	woodland = Woodland.new()
	robot.add_child(woodland)
	woodland.build(space_backdrop)
	alien = Alien.new()
	robot.add_child(alien)
	alien.build(space_backdrop)
	storybook = Storybook.new()
	robot.add_child(storybook)
	storybook.build(space_backdrop)
	moogie = Moogie.new()
	robot.add_child(moogie)
	moogie.build(space_backdrop)

	outline_character(robot)
	update_courier_gear()


func build_power_effect() -> void:
	power_effect = Node3D.new()
	power_effect.visible = false
	power_effect.position.y = 0.55
	runner.add_child(power_effect)

	power_glow = material(Color.WHITE)
	power_glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	power_glow.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	power_glow.cull_mode = BaseMaterial3D.CULL_DISABLED
	var ring := TorusMesh.new()
	ring.inner_radius = 0.44
	ring.outer_radius = 0.47
	ring.rings = 32
	ring.ring_segments = 8
	for angle_index in [-1, 1]:
		var arc := MeshInstance3D.new()
		arc.mesh = ring
		arc.material_override = power_glow
		arc.rotation.z = angle_index * 0.48
		arc.position.y = angle_index * 0.17
		power_effect.add_child(arc)

	for index in range(8):
		var azimuth := TAU * float(index) / 8.0
		var offset := Vector3(cos(azimuth) * 0.64, sin(azimuth * 2.0) * 0.38,
			sin(azimuth) * 0.64)
		var spark := add_star(power_effect, offset, 0.13 if index % 2 == 0 else 0.09)
		spark.material_override = power_glow


func paint_course(color: Color) -> void:
	solid.albedo_color = color
	fractured_finish.set_shader_parameter("ceramic", color.darkened(0.16))


func celebrate_power(courier: int) -> void:
	var family := courier_family(courier)
	if family == 0:
		return
	var color: Color = POWER_TRACK_COLORS[family - 1]
	paint_course(color)
	power_glow.albedo_color = color.lightened(0.47)
	power_animation_left = POWER_ANIMATION_TIME
	power_effect.rotation.y = 0.0
	power_effect.scale = Vector3.ONE * 0.52
	power_effect.show()


func update_power_animation(delta: float) -> void:
	if power_animation_left <= 0.0 or state != State.RUNNING:
		return
	power_animation_left = maxf(0.0, power_animation_left - delta)
	var progress := 1.0 - power_animation_left / POWER_ANIMATION_TIME
	power_effect.rotation.y = TAU * progress
	power_effect.position.y = 0.46 + progress * 0.52
	power_effect.scale = Vector3.ONE * lerpf(0.52, 1.85, progress)
	var glow_color := power_glow.albedo_color
	glow_color.a = 1.0 - smoothstep(0.22, 1.0, progress)
	power_glow.albedo_color = glow_color
	power_effect.visible = power_animation_left > 0.0


func update_courier_gear() -> void:
	if is_instance_valid(courier_gear):
		robot.remove_child(courier_gear)
		courier_gear.queue_free()
	courier_gear = Node3D.new()
	robot.add_child(courier_gear)
	var gear_type := courier_family(current_courier)
	robot.position.y = 0.12 if gear_type == SPEED_COURIER else 0.0
	build_courier_gear(courier_gear, gear_type, courier_paint)


func build_courier_gear(gear: Node3D, gear_type: int, suit_paint: Material) -> void:
	match gear_type:
		1:
			var maple := material(Color("#ad784a"))
			rounded(gear, Vector3(0.49, 0.058, 0.96), Vector3(0, -0.022, 0), maple)
			rounded(gear, Vector3(0.46, 0.028, 0.90), Vector3(0, -0.006, 0), dark)
			for axle in [-1, 1]:
				box(gear, Vector3(0.46, 0.035, 0.045), Vector3(0, -0.065, axle * 0.29), sector_metal)
				for side in [-1, 1]:
					var wheel_at := Vector3(side * 0.225, -0.067, axle * 0.29)
					var wheel := gear_cylinder(gear, 0.054, 0.059, 0.074, wheel_at, suit_paint)
					wheel.rotation.z = PI * 0.5
					var hub := gear_cylinder(gear, 0.023, 0.023, 0.01, wheel_at + Vector3(side * 0.038, 0, 0), sector_metal)
					hub.rotation.z = PI * 0.5
		2:
			build_kite_gear(gear)
		3:
			for side in [-1, 1]:
				var center := Vector3(side * 0.15, 0.18, 0.025)
				rounded(gear, Vector3(0.27, 0.17, 0.29), center, sector_metal)
				rounded(gear, Vector3(0.20, 0.09, 0.30), center + Vector3(0, 0.052, 0), dark)
				for rivet in [-1, 1]:
					rounded(gear, Vector3.ONE * 0.039,
						center + Vector3(rivet * 0.065, 0.038, 0.13), gold)
		4:
			for side in [-1, 1]:
				var pod := Vector3(side * 0.26, 0.64, 0.29)
				gear_cylinder(gear, 0.071, 0.088, 0.31, pod, sector_metal)
				rounded(gear, Vector3(0.14, 0.14, 0.14), pod + Vector3.UP * 0.15, suit_paint)
				gear_cylinder(gear, 0.066, 0.096, 0.10, pod + Vector3.DOWN * 0.19, dark)
				gear_cylinder(gear, 0.042, 0.042, 0.018, pod + Vector3.DOWN * 0.25, gold)
		5:
			for side in [-1, 1]:
				var spar := rounded(gear, Vector3(0.53, 0.045, 0.14),
					Vector3(side * 0.32, 0.62, 0.25), sector_metal)
				spar.rotation.y = side * 0.4
				var fin := rounded(gear, Vector3(0.43, 0.038, 0.30),
					Vector3(side * 0.35, 0.62, 0.34), teal)
				fin.rotation.y = side * 0.52
	outline_character(gear)


func gear_cylinder(gear: Node3D, top_radius: float, bottom_radius: float, length: float,
		at: Vector3, paint: Material) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = top_radius
	mesh.bottom_radius = bottom_radius
	mesh.height = length
	mesh.radial_segments = 20
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.material_override = paint
	gear.add_child(part)
	part.position = at
	return part


func build_kite_gear(gear: Node3D) -> void:
	var tip := Vector3(0, 1.89, 0.52)
	var tail := Vector3(0, 0.92, 0.69)
	var spine := Vector3(0, 1.48, 0.43)
	for side in [-1, 1]:
		var wingtip := Vector3(side * 0.52, 1.53, 0.62)
		var sail := SurfaceTool.new()
		sail.begin(Mesh.PRIMITIVE_TRIANGLES)
		sail.add_triangle_fan(PackedVector3Array([tip, wingtip, spine]))
		sail.add_triangle_fan(PackedVector3Array([spine, wingtip, tail]))
		sail.generate_normals()
		var canvas := MeshInstance3D.new()
		canvas.mesh = sail.commit()
		var fabric := material(Color("#a098ea") if side < 0 else Color("#685ac6"))
		fabric.cull_mode = BaseMaterial3D.CULL_DISABLED
		canvas.material_override = fabric
		gear.add_child(canvas)
		for attachment in [tip, tail, Vector3(side * 0.22, 0.72, 0.23)]:
			var segment: Vector3 = attachment - wingtip
			var cord := gear_cylinder(gear, 0.009, 0.009, segment.length(), (attachment + wingtip) * 0.5, dark)
			cord.quaternion = Quaternion(Vector3.UP, segment.normalized())


func build_danger_sound() -> void:
	var sample_rate := 22050
	var samples := PackedByteArray()
	samples.resize(2 * 2205)
	for sample in range(2205):
		var time := float(sample) / sample_rate
		var pulse := exp(-38.0 * fposmod(time, 0.048))
		var fade := maxf(0.0, 1.0 - time / 0.1)
		var wave := sin(TAU * 940.0 * time) * pulse * fade
		samples.encode_s16(2 * sample, int(wave * 13000.0))
	var clip := AudioStreamWAV.new()
	clip.format = AudioStreamWAV.FORMAT_16_BITS
	clip.mix_rate = sample_rate
	clip.data = samples
	danger_click = AudioStreamPlayer.new()
	danger_click.stream = clip
	danger_click.volume_db = -9.0
	add_child(danger_click)


func build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var screen := Control.new()
	layer.add_child(screen)
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	build_start_screen(screen)

	level_label = make_label("", 28, Color("#baf6ff"))
	screen.add_child(level_label)
	level_label.position = Vector2(30, 22)
	pickup_hud = make_label("", 18, Color.WHITE)
	screen.add_child(pickup_hud)
	pickup_hud.position = Vector2(30, 59)
	pickup_hud.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT

	best_label = make_label("", 21, Color("#e8efff"))
	screen.add_child(best_label)
	best_label.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	best_label.offset_left = -425
	best_label.offset_right = -30
	best_label.offset_top = 24
	best_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

	tutorial_label = make_label("", 23, Color("#f0f8ff"))
	screen.add_child(tutorial_label)
	tutorial_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	tutorial_label.offset_left = -410
	tutorial_label.offset_right = 410
	tutorial_label.offset_top = -100
	tutorial_label.offset_bottom = -36
	var tip_style := StyleBoxFlat.new()
	tip_style.bg_color = Color("#101831ed")
	tip_style.set_corner_radius_all(12)
	tutorial_label.add_theme_color_override("font_outline_color", Color("#10172e"))
	tutorial_label.add_theme_constant_override("outline_size", 6)
	tutorial_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

	level_banner = make_label("", 52, Color("#baf6ff"))
	screen.add_child(level_banner)
	level_banner.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	level_banner.offset_left = -310
	level_banner.offset_right = 310
	level_banner.offset_top = -40
	level_banner.offset_bottom = 40
	level_banner.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	level_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	level_banner.add_theme_stylebox_override("normal", tip_style)

	overlay = CenterContainer.new()
	screen.add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	panel_style = style
	style.bg_color = Color("#101831f5")
	style.border_color = Color("#436683")
	style.set_border_width_all(1)
	style.set_corner_radius_all(18)
	style.content_margin_left = 34
	style.content_margin_right = 34
	style.content_margin_top = 22
	style.content_margin_bottom = 26
	panel.add_theme_stylebox_override("panel", style)
	overlay.add_child(panel)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 10)
	panel.add_child(stack)

	title_label = make_label("VOID COURIER", 52, Color("#baf6ff"))
	stack.add_child(title_label)
	detail_label = make_label("", 19, Color("#eef1ff"))
	stack.add_child(detail_label)
	equip_button = Button.new()
	equip_button.pressed.connect(equip_unlocked_courier)
	stack.add_child(equip_button)
	original_button = Button.new()
	original_button.text = "2   Use Relay (original)"
	original_button.pressed.connect(equip_original_courier)
	stack.add_child(original_button)

	play_button = Button.new()
	play_button.text = "Play Game"
	play_button.custom_minimum_size.y = 44
	play_button.pressed.connect(resume_run)
	stack.add_child(play_button)
	build_pause_controls(screen)


func build_pause_controls(screen: Control) -> void:
	pause_button = Button.new()
	var pause_icon := Image.create(18, 18, false, Image.FORMAT_RGBA8)
	pause_icon.fill_rect(Rect2i(4, 3, 4, 12), Color.WHITE)
	pause_icon.fill_rect(Rect2i(10, 3, 4, 12), Color.WHITE)
	pause_button.icon = ImageTexture.create_from_image(pause_icon)
	pause_button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pause_button.tooltip_text = "Pause (Esc)"
	pause_button.accessibility_name = "Pause"
	pause_button.focus_mode = Control.FOCUS_NONE
	pause_button.pressed.connect(pause_run)
	screen.add_child(pause_button)
	pause_button.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	pause_button.offset_left = -118
	pause_button.offset_right = -30
	pause_button.offset_top = 60
	pause_button.offset_bottom = 96
	pause_button.hide()

	pause_screen = ColorRect.new()
	pause_screen.color = Color(0.015, 0.025, 0.065, 0.78)
	screen.add_child(pause_screen)
	pause_screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	pause_screen.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var actions := VBoxContainer.new()
	actions.custom_minimum_size.x = 220
	actions.add_theme_constant_override("separation", 12)
	center.add_child(actions)
	actions.add_child(make_label("Paused", 38, Color.WHITE))
	resume_button = Button.new()
	resume_button.text = "Resume"
	resume_button.custom_minimum_size.y = 44
	resume_button.pressed.connect(unpause_run)
	actions.add_child(resume_button)
	var menu_button := Button.new()
	menu_button.text = "Main Menu"
	menu_button.custom_minimum_size.y = 44
	menu_button.pressed.connect(return_to_title)
	actions.add_child(menu_button)

	var scroll := ScrollContainer.new()
	pause_screen.add_child(scroll)
	scroll.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	scroll.offset_left = 20
	scroll.offset_right = -20
	scroll.offset_top = -164
	scroll.offset_bottom = -18
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var row := CenterContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(row)
	pause_characters = HBoxContainer.new()
	pause_characters.add_theme_constant_override("separation", 8)
	row.add_child(pause_characters)
	var lock := Image.create(86, 92, false, Image.FORMAT_RGBA8)
	lock.fill(Color("#090b12"))
	lock.fill_rect(Rect2i(34, 31, 18, 22), Color("#81899c"))
	lock.fill_rect(Rect2i(38, 35, 10, 15), Color("#090b12"))
	lock.fill_rect(Rect2i(30, 45, 26, 21), Color("#a5aec0"))
	lock.fill_rect(Rect2i(41, 51, 4, 9), Color("#242a39"))
	locked_portrait = ImageTexture.create_from_image(lock)
	pause_screen.hide()


func pause_run() -> void:
	if state != State.RUNNING:
		return
	state = State.PAUSED
	build_pause_characters()
	pause_screen.show()
	resume_button.grab_focus()
	pause_button.hide()


func build_pause_characters() -> void:
	for card in pause_characters.get_children():
		pause_characters.remove_child(card)
		card.queue_free()
	var required := required_courier(level)
	for courier in range(maxi(COURIERS.size(), unlocked_courier + 1)):
		var card := Button.new()
		card.custom_minimum_size = Vector2(104, 125)
		card.text = courier_name(courier)
		card.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		card.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		card.alignment = HORIZONTAL_ALIGNMENT_CENTER
		card.toggle_mode = true
		card.set_meta("courier", courier)
		pause_characters.add_child(card)
		var available := courier <= unlocked_courier and courier_available(courier)
		card.disabled = not available or (required != 0 and courier != required)
		card.icon = build_courier_portrait(card, courier) if available else locked_portrait
		card.tooltip_text = courier_description(courier) if available else "%s is locked" % courier_name(courier)
		card.set_pressed_no_signal(courier == current_courier)
		card.pressed.connect(select_paused_ability.bind(courier))


func active_portrait_model() -> Node3D:
	match visual_theme:
		VisualTheme.OUTER_SECTOR:
			return vader_model if dark_side else anakin_model
		VisualTheme.WOODLAND:
			return woodland.spellcaster if royal_character else woodland.ranger
		VisualTheme.ALIEN:
			return alien.forms[alien_form]
		VisualTheme.STORYBOOK:
			return storybook.models[storybook_character]
		VisualTheme.MOOGIE:
			return moogie.models[moogie_character]
	return standard_suit


func build_courier_portrait(card: Button, courier: int) -> Texture2D:
	var viewport := SubViewport.new()
	viewport.size = Vector2i(86, 92)
	viewport.own_world_3d = true
	viewport.transparent_bg = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	card.add_child(viewport)
	var pose := Node3D.new()
	viewport.add_child(pose)
	var suit := active_portrait_model().duplicate() as Node3D
	pose.add_child(suit)
	suit.show()
	suit.rotation = Vector3.ZERO
	var preview_paint := courier_paint.duplicate() as StandardMaterial3D
	preview_paint.albedo_color = Color(courier_power(courier)[5])
	for mesh in suit.find_children("*", "MeshInstance3D", true, false):
		if mesh.material_override == courier_paint:
			mesh.material_override = preview_paint
	var gear := Node3D.new()
	pose.add_child(gear)
	var family := courier_family(courier)
	pose.position.y = 0.12 if family == SPEED_COURIER else 0.0
	build_courier_gear(gear, family, preview_paint)
	var light := DirectionalLight3D.new()
	viewport.add_child(light)
	light.rotation_degrees = Vector3(-35, -145, 0)
	var camera_preview := Camera3D.new()
	viewport.add_child(camera_preview)
	camera_preview.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera_preview.size = 2.18
	camera_preview.position = Vector3(1.55, 1.35, -3.1)
	camera_preview.look_at(Vector3(0, 0.9, 0))
	camera_preview.current = true
	return viewport.get_texture()


func select_paused_ability(courier: int) -> void:
	if state != State.PAUSED:
		return
	var changed := courier != current_courier
	for card in pause_characters.get_children():
		card.set_pressed_no_signal(card.get_meta("courier") == courier)
	if not changed:
		return
	select_courier(courier)
	if courier == 0:
		paint_course(theme_track_color)
		power_animation_left = 0.0
		power_effect.hide()
	else:
		celebrate_power(courier)


func unpause_run() -> void:
	if state != State.PAUSED:
		return
	state = State.RUNNING
	pause_screen.hide()
	pause_button.show()


func build_start_screen(screen: Control) -> void:
	start_screen = Control.new()
	screen.add_child(start_screen)
	start_screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var shade := TextureRect.new()
	shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	menu_shade = Gradient.new()
	menu_shade.offsets = PackedFloat32Array([0.0, 0.36, 0.71, 1.0])
	menu_shade.colors = PackedColorArray([Color("#050711"), Color("#080a16fc"),
		Color("#080a1640"), Color("#080a1620")])
	var texture := GradientTexture2D.new()
	texture.gradient = menu_shade
	texture.fill_to = Vector2.RIGHT
	shade.texture = texture
	start_screen.add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	menu_stars = Control.new()
	menu_stars.mouse_filter = Control.MOUSE_FILTER_IGNORE
	start_screen.add_child(menu_stars)
	menu_stars.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	menu_stars.draw.connect(draw_menu_stars)
	menu_stars.resized.connect(menu_stars.queue_redraw)

	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 20)
	start_screen.add_child(content)
	content.set_anchors_and_offsets_preset(Control.PRESET_CENTER_LEFT)
	content.offset_left = 82
	content.offset_top = -181

	menu_heading = make_label("VOID\nCOURIER", 93, Color("#f4f7ff"))
	menu_heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	menu_heading.add_theme_constant_override("line_spacing", -23)
	content.add_child(menu_heading)

	var controls := make_label("See how far you can run.\nA / D or arrow keys   Steer     •     Space   Jump", 20, Color("#b2b9d3"))
	controls.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	content.add_child(controls)

	map_label = make_label("", 18, Color("#b2b9d3"))
	map_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	content.add_child(map_label)

	var mode_row := HBoxContainer.new()
	mode_row.add_theme_constant_override("separation", 14)
	content.add_child(mode_row)
	mode_row.add_child(make_label("Mode Type", 20, Color("#b2b9d3")))

	mode_picker = OptionButton.new()
	mode_picker.custom_minimum_size = Vector2(150, 38)
	mode_picker.add_item("Endless", Mode.ENDLESS)
	mode_picker.add_item("Practice", Mode.PRACTICE)
	mode_picker.add_item("Troll Level", Mode.TROLL)
	mode_picker.add_item("Rage Baiting One", Mode.RAGE)
	mode_row.add_child(mode_picker)
	mode_picker.select(0)

	launch_button = Button.new()
	var start := launch_button
	start.text = "Play Game"
	start.custom_minimum_size = Vector2(220, 57)
	start.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	start.add_theme_font_size_override("font_size", 24)
	start.add_theme_color_override("font_color", Color("#071328"))
	start.add_theme_color_override("font_hover_color", Color("#071328"))
	start.add_theme_color_override("font_pressed_color", Color("#071328"))
	for button_state in ["normal", "hover", "pressed"]:
		var style := StyleBoxFlat.new()
		style.bg_color = Color("#80b4ff") if button_state == "normal" else Color("#b4d3ff")
		style.set_corner_radius_all(10)
		start.add_theme_stylebox_override(button_state, style)
	start.pressed.connect(start_selected_mode)
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 14)
	content.add_child(buttons)
	buttons.add_child(start)

	var settings := Button.new()
	settings.text = "Settings"
	settings.custom_minimum_size.x = 120
	settings.pressed.connect(open_settings)
	buttons.add_child(settings)

	dark_side_button = Button.new()
	dark_side_button.custom_minimum_size.x = 166
	dark_side_button.pressed.connect(toggle_dark_side)
	buttons.add_child(dark_side_button)

	woodland_button = Button.new()
	woodland_button.custom_minimum_size.x = 166
	woodland_button.pressed.connect(toggle_woodland_character)
	buttons.add_child(woodland_button)

	alien_button = Button.new()
	alien_button.custom_minimum_size.x = 166
	alien_button.pressed.connect(cycle_alien_form)
	buttons.add_child(alien_button)

	storybook_picker = OptionButton.new()
	storybook_picker.custom_minimum_size.x = 153
	for character_name in Storybook.NAMES:
		storybook_picker.add_item(character_name)
	storybook_picker.item_selected.connect(select_storybook_character)
	buttons.add_child(storybook_picker)

	moogie_picker = OptionButton.new()
	moogie_picker.custom_minimum_size.x = 153
	for monster_name in Moogie.NAMES:
		moogie_picker.add_item(monster_name)
	moogie_picker.item_selected.connect(select_moogie)
	buttons.add_child(moogie_picker)
	build_settings()


func build_settings() -> void:
	settings_panel = PopupPanel.new()
	add_child(settings_panel)
	var inset := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		inset.add_theme_constant_override("margin_" + side, 24)
	settings_panel.add_child(inset)
	inset.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var form := VBoxContainer.new()
	form.add_theme_constant_override("separation", 12)
	inset.add_child(form)
	form.add_child(make_label("Settings", 32, Color("#f4f7ff")))
	form.add_child(make_label("Theme code", 18, Color("#b2b9d3")))

	code_input = LineEdit.new()
	code_input.placeholder_text = "I_LOVE_…"
	code_input.max_length = 40
	code_input.custom_minimum_size.y = 40
	code_input.text_submitted.connect(apply_theme_code)
	form.add_child(code_input)
	code_feedback = make_label("", 16, STAR_INK)
	form.add_child(code_feedback)

	var apply_button := Button.new()
	apply_button.text = "Apply Code"
	apply_button.pressed.connect(func() -> void: apply_theme_code(code_input.text))
	form.add_child(apply_button)

	normal_theme_button = Button.new()
	normal_theme_button.text = "Back to Normal"
	normal_theme_button.pressed.connect(set_visual_theme.bind(VisualTheme.NORMAL))
	form.add_child(normal_theme_button)

	courier_picker = OptionButton.new()
	courier_picker.item_selected.connect(func(index: int) -> void: select_courier(courier_picker.get_item_id(index)))
	form.add_child(courier_picker)
	update_roster_picker()


func open_settings() -> void:
	code_input.clear()
	code_feedback.text = ""
	if stars_enabled:
		code_feedback.text = "Outer Sector active"
	elif woodland_enabled:
		code_feedback.text = "Moonlit Wilds active"
	elif visual_theme == VisualTheme.ALIEN:
		code_feedback.text = "Alien Outpost active"
	elif visual_theme == VisualTheme.STORYBOOK:
		code_feedback.text = "%s selected" % Storybook.NAMES[storybook_character]
	elif visual_theme == VisualTheme.MOOGIE:
		code_feedback.text = "Moogie Hollow active"
	normal_theme_button.visible = visual_theme != VisualTheme.NORMAL
	courier_picker.visible = courier_picker.item_count > 1
	var dialog_height := 255 + (40 if normal_theme_button.visible else 0) + (42 if courier_picker.visible else 0)
	settings_panel.popup_centered(Vector2i(430, dialog_height))
	code_input.grab_focus()


func apply_theme_code(code: String) -> void:
	var normalized := code.strip_edges().to_upper()
	var storybook_index := Storybook.CODES.find(normalized)
	if storybook_index >= 0:
		storybook_character = storybook_index
		set_visual_theme(VisualTheme.STORYBOOK)
		return
	match normalized:
		STARS_CODE:
			set_visual_theme(VisualTheme.OUTER_SECTOR)
		WOODLAND_CODE:
			set_visual_theme(VisualTheme.WOODLAND)
		ALIEN_CODE, "I_LOVE_BEN10":
			set_visual_theme(VisualTheme.ALIEN)
		MOOGIE_CODE:
			set_visual_theme(VisualTheme.MOOGIE)
		KIRBY_CODE:
			moogie_character = Moogie.COMET_BUNNY
			set_visual_theme(VisualTheme.MOOGIE)
		_:
			code_feedback.text = "Code not recognized."


func set_visual_theme(theme_choice: VisualTheme) -> void:
	visual_theme = theme_choice
	apply_visual_theme()
	save_roster()
	reset_run()
	settings_panel.hide()


func apply_visual_theme() -> void:
	var hud_color := Color("#baf6ff")
	var heading_color := Color("#f4f7ff")
	var button_color := Color("#80b4ff")
	var button_hover := Color("#b4d3ff")
	var menu_colors := PackedColorArray([Color("#050711"), Color("#080a16fc"),
		Color("#080a1640"), Color("#080a1620")])
	solid.albedo_color = DEFAULT_TRACK
	menu_heading.text = "VOID\nCOURIER"
	panel_style.bg_color = Color("#101831f5")
	panel_style.border_color = Color("#436683")
	if stars_enabled:
		solid.albedo_color = STARS_TRACK
		menu_heading.text = "OUTER\nSECTOR"
		hud_color = STAR_INK
		heading_color = STAR_INK
		button_color = Color("#e5ba75")
		button_hover = STAR_INK
		menu_colors = PackedColorArray([Color("#100c16"), Color("#100c16ef"),
			Color("#100c1634"), Color("#100c1610")])
		panel_style.bg_color = Color("#241d2df5")
		panel_style.border_color = Color("#ae8c61")
		start_sector_music()
	elif woodland_enabled:
		solid.albedo_color = Woodland.FOREST_TRACK
		menu_heading.text = "MOONLIT\nWILDS"
		hud_color = Woodland.FOREST_INK
		heading_color = hud_color
		button_color = Color("#acc98a")
		button_hover = hud_color
		menu_colors = PackedColorArray([Color("#101c1d"), Color("#101c1de8"),
			Color("#101c1d35"), Color("#101c1d08")])
		panel_style.bg_color = Color("#203332f5")
		panel_style.border_color = Color("#7c9e79")
	elif visual_theme == VisualTheme.ALIEN:
		solid.albedo_color = Alien.TRACK
		menu_heading.text = "ALIEN\nOUTPOST"
		hud_color = Alien.INK
		heading_color = hud_color
		button_color = Color("#8dd978")
		button_hover = hud_color
		menu_colors = PackedColorArray([Color("#101c18"), Color("#101c18f0"),
			Color("#101c1838"), Color("#101c1809")])
		panel_style.bg_color = Color("#243535f5")
		panel_style.border_color = Color("#719a78")
	elif visual_theme == VisualTheme.STORYBOOK:
		solid.albedo_color = Storybook.TRACK
		menu_heading.text = "STORYBOOK\nTERRACE"
		menu_heading.add_theme_font_size_override("font_size", 79)
		hud_color = Storybook.INK
		heading_color = hud_color
		button_color = Color("#d6aa72")
		button_hover = hud_color
		menu_colors = PackedColorArray([Color("#211811"), Color("#211811ed"),
			Color("#21181132"), Color("#2118110b")])
		panel_style.bg_color = Color("#352b25f5")
		panel_style.border_color = Color("#ae8761")
	elif visual_theme == VisualTheme.MOOGIE:
		solid.albedo_color = Moogie.TRACK
		menu_heading.text = "MOOGIE\nHOLLOW"
		hud_color = Moogie.INK
		heading_color = hud_color
		button_color = Color("#efaacb")
		button_hover = hud_color
		menu_colors = PackedColorArray([Color("#29162a"), Color("#29162aec"),
			Color("#29162a30"), Color("#29162a09")])
		panel_style.bg_color = Color("#40253bf5")
		panel_style.border_color = Color("#ad6d95")
	theme_track_color = solid.albedo_color
	paint_course(theme_track_color)
	if visual_theme != VisualTheme.STORYBOOK:
		menu_heading.add_theme_font_size_override("font_size", 93)
	if not stars_enabled and is_instance_valid(sector_music):
		sector_music.stop()

	var sky_color := STAR_INK if stars_enabled else Color("#b3b9cc")
	sky_star_material.albedo_color = sky_color
	sky_star_material.emission = sky_color
	for label in [level_label, level_banner, title_label]:
		label.add_theme_color_override("font_color", hud_color)
	standard_suit.visible = visual_theme == VisualTheme.NORMAL
	standard_planet.visible = visual_theme == VisualTheme.NORMAL
	orbital_scene.visible = stars_enabled
	update_sector_character()
	update_woodland_character()
	update_alien_form()
	update_storybook_character()
	update_moogie()
	map_choice_changed()
	rim_light.visible = visual_theme != VisualTheme.NORMAL
	scene_environment.ambient_light_energy = 0.49 if stars_enabled else 0.65
	solid.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	menu_heading.add_theme_color_override("font_color", heading_color)
	menu_shade.colors = menu_colors
	for button_state in ["normal", "hover", "pressed"]:
		var style := launch_button.get_theme_stylebox(button_state) as StyleBoxFlat
		style.bg_color = button_color if button_state == "normal" else button_hover
	menu_stars.visible = visual_theme != VisualTheme.NORMAL
	menu_stars.queue_redraw()


func selected_map_id() -> int:
	var character := current_courier
	match visual_theme:
		VisualTheme.OUTER_SECTOR:
			character = int(dark_side)
		VisualTheme.WOODLAND:
			character = int(royal_character)
		VisualTheme.ALIEN:
			character = alien_form
		VisualTheme.STORYBOOK:
			character = storybook_character
		VisualTheme.MOOGIE:
			character = moogie_character
	return character * 8 + int(visual_theme)


func character_map_name(profile: int) -> String:
	var character := profile >> 3
	match profile % 8:
		VisualTheme.OUTER_SECTOR:
			return ["Twin-Sun Crossing", "Ember Citadel"][character]
		VisualTheme.WOODLAND:
			return ["Shieldleaf Trail", "Moonstone Steps"][character]
		VisualTheme.ALIEN:
			return ["Watchtower Loop", "Velocity Vents", "Starfall Rift"][character]
		VisualTheme.STORYBOOK:
			return ["Lantern Rooftops", "Bronze Colonnade", "Lost Archive"][character]
		VisualTheme.MOOGIE:
			return ["Berrybounce Burrow", "Bristleberry Bend", "Comet Hollow"][character]
	var courier_maps := ["Courier Tunnel", "Skateway Sprint", "Updraft Spires",
		"Gravity Foundry", "Comet Chutes", "Driftglass Reach"]
	if character < courier_maps.size():
		return courier_maps[character]
	return "%s Circuit" % courier_name(character)


func map_choice_changed() -> void:
	var selected := selected_map_id()
	map_label.text = character_map_name(selected)
	if visual_theme == VisualTheme.ALIEN:
		map_label.text += "   •   T transforms"
	if state == State.READY or selected == queued_map_id or not is_instance_valid(track):
		return
	queued_map_id = selected
	var next_boundary := level * LEVEL_ROWS
	if next_row <= next_boundary:
		return
	for row in range(next_boundary, next_row):
		for tile in rows[row]:
			if tile != null:
				track.remove_child(tile)
				tile.queue_free()
		rows.erase(row)
	next_row = next_boundary
	stream_track()


func select_moogie(index: int) -> void:
	moogie_character = index
	update_moogie()
	map_choice_changed()
	save_roster()


func update_moogie() -> void:
	var active := visual_theme == VisualTheme.MOOGIE
	moogie.show_monster(active, moogie_character)
	moogie_picker.visible = active
	moogie_picker.select(moogie_character)


func select_storybook_character(index: int) -> void:
	storybook_character = index
	update_storybook_character()
	map_choice_changed()
	save_roster()


func update_storybook_character() -> void:
	var active := visual_theme == VisualTheme.STORYBOOK
	storybook.show_character(active, storybook_character)
	storybook_picker.visible = active
	storybook_picker.select(storybook_character)


func cycle_alien_form() -> void:
	if visual_theme != VisualTheme.ALIEN:
		return
	alien_form = (alien_form + 1) % Alien.FORMS.size()
	update_alien_form()
	map_choice_changed()
	update_hud()
	save_roster()


func update_alien_form() -> void:
	var active := visual_theme == VisualTheme.ALIEN
	alien.set_form(active, alien_form)
	alien_button.visible = active
	alien_button.text = "Transform   •   %s" % Alien.FORMS[alien_form]


func toggle_woodland_character() -> void:
	royal_character = not royal_character
	update_woodland_character()
	map_choice_changed()
	save_roster()


func update_woodland_character() -> void:
	woodland.show_character(woodland_enabled, royal_character)
	woodland_button.visible = woodland_enabled
	woodland_button.text = "Play as the Ranger" if royal_character else "Play as the Princess"


func toggle_dark_side() -> void:
	if not stars_enabled:
		return
	dark_side = not dark_side
	update_sector_character()
	map_choice_changed()
	save_roster()


func update_sector_character() -> void:
	anakin_model.visible = stars_enabled and not dark_side
	vader_model.visible = stars_enabled and dark_side
	twin_sun_scene.visible = stars_enabled and not dark_side
	fortress_scene.visible = stars_enabled and dark_side
	battle_station.visible = stars_enabled
	battle_station.position = Vector3(31, 16, -105) if dark_side else Vector3(-29, 13, -122)
	battle_station.scale = Vector3.ONE if dark_side else Vector3.ONE * 0.72
	scene_environment.background_color = Color("#10070e") if stars_enabled and dark_side else Color("#04060f")
	rim_light.light_color = Color("#f7837e") if stars_enabled and dark_side else Color("#9ec4ff")
	sector_signal.albedo_color = Color("#ff515f") if dark_side else Color("#fff0b8")
	sector_signal.emission = sector_signal.albedo_color
	dark_side_button.visible = stars_enabled
	dark_side_button.text = "Return to the Light" if dark_side else "The Dark Side"
	dark_side_button.tooltip_text = "Switch to Anakin Skywalker" if dark_side else "Switch to Darth Vader"


func start_sector_music() -> void:
	if is_instance_valid(sector_music):
		if not sector_music.playing and DisplayServer.get_name() != "headless":
			sector_music.play()
		return
	const SAMPLE_RATE := 22050
	const SECONDS := 8.0
	const NOTES := [65.41, 73.42, 58.27, 55.0]
	var frames := int(SAMPLE_RATE * SECONDS)
	var samples := PackedByteArray()
	samples.resize(frames * 2)
	for frame in range(frames):
		var time := float(frame) / SAMPLE_RATE
		var phrase := int(time / 2.0)
		var local_time := fposmod(time, 2.0)
		var envelope := minf(1.0, local_time * 4.0) * minf(1.0, (2.0 - local_time) * 3.0)
		var root: float = NOTES[phrase]
		var chord := sin(TAU * root * time) * 0.48 + sin(TAU * root * 1.5 * time) * 0.17
		var beat := fposmod(time, 0.5)
		var pulse := exp(-15.0 * beat) * sin(TAU * root * 2.0 * beat) * 0.20
		samples.encode_s16(frame * 2, int((chord * envelope + pulse) * 8500.0))
	var soundtrack := AudioStreamWAV.new()
	soundtrack.format = AudioStreamWAV.FORMAT_16_BITS
	soundtrack.mix_rate = SAMPLE_RATE
	soundtrack.data = samples
	soundtrack.loop_mode = AudioStreamWAV.LOOP_FORWARD
	soundtrack.loop_end = frames
	sector_music = AudioStreamPlayer.new()
	sector_music.stream = soundtrack
	sector_music.volume_db = -18.0
	add_child(sector_music)
	if DisplayServer.get_name() != "headless":
		sector_music.play()


func build_theme_star() -> void:
	star_material = material(STAR_INK)
	star_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	star_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	var vertices := SurfaceTool.new()
	vertices.begin(Mesh.PRIMITIVE_TRIANGLES)
	for corner in range(10):
		vertices.add_vertex(Vector3.ZERO)
		for point in [corner, corner + 1]:
			var radial := TAU * float(point) / 10.0 + PI * 0.5
			var length := 0.5 if point % 2 == 0 else 0.22
			vertices.add_vertex(Vector3(cos(radial), sin(radial), 0) * length)
	star_shape = vertices.commit()


func add_star(parent: Node3D, position_on_parent: Vector3, size: float) -> MeshInstance3D:
	var star := MeshInstance3D.new()
	star.mesh = star_shape
	star.material_override = star_material
	parent.add_child(star)
	star.position = position_on_parent
	star.scale = Vector3.ONE * size
	return star


func draw_menu_stars() -> void:
	var random := RandomNumberGenerator.new()
	random.seed = 1052
	for spark in range(95):
		var at := Vector2(random.randf(), random.randf()) * menu_stars.size
		var radius := random.randf_range(0.65, 2.20)
		var spark_color := Woodland.FOREST_INK if woodland_enabled else STAR_INK
		var paint := Color(spark_color, random.randf_range(0.20, 0.72))
		menu_stars.draw_circle(at, radius, paint)
		if spark % 7 == 0:
			menu_stars.draw_line(at - Vector2(radius * 3.4, 0), at + Vector2(radius * 3.4, 0), paint)
			menu_stars.draw_line(at - Vector2(0, radius * 3.4), at + Vector2(0, radius * 3.4), paint)


func start_selected_mode() -> void:
	var mode := mode_picker.get_selected_id()
	practice = mode == Mode.PRACTICE
	challenge_mode = mode if mode in [Mode.TROLL, Mode.RAGE] else 0
	reset_run()
	resume_run()


func return_to_title() -> void:
	record_run()
	practice = false
	challenge_mode = 0
	reset_run()


func record_run() -> bool:
	if practice or challenge_mode > 0 or int(distance) == 0:
		return false
	if level <= best_level and int(distance) <= best_distance:
		return false
	best_level = maxi(best_level, level)
	best_distance = maxi(best_distance, int(distance))
	save_roster()
	return true


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		record_run()


func make_label(copy: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = copy
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label


func reset_run(start_level := 1, keep_checkpoint := false) -> void:
	pause_screen.hide()
	pause_button.hide()
	state = State.READY
	if not keep_checkpoint:
		reset_run_tools()
		paint_course(theme_track_color)
	power_animation_left = 0.0
	power_effect.hide()
	clear_pickup()
	if is_instance_valid(track):
		remove_child(track)
		track.queue_free()
	track = Node3D.new()
	add_child(track)
	rows.clear()
	level = start_level
	suppress_level_intro = keep_checkpoint
	if not keep_checkpoint:
		active_map_id = selected_map_id()
		queued_map_id = active_map_id
	first_row = (level - 1) * LEVEL_ROWS
	next_row = first_row
	safe_lane = 0
	rng.seed = 9307
	steering_shove = 0.0
	steering_velocity = 0.0
	angle = 0.0
	camera_angle = 0.0
	height = 0.0
	vertical_speed = 0.0
	grounded = true
	jump_buffer = 0.0
	last_crumble_step = -1
	last_ground_tile = null
	crumble_chain = 0
	distance = (level - 1) * LEVEL_LENGTH
	event_level = 0
	tool_award_left = 0.0
	tool_award_message = ""
	followup_row = -1
	challenge_effect.clear()
	challenge_effect_end = 0.0
	challenge_effect_left = 0.0
	delayed_jump_left = -1.0
	challenge_roll = 0.0
	challenge_event_index = -1
	record_toast_left = 0.0
	trap_alert_left = 0.0
	stream_track()
	update_runner(0.0)
	state = State.READY
	update_hud()
	start_screen.show()
	overlay.hide()
	level_label.hide()
	tutorial_label.hide()
	track.visible = visual_theme == VisualTheme.NORMAL
	runner_shadow.visible = track.visible
	camera.fov = 52.0 if visual_theme != VisualTheme.NORMAL else 57.0
	camera.position = Vector3(-2.4, -0.6, 6.7)
	camera.look_at(Vector3(-2.0, -2.8, -7.0))
	robot.rotation.y = 2.7
	reset_view_interpolation()


func show_menu(heading: String, details: String, button_text: String) -> void:
	title_label.text = heading
	detail_label.text = details
	play_button.text = button_text
	tutorial_label.hide()
	level_banner.hide()
	pause_button.hide()
	overlay.show()


func resume_run() -> void:
	if state == State.SKILL_REQUIRED:
		equip_run_tool(required_courier(level))
	elif require_skill_courier():
		return
	camera.fov = 57.0
	track.show()
	state = State.RUNNING
	robot.rotation.y = 0.0
	start_screen.hide()
	overlay.hide()
	level_label.show()
	pause_button.show()
	update_runner(0.0)
	reset_view_interpolation()
	update_hud()


func reset_view_interpolation() -> void:
	runner.reset_physics_interpolation()
	camera.reset_physics_interpolation()
	space_backdrop.reset_physics_interpolation()


func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo or settings_panel.visible:
		return
	if state == State.PAUSED:
		if event.keycode == KEY_ESCAPE:
			unpause_run()
		return
	if event.keycode == KEY_R:
		var new_record := record_run()
		reset_run()
		record_toast_left = 3.0 if new_record else 0.0
		resume_run()
		return
	if state == State.SKILL_REQUIRED:
		if event.keycode in [KEY_ENTER, KEY_SPACE]:
			resume_run()
		elif event.keycode == KEY_ESCAPE:
			return_to_title()
		return
	if state == State.REWARD:
		match event.keycode:
			KEY_1:
				equip_unlocked_courier()
			KEY_2:
				equip_original_courier()
			KEY_ENTER, KEY_ESCAPE:
				resume_run()
		return
	if state != State.RUNNING:
		if event.keycode in [KEY_ENTER, KEY_SPACE]:
			start_selected_mode()
		return
	match event.keycode:
		KEY_SPACE, KEY_UP, KEY_W:
			if active_pickup == PowerPickup.JUMP_LOCK:
				return
			var delay := float(challenge_effect.get("jump_delay", 0.0))
			if delay <= 0.0:
				jump_buffer = 0.13
			elif delayed_jump_left < 0.0:
				delayed_jump_left = delay
		KEY_ESCAPE:
			pause_run()
		KEY_T:
			cycle_alien_form()


func create_row(row: int) -> void:
	var row_level := int(float(row) / LEVEL_ROWS) + 1
	var local_row := row % LEVEL_ROWS
	var sides := tunnel_shape.side_count(row_level)
	if local_row == 0:
		rng.seed = 9307 + row_level * 127
		safe_lane = 0
		plan_pickups(row_level)
	var safe_section := local_row < SAFE_ROWS or local_row >= LEVEL_ROWS - SAFE_ROWS
	var pattern := "#".repeat(sides)
	if practice:
		pattern = practice_pattern(row, sides)
	elif not safe_section:
		if challenge_mode > 0:
			pattern = countdown_pattern(row_level, local_row, sides)
		else:
			pattern = tutorial_pattern(local_row, sides) if row_level == 1 else level_pattern(row_level, local_row, sides)
	if not safe_section and required_courier(row_level) == 0:
		var map_id := active_map_id if row_level <= level else queued_map_id
		pattern = CourseLayouts.character_variant(pattern, map_id, row_level, local_row, practice, challenge_mode > 0)
	var profile := tunnel_shape.profile_for_row(row_level, local_row)
	var tiles: Array[Tile] = []
	for side in range(sides):
		var marker := pattern[side]
		if marker in [".", ":"]:
			tiles.append(null)
			continue
		var tile := Tile.new()
		var facing := side * TAU / sides
		var up := Vector3(-sin(facing), cos(facing), 0)
		tile.outward = -up
		tile.rotation.z = facing
		var surface := tunnel_shape.contact(facing, profile, 0.5)
		var center := Vector2(surface.x, surface.y)
		tile.position = Vector3(center.x, center.y, -row * DEPTH)
		track.add_child(tile)
		tile.high_barrier = marker == "H"
		tile.countdown_drop = marker == "D"
		tile.trapdoor = marker == "T" or tile.countdown_drop
		tile.fragile = marker == "!" or tile.trapdoor
		if tile.countdown_drop:
			tile.warning_left = 0.23 - 0.11 * difficulty(row_level) if challenge_mode == Mode.TROLL else 0.09
		elif tile.trapdoor:
			tile.warning_left = 0.12
		tile.single_crack = marker == "|"
		tile.surface = solid
		if tile.trapdoor:
			tile.surface = material(solid.albedo_color, true)
			tile.surface.emission_energy_multiplier = 0.0
			tile.surface.shading_mode = solid.shading_mode
			tile.surface.emission = Color("#ffce7c")
		elif tile.fragile:
			var stone_color := theme_track_color.lerp(Color("#69717a"), 0.76).darkened(0.08)
			tile.surface = material(stone_color.darkened(0.18))
			tile.surface.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			tile.crumble_finish = fractured_finish.duplicate() as ShaderMaterial
			tile.crumble_finish.set_shader_parameter("ceramic", stone_color)
			tile.crumble_finish.set_shader_parameter("brittle", true)
		if profile.x != profile.y:
			build_shape_connector(tile, profile, side, center, facing)
			tiles.append(tile)
			continue

		if sides == TunnelShape.CIRCLE_LANES and tile.crumble_finish == null and not tile.high_barrier:
			var curved_panel := build_shape_connector(tile, profile, side, center, facing)
			curved_panel.set_meta("panel_width", 2.0 * center.length() * sin(PI / sides))
			curved_panel.set_meta("primary_face", true)
			if row % 2 == 0:
				decorate_theme_tile(curved_panel, float(curved_panel.get_meta("panel_width")))
			tiles.append(tile)
			continue

		var points := tunnel_shape.lane_points(profile, side)
		if tile.crumble_finish != null:
			var slab_width := points[0].distance_to(points[-1])
			if sides == TunnelShape.CIRCLE_LANES:
				tile.crumble_finish.set_shader_parameter("curve_center", facing)
				tile.crumble_finish.set_shader_parameter("curve_radius", TunnelShape.RADIUS)
				slab_width = TunnelShape.RADIUS * TAU / sides
			tile.crumble_finish.set_shader_parameter("outline_half_size", Vector2(slab_width, DEPTH) * 0.5)
		var widest := 0
		for index in range(1, points.size() - 1):
			if points[index].distance_squared_to(points[index + 1]) > points[widest].distance_squared_to(points[widest + 1]):
				widest = index
		for index in range(points.size() - 1):
			var edge := points[index + 1] - points[index]
			var middle := (points[index] + points[index + 1]) * 0.5
			var local_middle := (middle - center).rotated(-facing)
			var face := Node3D.new()
			face.position = Vector3(local_middle.x, local_middle.y, 0)
			face.rotation.z = edge.angle() - facing
			face.set_meta("panel_width", edge.length())
			face.set_meta("primary_face", index == widest)
			tile.add_child(face)
			build_tile_face(tile, face, edge.length(), index == widest, row)

		tiles.append(tile)
	rows[row] = tiles
	spawn_pickup(tiles, local_row)


func build_shape_connector(tile: Tile, profile: Vector3i, side: int,
		center: Vector2, facing: float) -> MeshInstance3D:
	var segments := 1 if profile.x == profile.y else 12
	var geometry := SurfaceTool.new()
	geometry.begin(Mesh.PRIMITIVE_TRIANGLES)
	var front := tunnel_shape.lane_points(profile, side, 0.0)
	for step in range(segments):
		var amount := float(step + 1) / segments
		var back := tunnel_shape.lane_points(profile, side, amount)
		var front_z := DEPTH * (0.5 - float(step) / segments)
		var back_z := DEPTH * (0.5 - amount)
		for facet in range(front.size() - 1):
			var a := connector_vertex(front[facet], center, facing, front_z)
			var b := connector_vertex(front[facet + 1], center, facing, front_z)
			var c := connector_vertex(back[facet + 1], center, facing, back_z)
			var d := connector_vertex(back[facet], center, facing, back_z)
			var normal := (a - b).cross(c - b).normalized()
			add_crack_face(geometry, a, d, c, b, -normal)
		front = back

	var connector := MeshInstance3D.new()
	connector.mesh = geometry.commit()
	connector.material_override = tile.surface
	tile.add_child(connector)
	return connector


func connector_vertex(point: Vector2, center: Vector2, facing: float, depth: float) -> Vector3:
	var local := (point - center).rotated(-facing)
	return Vector3(local.x, local.y, depth)


func build_tile_face(tile: Tile, face: Node3D, width: float, primary_face: bool, row: int) -> void:
	if tile.high_barrier:
		box(face, Vector3(width, KITE_WALL_HEIGHT, 0.27),
			Vector3(0, KITE_WALL_HEIGHT * 0.5, 0), sector_metal)
		box(face, Vector3(width, 0.065, 0.29),
			Vector3(0, KITE_WALL_HEIGHT - 0.035, 0), gold)
	var panel := box(face, Vector3(width, PANEL_THICKNESS, DEPTH),
		Vector3(0, -PANEL_THICKNESS * 0.5, 0), tile.surface)
	if tile.crumble_finish != null:
		panel.material_overlay = tile.crumble_finish
		tile.prepare_fracture()
		tile.crumble_panels.append(panel)
	else:
		panel.material_overlay = panel_finish
		if primary_face and row % 2 == 0:
			decorate_theme_tile(face, width)


func plan_pickups(row_level: int) -> void:
	pending_pickup_rows.clear()
	if practice or row_level % 2 != 0:
		return
	var profile := active_map_id if row_level <= level else queued_map_id
	pickup_rng.seed = 79823 + row_level * 1291 + profile * 317
	var count := pickup_rng.randi_range(1, 3)
	if required_courier(row_level) != 0:
		pending_pickup_rows.assign([1, 3, 5].slice(0, count))
		return
	match count:
		1:
			pending_pickup_rows.append(pickup_rng.randi_range(8, 12))
		2:
			pending_pickup_rows.assign([4, 15])
		3:
			pending_pickup_rows.assign([3, 8, 16])


func spawn_pickup(tiles: Array[Tile], row: int) -> void:
	if row < TunnelShape.MORPH_ROWS or pending_pickup_rows.is_empty() or row < pending_pickup_rows[0]:
		return
	var candidates: Array[Tile] = []
	for tile in tiles:
		if tile != null and not tile.fragile and not tile.high_barrier and not tile.single_crack:
			candidates.append(tile)
	if candidates.is_empty() or (candidates.size() == 1 and row < LEVEL_ROWS - SAFE_ROWS - 1):
		return
	var slot := candidates[pickup_rng.randi_range(0, candidates.size() - 1)]
	var pickup := PowerPickup.new()
	pickup.kind = pickup_rng.randi_range(0, PowerPickup.EFFECTS.size() - 1)
	var faces := slot.get_children()
	slot.add_child(pickup)
	for face in faces:
		pickup.add_surface(face.transform, float(face.get_meta("panel_width")), bool(face.get_meta("primary_face")))
	slot.pickup = pickup
	pending_pickup_rows.pop_front()


func pickup_modifier(key: String) -> float:
	if active_pickup < 0:
		return 1.0
	var effect: Dictionary = PowerPickup.EFFECTS[active_pickup]
	var multiplier := float(effect.get(key, 1.0))
	if active_pickup == PowerPickup.BOOST_PAD and key == "speed":
		var remaining := clampf(pickup_time_left / float(effect["duration"]), 0.0, 1.0)
		return lerpf(1.0, multiplier, remaining * remaining)
	return multiplier


func clear_pickup() -> void:
	active_pickup = -1
	pickup_time_left = 0.0
	pickup_end_distance = INF


func advance_pickup(delta: float) -> void:
	if active_pickup < 0:
		return
	pickup_time_left -= delta
	if pickup_time_left <= 0.0 or distance >= pickup_end_distance:
		clear_pickup()


func collect_pickup(tile: Tile, row_offset: float) -> void:
	if tile == null or not is_instance_valid(tile.pickup):
		return
	var pickup := tile.pickup as PowerPickup
	if absf(row_offset) > PowerPickup.length_for_kind(pickup.kind) * 0.5 - 0.01 or not grounded or absf(height) > 0.08:
		return
	active_pickup = pickup.kind
	pickup_time_left = float(PowerPickup.EFFECTS[active_pickup]["duration"])
	pickup_end_distance = (level - 1) * LEVEL_LENGTH + 25.0 if required_courier(level) != 0 else INF
	tile.pickup = null
	pickup.queue_free()
	if active_pickup == PowerPickup.JUMP_LOCK:
		jump_buffer = 0.0
		delayed_jump_left = -1.0


func decorate_theme_tile(tile: Node3D, width: float) -> void:
	var accent := theme_decor[int(visual_theme)]
	for side in [-1, 1]:
		var edge: float = side * maxf(0.04, width * 0.5 - 0.29)
		match visual_theme:
			VisualTheme.OUTER_SECTOR:
				box(tile, Vector3(0.35, 0.037, DEPTH - 0.24), Vector3(edge, 0.016, 0), sector_metal)
				for vent in range(-1, 2):
					box(tile, Vector3(0.22, 0.022, 0.10), Vector3(edge, 0.040, vent * 0.84), accent)
				box(tile, Vector3(0.05, 0.016, 0.48), Vector3(edge - side * 0.21, 0.015, -0.98), sector_signal)
				box(tile, Vector3(0.05, 0.016, 0.48), Vector3(edge - side * 0.21, 0.015, 0.98), sector_signal)
			VisualTheme.WOODLAND:
				for leaf_index in [-1, 1]:
					var leaf := box(tile, Vector3(0.12, 0.028, 0.36),
						Vector3(edge - side * 0.10, 0.018, leaf_index * 0.20), accent)
					leaf.rotation.y = side * leaf_index * 0.58
			VisualTheme.ALIEN:
				box(tile, Vector3(0.34, 0.026, 1.50), Vector3(edge, 0.016, 0), dark)
				for diode in range(-1, 2):
					box(tile, Vector3(0.19, 0.022, 0.094), Vector3(edge, 0.034, diode * 0.38), accent)
			VisualTheme.STORYBOOK:
				var brass := box(tile, Vector3(0.22, 0.026, 0.22), Vector3(edge, 0.016, 0), accent)
				brass.rotation.y = PI * 0.25
				box(tile, Vector3(0.081, 0.020, 1.1), Vector3(edge, 0.012, 0), accent)
			VisualTheme.MOOGIE:
				for sprinkle in range(-1, 2):
					var mark := box(tile, Vector3(0.16, 0.022, 0.31),
						Vector3(edge - side * 0.07, 0.016, sprinkle * 0.40), accent)
					mark.rotation.y = side * (0.28 + sprinkle * 0.42)


func tutorial_pattern(row: int, sides: int) -> String:
	match row:
		5, 6:
			return "." + "#".repeat(sides - 1)
		9:
			return "|".repeat(sides)
		11:
			return ":".repeat(sides)
		16:
			return "!".repeat(sides)
		17:
			return "!" + "#".repeat(sides - 1)
	return "#".repeat(sides)


func practice_pattern(row: int, sides: int) -> String:
	if visual_theme == VisualTheme.OUTER_SECTOR and row == 14:
		return ":".repeat(sides)
	if visual_theme == VisualTheme.WOODLAND and row in [7, 8]:
		return "##|" + "#".repeat(sides - 3)
	if visual_theme == VisualTheme.ALIEN and row in [14, 15]:
		return ("###.." + "#".repeat(sides)).left(sides)
	match row:
		5, 6:
			return ".".repeat(sides - 1) + "#"
		11:
			return ":".repeat(sides)
		16:
			return "!".repeat(sides)
		17:
			return "!!" + "#".repeat(sides - 2)
	return "#".repeat(sides)


func countdown_pattern(row_level: int, row: int, sides: int) -> String:
	if row < COUNTDOWN_ROW:
		if row == 7 and visual_theme == VisualTheme.WOODLAND:
			return "|".repeat(sides)
		if row == 8 and visual_theme == VisualTheme.ALIEN:
			return "##|" + "#".repeat(sides - 3)
		if row == 7 and visual_theme == VisualTheme.OUTER_SECTOR:
			return ("###|" + "#".repeat(sides)).left(sides)
		return "#".repeat(sides)
	if row <= COUNTDOWN_ROW + 1:
		return "D".repeat(sides)
	if challenge_mode == Mode.TROLL:
		if row_level > 1 and row == TRAP_ROW:
			return "T".repeat(sides)
		return "#".repeat(sides)

	var progress := row - COUNTDOWN_ROW
	var phase := progress % 4
	var lane_change := floori(float(progress) / 4.0)
	var route := posmod(lane_change, sides)
	if visual_theme == VisualTheme.WOODLAND:
		route = posmod(-lane_change, sides)
	elif visual_theme == VisualTheme.ALIEN:
		route = lane_change % 2
	if phase == 1:
		return ":".repeat(sides)
	var pattern := ""
	for side in range(sides):
		if side == route or side == posmod(route + 1, sides):
			pattern += "#"
		elif row_level < 3 and phase == 3 and side == posmod(route + 2, sides):
			pattern += "!"
		else:
			pattern += "."
	return pattern


func rage_pattern(row: int, sides: int) -> String:
	if row == SAFE_ROWS:
		safe_lane = 0
		return "#".repeat(sides)
	var phase := (row - SAFE_ROWS) % 4
	var old_lane := safe_lane
	if phase == 0:
		safe_lane = posmod(safe_lane + 1, sides)
	if phase == 2:
		return ":".repeat(sides)
	var pattern := ""
	for side in range(sides):
		if side == safe_lane or (phase == 0 and side == old_lane):
			pattern += "#"
		elif side == posmod(safe_lane - 1, sides) and phase == 3:
			pattern += "!"
		else:
			pattern += "."
	return pattern


func themed_course_pattern(row_level: int, row: int, sides: int) -> String:
	var stretch := row - SAFE_ROWS
	var phase := stretch % 4
	var previous_lane := safe_lane
	if phase == 0:
		match visual_theme:
			VisualTheme.OUTER_SECTOR:
				safe_lane = posmod(safe_lane + 1, sides)
			VisualTheme.WOODLAND:
				safe_lane = posmod(safe_lane + (-1 if stretch < 8 else 1), sides)
			VisualTheme.ALIEN:
				var direction := 1 if (stretch / 4) % 2 == 0 else -1
				safe_lane = posmod(safe_lane + direction, sides)
			VisualTheme.STORYBOOK:
				safe_lane = posmod(safe_lane - 1, sides)
			VisualTheme.MOOGIE:
				safe_lane = posmod(safe_lane + (1 if stretch % 8 == 0 else -1), sides)

	if visual_theme == VisualTheme.OUTER_SECTOR and phase == 2:
		return (":" if stretch < 6 or row_level < 4 else ".").repeat(sides)

	var pattern := ""
	for side in range(sides):
		var offset := posmod(side - safe_lane, sides)
		if offset == 0 or (phase == 0 and side == previous_lane):
			pattern += "#"
		elif visual_theme == VisualTheme.WOODLAND and offset in [1, sides - 1]:
			pattern += "!" if phase in [1, 2] else "|"
		elif visual_theme == VisualTheme.ALIEN and offset == (2 if phase % 2 == 0 else sides - 2):
			pattern += ":" if row_level >= 4 else "|"
		elif visual_theme == VisualTheme.OUTER_SECTOR and offset == 1 and phase == 3:
			pattern += "#"
		elif visual_theme == VisualTheme.STORYBOOK and offset in [1, 2]:
			pattern += ":" if phase == 2 or (phase == 3 and row_level > 5) else "#"
		elif visual_theme == VisualTheme.MOOGIE and offset in [1, sides - 1]:
			pattern += ":" if phase == 1 and offset == 1 else "|"
		else:
			pattern += "."
	return pattern


func required_courier(for_level: int) -> int:
	if practice or challenge_mode > 0 or for_level < 11:
		return 0
	var slot := for_level % 10
	if slot in [1, 6]:
		return SPEED_COURIER if for_level < 21 else KITE_COURIER
	if slot in [3, 8]:
		return SPEED_COURIER
	return 0


func require_skill_courier() -> bool:
	var required := required_courier(level)
	if required == 0 or current_courier == required:
		return false
	if unlocked_courier < required:
		unlocked_courier = required
		save_roster()
		update_roster_picker()
	state = State.SKILL_REQUIRED
	equip_button.hide()
	original_button.hide()
	var speed_trial := required == SPEED_COURIER
	var details := "Only Speed’s skateboard can clear this long gap." if speed_trial else "Only Kite can jump high enough to clear these barriers."
	var action := "Ride with Speed" if speed_trial else "Jump with Kite"
	show_menu("LEVEL %d" % level, details, action)
	return true


func level_pattern(row_level: int, row: int, sides: int) -> String:
	var required := required_courier(row_level)
	if required == SPEED_COURIER:
		return ("." if row >= SPEED_GAP_ROW and row < SPEED_GAP_ROW + 3 else "#").repeat(sides)
	if required == KITE_COURIER:
		return ("H" if row in KITE_WALL_ROWS else "#").repeat(sides)
	if row_level % 10 == 9:
		return rage_pattern(row, sides)
	var original_course := CourseLayouts.pattern(row_level, row - SAFE_ROWS, int(visual_theme), sides)
	if not original_course.is_empty():
		return original_course
	if visual_theme != VisualTheme.NORMAL:
		return themed_course_pattern(row_level, row, sides)
	var phase := (row - SAFE_ROWS) % 4
	var challenge := difficulty(row_level)
	var wall_run := row_level % 3 == 2
	var jump_circuit := row_level % 3 == 0
	if phase == 2:
		if jump_circuit:
			return (":" if row % 8 == 6 else ".").repeat(sides)
		if not wall_run and rng.randf() < 0.18 + 0.50 * challenge:
			return ".".repeat(sides)
	var old_lane := safe_lane
	if phase == 0:
		var turn_direction := 1 if wall_run or rng.randf() < 0.5 else -1
		safe_lane = posmod(safe_lane + turn_direction, sides)
	var pattern := ""
	for side in range(sides):
		if side == safe_lane or (phase == 0 and side == old_lane):
			pattern += "#"
		elif wall_run and posmod(side - safe_lane, sides) > (2 if challenge < 0.45 else 1):
			pattern += "."
		elif rng.randf() < 0.19 + 0.58 * challenge:
			pattern += "."
		else:
			var hazard := rng.randf()
			if hazard < 0.12 + 0.26 * challenge:
				pattern += "!"
			elif hazard < 0.23 + 0.36 * challenge:
				pattern += ":"
			elif hazard < 0.35 + 0.36 * challenge:
				pattern += "|"
			else:
				pattern += "#"
	return pattern


func difficulty(for_level: int) -> float:
	return 1.0 - 1.0 / (1.0 + (for_level - 1) * 0.09)


func stream_track() -> void:
	var current := floori((distance + DEPTH * 0.5) / DEPTH)
	while next_row <= current + 24:
		create_row(next_row)
		next_row += 1
	while first_row < current - 4:
		for tile in rows[first_row]:
			if tile != null:
				tile.queue_free()
		rows.erase(first_row)
		first_row += 1


func _physics_process(delta: float) -> void:
	if state != State.RUNNING:
		return
	record_toast_left = maxf(0.0, record_toast_left - delta)
	trap_alert_left = maxf(0.0, trap_alert_left - delta)
	tool_award_left = maxf(0.0, tool_award_left - delta)
	update_challenge_effect(delta)
	advance_pickup(delta)
	var speed := run_speed()
	var previous_distance := distance
	distance += speed * delta
	if practice and distance >= PRACTICE_LENGTH:
		return_to_title()
		return
	var current_level := floori((distance + DEPTH * 0.5) / LEVEL_LENGTH) + 1
	if current_level > level:
		level = current_level
		suppress_level_intro = false
		active_map_id = queued_map_id
		if challenge_mode == 0 and level in [10, 20]:
			award_milestone_tool()
		elif challenge_mode == 0 and level % UNLOCK_INTERVAL == 0 and level / UNLOCK_INTERVAL > unlocked_courier:
			unlock_courier()
			return
		if require_skill_courier():
			return

	stream_track()
	trigger_countdown_event()
	var row := floori((distance + DEPTH * 0.5) / DEPTH)
	var profile := tunnel_shape.profile_for_row(level, row % LEVEL_ROWS)
	var left := Input.is_key_pressed(KEY_LEFT) or Input.is_physical_key_pressed(KEY_A)
	var right := Input.is_key_pressed(KEY_RIGHT) or Input.is_physical_key_pressed(KEY_D)
	var steering := float(int(right) - int(left)) * float(challenge_effect.get("steering", 1))
	var target_turn_speed := steering * 3.2 * pickup_modifier("steering")
	# Ease into a turn and brake more quickly when the key is released.
	var response := 42.0 if steering == 0.0 else 11.0
	var blend := 1.0 - exp(-response * delta)
	var turn := target_turn_speed * delta + (steering_velocity - target_turn_speed) * blend / response
	steering_velocity = lerpf(steering_velocity, target_turn_speed, blend)
	if steering == 0.0 and absf(steering_velocity) < 0.001:
		steering_velocity = 0.0
	var remaining_shove := move_toward(steering_shove, 0.0, 3.2 * delta)
	var along := clampf(0.5 + (distance - row * DEPTH) / DEPTH, 0.0, 1.0)
	var walked_angle := tunnel_shape.move_along_surface(angle, turn * TunnelShape.RADIUS, profile, along)
	angle = wrapf(walked_angle + steering_shove - remaining_shove, -PI, PI)
	steering_shove = remaining_shove
	var corner_clearance := tunnel_shape.corner_clearance(angle, profile)
	if steering == 0.0 and steering_shove == 0.0:
		angle = wrapf(angle + clampf(corner_clearance, -delta * 1.5, delta * 1.5), -PI, PI)
	var on_corner := absf(tunnel_shape.corner_clearance(angle, profile)) > 0.0001
	var side := tunnel_shape.face_at(angle, profile.y)
	var support: Tile = null if on_corner else rows[row][side]
	var row_offset := distance - row * DEPTH
	collect_pickup(support, row_offset)
	if support != null and support.falling:
		if grounded and jump_buffer <= 0.0:
			height = -0.30
		support = null
	if jump_buffer > 0.0 and grounded and active_pickup != PowerPickup.JUMP_LOCK:
		var form_jump := 1.18 if visual_theme == VisualTheme.ALIEN and alien_form == 2 else 1.0
		vertical_speed = JUMP * float(active_power[3]) * form_jump * pickup_modifier("jump")
		grounded = false
		jump_buffer = 0.0
	else:
		jump_buffer = maxf(0.0, jump_buffer - delta)

	if not grounded or support == null:
		vertical_speed -= GRAVITY * float(active_power[4]) * float(challenge_effect.get("gravity", 1.0)) * delta
		height += vertical_speed * delta
	grounded = support != null and height <= 0.0 and height >= -0.27 and vertical_speed <= 0.0
	if grounded:
		height = 0.0
		vertical_speed = 0.0
	update_crumbling_contact(support if grounded else null)

	for index in range(maxi(first_row, row - 4), row + 1):
		for tile in rows[index]:
			if tile != null:
				tile.advance(delta)

	if hits_kite_wall(previous_distance) or height < -0.85:
		var new_record := record_run()
		reset_run(level, true)
		record_toast_left = 3.0 if new_record else 0.0
		resume_run()
		return
	update_runner(delta)
	update_hud()


func run_speed() -> float:
	var form_speed := 1.14 if visual_theme == VisualTheme.ALIEN and alien_form == 1 else 1.0
	var courier_speed := (10.0 + 8.0 * difficulty(level)) * float(active_power[2])
	var challenge_speed := float(challenge_effect.get("speed", 1.0))
	return courier_speed * form_speed * challenge_speed * pickup_modifier("speed")


func hits_kite_wall(previous_distance: float) -> bool:
	if required_courier(level) != KITE_COURIER or height >= KITE_WALL_HEIGHT:
		return false
	var level_start := (level - 1) * LEVEL_LENGTH
	for row in KITE_WALL_ROWS:
		var wall: float = level_start + row * DEPTH
		if previous_distance < wall and distance >= wall:
			return true
	return false


func skill_course_tip() -> String:
	var required := required_courier(level)
	var progress := distance - (level - 1) * LEVEL_LENGTH
	if required == SPEED_COURIER:
		var edge := (SPEED_GAP_ROW - 0.5) * DEPTH
		if progress >= edge - 1.5 and progress < edge:
			return "JUMP NOW   •   Carry your speed across"
		if progress >= edge - 10.0 and progress < edge:
			return "Long gap ahead   •   Jump at the edge"
	elif required == KITE_COURIER:
		for row in KITE_WALL_ROWS:
			var until_wall: float = (row * DEPTH - progress) / run_speed()
			if until_wall >= 0.25 and until_wall <= 0.44:
				return "JUMP NOW   •   Clear the high barrier"
			if until_wall > 0.44 and until_wall < 0.92:
				return "High barrier ahead   •   Get ready to jump"
	return ""


func next_challenge_event(mode: int) -> int:
	var catalog := ChallengeEvents.TROLL if mode == Mode.TROLL else ChallengeEvents.RAGE
	var deck: Array = challenge_decks.get(mode, [])
	if deck.is_empty():
		deck = range(catalog.size())
		for index in range(deck.size() - 1, 0, -1):
			var target := challenge_rng.randi_range(0, index)
			var swap: int = deck[index]
			deck[index] = deck[target]
			deck[target] = swap
		if deck.back() == last_challenge_draw.get(mode, -1):
			var repeated: int = deck.back()
			deck[deck.size() - 1] = deck[0]
			deck[0] = repeated
	var selected: int = deck.pop_back()
	challenge_decks[mode] = deck
	last_challenge_draw[mode] = selected
	return selected


func update_challenge_effect(delta: float) -> void:
	if delayed_jump_left >= 0.0:
		delayed_jump_left -= delta
		if delayed_jump_left < 0.0:
			jump_buffer = 0.13
	challenge_effect_left = maxf(0.0, challenge_effect_left - delta)
	if not challenge_effect.is_empty() and challenge_effect_left == 0.0 and distance >= challenge_effect_end:
		challenge_effect.clear()


func trigger_countdown_event() -> void:
	if challenge_mode == 0:
		return
	if followup_row >= 0 and distance >= (followup_row - 0.5) * DEPTH:
		drop_countdown_tiles(followup_row, followup_survivors)
		followup_row = -1

	var event_row := (level - 1) * LEVEL_ROWS + COUNTDOWN_ROW
	if event_level == level or distance < (event_row - 0.5) * DEPTH:
		return
	event_level = level
	challenge_event_index = next_challenge_event(challenge_mode)
	var catalog := ChallengeEvents.TROLL if challenge_mode == Mode.TROLL else ChallengeEvents.RAGE
	apply_challenge_event(catalog[challenge_event_index], event_row)


func apply_challenge_event(event: Dictionary, event_row: int) -> void:
	challenge_effect = event.duplicate()
	challenge_effect_end = distance + float(event.get("meters", 0.0))
	challenge_effect_left = float(event.get("seconds", 0.0))
	if event.has("keep"):
		drop_countdown_tiles(event_row, event["keep"])
	else:
		danger_click.play()
	if event.has("next_keep"):
		followup_row = event_row + 1
		followup_survivors.assign(event["next_keep"])
	if event.has("shove"):
		steering_shove = float(event["shove"]) * TAU / tunnel_shape.side_count(level)
	if event.has("bounce") and grounded:
		grounded = false
		vertical_speed = float(event["bounce"])


func drop_countdown_tiles(row: int, survivors: Array) -> void:
	danger_click.play()
	var tiles: Array[Tile] = rows[row]
	for side in range(tiles.size()):
		var tile := tiles[side]
		var keep := side in survivors
		if challenge_mode == Mode.TROLL and challenge_event_index == 2:
			keep = side % 2 == (row % LEVEL_ROWS - COUNTDOWN_ROW) % 2
		elif challenge_mode == Mode.RAGE and challenge_event_index == 2 and survivors.size() >= tiles.size():
			keep = side < tiles.size() - 1
		if tile != null and tile.countdown_drop and not keep:
			tile.arm()


func update_crumbling_contact(support: Tile) -> void:
	if support == null:
		return
	var tile_changed := support != last_ground_tile
	if tile_changed:
		last_ground_tile = support
		if support.countdown_drop:
			return
		if not support.fragile:
			crumble_chain = 0
			return
		if support.trapdoor:
			trap_alert_left = 0.55
			support.arm()
			danger_click.play()
			return
		crumble_chain += 1
		if crumble_chain > 1:
			danger_click.play()
	if support.crumble_finish == null:
		return
	var step_index := floori(distance / 1.1)
	if tile_changed or step_index != last_crumble_step:
		last_crumble_step = step_index
		var crossing_time := DEPTH / run_speed()
		var countdown_time := maxf(0.32, crossing_time + 0.14) if crumble_chain == 1 else minf(0.24, crossing_time * 0.56)
		support.step_on_crumbling_slab(countdown_time)


func _process(delta: float) -> void:
	if state == State.PAUSED:
		return
	update_power_animation(delta)
	if not stars_enabled:
		return
	orbit_time += delta
	orbital_ship.position.y = -3.0 + 0.48 * sin(orbit_time * 0.48)
	orbital_ship.rotation.z = deg_to_rad(12.0) + 0.045 * sin(orbit_time * 0.34)
	patrol_ship.position = Vector3(13.5 + 5.3 * sin(orbit_time * 0.42),
		-2.2 + 1.2 * cos(orbit_time * 0.59), -32.0 - 5.0 * sin(orbit_time * 0.52))
	patrol_ship.rotation.z = 0.24 * cos(orbit_time * 0.42)


func update_runner(delta: float) -> void:
	var floor_row := floori((distance + DEPTH * 0.5) / DEPTH)
	var floor_level := floori(float(floor_row) / LEVEL_ROWS) + 1
	var profile := tunnel_shape.profile_for_row(floor_level, floor_row % LEVEL_ROWS)
	var along := clampf(0.5 + (distance - floor_row * DEPTH) / DEPTH, 0.0, 1.0)
	var foot := tunnel_shape.contact(angle, profile, along)
	# Keep the feet on the exact surface while the suit and camera bank across corners.
	var before := tunnel_shape.contact(angle - 0.22, profile, along)
	var after := tunnel_shape.contact(angle + 0.22, profile, along)
	var surface_bank := atan2(after.y - before.y, after.x - before.x)
	runner_bank = lerp_angle(runner_bank, surface_bank, 1.0 - exp(-12.0 * delta)) if delta > 0.0 else surface_bank
	var surface_up := Vector3(-sin(surface_bank), cos(surface_bank), 0)
	var runner_up := Vector3(-sin(runner_bank), cos(runner_bank), 0)
	var contact_point := Vector3(foot.x, foot.y, -distance)
	# A small clearance keeps the boots from clipping as the suit rolls.
	var boot_clearance := 0.24 * absf(sin(runner_bank - surface_bank)) if grounded else 0.0
	runner.rotation.z = runner_bank
	runner.position = contact_point + surface_up * height + runner_up * boot_clearance

	var floor_side := tunnel_shape.face_at(angle, profile.y)
	var floor_tile: Tile = rows[floor_row][floor_side]
	var on_flat := absf(tunnel_shape.corner_clearance(angle, profile)) <= 0.0001
	runner_shadow.visible = floor_tile != null and not floor_tile.falling and on_flat
	runner_shadow.position = runner.to_local(contact_point + surface_up * 0.016)
	runner_shadow.rotation.z = wrapf(surface_bank - runner_bank, -PI, PI)

	var stride := sin(distance * 2.7) if grounded and robot.position.y == 0.0 else 0.0
	Proportions.stride_pair(feet, stride)
	Proportions.stride_pair(anakin_feet, stride)
	if anakin_model.visible:
		var pose_blend := 1.0 - exp(-16.0 * delta) if delta > 0.0 else 1.0
		anakin_free_arm.rotation.x = lerpf(anakin_free_arm.rotation.x, -stride * 0.30, pose_blend)
		anakin_model.rotation.z = lerpf(anakin_model.rotation.z, -steering_velocity * 0.035, pose_blend)
		anakin_model.rotation.x = lerpf(anakin_model.rotation.x, -0.06 if grounded else 0.0, pose_blend)
	Proportions.stride_pair(vader_feet, stride)
	woodland.animate(stride)
	alien.animate(stride, alien_form)
	storybook.animate(stride, storybook_character)
	moogie.animate(stride, grounded)
	camera_angle = lerp_angle(camera_angle, runner_bank, 1.0 - exp(-18.0 * delta)) if delta > 0.0 else runner_bank
	var camera_up := Vector3(-sin(camera_angle), cos(camera_angle), 0)
	camera.position = Vector3(0, 0, 7.8 - distance) + camera_up * 0.68
	space_backdrop.position.z = -distance
	var target := Vector3(0, 0, -distance - 8.0) - camera_up * 1.3
	camera.look_at(target, camera_up)
	challenge_roll = lerpf(challenge_roll, float(challenge_effect.get("roll", 0.0)), minf(1.0, delta * 7.0))
	camera.rotate_object_local(Vector3.BACK, challenge_roll)
	camera.fov = lerpf(camera.fov, float(challenge_effect.get("fov", 57.0)), minf(1.0, delta * 8.0))


func update_hud() -> void:
	level_label.text = "PRACTICE" if practice else "LEVEL %d" % level
	pickup_hud.visible = state == State.RUNNING and active_pickup >= 0
	if pickup_hud.visible:
		var effect: Dictionary = PowerPickup.EFFECTS[active_pickup]
		pickup_hud.text = "%s   •   %d s" % [effect["name"], ceili(pickup_time_left)]
		pickup_hud.add_theme_color_override("font_color", effect["color"])
	best_label.text = "BEST   Level %d" % best_level
	if record_toast_left > 0.0:
		best_label.text = "NEW BEST   Level %d" % best_level
	var distance_into_level := distance + DEPTH * 0.5 - (level - 1) * LEVEL_LENGTH
	var announcing_next := distance_into_level >= LEVEL_LENGTH - LEVEL_ANNOUNCEMENT_LEAD
	var announcing_current := not suppress_level_intro and distance_into_level < LEVEL_ANNOUNCEMENT_TRAIL
	level_banner.visible = not practice and state == State.RUNNING and (announcing_next or announcing_current)
	if level_banner.visible:
		var announced_level := level + 1 if announcing_next else level
		level_banner.text = "LEVEL %d" % announced_level

	var tip := skill_course_tip()
	if challenge_mode > 0:
		var event_distance := COUNTDOWN_ROW * DEPTH
		if distance_into_level >= COUNTDOWN_START and distance_into_level < event_distance:
			var remaining := (event_distance - distance_into_level) / (event_distance - COUNTDOWN_START)
			level_banner.text = str(ceili(3.0 * remaining))
			level_banner.visible = true
		elif challenge_effect.get("fake_countdown", false):
			level_banner.text = str(clampi(ceili(3.0 * challenge_effect_left / 1.35), 1, 3))
			level_banner.visible = true
	elif level == 1:
		if distance < 9.0:
			tip = "Left / Right or A / D   Move around the tube"
		elif distance < 18.0:
			tip = "Move left or right now to dodge the holes ahead"
		elif distance < 38.5:
			tip = "Jump across open gaps or steer around them."
		elif distance < 40.8:
			tip = "Gap ahead   •   Get ready to jump"
		elif distance < 42.0:
			tip = "JUMP NOW   •   Space, Up or W"
		elif distance < 53.0:
			tip = "Keep turning to run up the walls and onto the ceiling"
		elif distance < 65.0:
			tip = "Cracked slabs break more with each step. Keep moving!"
		elif distance < 70.0:
			tip = "The second cracked slab breaks faster. Jump or steer away."
		elif distance < 88.0:
			tip = "Keep running. Level 2 is just ahead."
	if practice:
		if distance < 18.0:
			tip = "Practice with %s   •   Move left onto the wall" % courier_name(current_courier)
		elif distance < 41.0:
			tip = "Double crack ahead   •   Get ready to jump"
		elif distance < 42.0:
			tip = "JUMP NOW   •   Space, Up or W"
		elif stars_enabled and distance >= 53.8 and distance < 54.7:
			tip = "JUMP NOW   •   Second break"
		else:
			tip = "Practice   •   Esc returns to the menu"
	if tool_award_left > 0.0:
		tip = tool_award_message
	if trap_alert_left > 0.0:
		tip = "TRAPDOOR   •   JUMP NOW"
	tutorial_label.text = tip
	tutorial_label.visible = state == State.RUNNING and challenge_mode == 0 and not tip.is_empty()


func courier_power(courier: int) -> Array:
	if courier == 0:
		return COURIERS[0]
	var variants := COURIERS.size() - 1
	var archetype: Array = COURIERS[1 + (courier - 1) % variants]
	var rank := floori(float(courier - 1) / variants)
	if rank == 0:
		return archetype
	var power := archetype.duplicate()
	var multiplier := 1.0 + 0.35 * float(rank) / (rank + 3.0)
	power[1] = "Enhanced power: %s" % archetype[1]
	for stat in range(2, 5):
		power[stat] = 1.0 + (float(archetype[stat]) - 1.0) * multiplier
	return power


func courier_name(courier: int) -> String:
	var call_sign: String = courier_power(courier)[0]
	if courier <= COURIERS.size() - 1:
		return call_sign
	return "%s %d" % [call_sign, 1 + int(float(courier - 1) / (COURIERS.size() - 1))]


func courier_description(courier: int) -> String:
	var power: Array = courier_power(courier)
	return "%s  •  %s" % [courier_name(courier), power[1]]


func load_roster() -> void:
	var config := ConfigFile.new()
	if config.load(ROSTER_FILE) == OK:
		unlocked_courier = maxi(0, int(config.get_value("roster", "unlocked", 0)))
		current_courier = clampi(int(config.get_value("roster", "selected", 0)), 0, unlocked_courier)
		if courier_family(current_courier) in [SPEED_COURIER, KITE_COURIER]:
			current_courier = 0
		best_level = maxi(0, int(config.get_value("records", "level", 0)))
		best_distance = maxi(0, int(config.get_value("records", "distance", 0)))
		var legacy_theme := VisualTheme.OUTER_SECTOR if config.get_value("settings", "stars_theme", false) else VisualTheme.NORMAL
		var stored_theme := int(config.get_value("settings", "visual_theme", legacy_theme))
		visual_theme = clampi(stored_theme, VisualTheme.NORMAL, VisualTheme.MOOGIE) as VisualTheme
		royal_character = bool(config.get_value("settings", "royal_character", false))
		alien_form = clampi(int(config.get_value("settings", "alien_form", 0)), 0, Alien.FORMS.size() - 1)
		dark_side = bool(config.get_value("settings", "dark_side", false))
		moogie_character = clampi(int(config.get_value("settings", "moogie_character", 0)), 0, Moogie.NAMES.size() - 1)
		storybook_character = clampi(int(config.get_value("settings", "storybook_character", 0)), 0, Storybook.NAMES.size() - 1)
	active_power = courier_power(current_courier)
	courier_paint.albedo_color = Color(active_power[5])


func save_roster() -> void:
	var config := ConfigFile.new()
	config.set_value("roster", "unlocked", unlocked_courier)
	config.set_value("roster", "selected", current_courier)
	config.set_value("records", "level", best_level)
	config.set_value("records", "distance", best_distance)
	config.set_value("settings", "visual_theme", int(visual_theme))
	config.set_value("settings", "royal_character", royal_character)
	config.set_value("settings", "alien_form", alien_form)
	config.set_value("settings", "dark_side", dark_side)
	config.set_value("settings", "storybook_character", storybook_character)
	config.set_value("settings", "moogie_character", moogie_character)
	var error := config.save(ROSTER_FILE)
	if error != OK:
		push_warning("Could not save the courier roster: %s" % error_string(error))


func courier_family(courier: int) -> int:
	return 0 if courier == 0 else 1 + (courier - 1) % (COURIERS.size() - 1)


func courier_available(courier: int) -> bool:
	match courier_family(courier):
		SPEED_COURIER:
			return speed_earned
		KITE_COURIER:
			return kite_earned
	return true


func reset_run_tools() -> void:
	speed_earned = false
	kite_earned = false
	if not courier_available(current_courier):
		select_courier(0)
	update_roster_picker()


func update_roster_picker() -> void:
	courier_picker.clear()
	for courier in range(unlocked_courier + 1):
		if courier_available(courier):
			courier_picker.add_item(courier_description(courier), courier)
	courier_picker.select(courier_picker.get_item_index(current_courier))


func select_courier(courier: int) -> void:
	current_courier = courier
	active_power = courier_power(courier)
	courier_paint.albedo_color = Color(active_power[5])
	courier_picker.select(courier_picker.get_item_index(courier))
	update_courier_gear()
	map_choice_changed()
	save_roster()


func equip_run_tool(courier: int) -> void:
	if courier == SPEED_COURIER:
		speed_earned = true
	elif courier == KITE_COURIER:
		kite_earned = true
	unlocked_courier = maxi(unlocked_courier, courier)
	update_roster_picker()
	select_courier(courier)
	celebrate_power(courier)


func award_milestone_tool() -> void:
	var courier := SPEED_COURIER if level == 10 else KITE_COURIER
	equip_run_tool(courier)
	tool_award_message = "SKATEBOARD EQUIPPED   •   Speed" if courier == SPEED_COURIER else "HIGH JUMP EQUIPPED   •   Kite"
	tool_award_left = 3.0


func unlock_courier() -> void:
	unlocked_courier += 1
	save_roster()
	update_roster_picker()
	state = State.REWARD
	update_hud()
	equip_button.show()
	equip_button.text = "1   Try %s" % courier_name(unlocked_courier)
	original_button.visible = current_courier != 0
	show_menu("COURIER UNLOCKED", "Level %d\n%s" % [level, courier_description(unlocked_courier)],
		"Keep Relay (original)" if current_courier == 0 else "Keep %s" % courier_name(current_courier))


func equip_unlocked_courier() -> void:
	if state == State.REWARD:
		select_courier(unlocked_courier)
		celebrate_power(unlocked_courier)
		resume_run()


func equip_original_courier() -> void:
	if state == State.REWARD:
		select_courier(0)
		paint_course(theme_track_color)
		resume_run()
