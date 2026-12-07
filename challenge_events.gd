extends RefCounted

const TROLL := [
	{"keep": []},
	{"next_keep": []},
	{"keep": [0, 2, 4, 6], "next_keep": [1, 3, 5, 7]},
	{"speed": 0.25, "seconds": 0.7, "fov": 43.0},
	{"steering": -1, "meters": 11.0},
	{"roll": 0.82, "meters": 10.0},
	{"fake_countdown": true, "seconds": 1.35},
	{"shove": -1, "meters": 0.7},
	{"bounce": 6.4, "meters": 0.7},
	{"speed": 1.48, "meters": 8.0},
]

const RAGE := [
	{"keep": [0, 1]},
	{"next_keep": []},
	{"keep": [0, 1, 2, 3], "next_keep": [0, 1]},
	{"speed": 1.42, "meters": 16.0},
	{"steering": -1, "meters": 17.0},
	{"gravity": 1.45, "meters": 25.0},
	{"gravity": 0.61, "meters": 22.0},
	{"shove": 1, "next_keep": [0, 1]},
	{"fov": 34.0, "speed": 1.13, "meters": 19.0},
	{"jump_delay": 0.15, "meters": 25.0},
]
