extends RefCounted
class_name RarityTable

# How often each rarity shows up (card rewards, shop cards and shop chips) and what it costs.
# Rarities use the Card.Rarity enum for both cards and chips.

# Chance of each rarity, in percent. When a pool has nothing of a rarity left
# (e.g. no Mythic cards yet) the remaining chances are rescaled between the others.
const WEIGHTS := {
	Card.Rarity.COMMON: 80,
	Card.Rarity.UNCOMMON: 15,
	Card.Rarity.RARE: 4,
	Card.Rarity.MYTHIC: 1,
}

# Shop prices in screws (a won combat gives 10–30).
const CARD_PRICES := {
	Card.Rarity.COMMON: 10,
	Card.Rarity.UNCOMMON: 18,
	Card.Rarity.RARE: 30,
	Card.Rarity.MYTHIC: 45,
}
const CHIP_PRICES := {
	Card.Rarity.COMMON: 15,
	Card.Rarity.UNCOMMON: 25,
	Card.Rarity.RARE: 40,
	Card.Rarity.MYTHIC: 60,
}

static var _card_rarity_cache: Dictionary = {}
static var _chip_rarity_cache: Dictionary = {}


static func card_rarity(scene_path: String) -> int:
	if not _card_rarity_cache.has(scene_path):
		var card: Card = load(scene_path).instantiate()
		_card_rarity_cache[scene_path] = card.rarity
		card.free()
	return _card_rarity_cache[scene_path]


static func chip_rarity(script_path: String) -> int:
	if not _chip_rarity_cache.has(script_path):
		_chip_rarity_cache[script_path] = load(script_path).new().rarity
	return _chip_rarity_cache[script_path]


static func card_price(rarity: int) -> int:
	return CARD_PRICES.get(rarity, CARD_PRICES[Card.Rarity.COMMON])


static func chip_price(rarity: int) -> int:
	return CHIP_PRICES.get(rarity, CHIP_PRICES[Card.Rarity.COMMON])


# min_rarity: only items of that rarity or better (e.g. the boss reward). If the
# pool has none, the best rarity available is used instead.
static func pick_cards(pool: Array, count: int, min_rarity: int = Card.Rarity.COMMON) -> Array:
	return _pick(pool, count, card_rarity, min_rarity)


static func pick_chips(pool: Array, count: int, min_rarity: int = Card.Rarity.COMMON) -> Array:
	return _pick(pool, count, chip_rarity, min_rarity)


# Picks up to `count` different paths: first a rarity by WEIGHTS, then a random item of it.
static func _pick(pool: Array, count: int, rarity_of: Callable, min_rarity: int = Card.Rarity.COMMON) -> Array:
	if min_rarity > Card.Rarity.COMMON and not pool.is_empty():
		var best := -1
		for path in pool:
			best = maxi(best, rarity_of.call(path))
		var floor_rarity := mini(min_rarity, best)
		pool = pool.filter(func(p): return rarity_of.call(p) >= floor_rarity)
	var by_rarity := {}
	for path in pool:
		var r: int = rarity_of.call(path)
		if not by_rarity.has(r):
			by_rarity[r] = []
		by_rarity[r].append(path)
	var picks: Array = []
	while picks.size() < count and not by_rarity.is_empty():
		var total := 0
		for r in by_rarity:
			total += WEIGHTS.get(r, 0)
		var roll := randi_range(1, max(total, 1))
		var chosen: int = by_rarity.keys()[0]
		for r in by_rarity:
			roll -= WEIGHTS.get(r, 0)
			if roll <= 0:
				chosen = r
				break
		var items: Array = by_rarity[chosen]
		picks.append(items.pop_at(randi() % items.size()))
		if items.is_empty():
			by_rarity.erase(chosen)
	return picks
