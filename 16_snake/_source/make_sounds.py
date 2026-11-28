"""Generates the two short sound effects used by Snake (run with: python3 make_sounds.py).
A sound is just a list of numbers (samples); here we build simple 'blip' tones with a fade-out."""
import math, struct, wave

RATE = 44100

def tone(path, start_freq, end_freq, seconds, volume=0.5):
    frames = []
    count = int(RATE * seconds)
    phase = 0.0
    for i in range(count):
        t = i / count                                   # 0 -> 1 along the sound
        freq = start_freq + (end_freq - start_freq) * t  # slide the pitch
        phase += 2 * math.pi * freq / RATE
        wave_value = 1.0 if math.sin(phase) > 0 else -1.0  # square wave = retro sound
        envelope = (1.0 - t) ** 2                       # fade out
        frames.append(struct.pack("<h", int(wave_value * envelope * volume * 12000)))
    with wave.open(path, "wb") as f:
        f.setnchannels(1); f.setsampwidth(2); f.setframerate(RATE)
        f.writeframes(b"".join(frames))

tone("../assets/sounds/eat.wav", 520, 1040, 0.09)
tone("../assets/sounds/death.wav", 330, 70, 0.45)
print("sounds ok")
