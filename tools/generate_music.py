#!/usr/bin/env python3
"""Generates the three dynamic-music layers for Robo Express (original
compositions, synthesized from scratch: no samples, no third-party audio).

All layers share tempo, key and length so they can play in sync and be
crossfaded: stealth (sigilo), suspicion (sospecha) and chase (persecución).

Usage: python3 tools/generate_music.py   (needs numpy and ffmpeg with libvorbis)
Output: assets/audio/music_{stealth,suspicion,chase}.ogg
"""
import os
import subprocess
import tempfile
import wave

import numpy as np

SR = 32000
BPM = 120
BEAT = 60 / BPM
BARS = 8
LENGTH = BARS * 4 * BEAT  # 16 s
N = int(LENGTH * SR)
OUT = os.path.join(os.path.dirname(__file__), "..", "assets", "audio")

# D minor progression, 2 bars each: Dm | Bb | Gm | A
CHORDS = [
    [50, 53, 57],  # Dm  (D3 F3 A3)
    [46, 50, 53],  # Bb
    [43, 46, 50],  # Gm
    [45, 49, 52],  # A   (with C#: harmonic minor)
]


def hz(midi):
    return 440.0 * 2 ** ((midi - 69) / 12)


def env(n, attack=0.005, release=0.08, sustain=1.0):
    t = np.arange(n) / SR
    a = np.clip(t / max(attack, 1e-4), 0, 1)
    r = np.clip((n / SR - t) / max(release, 1e-4), 0, 1)
    return a * r * sustain


def tone(midi, dur, wave_type="square", vol=0.2, attack=0.005, release=0.08, decay=0.0):
    n = int(dur * SR)
    t = np.arange(n) / SR
    ph = (hz(midi) * t) % 1.0
    if wave_type == "square":
        s = np.where(ph < 0.5, 1.0, -1.0)
    elif wave_type == "pulse":
        s = np.where(ph < 0.25, 1.0, -1.0)
    elif wave_type == "triangle":
        s = 4 * np.abs(ph - 0.5) - 1
    elif wave_type == "saw":
        s = 2 * ph - 1
    else:
        s = np.sin(2 * np.pi * ph)
    e = env(n, attack, release)
    if decay > 0:
        e *= np.exp(-t / decay)
    return s * e * vol


def noise(dur, vol, decay):
    n = int(dur * SR)
    t = np.arange(n) / SR
    return np.random.default_rng(int(dur * 1e6)).uniform(-1, 1, n) * np.exp(-t / decay) * vol


def kick(vol=0.6):
    n = int(0.18 * SR)
    t = np.arange(n) / SR
    f = 120 * np.exp(-t * 25) + 45
    return np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-t * 18) * vol


def put(buf, at, sig):
    i = int(at * SR)
    j = min(N, i + len(sig))
    if i < N:
        buf[i:j] += sig[: j - i]


def chord_at(bar):
    return CHORDS[(bar // 2) % 4]


def stealth():
    b = np.zeros(N)
    # Sneaky melody (original), in eighths; None = rest. One phrase per 2 bars.
    phrases = [
        [62, None, 65, None, 64, 63, 62, None, None, 69, None, 68, 67, None, None, None],
        [62, None, 65, None, 64, 63, 62, None, 58, None, 57, None, 58, 60, 62, None],
        [67, None, 70, None, 69, 68, 67, None, None, 62, None, 63, 62, None, None, None],
        [61, None, 64, None, 67, None, 69, 70, 69, None, 67, None, 64, None, 61, None],
    ]
    for bar in range(BARS):
        root = chord_at(bar)[0]
        # Walking pizzicato bass on quarters.
        walk = [root - 12, root - 5, root - 12 + 2, root - 7]
        for q in range(4):
            put(b, (bar * 4 + q) * BEAT, tone(walk[q], 0.22, "triangle", 0.33, release=0.12, decay=0.12))
        # Soft brushed hi-hat on off-beats.
        for q in range(4):
            put(b, (bar * 4 + q + 0.5) * BEAT, noise(0.05, 0.05, 0.015))
        if bar % 2 == 0:
            phrase = phrases[(bar // 2) % 4]
            for k, note in enumerate(phrase):
                if note is not None:
                    put(b, (bar * 4 + k * 0.5) * BEAT, tone(note + 12, 0.2, "pulse", 0.09, release=0.1, decay=0.25))
    return b


def suspicion():
    b = np.zeros(N)
    for bar in range(BARS):
        ch = chord_at(bar)
        start = bar * 4 * BEAT
        # Low sustained drone with slow tremolo.
        d = tone(ch[0] - 12, 4 * BEAT, "saw", 0.12, attack=0.2, release=0.3)
        t = np.arange(len(d)) / SR
        put(b, start, d * (0.75 + 0.25 * np.sin(2 * np.pi * 6 * t)))
        # Tremolo "strings" on the chord's upper notes.
        for note in ch[1:]:
            s = tone(note + 12, 4 * BEAT, "triangle", 0.05, attack=0.3, release=0.3)
            put(b, start, s * (0.6 + 0.4 * np.sin(2 * np.pi * 9 * t)))
        # Ticking clock on eighths, accent on the beat.
        for k in range(8):
            put(b, start + k * 0.5 * BEAT, tone(96 if k % 2 == 0 else 91, 0.03, "square", 0.05, release=0.02))
        # Rising tension note every second bar.
        if bar % 2 == 1:
            put(b, start + 2 * BEAT, tone(ch[2] + 12, 2 * BEAT, "sine", 0.08, attack=0.4, release=0.2))
    return b


def chase():
    b = np.zeros(N)
    for bar in range(BARS):
        ch = chord_at(bar)
        start = bar * 4 * BEAT
        # Driving octave bass in eighths.
        for k in range(8):
            note = ch[0] - 12 + (12 if k % 2 else 0)
            put(b, start + k * 0.5 * BEAT, tone(note, 0.2, "square", 0.14, release=0.05, decay=0.15))
        # Drums: kick on beats, snare (noise) on 2 and 4, hats on 16ths.
        for q in range(4):
            put(b, start + q * BEAT, kick())
            if q % 2 == 1:
                put(b, start + q * BEAT, noise(0.15, 0.25, 0.05))
            for s in range(4):
                put(b, start + (q + s * 0.25) * BEAT, noise(0.03, 0.04, 0.008))
        # Comic arpeggio in sixteenths (up-down over the chord).
        arp = [ch[0], ch[1], ch[2], ch[0] + 12, ch[2], ch[1]]
        for s in range(16):
            put(b, start + s * 0.25 * BEAT, tone(arp[s % len(arp)] + 24, 0.11, "pulse", 0.06, release=0.04, decay=0.1))
        # Brass-like stabs on the off-beat of 1 and 3.
        for q in (0.5, 2.5):
            for note in ch:
                put(b, start + q * BEAT, tone(note + 12, 0.18, "saw", 0.05, release=0.08))
    return b


def write_ogg(name, sig):
    sig = sig / max(1e-6, np.max(np.abs(sig))) * 0.8
    pcm = (sig * 32767).astype(np.int16)
    os.makedirs(OUT, exist_ok=True)
    with tempfile.NamedTemporaryFile(suffix=".wav", delete=False) as tmp:
        path = tmp.name
    with wave.open(path, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(pcm.tobytes())
    out = os.path.join(OUT, f"music_{name}.ogg")
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", path, "-c:a", "libvorbis", "-q:a", "4", out], check=True)
    os.remove(path)
    print("wrote", os.path.normpath(out))


if __name__ == "__main__":
    write_ogg("stealth", stealth())
    write_ogg("suspicion", suspicion())
    write_ogg("chase", chase())
