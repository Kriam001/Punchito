extends Node2D
class_name Card

#Signals
signal card_hovered(card: Card)
signal card_unhovered(card: Card)
signal card_drag_started(card: Card)
signal card_drag_ended(card: Card)

var card_interaction_manager: CardInteractionManager
var player: Player
var enemy: Enemy

#Card logic values
var is_dragging: bool = false
var drag_offset: Vector2 = Vector2.ZERO
var release_zone: Area2D = null
var default_release_zone: Area2D = null
var current_slot: Slot = null
var card_being_showed: bool = false
var tween: Tween = null
var card_z_index_before_showing: int
var card_type: Types.CardSlotType = Types.CardSlotType.NOTHING

#Card visual and combat values
var card_name: String = "Carta Genérica"
var effect_text: String = "Hace algo especial"
var punch_bonus: int = 0
var force_bonus: int = 0
var uppercut_bonus: int = 0
var shield_bonus: int = 0

# Context from previous executed card during a command sequence.
# This value is set by ScoreManager before executing the card so cards
# can inspect what was played right before them.
var previous_executed_card: Card = null

func set_previous_executed_card(prev: Card) -> void:
	previous_executed_card = prev

func clear_previous_executed_card() -> void:
	previous_executed_card = null

func previous_was_type(t: Types.CardSlotType) -> bool:
	return previous_executed_card != null and previous_executed_card.card_type == t

#Card animation times
var up_time: float = 0.2
var down_time: float = 0.2
var total_animation_time: float

@onready var card_root: Node2D = $CardRoot
@onready var card_background: ColorRect = $CardRoot/CardBackground
@onready var name_label: Label = $CardRoot/CardNameBox/CardNameLabel
@onready var effect_label: Label = $CardRoot/CardEffectBox/CardEffectLabel
@onready var playable_area: Area2D = $CardRoot/CardPlayableArea
@onready var initial_position_before_showing_card: Vector2


func _ready() -> void:
	card_interaction_manager = get_tree().current_scene.get_node("CardInteractionManager")
	release_zone = get_tree().current_scene.get_node("HandZone").get_node("HandZoneArea")
	player = get_tree().current_scene.get_node("Player")
	enemy = get_tree().current_scene.get_node("Enemy")
	default_release_zone = release_zone
	total_animation_time = up_time + down_time
	update_card_display()
	#card_z_index_before_showing = z_index

	
func _process(delta: float) -> void:
	if not is_inside_tree():
		return
	if is_dragging:
		global_position = get_global_mouse_position() - drag_offset
	

#Virtual effect that is overwritten by every card subclass
func card_special_effect(player: Player, enemy: Enemy) -> void:
	pass
	

func has_bonus() -> bool:
	return card_type == current_slot.slot_type

	
func update_card_display():
	name_label.text = card_name
	effect_label.text = effect_text
	
	
func get_card_size() -> Vector2:
	return card_background.size


func get_card_position() -> Vector2:
	return card_background.global_position
	
	
func highlight():
	card_background.set_modulate(Color(1, 0.5, 0.1, 1))


func highlight2():
	card_background.set_modulate(Color(0.4, 0.8, 0.0, 1.0))
	

func unhighlight():
	if is_dragging:
		return
	card_background.set_modulate(Color(1, 1, 1, 1))


func is_card_in_hand() -> bool:
	if get_parent() is HandZone:
		return true
	else:
		return false


func show_card_in_hand() -> void:
	card_being_showed = true
	if tween and tween.is_running():
		tween.kill()
	tween = create_tween()
	z_index = 999
	
	#Lifts the card a bit
	var viewport_rect: Rect2 = get_viewport().get_visible_rect() 
	var overflow_bottom: float = (get_card_position().y + get_card_size().y) - viewport_rect.end.y
	var target_final_pos = initial_position_before_showing_card - Vector2(0, overflow_bottom * 1.1)
	tween.tween_property(self, "global_position", target_final_pos, 0.2)
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_OUT)
	
	#await tween.finished
	#z_index = 999
	

func hide_showed_card_in_hand() -> void:
	if tween and tween.is_running():
		tween.kill()
	tween = create_tween()
	
	#Goes back to the original position before showing it
	tween.tween_property(self, "global_position", initial_position_before_showing_card, 0.2)
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_IN)
	
	#Goes back to the original scale before showing it
	#tween.tween_property(card_root, "scale", Vector2(1.0, 1.0), 0.2)
	#tween.set_trans(Tween.TRANS_SINE)
	#tween.set_ease(Tween.EASE_IN)
	
	#await tween.finished
	z_index = card_z_index_before_showing
	card_being_showed = false


func pulse_card() -> Tween:
	tween = create_tween()
	
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(card_root, "scale", Vector2(1.2, 1.2), up_time)
	tween.tween_property(card_root, "scale", Vector2(1.0, 1.0), down_time)
	
	return tween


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
	#z_index = 0
	card_drag_ended.emit(self)


func _on_card_playable_area_area_entered(area: Area2D) -> void:
	if area.is_in_group("SlotZone"):
		release_zone = area
		highlight2()
	elif area.is_in_group("HandZone"):
		release_zone = area
	else:
		release_zone = default_release_zone


func _on_card_playable_area_area_exited(area: Area2D) -> void:
	if release_zone == area:
		highlight()
		release_zone = default_release_zone
