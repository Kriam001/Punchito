@tool
extends RichTextEffect
class_name TextFxDim

# [dim]text[/dim]: the letters look switched off (dull and dark, like the
# weakness icons not hit yet), keeping a hint of their colour. Used by the cards
# for a slot bonus or a condition that is not active while the card is in a slot.
# Images ([img]) are not glyphs: dim their colour with dim_color().

const AMOUNT := 0.62
const OFF := Color(0.3, 0.3, 0.33)

var bbcode := "dim"


static func dim_color(c: Color) -> Color:
	return Color(c.lerp(OFF, AMOUNT), c.a)


func _process_custom_fx(fx: CharFXTransform) -> bool:
	fx.color = dim_color(fx.color)
	return true
