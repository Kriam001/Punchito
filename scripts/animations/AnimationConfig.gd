extends Object
class_name AnimationConfig

# =============================================================
# Global speed control
# =============================================================

# Per-sequence speedup factor (Balatro-style): ScoreManager multiplies this
# by SEQUENCE_SPEEDUP_RATE after each card is executed, so the sequence gets
# progressively faster. Reset to 1.0 at the start of every player turn.
static var sequence_speed: float = 1.0

# Slow-motion factor: set to SLOW_MO_FACTOR when the enemy's HP hits 0 during
# a sequence, giving a dramatic impact moment. Reset to 1.0 at turn start.
static var slow_mo: float = 1.0

# How much to multiply sequence_speed by after each card (< 1.0 = gets faster).
const SEQUENCE_SPEEDUP_RATE: float = 1.0

# The slow-motion multiplier applied to all durations on a killing blow.
const SLOW_MO_FACTOR: float = 4.0

# How long (in seconds) the slow-motion effect lasts before returning to normal speed.
const SLOW_MO_DURATION: float = 2.0

# Converts a base duration into the current effective duration.
# All animation code should pass durations through this function.
static func t(base_duration: float) -> float:
	return base_duration * sequence_speed * slow_mo

# Called by CombatManager at the start of every player turn.
static func reset() -> void:
	sequence_speed = 1.0
	slow_mo = 1.0
	Engine.time_scale = 1.0

# Called after SLOW_MO_DURATION to restore normal game speed.
static func clear_slow_mo() -> void:
	slow_mo = 1.0
	Engine.time_scale = 1.0


# =============================================================
# Base timing constants  (always in "normal-speed" seconds)
# =============================================================

# --- Shared timing values (apply to both punches and kicks) ---

# How long one full hit cycle lasts (seconds): lunge/jump + return.
# This is the main speed knob — raise it to slow down all attacks, lower it to speed them up.
const HIT_DURATION: float = 0.4

# How fast the player travels to and from combat range (seconds).
# Controls the advance at the start and the retreat at the end of the animation.
const ATTACK_SPEED: float = 0.12

# Pause between bursts when a card fires multiple bursts (seconds).
# Only relevant for multi-burst cards like Multiple Punch.
const BURST_PAUSE: float = 0.15


# --- Punch-specific defaults ---

# How far the player advances toward the enemy before starting the flurry (pixels).
const PUNCH_ATTACK_DISTANCE: float = 100.0

# How far the player lunges forward on each individual punch (pixels).
# Smaller values feel like jabs; larger values feel like heavy crosses.
const PUNCH_HIT_DISTANCE: float = 12.0


# --- Kick-specific defaults ---

# How far the player advances toward the enemy before starting the kicks (pixels).
const KICK_ATTACK_DISTANCE: float = 120.0

# How high the player jumps on each individual kick (pixels).
const KICK_JUMP_HEIGHT: float = 20.0

# How much the player rotates during each kick (radians).
# 0.3 ≈ ~17 degrees. Raise for a more dramatic spinning look.
const KICK_TILT_ANGLE: float = 0.3


# =============================================================
# Discard timing
# =============================================================

# How long one card takes to fly to the discard pile (seconds).
# Not affected by sequence_speed — discard happens outside the combat sequence.
const DISCARD_DURATION: float = 0.25

# --- Purge animation ---
# Phase 1: card flashes white.
const PURGE_FLASH_DURATION: float = 0.08
# Phase 2: card scales up slightly before collapsing (impact beat).
const PURGE_IMPACT_DURATION: float = 0.08
# Phase 3: card shrinks to nothing, spins, and fades out.
const PURGE_COLLAPSE_DURATION: float = 0.22
