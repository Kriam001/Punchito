extends Node

# Persists the player's deck across scene reloads as a list of scene paths.
# Empty means "use the default starting deck".
var deck_card_scenes: Array[String] = []
# Card chips plugged into each deck card, parallel to deck_card_scenes: entry i is
# the Array of CardChip script paths of card i (see scripts/chips/card_chips/card_chip.gd).
var deck_card_chips: Array = []
# Global / player chips (e.g. ProcessingUnitChip). Applied to the player node.
var owned_chips: Array[String] = []
# Slot chip assignments indexed by slot position (3 slots). "" means no chip.
var slot_chip_assignments: Array[String] = ["", "", ""]

# Character chosen for this run (Characters.ORDER). "" = not chosen yet: the map
# sends the player to the character select screen first.
var selected_character: String = ""

# Currency used in the shop.
var screws: int = 0

# Player HP carried between combats. -1 means uninitialised (use full HP).
var player_hp: int = -1

# Permanent strength bonus accumulated across combats (e.g. from Combo Breaker Chip).
var permanent_strength: int = 0

# ── Run map ───────────────────────────────────────────────────────────────────
# Each node: {id:int, col:int, type:String, pos:Vector2, next:Array[int],
#             enemy:String (scene path, combat and veteran nodes only)}
# Node types: "combat", "veteran" (tougher fight, better rewards), "shop",
# "rest" (heals REST_HEAL_PERCENT of max HP) and "boss".
# Start column + 4 middle columns + boss column.
const MAP_COLUMNS := 6
const MAP_X_RANGE := Vector2(150, 1130)
const MAP_Y_RANGE := Vector2(215, 615)
const DUMMY_SCENE := "res://scenes/enemies/dummy_bot.tscn"
const WELDER_SCENE := "res://scenes/enemies/welder.tscn"
const DRONE_SCENE := "res://scenes/enemies/drone_mk1.tscn"
const SPIKY_SCENE := "res://scenes/enemies/spiky_bot.tscn"
const SPARK_SCENE := "res://scenes/enemies/spark_plug.tscn"
const GLITCH_SCENE := "res://scenes/enemies/glitch_bot.tscn"
const PRESS_SCENE := "res://scenes/enemies/hydraulic_press.tscn"
const OVERCLOCKER_SCENE := "res://scenes/enemies/overclocker.tscn"
const GOLEM_SCENE := "res://scenes/enemies/junk_golem.tscn"
const MAGNET_SCENE := "res://scenes/enemies/magnet_bot.tscn"
const RUST_SCENE := "res://scenes/enemies/rust_crawler.tscn"
const HACKER_SCENE := "res://scenes/enemies/hacker.tscn"
const TITAN_SCENE := "res://scenes/enemies/foundry_titan.tscn"
const OVERSEER_SCENE := "res://scenes/enemies/overseer.tscn"
# Every opponent and its display name (shown on the map tooltip).
const ENEMY_NAMES := {
	DUMMY_SCENE: "Dummy Bot",
	WELDER_SCENE: "Welder",
	DRONE_SCENE: "Drone Mk.I",
	SPIKY_SCENE: "Spiky Bot",
	SPARK_SCENE: "Spark Plug",
	GLITCH_SCENE: "Glitch Bot",
	PRESS_SCENE: "Hydraulic Press",
	OVERCLOCKER_SCENE: "Overclocker",
	GOLEM_SCENE: "Junk Golem",
	MAGNET_SCENE: "Magnet Bot",
	RUST_SCENE: "Rust Crawler",
	HACKER_SCENE: "Hacker",
	TITAN_SCENE: "Foundry Titan",
	OVERSEER_SCENE: "Overseer",
}
# Enemy lists by category (scene paths). The map picks from these:
# - normal rooms: NORMAL_ENEMIES (only NORMAL_ENEMIES_FIRST in the first column);
# - "veteran" rooms: VETERAN_ENEMIES;
# - the boss node at the end of the map: one of CHAMPION_ENEMIES.
const NORMAL_ENEMIES_FIRST := [DUMMY_SCENE, SPIKY_SCENE, GLITCH_SCENE]
const NORMAL_ENEMIES := [DUMMY_SCENE, WELDER_SCENE, DRONE_SCENE, SPIKY_SCENE, SPARK_SCENE, GLITCH_SCENE, RUST_SCENE]
const VETERAN_ENEMIES := [PRESS_SCENE, OVERCLOCKER_SCENE, GOLEM_SCENE, MAGNET_SCENE]
const CHAMPION_ENEMIES := [HACKER_SCENE, TITAN_SCENE, OVERSEER_SCENE]
# Old names still used by the map generator (until the map uses the lists above).
const ENEMY_POOL_FIRST := NORMAL_ENEMIES_FIRST
const ENEMY_POOL := NORMAL_ENEMIES
const BOSS_SCENE := HACKER_SCENE

var map_nodes: Array = []
var map_current: int = -1          # -1 = not on the map yet (start, left of column 0)
var map_visited: Array[int] = []
# Set by the map before loading the combat scene.
var current_enemy_scene: String = ""
var is_boss_fight: bool = false
# Type of the map node being played ("combat", "veteran", "boss"…). Decides the rewards.
var current_node_type: String = ""

# Map node odds and limits.
const SHOP_CHANCE := 0.15
const REST_CHANCE := 0.15
const VETERAN_MIN := 1
const VETERAN_MAX := 2
# Veterans only show up in the last two middle columns.
const VETERAN_FIRST_COL := MAP_COLUMNS - 3

const REST_HEAL_PERCENT := 50


# Default starting deck (characters with an empty starter_deck use it).
const STARTER_DECK_COUNTS := {
	"res://scenes/cards/arm/ability/basic_defense_card.tscn": 3,
	"res://scenes/cards/arm/attack/basic_punch_attack_card.tscn": 3,
	"res://scenes/cards/leg/attack/powered_kick_card.tscn": 2,
	"res://scenes/cards/head/attack/headbutt_card.tscn": 2,
}


# Scene paths of every card in the player's deck (the starter deck before the first combat).
func get_deck_paths() -> Array[String]:
	if is_initialized():
		return deck_card_scenes.duplicate()
	var paths: Array[String] = []
	var counts: Dictionary = get_character().starter_deck
	if counts.is_empty():
		counts = STARTER_DECK_COUNTS
	for path in counts:
		for i in range(counts[path]):
			paths.append(path)
	return paths


func is_initialized() -> bool:
	return deck_card_scenes.size() > 0


func set_deck(scenes: Array[String]) -> void:
	deck_card_scenes = scenes.duplicate()
	deck_card_chips = []
	_sync_card_chips()


func add_card(scene_path: String) -> void:
	deck_card_scenes.append(scene_path)
	_sync_card_chips()


# ── Card chips ────────────────────────────────────────────────────────────────

# Keeps deck_card_chips the same length as deck_card_scenes.
func _sync_card_chips() -> void:
	while deck_card_chips.size() < deck_card_scenes.size():
		deck_card_chips.append([])
	if deck_card_chips.size() > deck_card_scenes.size():
		deck_card_chips.resize(deck_card_scenes.size())


# Script paths of the card chips plugged into deck card `card_idx`.
func get_card_chips(card_idx: int) -> Array:
	_sync_card_chips()
	if card_idx < 0 or card_idx >= deck_card_chips.size():
		return []
	return (deck_card_chips[card_idx] as Array).duplicate()


func add_chip_to_card(card_idx: int, chip_path: String) -> void:
	if not is_initialized():
		set_deck(get_deck_paths())   # Chip bought before the first combat.
	_sync_card_chips()
	if card_idx >= 0 and card_idx < deck_card_chips.size():
		(deck_card_chips[card_idx] as Array).append(chip_path)


# Unplugs chip number `chip_idx` of deck card `card_idx`. Returns its path ("" if none).
func remove_chip_from_card(card_idx: int, chip_idx: int) -> String:
	_sync_card_chips()
	if card_idx < 0 or card_idx >= deck_card_chips.size():
		return ""
	var chips: Array = deck_card_chips[card_idx]
	if chip_idx < 0 or chip_idx >= chips.size():
		return ""
	var path: String = chips[chip_idx]
	chips.remove_at(chip_idx)
	return path


# Swaps chip number `chip_idx` of deck card `card_idx` for another one.
func replace_card_chip(card_idx: int, chip_idx: int, chip_path: String) -> void:
	_sync_card_chips()
	if card_idx < 0 or card_idx >= deck_card_chips.size():
		return
	var chips: Array = deck_card_chips[card_idx]
	if chip_idx >= 0 and chip_idx < chips.size():
		chips[chip_idx] = chip_path


# Creates deck card `card_idx` with its card chips plugged in (not added to the tree).
# Before the first combat the deck is the character's starting deck (no chips yet).
func instantiate_deck_card(card_idx: int) -> Card:
	var path: String = get_deck_paths()[card_idx]
	var card: Card = load(path).instantiate()
	card.scene_path = path
	card.deck_index = card_idx
	for chip_path in get_card_chips(card_idx):
		card.attach_chip((load(chip_path) as GDScript).new())
	return card


func add_chip(script_path: String) -> void:
	owned_chips.append(script_path)


func assign_chip_to_slot(slot_idx: int, script_path: String) -> void:
	if slot_idx >= 0 and slot_idx < slot_chip_assignments.size():
		slot_chip_assignments[slot_idx] = script_path


func reset() -> void:
	deck_card_scenes = []
	deck_card_chips = []
	owned_chips = []
	slot_chip_assignments = ["", "", ""]
	screws = 0
	player_hp = -1
	permanent_strength = 0
	selected_character = ""
	map_nodes = []
	map_current = -1
	map_visited = []
	current_enemy_scene = ""
	is_boss_fight = false
	current_node_type = ""


# ── Character ─────────────────────────────────────────────────────────────────

# Data of the run's character (Punchito if none is chosen). See characters.gd.
func get_character() -> Dictionary:
	return Characters.get_data(selected_character)


func get_player_max_hp() -> int:
	return get_character().max_hp


# Slot types from left to right for every combat.
func get_slot_layout() -> Array:
	return get_character().slots


# Extra hits for ATTACK cards of this part (character passive, can be negative).
func get_attack_bonus(part: Types.CardSlotType) -> int:
	return get_character().attack_bonus.get(part, 0)


# Cards that can show up in rewards and the shop (starter cards excluded).
func get_card_pool() -> Array:
	var pool: Array = get_character().card_pool
	if pool.is_empty():
		pool = CardManager.ALL_CARD_SCENES
	return pool.filter(func(p): return not CardManager.STARTER_CARD_SCENES.has(p))


# Current HP (player_hp is -1 before the first combat, which means full HP).
func get_player_hp() -> int:
	return get_player_max_hp() if player_hp < 0 else player_hp


# Heals the player outside combat. Returns the HP actually recovered.
func heal_player(amount: int) -> int:
	var before := get_player_hp()
	player_hp = mini(get_player_max_hp(), before + amount)
	return player_hp - before


# ── Map generation ────────────────────────────────────────────────────────────

func ensure_map() -> void:
	if map_nodes.is_empty():
		generate_map()


func generate_map() -> void:
	map_nodes = []
	map_current = -1
	map_visited = []
	var columns: Array = []  # Array of Array[int] (node ids per column)
	for col in range(MAP_COLUMNS):
		var count: int
		if col == MAP_COLUMNS - 1:
			count = 1
		elif col == 0:
			count = randi_range(2, 3)
		else:
			count = randi_range(2, 4)
		var ids: Array = []
		var x: float = lerpf(MAP_X_RANGE.x, MAP_X_RANGE.y, float(col) / (MAP_COLUMNS - 1))
		for i in range(count):
			var type := "combat"
			if col == MAP_COLUMNS - 1:
				type = "boss"
			elif col >= 1:
				var roll := randf()
				if roll < SHOP_CHANCE:
					type = "shop"
				elif roll < SHOP_CHANCE + REST_CHANCE:
					type = "rest"
			var y: float
			if count == 1:
				y = (MAP_Y_RANGE.x + MAP_Y_RANGE.y) / 2.0
			else:
				y = lerpf(MAP_Y_RANGE.x, MAP_Y_RANGE.y, float(i) / (count - 1))
				y += randf_range(-25.0, 25.0)
			var jitter_x: float = 0.0
			if col > 0 and col < MAP_COLUMNS - 1:
				jitter_x = randf_range(-18.0, 18.0)
			var node := {
				"id": map_nodes.size(), "col": col, "type": type,
				"pos": Vector2(x + jitter_x, y),
				"next": [],
				"enemy": "",
			}
			map_nodes.append(node)
			ids.append(node.id)
		columns.append(ids)

	_place_veterans(columns)
	# Guarantee at least one shop and one rest area in the middle of the run.
	for needed in ["shop", "rest"]:
		if not map_nodes.any(func(n): return n.type == needed):
			_convert_random(columns, range(1, MAP_COLUMNS - 1), needed, ["combat"])

	_assign_enemies()
	# The boss (a random champion) is chosen once per map, so the map title,
	# the boss tooltip and the final fight all show the same one.
	for node in map_nodes:
		if node.type == "boss":
			node.enemy = CHAMPION_ENEMIES[randi() % CHAMPION_ENEMIES.size()]

	# Connect each column to the next one without crossing lines.
	for col in range(MAP_COLUMNS - 1):
		var a: Array = columns[col]
		var b: Array = columns[col + 1]
		var straight: Array = []
		for i in range(a.size()):
			# Proportional "straight ahead" target...
			var t: float = 0.0 if a.size() == 1 else float(i) / (a.size() - 1)
			var j: int = roundi(t * (b.size() - 1))
			straight.append(j)
			_link(a[i], b[j])
		for i in range(a.size()):
			# ...plus sometimes a fork to a neighbour.
			if randf() < 0.45:
				var k: int = straight[i] + (1 if randf() < 0.5 else -1)
				if k >= 0 and k < b.size() and not _crosses(a, b, i, k):
					_link(a[i], b[k])
		# Every node in the next column must be reachable.
		for j in range(b.size()):
			var reached := false
			for i in a:
				if map_nodes[i].next.has(b[j]):
					reached = true
					break
			if not reached:
				var tb: float = 0.0 if b.size() == 1 else float(j) / (b.size() - 1)
				_link(a[roundi(tb * (a.size() - 1))], b[j])


# Turns a random node of one of `cols` whose type is in `from_types` into `type`.
# Returns false if there was none.
func _convert_random(columns: Array, cols: Array, type: String, from_types: Array) -> bool:
	var candidates: Array = []
	for col in cols:
		for id in columns[col]:
			if from_types.has(map_nodes[id].type):
				candidates.append(id)
	if candidates.is_empty():
		return false
	map_nodes[candidates[randi() % candidates.size()]].type = type
	return true


# 1 or 2 veterans in the last two middle columns, never two in the same column.
func _place_veterans(columns: Array) -> void:
	var cols: Array = range(VETERAN_FIRST_COL, MAP_COLUMNS - 1)
	cols.shuffle()
	var wanted := randi_range(VETERAN_MIN, VETERAN_MAX)
	var placed := 0
	for col in cols:
		if placed >= wanted:
			break
		# Prefer a combat node; if the column has none, a shop or rest area makes way.
		if _convert_random(columns, [col], "veteran", ["combat"]) \
				or _convert_random(columns, [col], "veteran", ["shop", "rest"]):
			placed += 1


# Picks the opponent of every combat node. Avoids repeating the same enemy in
# two nodes of the same column so the choices on the map feel different.
func _assign_enemies() -> void:
	var used_in_col := {}
	for node in map_nodes:
		if node.type != "combat" and node.type != "veteran":
			continue
		var pool: Array = (ENEMY_POOL_FIRST if node.col == 0 else ENEMY_POOL).duplicate()
		# Veteran rooms use VETERAN_ENEMIES; while it is empty they fall back to normal enemies.
		if node.type == "veteran" and not VETERAN_ENEMIES.is_empty():
			pool = VETERAN_ENEMIES.duplicate()
		var used: Array = used_in_col.get(node.col, [])
		var fresh := pool.filter(func(p): return not used.has(p))
		if not fresh.is_empty():
			pool = fresh
		node.enemy = pool[randi() % pool.size()]
		used.append(node.enemy)
		used_in_col[node.col] = used


# Display name of this map's boss (chosen in generate_map).
func get_boss_name() -> String:
	for node in map_nodes:
		if node.type == "boss":
			return ENEMY_NAMES.get(node.get("enemy", ""), "Hacker")
	return "Hacker"


# Display name of the enemy waiting in a map node.
func get_node_enemy_name(node: Dictionary) -> String:
	return ENEMY_NAMES.get(node.get("enemy", ""), "Dummy Bot")


# True if an edge a[i] -> b[k] would cross an existing edge between the two columns.
func _crosses(a: Array, b: Array, i: int, k: int) -> bool:
	for i2 in range(a.size()):
		for to_id in map_nodes[a[i2]].next:
			var k2: int = b.find(to_id)
			if (i2 - i) * (k2 - k) < 0:
				return true
	return false


func _link(from_id: int, to_id: int) -> void:
	if not map_nodes[from_id].next.has(to_id):
		map_nodes[from_id].next.append(to_id)


# Nodes the player can travel to right now.
func get_available_nodes() -> Array[int]:
	var result: Array[int] = []
	if map_current < 0:
		for n in map_nodes:
			if n.col == 0:
				result.append(n.id)
	else:
		for id in map_nodes[map_current].next:
			result.append(id)
	return result


func enter_map_node(id: int) -> void:
	map_current = id
	map_visited.append(id)
	var node: Dictionary = map_nodes[id]
	current_node_type = node.type
	is_boss_fight = node.type == "boss"
	var enemy_scene: String = node.get("enemy", "")
	if enemy_scene.is_empty():
		enemy_scene = CHAMPION_ENEMIES[0] if is_boss_fight else DUMMY_SCENE
	current_enemy_scene = enemy_scene
