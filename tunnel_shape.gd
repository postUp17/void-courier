extends RefCounted

const RADIUS := 4.98
const MORPH_ROWS := 4
const CIRCLE_LANES := 10
const CIRCLE_FACETS := 80
const CORNER_CLEARANCE := 0.085
const SHAPES := [4, CIRCLE_LANES, 5, 4, 6, CIRCLE_LANES, 5, 8, 4, 12, 3, 7]

var cached_facets: Dictionary = {}


func side_count(level: int) -> int:
	return SHAPES[posmod(level - 1, SHAPES.size())]


func profile_for_row(level: int, local_row: int) -> Vector3i:
	var sides := side_count(level)
	var previous := side_count(level - 1) if level > 1 else sides
	if local_row < MORPH_ROWS and previous != sides:
		return Vector3i(previous, sides, local_row)
	return Vector3i(sides, sides, MORPH_ROWS)


func facet_count(lanes: int) -> int:
	return CIRCLE_FACETS if lanes == CIRCLE_LANES else lanes


func polygon_radius(angle: float, lanes: int) -> float:
	var sides := facet_count(lanes)
	var half_turn := PI / sides
	var offset := fposmod(angle + half_turn, 2.0 * half_turn) - half_turn
	var radius := 6.1 if sides == 3 else RADIUS
	return radius * cos(half_turn) / cos(offset)


func lane_points(profile: Vector3i, lane: int, along := 0.5) -> PackedVector2Array:
	if profile.x == profile.y:
		return endpoint_points(profile.x, profile.y, lane, true)
	var before := endpoint_points(profile.x, profile.y, lane, false)
	var after := endpoint_points(profile.x, profile.y, lane, true)
	var progress := clampf((float(profile.z) + along) / MORPH_ROWS, 0.0, 1.0)
	# Ease in and out with zero slope and acceleration at both ends.
	var mix_amount := progress * progress * progress * (progress * (6.0 * progress - 15.0) + 10.0)
	var points := PackedVector2Array()
	for index in range(before.size()):
		points.append(before[index].lerp(after[index], mix_amount))
	return points


func endpoint_points(previous: int, next: int, lane: int, end: bool) -> PackedVector2Array:
	var key := Vector4i(previous, next, lane, int(end))
	if cached_facets.has(key):
		return cached_facets[key]
	var lane_angle := TAU / next
	var start := (float(lane) - 0.5) * lane_angle
	var finish := start + lane_angle
	var angles: Array[float] = [start, finish]
	for lanes in [previous, next]:
		var sides := facet_count(lanes)
		var first_corner := ceili(start * sides / TAU - 0.5)
		var last_corner := floori(finish * sides / TAU - 0.5)
		for corner in range(first_corner, last_corner + 1):
			var crossing: float = (float(corner) + 0.5) * TAU / sides
			if crossing > start + 0.00001 and crossing < finish - 0.00001:
				angles.append(crossing)
	angles.sort()
	var points := PackedVector2Array()
	var last := -INF
	for angle in angles:
		if angle - last > 0.00001:
			points.append(Vector2(sin(angle), -cos(angle)) * polygon_radius(angle, next if end else previous))
			last = angle
	cached_facets[key] = points
	return points


func contact(angle: float, profile: Vector3i, along: float) -> Vector3:
	var lane := face_at(angle, profile.y)
	var points := lane_points(profile, lane, along)
	var direction := Vector2(sin(angle), -cos(angle))
	for index in range(points.size() - 1):
		var start := points[index]
		var edge := points[index + 1] - start
		var divisor := direction.cross(edge)
		if absf(divisor) < 0.00001:
			continue
		var fraction := start.cross(direction) / divisor
		if fraction >= -0.00001 and fraction <= 1.00001:
			var hit := direction * (start.cross(edge) / divisor)
			return Vector3(hit.x, hit.y, edge.angle())
	var fallback := direction * polygon_radius(angle, profile.y)
	return Vector3(fallback.x, fallback.y, angle)


func move_along_surface(angle: float, meters: float, profile: Vector3i, along: float) -> float:
	if is_zero_approx(meters):
		return angle
	var initial_rate := meters_per_radian(angle, profile, along)
	var midpoint := angle + 0.5 * meters / initial_rate
	return angle + meters / meters_per_radian(midpoint, profile, along)


func meters_per_radian(angle: float, profile: Vector3i, along: float) -> float:
	var foot := contact(angle, profile, along)
	var radius := Vector2(foot.x, foot.y).length()
	# A flat face takes more distance per radian near its edges.
	return radius / maxf(0.25, absf(cos(angle - foot.z)))


func face_at(angle: float, sides: int) -> int:
	return posmod(roundi(angle * sides / TAU), sides)


func corner_clearance(angle: float, profile: Vector3i) -> float:
	if profile.x != profile.y or profile.y == CIRCLE_LANES:
		return 0.0
	var face_span := TAU / profile.y
	var face_center := roundf(angle / face_span) * face_span
	var offset := angle - face_center
	var flat_edge := face_span * 0.5 - CORNER_CLEARANCE
	return -signf(offset) * maxf(0.0, absf(offset) - flat_edge)
