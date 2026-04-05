@tool
extends Node2D
class_name ShopArea

@export var area_title: String = "Area":
	set(v):
		area_title = v
		if is_inside_tree(): _rebuild()

@export var border_color: Color = Color(0.5, 0.5, 0.5, 1.0):
	set(v):
		border_color = v
		if is_inside_tree(): _rebuild()

@export var area_size: Vector2 = Vector2(240.0, 240.0):
	set(v):
		area_size = v
		if is_inside_tree(): _rebuild()

const BORDER_THICKNESS: float = 3.0


func _ready() -> void:
	_build_visual()


func _rebuild() -> void:
	for child in get_children():
		child.free()
	_build_visual()


func _build_visual() -> void:
	var border := ColorRect.new()
	border.color = border_color
	border.size = area_size
	border.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(border)

	var inner := ColorRect.new()
	inner.color = Color(0.06, 0.06, 0.08, 1.0)
	inner.position = Vector2(BORDER_THICKNESS, BORDER_THICKNESS)
	inner.size = area_size - Vector2(BORDER_THICKNESS * 2.0, BORDER_THICKNESS * 2.0)
	inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(inner)

	var lbl := Label.new()
	lbl.text = area_title
	lbl.size = area_size
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.add_theme_color_override("font_color", border_color)
	lbl.add_theme_font_size_override("font_size", 15)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(lbl)
