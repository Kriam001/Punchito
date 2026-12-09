extends CanvasLayer
class_name CardRewardPicker

# "Choose a card" sub-screen of the RewardScreen: 3 cards to pick one from.
# Emitted with the scene path of the chosen card, or "" if the player went back.
signal card_picked(chosen_path: String)

# Only cards of this rarity or better (the boss reward offers Rare or better).
var min_rarity: int = Card.Rarity.COMMON

var _chosen := false
var _cards: Array[Card] = []
var _feedback_labels: Array[Label] = []
var _card_paths: Array[String] = []
var _hovered_idx: int = -1
var _start_x: int = 0

const CARD_W := 176
const CARD_H := 240
const GAP := 80
const CARD_Y := 195
const VIEWPORT_W := 1280
const VIEWPORT_H := 720


func _ready() -> void:
	layer = 25
	_build_ui()


func _process(_delta: float) -> void:
	if _chosen:
		return
	# Update card hover highlight based on mouse position
	var mouse := get_viewport().get_mouse_position()
	var new_hovered := -1
	for i in range(_cards.size()):
		var card_x: int = _start_x + i * (CARD_W + GAP)
		if Rect2(card_x, CARD_Y, CARD_W, CARD_H).has_point(mouse):
			new_hovered = i
			break
	if new_hovered != _hovered_idx:
		if _hovered_idx >= 0:
			_cards[_hovered_idx].unhighlight()
		if new_hovered >= 0:
			_cards[new_hovered].highlight()
		_hovered_idx = new_hovered


func _input(event: InputEvent) -> void:
	if _chosen:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var mouse: Vector2 = event.position
		for i in range(_cards.size()):
			var card_x: int = _start_x + i * (CARD_W + GAP)
			if Rect2(card_x, CARD_Y, CARD_W, CARD_H).has_point(mouse):
				_on_card_pressed(i)
				return


func _build_ui() -> void:
	# Semi-transparent dark overlay — blocks all clicks on the combat UI behind it
	var bg := ColorRect.new()
	bg.color = Color(0.02, 0.03, 0.06, 0.97)
	bg.position = Vector2.ZERO
	bg.size = Vector2(VIEWPORT_W, VIEWPORT_H)
	bg.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(bg)

	# Title
	var title := Label.new()
	title.text = "Choose a card"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", UIConfig.REWARD_TITLE_FONT_SIZE)
	title.add_theme_color_override("font_color", Color(1.0, 0.8, 0.4, 1.0))
	title.add_theme_constant_override("outline_size", 6)
	title.position = Vector2(0, 60)
	title.size = Vector2(VIEWPORT_W, 55)
	add_child(title)

	# Pick 3 different cards (starter cards excluded); rarer ones show up less often.
	var pool: Array = CardManager.ALL_CARD_SCENES.filter(
		func(p): return not CardManager.STARTER_CARD_SCENES.has(p))
	var picks: Array = RarityTable.pick_cards(pool, 3, min_rarity)

	var total_w: int = picks.size() * CARD_W + maxi(picks.size() - 1, 0) * GAP
	_start_x = (VIEWPORT_W - total_w) / 2

	for i in range(picks.size()):
		var card_x: int = _start_x + i * (CARD_W + GAP)
		var scene_path: String = picks[i]
		_card_paths.append(scene_path)

		# Card instance — displayed for preview; interaction area disabled to prevent dragging
		var card: Card = load(scene_path).instantiate()
		card.position = Vector2(card_x, CARD_Y)
		card.scene_path = scene_path
		add_child(card)
		card.set_interaction_enabled(false)
		_cards.append(card)

		# "Added to deck!" feedback label, shown after picking
		var fb := Label.new()
		fb.text = "Added to deck!"
		fb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		fb.add_theme_font_size_override("font_size", UIConfig.REWARD_CARD_BUTTON_FONT_SIZE)
		fb.add_theme_color_override("font_color", Color(0.3, 1.0, 0.45, 1.0))
		fb.position = Vector2(card_x, CARD_Y + CARD_H + 10)
		fb.size = Vector2(CARD_W, 28)
		fb.visible = false
		add_child(fb)
		_feedback_labels.append(fb)

	# Back button: returns to the reward list without taking a card.
	var skip := Button.new()
	skip.text = "Back"
	skip.position = Vector2((VIEWPORT_W - 160) / 2, 530)
	skip.size = Vector2(160, 50)
	skip.add_theme_font_size_override("font_size", UIConfig.REWARD_SKIP_BUTTON_FONT_SIZE)
	skip.pressed.connect(_on_skip_pressed)
	add_child(skip)


func _on_card_pressed(idx: int) -> void:
	_chosen = true
	AudioManager.play_sfx("card_draw", 4.0)
	_feedback_labels[idx].visible = true
	_cards[idx].highlight2()
	await get_tree().create_timer(0.9).timeout
	card_picked.emit(_card_paths[idx])
	queue_free()


func _on_skip_pressed() -> void:
	if _chosen:
		return
	_chosen = true
	card_picked.emit("")
	queue_free()
