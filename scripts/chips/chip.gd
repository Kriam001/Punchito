extends RefCounted
class_name Chip

var chip_name: String = ""
var description: String = ""
var color: Color = Color(0.5, 0.8, 1.0, 1.0)
# How rare the chip is (uses Card.Rarity): sets how often it shows up in the shop and its price.
var rarity: int = Card.Rarity.COMMON
var texture: Texture2D = null

# Called when the chip is equipped to a player.
func on_equipped(_player: Player) -> void:
	pass

# Called when the chip is removed from a player.
func on_removed(_player: Player) -> void:
	pass

# Called when the player successfully executes a combo sequence.
func on_combo_triggered(_combo: Array, _player: Player, _enemy: Enemy) -> void:
	pass

# Called when the player triggers an enemy's weakness combo.
func on_weakness_combo_triggered(_player: Player) -> void:
	pass

# Called when the player wins a combat, before the reward screen.
func on_combat_victory(_player: Player) -> void:
	pass
