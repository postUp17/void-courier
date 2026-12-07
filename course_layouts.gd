extends RefCounted

static func pattern(level: int, row_in_course: int, theme: int, sides: int) -> String:
	var route := PackedStringArray(".".repeat(sides).split(""))
	var lap := floori(float(level - 1) / 10.0)
	var direction := 1 if (lap + theme) % 2 == 0 else -1
	var origin := posmod(lap + theme % 3, sides)
	var group := floori(float(row_in_course) / 4.0)
	var phase := row_in_course % 4

	match level % 10:
		4:
			split_routes(route, origin, direction, group, phase, lap)
		5:
			if level in [5, 15]:
				switchback(route, origin, direction, row_in_course, level == 15)
			else:
				spiral(route, origin, direction, row_in_course, lap)
		6:
			staggered_jumps(route, origin, direction, group, phase)
		7:
			crumbling_stairs(route, origin, direction, group, phase, lap)
		8:
			side_switch(route, origin, direction, group, phase, lap)
		_:
			return ""
	return "".join(route)


static func split_routes(route: PackedStringArray, origin: int, direction: int,
		group: int, phase: int, lap: int) -> void:
	var bend: Array[int] = [0, 1, 1, 0]
	var primary := origin + bend[group] * direction
	var secondary := origin + route.size() / 2 - bend[group] * direction
	mark(route, secondary, ":" if phase == 2 and lap > 0 else "#")
	mark(route, secondary - direction, "!" if phase >= 2 else "|")
	mark(route, primary, "#")
	if phase == 0 and group > 0:
		mark(route, origin + bend[group - 1] * direction, "#")
		mark(route, origin + route.size() / 2 - bend[group - 1] * direction, "#")


static func switchback(route: PackedStringArray, origin: int, direction: int, row: int,
		harder: bool) -> void:
	const OFFSETS := [0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, -1, -1, -1]
	if row == 7 or (harder and row == 12):
		return
	mark(route, origin + OFFSETS[row] * direction, "#")
	if row > 0 and OFFSETS[row - 1] != OFFSETS[row]:
		mark(route, origin + OFFSETS[row - 1] * direction, "#")
	if harder and row == 11:
		mark(route, origin - direction, "#")


static func spiral(route: PackedStringArray, origin: int, direction: int, row: int, lap: int) -> void:
	var turn := floori(float(row) / 2.0)
	var lane := origin + turn * direction
	var entering := row % 2 == 0
	mark(route, lane, "#")
	if entering:
		mark(route, lane - direction, "#")
	elif lap == 0:
		mark(route, lane + direction, "|")


static func staggered_jumps(route: PackedStringArray, origin: int, direction: int,
		group: int, phase: int) -> void:
	var offset := direction if group % 2 == 0 else -direction
	var gap_phase := 1 + group % 2
	mark(route, origin, ":" if phase == gap_phase else "#")
	if phase <= gap_phase + 1:
		mark(route, origin + offset, "#")
	if phase == 0:
		mark(route, origin - offset, "#")


static func crumbling_stairs(route: PackedStringArray, origin: int, direction: int,
		group: int, phase: int, lap: int) -> void:
	var lane := origin + group * direction
	var crumbling_lane := lane + direction
	mark(route, lane, "#")
	mark(route, crumbling_lane, "!")
	if phase == 0:
		mark(route, lane - direction, "#")
	if phase == 1 and lap == 0:
		mark(route, crumbling_lane + direction, "|")


static func side_switch(route: PackedStringArray, origin: int, direction: int,
		group: int, phase: int, lap: int) -> void:
	var offsets: Array[int] = [0, -1, 0, 1, 0]
	var from := origin + offsets[group] * direction
	var to := origin + offsets[group + 1] * direction
	if phase <= 1:
		mark(route, from, "#")
	else:
		mark(route, from, ":" if lap > 0 else "|")
	if phase >= 1:
		mark(route, to, "#")
	if phase == 0 and lap == 0:
		mark(route, from - (to - from), "!")


static func mark(route: PackedStringArray, lane: int, tile: String) -> void:
	route[posmod(lane, route.size())] = tile


static func character_variant(base: String, profile: int, level: int, row: int,
		is_practice: bool, is_countdown: bool) -> String:
	if profile == 0:
		return base
	var sides := base.length()
	if level == 1 or is_practice or is_countdown:
		return signature_section(base, profile, row, is_countdown)
	if base == ".".repeat(sides) or base == "#".repeat(sides) or base.contains("T"):
		return base

	var offset := posmod(profile + 3 * (profile >> 3), sides)
	var direction := -1 if (profile / sides) % 2 == 1 else 1
	var route := PackedStringArray(".".repeat(sides).split(""))
	for lane in range(sides):
		mark(route, offset + lane * direction, base[lane])
	var detour := posmod(profile * 5 + level + row, sides)
	if route[detour] == "." and (row + profile) % 3 == 0:
		route[detour] = ["|", "!", ":"][profile % 3]
	return "".join(route)


static func signature_section(base: String, profile: int, row: int, is_countdown: bool) -> String:
	var sides := base.length()
	var signature_rows := [6, 7, 8, 9] if is_countdown else [12, 13, 14, 15, 18, 19]
	var section := signature_rows.find(row)
	if section < 0 or base != "#".repeat(sides):
		return base
	var route := PackedStringArray("#".repeat(sides).split(""))
	var signature := int(float(profile) / pow(4.0, float(section))) % 4
	var outside := 1 + posmod(1 + section, sides - 1)
	mark(route, outside, [".", "|", "!", ":"][signature])
	var neighbor := 1 + posmod(profile + section * 2, sides - 1)
	if neighbor != outside:
		mark(route, neighbor, [":", "!", ".", "|"][(profile + section) % 4])
	return "".join(route)
