extends Node2D
class_name Card

signal card_hovered(card: Card)
signal card_unhovered(card: Card)
signal card_drag_started(card: Card)
signal card_drag_ended(card: Card)

var card_interaction_manager: CardInteractionManager

var is_dragging: bool = false
var drag_offset: Vector2 = Vector2.ZERO
var release_zone: Area2D = null
var default_release_zone: Area2D = null
var current_slot: Slot = null

@export var card_name: String = "Carta Genérica"
@export var effect_text: String = "Hace algo especial"
@export var punch_bonus: int = 0
@export var force_bonus: int = 0
@export var uppercut_bonus: int = 0

@onready var card_background: ColorRect = $CardBackground
@onready var name_label: Label = $CardNameBox/CardNameLabel
@onready var effect_label: Label = $CardEffectBox/CardEffectLabel
@onready var playable_area: Area2D = $CardPlayableArea

func _ready() -> void:
	card_interaction_manager = get_tree().current_scene.get_node("CardInteractionManager")
	release_zone = get_tree().current_scene.get_node("HandZone").get_node("HandZoneArea")
	default_release_zone = release_zone
	print("FJHASGJHA")
	update_card_display()
	

func _process(delta: float) -> void:
	if not is_inside_tree():
		return
	if is_dragging:
		global_position = get_global_mouse_position() - drag_offset
	
	
func update_card_display():
	name_label.text = card_name
	effect_label.text = effect_text
	
	
func get_card_size() -> Vector2:
	return card_background.size


func get_card_position() -> Vector2:
	return card_background.global_position
	
	
func highlight():
	print("Highlight")
	#if is_dragging:
		#return
	card_background.set_modulate(Color(1, 0.5, 0.1, 1))

func highlight2():
	print("Highlight2")
	#if is_dragging:
		#return
	card_background.set_modulate(Color(0.4, 0.8, 0.0, 1.0))
	

func unhighlight():
	if is_dragging:
		return
	card_background.set_modulate(Color(1, 1, 1, 1))


func _on_area_2d_mouse_entered() -> void:
	card_hovered.emit(self)


func _on_area_2d_mouse_exited() -> void:
	card_unhovered.emit(self)


func _on_area_2d_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event.is_action_pressed("left_click") && self == card_interaction_manager.preselected_card:
		start_drag(event.position)
	elif event.is_action_released("left_click"):
		stop_drag()


func start_drag(mouse_pos: Vector2) -> void:
	is_dragging = true
	#drag_offset = mouse_pos - global_position
	drag_offset = get_card_size() / 2
	z_index = 999
	card_drag_started.emit(self)
	

func stop_drag() -> void:
	if not is_dragging:
		return
	is_dragging = false
	z_index = 0
	card_drag_ended.emit(self)


func _on_card_playable_area_area_entered(area: Area2D) -> void:
	if area.is_in_group("SlotZone"):
		release_zone = area
		self.highlight2()
		print("PRUEBA HIGHLIGHT SLOT")
	elif area.is_in_group("HandZone"):
		release_zone = area
	else:
		release_zone = default_release_zone


func _on_card_playable_area_area_exited(area: Area2D) -> void:
	if release_zone == area:
		print(release_zone)
		print("PRUEBA SALIR")
		self.highlight()
		release_zone = default_release_zone
