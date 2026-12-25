#!/usr/bin/env python3
"""Generate crisp original synthesized WAV sound effects for ACID & NITROGEN."""
import math
import random
import struct
import wave
from pathlib import Path

OUT_DIR = Path("AcidAndNitrogen/Resources/Sounds")
OUT_DIR.mkdir(parents=True, exist_ok=True)
SR = 44100


def write_wav(name: str, samples: list[float]) -> None:
    path = OUT_DIR / f"{name}.wav"
    with wave.open(str(path), "w") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(SR)
        clipped = [max(-0.98, min(0.98, s)) for s in samples]
        data = struct.pack("<" + "h" * len(clipped), *[int(s * 32767) for s in clipped])
        wf.writeframes(data)
    print(f"Generated {path.name} ({len(samples) / SR:.2f}s)")


def env_ad(t: float, dur: float, attack: float = 0.008) -> float:
    if t < attack:
        return t / max(attack, 1e-5)
    rem = (dur - t) / max(dur - attack, 1e-5)
    return max(0.0, rem) ** 1.6


def make_jump() -> list[float]:
    dur = 0.16
    n = int(SR * dur)
    out = []
    phase = 0.0
    for i in range(n):
        t = i / SR
        freq = 220.0 + 440.0 * (t / dur) ** 0.7
        phase += 2 * math.pi * freq / SR
        s = math.sin(phase) * 0.55 + math.sin(phase * 2) * 0.12
        out.append(s * env_ad(t, dur, 0.005) * 0.45)
    return out


def make_land() -> list[float]:
    dur = 0.09
    n = int(SR * dur)
    rng = random.Random(42)
    out = []
    for i in range(n):
        t = i / SR
        thud = math.sin(2 * math.pi * (110.0 - 60.0 * t / dur) * t)
        noise = (rng.random() * 2 - 1) * 0.25
        out.append((thud * 0.7 + noise) * env_ad(t, dur, 0.003) * 0.35)
    return out


def make_acid() -> list[float]:
    dur = 0.36
    n = int(SR * dur)
    rng = random.Random(7)
    out = []
    for i in range(n):
        t = i / SR
        fizz = (rng.random() * 2 - 1) * 0.35
        bubble = math.sin(2 * math.pi * (280 + 180 * math.sin(t * 28)) * t) * 0.4
        out.append((fizz + bubble) * env_ad(t, dur, 0.015) * 0.45)
    return out


def make_freeze() -> list[float]:
    dur = 0.38
    n = int(SR * dur)
    out = []
    freqs = [1046.5, 1318.5, 1567.98, 2093.0]
    for i in range(n):
        t = i / SR
        val = 0.0
        for idx, f in enumerate(freqs):
            delay = idx * 0.045
            if t >= delay:
                lt = t - delay
                val += math.sin(2 * math.pi * f * lt) * math.exp(-lt * 10.0) * 0.3
        out.append(val * 0.6)
    return out


def make_switch() -> list[float]:
    dur = 0.14
    n = int(SR * dur)
    out = []
    for i in range(n):
        t = i / SR
        f = 520.0 if t < 0.06 else 780.0
        out.append(math.sin(2 * math.pi * f * t) * env_ad(t, dur, 0.004) * 0.4)
    return out


def make_crystal() -> list[float]:
    dur = 0.42
    n = int(SR * dur)
    out = []
    notes = [659.25, 880.0, 1174.66, 1567.98]
    for i in range(n):
        t = i / SR
        s = 0.0
        for k, f in enumerate(notes):
            d = k * 0.055
            if t >= d:
                lt = t - d
                s += (math.sin(2 * math.pi * f * lt) + 0.3 * math.sin(4 * math.pi * f * lt)) * math.exp(-lt * 8.5)
        out.append(s * 0.25)
    return out


def make_secret() -> list[float]:
    dur = 0.72
    n = int(SR * dur)
    out = []
    chord = [523.25, 659.25, 783.99, 1046.5, 1318.5]
    for i in range(n):
        t = i / SR
        s = 0.0
        for k, f in enumerate(chord):
            d = k * 0.08
            if t >= d:
                lt = t - d
                s += math.sin(2 * math.pi * f * lt) * math.exp(-lt * 4.0)
        out.append(s * 0.22)
    return out


def make_portal() -> list[float]:
    dur = 0.85
    n = int(SR * dur)
    out = []
    notes = [392.0, 523.25, 659.25, 783.99, 1046.5]
    for i in range(n):
        t = i / SR
        s = 0.0
        for k, f in enumerate(notes):
            d = k * 0.09
            if t >= d:
                lt = t - d
                s += (math.sin(2 * math.pi * f * lt) + 0.25 * math.sin(2 * math.pi * (f * 1.5) * lt)) * math.exp(-lt * 3.2)
        out.append(s * 0.22)
    return out


def make_hurt() -> list[float]:
    dur = 0.30
    n = int(SR * dur)
    out = []
    phase = 0.0
    for i in range(n):
        t = i / SR
        f = 240.0 * math.exp(-t * 4.5) + 60.0
        phase += 2 * math.pi * f / SR
        s = math.sin(phase) * 0.7 + math.sin(phase * 3) * 0.2
        out.append(s * env_ad(t, dur, 0.004) * 0.5)
    return out


def make_click() -> list[float]:
    dur = 0.055
    n = int(SR * dur)
    out = []
    for i in range(n):
        t = i / SR
        s = math.sin(2 * math.pi * 880.0 * t)
        out.append(s * env_ad(t, dur, 0.002) * 0.28)
    return out


def make_hero_switch() -> list[float]:
    dur = 0.12
    n = int(SR * dur)
    out = []
    for i in range(n):
        t = i / SR
        f = 420.0 + 300.0 * (t / dur)
        out.append(math.sin(2 * math.pi * f * t) * env_ad(t, dur, 0.004) * 0.28)
    return out


if __name__ == "__main__":
    write_wav("jump", make_jump())
    write_wav("land", make_land())
    write_wav("acid", make_acid())
    write_wav("freeze", make_freeze())
    write_wav("switch", make_switch())
    write_wav("crystal", make_crystal())
    write_wav("secret", make_secret())
    write_wav("portal", make_portal())
    write_wav("hurt", make_hurt())
    write_wav("click", make_click())
    write_wav("hero_switch", make_hero_switch())
