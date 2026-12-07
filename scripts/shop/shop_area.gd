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
	var style := StyleBoxFlat.new()
	style.bg_color = Color(border_color.darkened(0.85), 0.85)
	style.border_color = border_color
	style.set_border_width_all(int(BORDER_THICKNESS))
	style.set_corner_radius_all(14)
	style.shadow_color = Color(border_color, 0.25)
	style.shadow_size = 10
	style.anti_aliasing = true
	var panel := Panel.new()
	panel.size = area_size
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_theme_stylebox_override("panel", style)
	add_child(panel)

	var lbl := Label.new()
	lbl.text = area_title
	lbl.size = area_size
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.add_theme_color_override("font_color", border_color)
	lbl.add_theme_font_size_override("font_size", 16)
	lbl.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	lbl.add_theme_constant_override("outline_size", 3)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(lbl)
