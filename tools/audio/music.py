"""Procedural music loops for Punchito: combat (synthwave) and menu (chill).

Usage (from the project root):  python tools/audio/music.py <tmp_dir>
then convert to OGG, e.g.:      ffmpeg -i <tmp_dir>/music_combat.wav -c:a libvorbis -q:a 5 audio/music/combat.ogg
"""
import os, sys, wave
import numpy as np

SR = 44100
OUT = sys.argv[1] if len(sys.argv) > 1 else "out"
os.makedirs(OUT, exist_ok=True)
rng = np.random.default_rng(3)


def fir_lowpass(x, cutoff, taps=255):
    n = np.arange(taps) - (taps - 1) / 2
    h = np.sinc(2 * cutoff / SR * n) * np.hamming(taps)
    h /= h.sum()
    return np.convolve(x, h, mode="same")


def note_freq(midi):
    return 440.0 * 2 ** ((midi - 69) / 12)


def tone(freq, dur, kind="saw", detune=0.0):
    t = np.arange(int(SR * dur)) / SR
    out = 0
    for d in ((0.0,) if detune == 0 else (-detune, detune)):
        ph = (freq * (1 + d) * t) % 1.0
        if kind == "saw":
            out = out + (2 * ph - 1)
        elif kind == "square":
            out = out + np.where(ph < 0.5, 1.0, -1.0)
        elif kind == "sine":
            out = out + np.sin(2 * np.pi * ph)
        elif kind == "tri":
            out = out + (4 * np.abs(ph - 0.5) - 1)
    return out


def adsr(n, a=0.01, d=0.1, s=0.6, r=0.05):
    t = np.arange(n) / SR
    dur = n / SR
    e = np.where(t < a, t / a, s + (1 - s) * np.exp(-(t - a) / max(d, 1e-4)))
    rel = np.clip((dur - t) / r, 0, 1)
    return e * rel


def place(buf, x, start):
    s = int(start)
    e = min(len(buf), s + len(x))
    if s < len(buf):
        buf[s:e] += x[: e - s]


def kick_drum():
    d = 0.35
    t = np.arange(int(SR * d)) / SR
    f = 50 + 110 * np.exp(-t * 30)
    return np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-t * 9)


def snare():
    d = 0.25
    t = np.arange(int(SR * d)) / SR
    n = rng.uniform(-1, 1, len(t))
    n = n - fir_lowpass(n, 1500, 63)
    return n * np.exp(-t * 18) * 0.7 + np.sin(2 * np.pi * 190 * t) * np.exp(-t * 25) * 0.5


def hat(open_=False):
    d = 0.2 if open_ else 0.05
    t = np.arange(int(SR * d)) / SR
    n = rng.uniform(-1, 1, len(t))
    n = n - fir_lowpass(n, 7000, 63)
    return n * np.exp(-t * (12 if open_ else 70)) * 0.35


def schroeder_verb(x, wet=0.25):
    out = np.zeros(len(x) + SR)
    xx = np.pad(x, (0, SR))
    for dl, g in ((0.0297, 0.77), (0.0371, 0.75), (0.0411, 0.73), (0.0437, 0.71)):
        n = int(SR * dl)
        y = xx.copy()
        # Approximate a feedback comb with a few explicit echoes (vectorised).
        for k in range(1, 12):
            if n * k >= len(xx):
                break
            y[n * k:] += xx[:-n * k] * g ** k
        out += y
    out = fir_lowpass(out, 5000, 63)
    return xx * (1 - wet) + out / 4 * wet


def save(name, x, gain=0.85):
    x = np.asarray(x, dtype=float)
    x = x / (np.max(np.abs(x)) or 1) * gain
    data = (x * 32767).astype(np.int16)
    with wave.open(os.path.join(OUT, name + ".wav"), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(data.tobytes())


# A minor: Am – F – C – G  (root midi notes)
PROG = [(57, "m"), (53, "M"), (48, "M"), (55, "M")]


def chord_notes(root, q):
    return [root, root + (3 if q == "m" else 4), root + 7]


def combat_track():
    bpm = 112
    beat = 60 / bpm
    bars = 16
    total = int(SR * beat * 4 * bars)
    drums = np.zeros(total)
    bass = np.zeros(total)
    arp = np.zeros(total)
    pad = np.zeros(total)
    lead = np.zeros(total)

    lead_line = [69, 72, 76, 74, 72, 69, 67, 69, 65, 69, 72, 69, 67, 71, 74, 72]
    for bar in range(bars):
        root, q = PROG[bar % 4]
        notes = chord_notes(root, q)
        bar_start = bar * 4 * beat
        section_b = bar >= 8
        # Drums
        for b in range(4):
            place(drums, kick_drum(), SR * (bar_start + b * beat))
            if b in (1, 3):
                place(drums, snare(), SR * (bar_start + b * beat))
            for h in range(2):
                place(drums, hat(open_=(h == 1 and b == 3)), SR * (bar_start + b * beat + h * beat / 2))
            if section_b:
                place(drums, hat() * 0.6, SR * (bar_start + b * beat + beat / 4 * 3))
        # Bass: driving 8ths
        for e in range(8):
            f = note_freq(root - 12 + (12 if e % 2 else 0))
            n = tone(f, beat / 2 * 0.9, "saw", 0.003)
            n = fir_lowpass(n, 700, 127) * adsr(len(n), 0.005, 0.08, 0.4, 0.02)
            place(bass, n, SR * (bar_start + e * beat / 2))
        # Arp: 16ths over chord tones
        pattern = notes + [notes[1] + 12, notes[2] + 12, notes[0] + 12]
        for s in range(16):
            m = pattern[s % len(pattern)] + 12
            n = tone(note_freq(m), beat / 4 * 0.8, "square")
            n = fir_lowpass(n, 2600 if section_b else 1800, 63) * adsr(len(n), 0.002, 0.05, 0.2, 0.02)
            place(arp, n, SR * (bar_start + s * beat / 4))
        # Pad: whole-bar chord
        chord = sum(tone(note_freq(m), beat * 4, "saw", 0.006) for m in notes)
        chord = fir_lowpass(chord, 1200, 255) * adsr(len(chord), 0.4, 1.0, 0.8, 0.4)
        place(pad, chord, SR * bar_start)
        # Lead only in section B: two half-notes per bar
        if section_b:
            for h in range(2):
                m = lead_line[((bar - 8) * 2 + h) % len(lead_line)] + 12
                n = tone(note_freq(m), beat * 2 * 0.95, "saw", 0.004) + 0.5 * tone(note_freq(m) * 2, beat * 2 * 0.95, "tri")
                t = np.arange(len(n)) / SR
                n *= 1 + 0.004 * np.sin(2 * np.pi * 5.5 * t)
                n = fir_lowpass(n, 3000, 127) * adsr(len(n), 0.03, 0.3, 0.7, 0.1)
                place(lead, n, SR * (bar_start + h * beat * 2))

    mixed = drums * 0.9 + bass * 0.55 + arp * 0.16 + pad * 0.12 + schroeder_verb(lead, 0.35)[:total] * 0.18
    # Sidechain-style pump on pad/arp for the synthwave feel is approximated by ducking on each beat.
    t = np.arange(total) / SR
    duck = 0.75 + 0.25 * np.clip((t % beat) / (beat * 0.4), 0, 1)
    mixed = drums * 0.9 + (bass * 0.55 + arp * 0.16 + pad * 0.12) * duck + schroeder_verb(lead, 0.35)[:total] * 0.18
    return np.tanh(mixed * 1.2)


def menu_track():
    bpm = 84
    beat = 60 / bpm
    bars = 8
    total = int(SR * beat * 4 * bars)
    keys = np.zeros(total)
    pad = np.zeros(total)
    bass = np.zeros(total)
    drums = np.zeros(total)
    for bar in range(bars):
        root, q = PROG[bar % 4]
        notes = chord_notes(root, q)
        bar_start = bar * 4 * beat
        chord = sum(tone(note_freq(m + 12), beat * 4, "tri", 0.004) for m in notes)
        chord = fir_lowpass(chord, 1500, 255) * adsr(len(chord), 0.8, 1.5, 0.7, 0.6)
        place(pad, chord, SR * bar_start)
        n = tone(note_freq(root - 12), beat * 4, "sine") * adsr(int(SR * beat * 4), 0.05, 1.0, 0.6, 0.3)
        place(bass, n, SR * bar_start)
        # Gentle electric-piano style broken chord
        seq = [notes[0] + 12, notes[2] + 12, notes[1] + 24, notes[2] + 12, notes[0] + 24, notes[2] + 12, notes[1] + 24, notes[2] + 12]
        for i, m in enumerate(seq):
            d = beat / 2
            t = np.arange(int(SR * d * 1.8)) / SR
            f = note_freq(m)
            n = (np.sin(2 * np.pi * f * t) + 0.3 * np.sin(2 * np.pi * f * 2 * t) * np.exp(-t * 6)) * np.exp(-t * 3.5)
            place(keys, n, SR * (bar_start + i * d))
        for b in range(4):
            place(drums, hat() * 0.5, SR * (bar_start + b * beat + beat / 2))
            if b in (0, 2):
                place(drums, kick_drum() * 0.5, SR * (bar_start + b * beat))
    mixed = schroeder_verb(keys, 0.4)[:total] * 0.3 + pad * 0.15 + bass * 0.35 + drums * 0.4
    return np.tanh(mixed * 1.1)


if __name__ == "__main__":
    save("music_combat", combat_track())
    print("ok combat")
    save("music_menu", menu_track())
    print("ok menu")
