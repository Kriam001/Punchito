class_name UIConfig

# ============================================================
# All font sizes used across the UI, in one place.
# Change a value here and it takes effect everywhere it is used.
# ============================================================


# --- Card ---

# Card name label: this is the *maximum* size; adjust_font_for_label will
# shrink it automatically if the name is too long.
const CARD_NAME_MAX_FONT_SIZE: int = 20

# Effect text and slot-bonus text inside the card body.
const CARD_EFFECT_FONT_SIZE: int = 10

# "Arm Attack" type/subtype strip.
const CARD_TYPE_FONT_SIZE: int = 11


# --- Chips ---

# (Unused since chips draw a symbol with ChipIcon; kept for reference.)
const CHIP_ICON_FONT_SIZE: int = 11


# --- Keyword tooltips (shown to the right of the card on hover) ---

# Keyword name line at the top of each tooltip box.
const TOOLTIP_KEYWORD_TITLE_FONT_SIZE: int = 12

# Keyword description line below the title.
const TOOLTIP_KEYWORD_DESC_FONT_SIZE: int = 10


# --- Player status display ---

# Status name line (e.g. "Short-circuit (2)").
const STATUS_TITLE_FONT_SIZE: int = 11

# Status description line below the title.
const STATUS_DESC_FONT_SIZE: int = 10


# --- Reward screen ---

# "Choose a card" title at the top.
const REWARD_TITLE_FONT_SIZE: int = 40

# Card-choice buttons.
const REWARD_CARD_BUTTON_FONT_SIZE: int = 17

# "Skip" button.
const REWARD_SKIP_BUTTON_FONT_SIZE: int = 20


# ============================================================
# Scene-set sizes (defined in .tscn files — change them in the editor):
#   combat_ui.tscn  — bar numeric labels: 10 | turn counter: 28
#   enemy.tscn      — bar numeric labels: 8  | bar value: 22
#   player.tscn     — bar numeric labels: 8
#   slot.tscn       — cross overlay (✕): 96
#   score_manager.tscn — combo label: 32
# ============================================================
