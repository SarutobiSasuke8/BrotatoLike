"""Procedural placeholder audio for BrotatoLike.

Generates every SFX key referenced by AudioManager.play_sfx() plus the
"menu" and "arena" music loops, as 16-bit mono WAVs in assets/sounds/.
Stdlib only (math/wave/struct/random) — run with:  py tools/generate_audio.py

These are intentionally simple chiptune-style placeholders; drop real
.wav/.ogg files with the same names into assets/sounds/ to replace them.
"""

import math
import os
import random
import struct
import wave

SR = 32000  # sample rate — plenty for square waves, keeps files small
OUT = os.path.join(os.path.dirname(__file__), "..", "assets", "sounds")

random.seed(8)  # reproducible noise


# ── Core helpers ──────────────────────────────────────────────────────────────

def write_wav(name: str, samples: list[float]) -> None:
    path = os.path.join(OUT, name + ".wav")
    frames = b"".join(
        struct.pack("<h", max(-32767, min(32767, int(s * 32767.0))))
        for s in samples
    )
    with wave.open(path, "wb") as f:
        f.setnchannels(1)
        f.setsampwidth(2)
        f.setframerate(SR)
        f.writeframes(frames)
    print(f"  {name}.wav  ({len(samples) / SR:.2f}s)")


def sine(p: float) -> float:
    return math.sin(p)


def square(p: float) -> float:
    return 1.0 if math.sin(p) >= 0.0 else -1.0


def saw(p: float) -> float:
    return 2.0 * ((p / (2.0 * math.pi)) % 1.0) - 1.0


def triangle(p: float) -> float:
    return 2.0 / math.pi * math.asin(math.sin(p))


def tone(dur: float, f_start: float, f_end: float, osc, amp: float,
         decay: float = 5.0, attack: float = 0.005) -> list[float]:
    """Frequency sweep with exponential decay and short attack ramp."""
    n = int(dur * SR)
    out = []
    phase = 0.0
    atk_n = max(1, int(attack * SR))
    for i in range(n):
        t = i / n
        freq = f_start + (f_end - f_start) * t
        phase += 2.0 * math.pi * freq / SR
        env = math.exp(-decay * t)
        if i < atk_n:
            env *= i / atk_n
        out.append(osc(phase) * amp * env)
    return out


def noise(dur: float, amp: float, decay: float = 8.0) -> list[float]:
    n = int(dur * SR)
    return [
        random.uniform(-1.0, 1.0) * amp * math.exp(-decay * (i / n))
        for i in range(n)
    ]


def mix(*layers: list[float]) -> list[float]:
    n = max(len(l) for l in layers)
    out = [0.0] * n
    for layer in layers:
        for i, s in enumerate(layer):
            out[i] += s
    return [math.tanh(s) for s in out]  # soft clip


def concat(*parts: list[float]) -> list[float]:
    out = []
    for p in parts:
        out.extend(p)
    return out


def add_at(buf: list[float], samples: list[float], at_sec: float) -> None:
    start = int(at_sec * SR)
    for i, s in enumerate(samples):
        j = start + i
        if 0 <= j < len(buf):
            buf[j] += s


# ── SFX ───────────────────────────────────────────────────────────────────────

def gen_sfx() -> None:
    # laser pew: fast downward square chirp
    write_wav("shoot", tone(0.08, 950, 420, square, 0.16, decay=6.0))

    # bullet impact: short noise crack
    write_wav("hit", mix(
        noise(0.06, 0.25, decay=14.0),
        tone(0.05, 320, 120, square, 0.10, decay=12.0),
    ))

    # enemy pop: downward sweep + debris noise
    write_wav("enemy_death", mix(
        tone(0.22, 320, 70, square, 0.18, decay=7.0),
        noise(0.15, 0.10, decay=10.0),
    ))

    # gold/xp pickup: two quick rising blips
    write_wav("pickup", concat(
        tone(0.05, 660, 660, sine, 0.18, decay=3.0),
        tone(0.08, 990, 990, sine, 0.18, decay=5.0),
    ))

    # player hurt: low thud + noise
    write_wav("player_hit", mix(
        tone(0.15, 130, 60, square, 0.28, decay=8.0),
        noise(0.10, 0.15, decay=10.0),
    ))

    # player death: long falling saw
    write_wav("player_death", mix(
        tone(0.85, 240, 40, saw, 0.28, decay=3.5),
        noise(0.40, 0.10, decay=5.0),
    ))

    # level up: ascending major arpeggio (C5 E5 G5 C6)
    write_wav("level_up", concat(
        tone(0.09, 523.25, 523.25, square, 0.14, decay=2.0),
        tone(0.09, 659.25, 659.25, square, 0.14, decay=2.0),
        tone(0.09, 783.99, 783.99, square, 0.14, decay=2.0),
        tone(0.16, 1046.50, 1046.50, square, 0.14, decay=4.0),
    ))

    # classic coin: short B5 then long E6
    write_wav("shop_buy", concat(
        tone(0.06, 987.77, 987.77, square, 0.14, decay=1.5),
        tone(0.16, 1318.51, 1318.51, square, 0.14, decay=4.5),
    ))


# ── Music ─────────────────────────────────────────────────────────────────────

# Am — F — C — G progression: (bass root, [chord tones])
PROGRESSION = [
    (110.00, [220.00, 261.63, 329.63]),  # A minor
    (87.31,  [174.61, 220.00, 261.63]),  # F major
    (130.81, [261.63, 329.63, 392.00]),  # C major
    (98.00,  [196.00, 246.94, 293.66]),  # G major
]


def pad_chord(dur: float, freqs: list[float], amp: float) -> list[float]:
    """Soft sine pad with attack/release so bars don't click."""
    n = int(dur * SR)
    out = [0.0] * n
    atk = int(n * 0.15)
    rel = int(n * 0.20)
    for f in freqs:
        phase = 0.0
        for i in range(n):
            phase += 2.0 * math.pi * f / SR
            env = 1.0
            if i < atk:
                env = i / atk
            elif i > n - rel:
                env = (n - i) / rel
            out[i] += math.sin(phase) * amp * env
    return out


def note(dur: float, freq: float, osc, amp: float, decay: float = 4.0) -> list[float]:
    return tone(dur, freq, freq, osc, amp, decay=decay)


def gen_menu_music() -> None:
    """Slow ambient pad loop, ~12s."""
    bar = 3.0
    buf = [0.0] * int(bar * len(PROGRESSION) * SR)
    for b, (_root, chord) in enumerate(PROGRESSION):
        add_at(buf, pad_chord(bar, chord, 0.10), b * bar)
        # gentle high arpeggio over the pad
        for k in range(6):
            f = chord[k % len(chord)] * 2.0
            add_at(buf, note(0.40, f, sine, 0.05, decay=3.0), b * bar + k * 0.5)
    write_wav("menu", [math.tanh(s) for s in buf])


def gen_arena_music() -> None:
    """Driving chiptune loop, ~8s at 120 BPM."""
    beat = 0.5
    bar = beat * 4.0
    buf = [0.0] * int(bar * len(PROGRESSION) * SR)
    for b, (root, chord) in enumerate(PROGRESSION):
        t0 = b * bar
        # bass: eighth-note square, alternating octave
        for k in range(8):
            f = root if k % 2 == 0 else root * 2.0
            add_at(buf, note(0.20, f, square, 0.11, decay=6.0), t0 + k * beat / 2.0)
        # lead: sixteenth-note triangle arpeggio
        arp = [chord[0] * 2, chord[1] * 2, chord[2] * 2, chord[1] * 4]
        for k in range(16):
            add_at(buf, note(0.10, arp[k % 4], triangle, 0.07, decay=8.0),
                   t0 + k * beat / 4.0)
        # hats: noise ticks on offbeats
        for k in range(4):
            add_at(buf, noise(0.03, 0.045, decay=20.0), t0 + (k + 0.5) * beat)
    write_wav("arena", [math.tanh(s) for s in buf])


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    print("Generating SFX:")
    gen_sfx()
    print("Generating music:")
    gen_menu_music()
    gen_arena_music()
    print("Done -> assets/sounds/")
