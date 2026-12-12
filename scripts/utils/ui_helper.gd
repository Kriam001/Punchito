extends Object
class_name UIHelper

static func update_bar_label(label: Label, current: int, maximum: int, hide_if_zero: bool = false) -> void:
    if not label:
        return
    if hide_if_zero and current <= 0:
        label.visible = false
        return
    label.visible = true
    label.text = str(current) + "/" + str(maximum)


# Applies the shared rounded look to a ProgressBar (health, shield...).
# A transparent background is used for bars that overlay another one.
static func style_bar(bar: ProgressBar, fill_color: Color, transparent_bg: bool = false) -> void:
    if not bar:
        return
    var bg := StyleBoxFlat.new()
    bg.set_corner_radius_all(5)
    bg.anti_aliasing = true
    if transparent_bg:
        bg.bg_color = Color(0, 0, 0, 0)
    else:
        bg.bg_color = Color(0.05, 0.06, 0.09, 0.95)
        bg.set_border_width_all(1)
        bg.border_color = Color(0, 0, 0, 0.9)
        bg.shadow_color = Color(0, 0, 0, 0.4)
        bg.shadow_size = 3
    bar.add_theme_stylebox_override("background", bg)

    var fill := StyleBoxFlat.new()
    fill.set_corner_radius_all(5)
    fill.anti_aliasing = true
    fill.bg_color = fill_color
    fill.set_border_width_all(1)
    fill.border_color = fill_color.lightened(0.35)
    bar.add_theme_stylebox_override("fill", fill)


# Readable numeric label on top of a bar.
static func style_bar_label(label: Label) -> void:
    if not label:
        return
    label.add_theme_font_size_override("font_size", 10)
    label.add_theme_color_override("font_color", Color(1, 1, 1, 1))
    label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
    label.add_theme_constant_override("outline_size", 3)


const HP_COLOR := Color(0.85, 0.18, 0.25)
const HP_SHIELDED_COLOR := Color(0.25, 0.6, 1.0)

# The health bar turns blue while there is shield (ShieldBadge), as a sign that
# the shield protects it; red otherwise.
static func set_bar_shielded(bar: ProgressBar, shielded: bool) -> void:
    if not bar:
        return
    var fill := bar.get_theme_stylebox("fill") as StyleBoxFlat
    if fill == null:
        return
    var col := HP_SHIELDED_COLOR if shielded else HP_COLOR
    fill.bg_color = col
    fill.border_color = col.lightened(0.35)
