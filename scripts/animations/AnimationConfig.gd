class_name AnimationConfig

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
