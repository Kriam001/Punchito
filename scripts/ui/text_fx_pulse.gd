@tool
extends RichTextEffect
class_name TextFxPulse

# [pop at=MS]text[/pop]: the letters grow a little and shrink back once, and
# shine a bit at the peak, starting at Time.get_ticks_msec() == MS. Used by the
# cards when a slot bonus or a condition (Chain, Opener…) switches on, and when
# a number changes. Install it on the RichTextLabel (install_effect).

const DURATION := 0.32   # seconds
const GROW := 0.22       # extra size at the peak
# Rough centre of a glyph from its origin (left end of the baseline) at the
# cards' font size, so each letter grows around its middle.
const CENTER := Vector2(3.5, -5.0)

var bbcode := "pop"   # "pulse" is a built-in tag of RichTextLabel


func _process_custom_fx(fx: CharFXTransform) -> bool:
	var t := (Time.get_ticks_msec() - float(fx.env.get("at", 0))) / 1000.0
	if t < 0.0 or t > DURATION:
		return true
	var k := sin(PI * t / DURATION)
	var s := 1.0 + GROW * k
	# fx.transform already places the glyph in the label: scale around the glyph's
	# own centre, not around the label's corner.
	var c := fx.transform * CENTER
	fx.transform = Transform2D.IDENTITY.translated(-c).scaled(Vector2(s, s)).translated(c) * fx.transform
	fx.color = fx.color.lerp(Color(1, 1, 1, fx.color.a), 0.35 * k)
	return true
