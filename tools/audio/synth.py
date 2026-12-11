"""Procedural sound effect generator for Punchito.

Usage (from the project root):  python tools/audio/synth.py audio/sfx [name ...]
With names, only those sounds are written (some files in audio/sfx are recordings
that a full run would overwrite).
Writes 44.1 kHz 16-bit mono WAVs. Tweak the functions below and re-run to change a sound.
"""
import os, sys, wave
import numpy as np

SR = 44100
OUT = sys.argv[1] if len(sys.argv) > 1 else "out"
os.makedirs(OUT, exist_ok=True)
rng = np.random.default_rng(7)


def t_axis(dur):
    return np.arange(int(SR * dur)) / SR


def env(dur, a=0.005, d=0.1, curve=4.0):
    t = t_axis(dur)
    e = np.minimum(t / max(a, 1e-4), 1.0) * np.exp(-np.maximum(t - a, 0) * curve / max(d, 1e-4))
    return e


def noise(dur):
    return rng.uniform(-1, 1, int(SR * dur))


def lowpass(x, cutoff):
    """One-pole lowpass; cutoff may be an array (sweep)."""
    cutoff = np.broadcast_to(np.asarray(cutoff, dtype=float), x.shape)
    a = np.exp(-2 * np.pi * cutoff / SR)
    y = np.zeros_like(x)
    prev = 0.0
    for i in range(len(x)):
        prev = (1 - a[i]) * x[i] + a[i] * prev
        y[i] = prev
    return y


def highpass(x, cutoff):
    return x - lowpass(x, cutoff)


def sweep_sine(f0, f1, dur, shape="exp"):
    t = t_axis(dur)
    if shape == "exp":
        f = f0 * (f1 / f0) ** (t / dur)
    else:
        f = f0 + (f1 - f0) * t / dur
    return np.sin(2 * np.pi * np.cumsum(f) / SR)


def osc(freq, dur, kind="sine"):
    t = t_axis(dur)
    ph = (freq * t) % 1.0
    if kind == "sine":
        return np.sin(2 * np.pi * ph)
    if kind == "saw":
        return 2 * ph - 1
    if kind == "square":
        return np.where(ph < 0.5, 1.0, -1.0)
    if kind == "tri":
        return 4 * np.abs(ph - 0.5) - 1


def pad(x, dur):
    n = int(SR * dur)
    return np.pad(x, (0, max(0, n - len(x))))[:n]


def mix(*parts):
    n = max(len(p) for p in parts)
    return sum(np.pad(p, (0, n - len(p))) for p in parts)


def delay_verb(x, delays=(0.031, 0.047, 0.071, 0.097), fb=0.35, wet=0.25, tail=0.4):
    x = np.pad(x, (0, int(SR * tail)))
    y = x.copy()
    for d in delays:
        n = int(SR * d)
        buf = np.zeros_like(x)
        for k in range(1, 6):
            if n * k >= len(x):
                break
            buf[n * k:] += x[:-n * k] * (fb ** k)
        y += buf * wet / len(delays) * 2
    return y


def soft_clip(x, drive=1.0):
    return np.tanh(x * drive) / np.tanh(drive)


def save(name, x, gain=0.9):
    x = np.asarray(x, dtype=float)
    peak = np.max(np.abs(x)) or 1.0
    x = x / peak * gain
    fade = min(len(x), int(SR * 0.005))
    x[-fade:] *= np.linspace(1, 0, fade)
    data = (x * 32767).astype(np.int16)
    with wave.open(os.path.join(OUT, name + ".wav"), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(data.tobytes())


# ───────────────────────── Player attacks ─────────────────────────

def punch(pitch=1.0):
    d = 0.22
    body = sweep_sine(170 * pitch, 55 * pitch, d) * env(d, 0.001, 0.07, 3)
    smack = lowpass(noise(d), 3500) * env(d, 0.0005, 0.025, 5) * 0.9
    whoosh = highpass(noise(0.015), 1500) * np.linspace(0.2, 1, int(SR * 0.015)) * 0.25
    x = mix(whoosh, np.pad(soft_clip(body * 1.4 + smack, 2.0), (int(SR * 0.012), 0)))
    return x


def kick(pitch=1.0):
    wd = 0.05
    whoosh = lowpass(noise(wd), np.linspace(600, 4000, int(SR * wd))) * np.sin(np.linspace(0, np.pi, int(SR * wd))) * 0.5
    d = 0.3
    body = sweep_sine(120 * pitch, 38 * pitch, d) * env(d, 0.001, 0.12, 3)
    thud = lowpass(noise(d), 1200) * env(d, 0.001, 0.04, 5) * 0.8
    return mix(whoosh, np.pad(soft_clip(body * 1.6 + thud, 2.5), (int(SR * 0.03), 0)))


def headbutt(pitch=1.0):
    d = 0.45
    t = t_axis(d)
    clonk = sum(np.sin(2 * np.pi * f * pitch * t) * a for f, a in ((310, 1), (742, 0.6), (1265, 0.35), (1893, 0.2)))
    clonk *= env(d, 0.001, 0.18, 4)
    hit = lowpass(noise(d), 2500) * env(d, 0.0005, 0.02, 5)
    body = sweep_sine(140 * pitch, 50 * pitch, d) * env(d, 0.001, 0.08, 3)
    return soft_clip(clonk * 0.55 + hit * 0.8 + body, 1.5)


# ───────────────────────── Abilities ─────────────────────────

def shield():
    d = 0.6
    t = t_axis(d)
    f = 300 * (900 / 300) ** (t / d)
    tone = sum(np.sin(2 * np.pi * np.cumsum(f * m) / SR) * a for m, a in ((1, 1), (1.5, 0.5), (2.01, 0.35)))
    shimmer = highpass(noise(d), 5000) * 0.15
    e = np.minimum(t / 0.05, 1) * np.exp(-np.maximum(t - 0.15, 0) * 6)
    return delay_verb((tone * 0.7 + shimmer) * e)


def strength():
    notes = [220, 277.2, 329.6, 440, 554.4]
    out = []
    for i, f in enumerate(notes):
        d = 0.09 if i < len(notes) - 1 else 0.4
        tone = (osc(f, d, "square") * 0.4 + osc(f * 2, d, "saw") * 0.2)
        tone = lowpass(tone, 3000) * env(d, 0.003, d * 0.8, 3)
        out.append(tone)
    grunt = sweep_sine(90, 140, 0.25) * env(0.25, 0.01, 0.2, 2) * 0.6
    return delay_verb(mix(np.concatenate(out), grunt))


def empower():
    d = 0.5
    t = t_axis(d)
    f = 200 * (1600 / 200) ** (t / d)
    buzz = osc(1, d, "saw")
    buzz = np.sign(np.sin(2 * np.pi * np.cumsum(f) / SR)) * 0.5
    crackle = highpass(noise(d), 3000) * (rng.random(int(SR * d)) > 0.97) * 1.5
    e = np.minimum(t / 0.02, 1) * np.exp(-np.maximum(t - 0.3, 0) * 10)
    return delay_verb(lowpass(buzz, 4000) * e + crackle * e * 0.5)


def burn():
    d = 0.8
    hiss = highpass(noise(d), 2500) * 0.4
    crackles = np.zeros(int(SR * d))
    for _ in range(40):
        p = rng.integers(0, len(crackles) - 400)
        crackles[p:p + 200] += rng.uniform(-1, 1, 200) * np.exp(-np.arange(200) / 30) * rng.uniform(0.3, 1)
    roar = lowpass(noise(d), 400) * 0.6
    t = t_axis(d)
    e = np.minimum(t / 0.05, 1) * np.exp(-t * 3)
    return (hiss + crackles + roar) * e


def purge():
    d = 0.6
    out = np.zeros(int(SR * d))
    pos = 0
    for i in range(12):
        seg = int(SR * rng.uniform(0.015, 0.05))
        f = rng.uniform(300, 2500)
        s = pad(osc(f, seg / SR, "square"), seg / SR)[:seg] * rng.uniform(0.3, 1)
        s = np.pad(s, (0, seg - len(s)))
        if pos + seg > len(out):
            break
        out[pos:pos + seg] += s * (1 - i / 12)
        pos += seg
    shatter = highpass(noise(d), 4000) * env(d, 0.001, 0.25, 3) * 0.6
    return lowpass(out, 5000) * 0.6 + shatter


# ───────────────────────── Enemy ─────────────────────────

def enemy_attack():
    wd = 0.2
    swoosh = lowpass(noise(wd), np.linspace(300, 2500, int(SR * wd))) * np.sin(np.linspace(0, np.pi, int(SR * wd))) * 0.6
    servo = sweep_sine(300, 600, wd, "lin") * 0.15
    d = 0.5
    slam = sweep_sine(90, 30, d) * env(d, 0.001, 0.2, 3)
    t = t_axis(d)
    metal = sum(np.sin(2 * np.pi * f * t) * a for f, a in ((180, 1), (433, 0.6), (731, 0.4))) * env(d, 0.001, 0.25, 4)
    crunch = lowpass(noise(d), 3000) * env(d, 0.0005, 0.05, 5)
    return mix(swoosh + servo, np.pad(soft_clip(slam * 1.5 + metal * 0.4 + crunch, 3), (int(SR * 0.18), 0)))


def player_hurt():
    d = 0.4
    hit = soft_clip(lowpass(noise(d), 2000) * env(d, 0.0005, 0.06, 5) * 1.5 + sweep_sine(200, 60, d) * env(d, 0.001, 0.1, 3), 3)
    whine = sweep_sine(1200, 300, d) * env(d, 0.02, 0.3, 3) * 0.25
    return hit + whine


def enemy_hurt():
    d = 0.3
    t = t_axis(d)
    clank = sum(np.sin(2 * np.pi * f * t) * a for f, a in ((520, 1), (1310, 0.5), (2230, 0.3))) * env(d, 0.001, 0.12, 4)
    return clank * 0.5 + lowpass(noise(d), 4000) * env(d, 0.0005, 0.02, 5) * 0.6


def enemy_defend():
    d = 0.5
    t = t_axis(d)
    hum = (osc(110, d, "saw") * 0.5 + osc(165, d, "saw") * 0.3)
    hum = lowpass(hum, np.linspace(300, 2500, len(t)))
    e = np.minimum(t / 0.08, 1) * np.exp(-np.maximum(t - 0.2, 0) * 8)
    clamp_ = lowpass(noise(0.05), 3000) * env(0.05, 0.001, 0.02, 4)
    return mix(hum * e, np.pad(clamp_, (int(SR * 0.08), 0)))


def enemy_debuff():
    d = 0.6
    t = t_axis(d)
    f = 800 + 400 * np.sin(2 * np.pi * 18 * t)
    zap = np.sign(np.sin(2 * np.pi * np.cumsum(f) / SR))
    zap *= (np.sin(2 * np.pi * 9 * t) > -0.2)
    e = np.minimum(t / 0.01, 1) * np.exp(-t * 4)
    return lowpass(zap, 3500) * e * 0.6 + highpass(noise(d), 6000) * e * 0.2


def weakness_combo():
    notes = [523.3, 659.3, 784, 1046.5]
    out = np.zeros(int(SR * 1.0))
    for i, f in enumerate(notes):
        d = 0.6
        t = t_axis(d)
        tone = (np.sin(2 * np.pi * f * t) + 0.4 * np.sin(2 * np.pi * f * 2 * t) + 0.2 * np.sin(2 * np.pi * f * 3 * t))
        tone *= env(d, 0.002, 0.35, 3)
        p = int(SR * 0.07 * i)
        out[p:p + len(tone)] += tone[: len(out) - p]
    return delay_verb(out)


# ───────────────────────── Cards / UI ─────────────────────────

def card_draw():
    d = 0.12
    x = lowpass(noise(d), np.linspace(1500, 7000, int(SR * d))) * np.sin(np.linspace(0, np.pi, int(SR * d))) ** 2
    return highpass(x, 800)


def card_discard():
    d = 0.16
    x = lowpass(noise(d), np.linspace(6000, 1200, int(SR * d))) * np.sin(np.linspace(0, np.pi, int(SR * d))) ** 2
    return highpass(x, 500)


def card_place():
    d = 0.08
    click = lowpass(noise(d), 5000) * env(d, 0.0003, 0.008, 5)
    knock = sweep_sine(600, 300, d) * env(d, 0.0005, 0.03, 4) * 0.5
    return click + knock


def go_button():
    d = 0.35
    clack = card_place()
    t = t_axis(d)
    rise = sweep_sine(200, 700, d) * np.minimum(t / 0.01, 1) * np.exp(-t * 8) * 0.5
    return mix(clack, np.pad(lowpass(rise, 3000), (int(SR * 0.03), 0)))


def ui_click():
    d = 0.05
    return osc(1400, d, "square") * env(d, 0.0005, 0.015, 5) * 0.3 + lowpass(noise(d), 6000) * env(d, 0.0003, 0.005, 5) * 0.3


# A card's slot bonus or condition (Chain, Opener…) switches on: a bright,
# rising two-note chime with a little sparkle.
def bonus_on():
    out = []
    for f, d in ((1046.5, 0.07), (1568.0, 0.22)):
        t = t_axis(d)
        tone = (np.sin(2 * np.pi * f * t) + 0.35 * np.sin(2 * np.pi * f * 2 * t)) * env(d, 0.003, d * 0.6, 3)
        out.append(tone)
    x = np.concatenate(out)
    sparkle = highpass(noise(len(x) / SR), 5000) * (rng.random(len(x)) > 0.985) * np.exp(-t_axis(len(x) / SR) * 10)
    return delay_verb(x + sparkle * 0.4, wet=0.18, tail=0.2)


# ...and switches off: a soft, falling blip.
def bonus_off():
    d = 0.16
    t = t_axis(d)
    x = sweep_sine(700, 380, d) * env(d, 0.004, 0.08, 3)
    return lowpass(x + 0.3 * osc(1, d) * 0, 2500)


# ───────────────────────── Bell / defeat ─────────────────────────

def bell_strike():
    d = 1.6
    t = t_axis(d)
    # Inharmonic partials typical of a struck bell.
    partials = ((1.0, 1.0, 1.2), (2.0, 0.6, 1.8), (2.76, 0.5, 2.5), (5.4, 0.25, 4), (8.9, 0.12, 6))
    base = 1180
    x = sum(np.sin(2 * np.pi * base * m * t) * a * np.exp(-t * dec) for m, a, dec in partials)
    x += lowpass(noise(d), 6000) * np.exp(-t * 80) * 0.4
    return x


def boxing_bell():
    out = np.zeros(int(SR * 2.4))
    for i in range(3):
        s = bell_strike()
        p = int(SR * 0.28 * i)
        out[p:p + len(s)] += s[: len(out) - p]
    return delay_verb(out, wet=0.15, tail=0.3)


def defeat():
    notes = [392, 349.2, 311.1, 261.6]
    out = []
    for i, f in enumerate(notes):
        d = 0.32 if i < 3 else 0.9
        tone = lowpass(osc(f, d, "saw") * 0.5 + osc(f * 0.5, d, "square") * 0.3, 1500) * env(d, 0.01, d * 0.9, 2)
        out.append(tone)
    return delay_verb(np.concatenate(out))


SOUNDS = {
    "punch_1": lambda: punch(1.0), "punch_2": lambda: punch(1.12), "punch_3": lambda: punch(0.9),
    "kick_1": lambda: kick(1.0), "kick_2": lambda: kick(1.15),
    "headbutt_1": lambda: headbutt(1.0), "headbutt_2": lambda: headbutt(1.1),
    "shield": shield, "strength": strength, "empower": empower, "burn": burn, "purge": purge,
    "enemy_attack": enemy_attack, "player_hurt": player_hurt, "enemy_hurt": enemy_hurt,
    "enemy_defend": enemy_defend, "enemy_debuff": enemy_debuff, "weakness_combo": weakness_combo,
    "card_draw": card_draw, "card_discard": card_discard, "card_place": card_place,
    "go_button": go_button, "ui_click": ui_click, "bonus_on": bonus_on, "bonus_off": bonus_off,
    "boxing_bell": boxing_bell, "defeat": defeat,
}

if __name__ == "__main__":
    only = sys.argv[2:]
    for name, fn in SOUNDS.items():
        if only and name not in only:
            continue
        save(name, fn())
        print("ok", name)
