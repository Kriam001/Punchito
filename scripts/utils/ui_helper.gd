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
