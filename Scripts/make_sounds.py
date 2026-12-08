"""Synthesizes the five original interface sounds (plan 6.4). No samples are used.

Run: python3 Scripts/make_sounds.py
"""
import math
import random
import struct
import wave
from pathlib import Path

RATE = 44_100
OUT = Path(__file__).resolve().parent.parent / "Packages/GarageMotion/Sources/GarageMotion/Resources"


def render(name, seconds, voice):
    random.seed(name)  # same bytes on every run
    frames = bytearray()
    count = int(RATE * seconds)
    for n in range(count):
        t = n / RATE
        fade = min(1.0, (count - n) / (RATE * 0.005))  # no click at the end
        sample = max(-1.0, min(1.0, voice(t) * fade))
        frames += struct.pack("<h", int(sample * 32767))
    with wave.open(str(OUT / f"{name}.wav"), "wb") as out:
        out.setnchannels(1)
        out.setsampwidth(2)
        out.setframerate(RATE)
        out.writeframes(bytes(frames))


def tone(t, hz):
    return math.sin(2 * math.pi * hz * t)


def noise():
    return random.uniform(-1, 1)


# Peak levels stay low so the sounds sit below system alerts.
render("tick", 0.030, lambda t: 0.18 * math.exp(-t * 260) * (0.6 * noise() + 0.4 * tone(t, 3200)))
render("detent", 0.060, lambda t: 0.22 * math.exp(-t * 130) * (0.5 * noise() + 0.5 * tone(t, 1500)))
render("relight", 0.340, lambda t: 0.16 * math.sin(math.pi * t / 0.340) ** 2 * tone(t, 520 + 520 * t))
render("stamp", 0.220, lambda t: 0.30 * math.exp(-t * 28) * (tone(t, 110 - 120 * t) + 0.25 * noise() * math.exp(-t * 90)))
render("start", 0.380, lambda t: 0.13 * math.exp(-t * 7) * min(1, t / 0.02) * (tone(t, 440) + tone(t, 659.25)))
