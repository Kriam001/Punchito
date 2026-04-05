@tool
extends Node2D
class_name ShopCardSlot

@export var cost: int = 10:
	set(v):
		cost = v
		if _cost_label: _cost_label.text = "%d screws" % cost

const CARD_W: float = 176.0
const CARD_H: float = 240.0

var _border: ColorRect
var _bg: ColorRect
var _placeholder_label: Label
var _cost_label: Label
var _card: Card = null
var is_sold: bool = false


func _ready() -> void:
	_build_visual()


func _build_visual() -> void:
	_border = ColorRect.new()
	_border.color = Color(0.45, 0.45, 0.5, 1.0)
	_border.size = Vector2(CARD_W, CARD_H)
	_border.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_border)

	_bg = ColorRect.new()
	_bg.color = Color(0.08, 0.08, 0.11, 1.0)
	_bg.position = Vector2(2.0, 2.0)
	_bg.size = Vector2(CARD_W - 4.0, CARD_H - 4.0)
	_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_bg)

	_placeholder_label = Label.new()
	_placeholder_label.text = "Card"
	_placeholder_label.size = Vector2(CARD_W, CARD_H)
	_placeholder_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_placeholder_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_placeholder_label.add_theme_color_override("font_color", Color(0.35, 0.35, 0.4, 1.0))
	_placeholder_label.add_theme_font_size_override("font_size", 14)
	_placeholder_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_placeholder_label)

	_cost_label = Label.new()
	_cost_label.text = "%d screws" % cost
	_cost_label.size = Vector2(CARD_W, 20.0)
	_cost_label.position = Vector2(0.0, CARD_H + 6.0)
	_cost_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_cost_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.2, 1.0))
	_cost_label.add_theme_font_size_override("font_size", 12)
	_cost_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_cost_label)


func populate(card: Card) -> void:
	_placeholder_label.visible = false
	_card = card
	add_child(card)
	card.set_interaction_enabled(false)
	card.position = Vector2.ZERO


func get_card() -> Card:
	return _card


func get_slot_size() -> Vector2:
	return Vector2(CARD_W, CARD_H)
