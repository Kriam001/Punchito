extends Node

# Global audio: sound effects (pooled players) and background music with crossfade.
# Autoloaded as "AudioManager". Usage:
#   AudioManager.play_sfx("punch")            # picks a random variant punch_1/2/3
#   AudioManager.play_sfx("shield", -4.0)     # optional volume offset in dB
#   AudioManager.play_music("combat")         # crossfades to res://audio/music/combat.ogg

const SFX_DIR := "res://audio/sfx/"
const MUSIC_DIR := "res://audio/music/"
const SFX_POOL_SIZE := 16
const MUSIC_FADE_TIME := 1.0

# Base volume (dB) per sound, so the mix is balanced without touching the files.
const SFX_VOLUME := {
	"punch": -4.0,
	"kick": -1.5,
	"headbutt": -5.0,
	"shield": -6.0,
	"strength": -6.0,
	"empower": -7.0,
	"burn": -5.0,
	"purge": -6.0,
	"enemy_attack": -2.0,
	"player_hurt": -4.0,
	"enemy_hurt": -12.0,
	"enemy_defend": -6.0,
	"enemy_debuff": -7.0,
	"weakness_combo": -4.0,
	"card_draw": -12.0,
	"card_discard": -13.0,
	"card_place": -6.0,
	"go_button": -5.0,
	"ui_click": -10.0,
	"bonus_on": -10.0,
	"bonus_off": -13.0,
	"boxing_bell": 0.0,
	"enemy_death": -3.0,
	"defeat": -5.0,
}

# Every sound gets a small random pitch and volume change so repeats never sound identical.
# Pitch variation is a fraction (0.08 = ±8%); sounds not listed use DEFAULT_PITCH_VARIATION.
const DEFAULT_PITCH_VARIATION := 0.05
const PITCH_VARIATION := {
	"punch": 0.09, "kick": 0.08, "headbutt": 0.1, "enemy_death": 0.08, "enemy_hurt": 0.1,
	"card_draw": 0.08, "card_discard": 0.08, "card_place": 0.06, "ui_click": 0.05,
	# Long tonal sounds: keep the change subtle so they stay in tune.
	"boxing_bell": 0.025, "defeat": 0.02,
}
const VOLUME_VARIATION_DB := 1.5

# Base bus levels (dB) at 100% on the volume sliders.
const MUSIC_BASE_DB := -14.0
const SFX_BASE_DB := 0.0
const SETTINGS_PATH := "user://settings.cfg"

signal volumes_changed

# User volume levels, 0.0 (muted) to 1.0 (full). Saved to SETTINGS_PATH.
var music_volume: float = 0.8
var sfx_volume: float = 0.8

var _sfx_cache: Dictionary = {}       # base name -> Array[AudioStream] (variants)
var _sfx_players: Array[AudioStreamPlayer] = []
var _next_player: int = 0
var _music_a: AudioStreamPlayer
var _music_b: AudioStreamPlayer
var _active_music: AudioStreamPlayer = null
var _current_music: String = ""
var _music_tween: Tween


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_ensure_bus("Music")
	_ensure_bus("SFX")
	_load_settings()
	_apply_volumes()

	for i in range(SFX_POOL_SIZE):
		var p := AudioStreamPlayer.new()
		p.bus = "SFX"
		add_child(p)
		_sfx_players.append(p)

	_music_a = AudioStreamPlayer.new()
	_music_b = AudioStreamPlayer.new()
	for p in [_music_a, _music_b]:
		p.bus = "Music"
		p.volume_db = -80.0
		add_child(p)

	# Every button in the game gets a click sound automatically.
	get_tree().node_added.connect(_on_node_added)


# ── Sound effects ─────────────────────────────────────────────────────────────

func play_sfx(sound: String, volume_offset_db: float = 0.0, pitch: float = 1.0) -> void:
	var variants := _get_variants(sound)
	if variants.is_empty():
		push_warning("AudioManager: sound not found: " + sound)
		return
	var player := _sfx_players[_next_player]
	_next_player = (_next_player + 1) % _sfx_players.size()
	player.stream = variants[randi() % variants.size()]
	player.volume_db = SFX_VOLUME.get(sound, 0.0) + volume_offset_db + randf_range(-VOLUME_VARIATION_DB, VOLUME_VARIATION_DB)
	var variation: float = PITCH_VARIATION.get(sound, DEFAULT_PITCH_VARIATION)
	player.pitch_scale = pitch * (1.0 + randf_range(-variation, variation))
	player.play()


func _get_variants(sound: String) -> Array:
	if _sfx_cache.has(sound):
		return _sfx_cache[sound]
	var variants: Array = []
	var single := SFX_DIR + sound + ".wav"
	if ResourceLoader.exists(single):
		variants.append(load(single))
	var i := 1
	while ResourceLoader.exists(SFX_DIR + "%s_%d.wav" % [sound, i]):
		variants.append(load(SFX_DIR + "%s_%d.wav" % [sound, i]))
		i += 1
	_sfx_cache[sound] = variants
	return variants


# ── Music ─────────────────────────────────────────────────────────────────────

func play_music(track: String) -> void:
	if track == _current_music:
		return
	var path := MUSIC_DIR + track + ".ogg"
	if not ResourceLoader.exists(path):
		push_warning("AudioManager: music not found: " + path)
		return
	_current_music = track
	var stream: AudioStream = load(path)
	if stream is AudioStreamOggVorbis:
		stream.loop = true

	# Crossfade: the idle player fades in the new track, the active one fades out.
	var outgoing := _active_music
	var incoming := _music_b if outgoing == _music_a else _music_a
	_active_music = incoming
	incoming.stream = stream
	incoming.volume_db = -40.0
	incoming.play()
	_fade(incoming, outgoing)


func stop_music() -> void:
	_current_music = ""
	var outgoing := _active_music
	_active_music = null
	_fade(null, outgoing)


func _fade(incoming: AudioStreamPlayer, outgoing: AudioStreamPlayer) -> void:
	if _music_tween and _music_tween.is_running():
		_music_tween.kill()
	_music_tween = create_tween().set_parallel(true)
	if incoming:
		_music_tween.tween_property(incoming, "volume_db", 0.0, MUSIC_FADE_TIME)
	if outgoing and outgoing.playing:
		_music_tween.tween_property(outgoing, "volume_db", -80.0, MUSIC_FADE_TIME)
		_music_tween.chain().tween_callback(outgoing.stop)


# ── Volume settings ───────────────────────────────────────────────────────────

func set_music_volume(value: float) -> void:
	music_volume = clampf(value, 0.0, 1.0)
	_apply_volumes()
	_save_settings()


func set_sfx_volume(value: float) -> void:
	sfx_volume = clampf(value, 0.0, 1.0)
	_apply_volumes()
	_save_settings()


func _apply_volumes() -> void:
	_set_bus_level("Music", music_volume, MUSIC_BASE_DB)
	_set_bus_level("SFX", sfx_volume, SFX_BASE_DB)
	volumes_changed.emit()


func _set_bus_level(bus_name: String, level: float, base_db: float) -> void:
	var idx := AudioServer.get_bus_index(bus_name)
	if idx == -1:
		return
	AudioServer.set_bus_mute(idx, level <= 0.001)
	AudioServer.set_bus_volume_db(idx, base_db + linear_to_db(maxf(level, 0.001)))


func _load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS_PATH) == OK:
		music_volume = clampf(float(cfg.get_value("audio", "music_volume", music_volume)), 0.0, 1.0)
		sfx_volume = clampf(float(cfg.get_value("audio", "sfx_volume", sfx_volume)), 0.0, 1.0)


func _save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.load(SETTINGS_PATH)  # Keep any other sections that may exist.
	cfg.set_value("audio", "music_volume", music_volume)
	cfg.set_value("audio", "sfx_volume", sfx_volume)
	cfg.save(SETTINGS_PATH)


# ── Helpers ───────────────────────────────────────────────────────────────────

func _on_node_added(node: Node) -> void:
	if node is BaseButton and not node.has_meta("no_click_sfx"):
		node.pressed.connect(func(): play_sfx("ui_click"))


func _ensure_bus(bus_name: String) -> void:
	if AudioServer.get_bus_index(bus_name) == -1:
		AudioServer.add_bus()
		var idx := AudioServer.bus_count - 1
		AudioServer.set_bus_name(idx, bus_name)
		AudioServer.set_bus_send(idx, "Master")

