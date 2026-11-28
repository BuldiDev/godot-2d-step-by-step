"""Generates two small sound effects of the Space Shooter (pure Python, no extra modules).
The third sound, hit.ogg, comes from the Kenney Interface Sounds pack (error_006.ogg, CC0).
Run from this folder:  python3 make_sounds.py"""
import math, random, struct, wave

RATE = 22050
OUT = "../assets/sounds/"

def save(name, samples):
    with wave.open(OUT + name, "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(RATE)
        w.writeframes(b"".join(struct.pack("<h", int(max(-1, min(1, s)) * 32000)) for s in samples))

def shoot():
    # A quick "pew": a square wave sliding from high to low pitch.
    n = int(RATE * 0.12); out = []; phase = 0.0
    for i in range(n):
        t = i / n
        freq = 1400 - 900 * t
        phase += freq / RATE
        square = 1.0 if (phase % 1.0) < 0.5 else -1.0
        out.append(square * 0.35 * (1 - t) ** 2)
    return out

def explosion():
    # Filtered noise that fades out: a soft "boom".
    random.seed(3); n = int(RATE * 0.5); out = []; last = 0.0
    for i in range(n):
        t = i / n
        last += (random.uniform(-1, 1) - last) * (0.35 - 0.3 * t)  # low-pass gets darker over time
        out.append(last * 1.6 * (1 - t) ** 2)
    return out

save("shoot.wav", shoot())
save("explosion.wav", explosion())
print("sounds ok")
