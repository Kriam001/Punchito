extends Node
class_name ScoreManager

@onready var damage_label: Label = $DamageLabel
@onready var shield_label: Label = $ShieldLabel

var damage: int = 0
var shield: int = 0


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	update_score()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	

func add_damage(amount: int = 1) -> void:
	damage += amount
	update_score()
	

func add_shield(amount: int = 1) -> void:
	shield += amount
	update_score()
	

func update_score() -> void:
	damage_label.text = str(damage)
	shield_label.text = str(shield)


func reset_score() -> void:
	damage = 0
	shield = 0
	update_score()


func _on_button_pressed() -> void:
	add_damage(100)
	add_shield(100)
