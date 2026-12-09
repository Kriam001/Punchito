extends Chip
class_name CardChip

# Base class for chips that plug into a card of the deck (into one of its chip ports,
# drawn on the card's left edge). Card chip implementations go in this folder.
#
# - Which chips each deck card carries is saved in GameState.deck_card_chips
#   (see GameState.add_chip_to_card / remove_chip_from_card / replace_card_chip).
# - Every time the card is created (deck, deck viewer, chip picker) its chips are
#   plugged again with Card.attach_chip(), which calls apply_to_card().
# - How many chips a card can carry: Card.chip_ports (1 by default).

# Line added to the card's effect text, e.g. "Purge." ("" = nothing).
# Keywords in it get their usual tooltip.
var card_text: String = ""


# False when the chip would do nothing on this card (e.g. it already has the keyword).
func can_apply_to(_card: Card) -> bool:
	return true


# Changes the card. Called once each time the card is created with this chip.
func apply_to_card(_card: Card) -> void:
	pass
