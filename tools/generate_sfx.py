#!/usr/bin/env python3
"""Generates the sound effects for Robo Express (original, synthesized from
scratch: no samples, no third-party audio, so no licensing concerns).

Classic-cartoon sound design: layered oscillators, filtered noise, pitch
envelopes, bell partials and a small room reverb. Sounds heard many times
(steps, barks, steals) get several variants so they do not repeat exactly.

Usage: python3 tools/generate_sfx.py   (needs numpy and ffmpeg with libvorbis)
Output: assets/audio/sfx/<name>.ogg and <name>_<n>.ogg for variants.
"""
import os
import subprocess
import tempfile
import wave

import numpy as np

SR = 32000
OUT = os.path.join(os.path.dirname(__file__), "..", "assets", "audio", "sfx")
rng = np.random.default_rng(20261221)


# ------------------------------------------------------------------ helpers
def t_axis(dur):
    return np.arange(int(dur * SR)) / SR


def glide(f0, f1, dur, curve=1.0):
    """Frequency curve from f0 to f1 (exponential-ish when curve != 1)."""
    u = np.linspace(0, 1, int(dur * SR)) ** curve
    return f0 * (f1 / f0) ** u if f0 > 0 and f1 > 0 else f0 + (f1 - f0) * u


def osc(freq, wave="sine"):
    phase = np.cumsum(freq) / SR
    p = phase % 1.0
    if wave == "sine":
        return np.sin(2 * np.pi * phase)
    if wave == "tri":
        return 4 * np.abs(p - 0.5) - 1
    if wave == "square":
        return np.where(p < 0.5, 1.0, -1.0)
    if wave == "pulse":
        return np.where(p < 0.25, 1.0, -1.0)
    return 2 * p - 1  # saw


def noise(dur):
    return rng.uniform(-1, 1, int(dur * SR))


def lowpass(x, cutoff):
    """One-pole low-pass; cutoff may be a scalar or a per-sample array."""
    cutoff = np.broadcast_to(np.asarray(cutoff, dtype=float), x.shape)
    a = 1 - np.exp(-2 * np.pi * cutoff / SR)
    y = np.empty_like(x)
    acc = 0.0
    for i in range(len(x)):
        acc += a[i] * (x[i] - acc)
        y[i] = acc
    return y


def highpass(x, cutoff):
    return x - lowpass(x, cutoff)


def bandpass(x, lo, hi):
    return lowpass(highpass(x, lo), hi)


def env(dur, attack=0.005, decay=None, sustain=1.0, release=0.05, curve=1.0):
    n = int(dur * SR)
    e = np.ones(n) * sustain
    a = max(1, int(attack * SR))
    e[:a] = np.linspace(0, 1, a)
    if decay:
        d = min(n - a, int(decay * SR))
        e[a:a + d] = np.linspace(1, sustain, d)
    r = min(n, int(release * SR))
    if r > 0:
        e[n - r:] *= np.linspace(1, 0, r) ** curve
    return e


def perc(dur, k=8.0, attack=0.002):
    """Percussive exponential decay."""
    t = t_axis(dur)
    e = np.exp(-k * t)
    a = max(1, int(attack * SR))
    e[:a] *= np.linspace(0, 1, a)
    return fade_tail(e)


def fade_tail(x, ms=8):
    """Short fade at the end so a cut-off sound never clicks."""
    n = min(len(x), int(ms / 1000 * SR))
    x = x.copy()
    x[len(x) - n:] *= np.linspace(1, 0, n)
    return x


def bell(f, dur, k=4.0, partials=((1, 1.0), (2.0, 0.5), (3.01, 0.25), (4.2, 0.15), (5.4, 0.08))):
    t = t_axis(dur)
    out = np.zeros_like(t)
    for ratio, amp in partials:
        out += amp * np.sin(2 * np.pi * f * ratio * t) * np.exp(-k * ratio ** 0.7 * t)
    return fade_tail(out * perc(dur, 0.0, 0.002), 30)


def seq(*parts, gap=0.0):
    pieces = []
    for p in parts:
        pieces.append(fade_tail(p))
        if gap:
            pieces.append(np.zeros(int(gap * SR)))
    return np.concatenate(pieces)


def mix(*parts):
    n = max(len(p) for p in parts)
    out = np.zeros(n)
    for p in parts:
        out[:len(p)] += fade_tail(p)
    return out


def at(x, start, total):
    out = np.zeros(int(total * SR))
    s = int(start * SR)
    end = min(len(out), s + len(x))
    out[s:end] += fade_tail(x[:end - s])
    return out


def reverb(x, amount=0.18, room=0.05):
    """Small room: a few decaying echoes, low-passed."""
    tail = int(0.35 * SR)
    y = np.concatenate([x, np.zeros(tail)])
    wet = np.zeros_like(y)
    for i, d in enumerate([room, room * 1.7, room * 2.6, room * 3.9]):
        k = int(d * SR)
        wet[k:] += y[:len(y) - k] * (0.5 ** (i + 1))
    return y + amount * lowpass(wet, 3500)


def finish(x, peak=0.85):
    x = x - np.mean(x)
    fade = min(len(x), int(0.01 * SR))
    x[-fade:] *= np.linspace(1, 0, fade)
    m = np.max(np.abs(x)) or 1.0
    return np.tanh(x / m * 1.2) / np.tanh(1.2) * peak


def write(name, x):
    x = finish(x)
    pcm = (x * 32767).astype(np.int16)
    with tempfile.NamedTemporaryFile(suffix=".wav", delete=False) as f:
        tmp = f.name
    with wave.open(tmp, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(pcm.tobytes())
    out = os.path.join(OUT, name + ".ogg")
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", tmp, "-c:a", "libvorbis", "-q:a", "4", out], check=True)
    os.remove(tmp)
    print(f"{name}.ogg  {len(x) / SR:.2f}s")


# ------------------------------------------------------------------ sounds
def step(i):
    # Soft sneaker thud: low sine knock + short filtered noise scuff.
    d = 0.12
    f = 95 + i * 12
    knock = osc(glide(f * 1.6, f, d, 0.3)) * perc(d, 38)
    scuff = bandpass(noise(d), 300, 1800 + i * 300) * perc(d, 60) * 0.5
    return mix(knock, scuff)


def steal(i):
    # Quick "bling": two bright bell notes going up, slight variation.
    root = [1318.5, 1396.9, 1244.5][i]
    a = bell(root, 0.35, 9)
    b = bell(root * 1.5, 0.45, 7)
    swish = bandpass(noise(0.12), 2000, 7000) * perc(0.12, 30) * 0.25
    return reverb(mix(swish, at(a, 0.0, 0.5), at(b, 0.06, 0.5)), 0.15)


def full():
    # Dull cartoon "bonk": low square through a closing filter.
    d = 0.3
    x = lowpass(osc(glide(220, 140, d), "square"), glide(1800, 300, d)) * perc(d, 9)
    return mix(x, osc(glide(110, 70, d)) * perc(d, 12) * 0.6)


def alert():
    # The "!" sting: brassy stab (detuned saws, filter opening) + cymbal hiss.
    d = 0.5
    f = 466.2
    brass = sum(osc(np.full(int(d * SR), f * r * det), "saw") for r in (1, 1.5, 2) for det in (0.995, 1.005))
    brass = lowpass(brass, glide(600, 4200, d, 0.25)) * env(d, 0.01, 0.12, 0.35, 0.25) * 0.4
    hit = bandpass(noise(d), 4000, 11000) * perc(d, 7) * 0.35
    bump = osc(glide(150, 60, 0.2)) * perc(0.2, 20)
    return reverb(mix(brass, hit, bump), 0.2)


def suspicious():
    # "Hmm?": a curious whistle that bends up, with vibrato.
    d = 0.45
    t = t_axis(d)
    f = glide(520, 860, d, 2.2) * (1 + 0.025 * np.sin(2 * np.pi * 7 * t))
    return reverb(osc(f) * env(d, 0.03, None, 1, 0.12) * 0.8 + osc(f * 2) * 0.1 * env(d, 0.03), 0.15)


def caught():
    # Slide whistle down + boing + thud.
    d1 = 0.55
    t = t_axis(d1)
    slide = osc(glide(1400, 220, d1, 0.8) * (1 + 0.01 * np.sin(2 * np.pi * 9 * t)))
    slide *= env(d1, 0.01, None, 1, 0.08)
    d2 = 0.45
    t2 = t_axis(d2)
    boing = osc(180 + 90 * np.sin(2 * np.pi * 14 * t2) * np.exp(-6 * t2)) * perc(d2, 6)
    thud = osc(glide(120, 45, 0.25)) * perc(0.25, 14)
    return reverb(seq(slide * 0.6, mix(boing * 0.8, thud)), 0.15)


def win():
    # Victory jingle: arpeggio of bells over a bass, ending on a chord.
    notes = [523.3, 659.3, 784.0, 1046.5]
    total = 1.6
    out = np.zeros(int(total * SR))
    for i, f in enumerate(notes):
        out += at(bell(f, 0.6, 5), i * 0.1, total)
        out += at(osc(np.full(int(0.12 * SR), f), "pulse") * perc(0.12, 18) * 0.25, i * 0.1, total)
    for f in (523.3, 659.3, 784.0, 1046.5, 1318.5):
        out += at(bell(f, 1.1, 2.5) * 0.6, 0.45, total)
    out += at(osc(np.full(int(1.0 * SR), 130.8), "tri") * env(1.0, 0.01, 0.2, 0.5, 0.4) * 0.5, 0.45, total)
    sparkle = bandpass(noise(1.0), 6000, 12000) * perc(1.0, 4) * 0.12
    out += at(sparkle, 0.45, total)
    return reverb(out, 0.25)


def lose():
    # Sad trombone: "wah wah wah waaah" with a plunger wobble.
    out = []
    for f0, f1, d in ((392, 370, 0.32), (370, 349, 0.32), (349, 330, 0.32), (330, 247, 1.1)):
        t = t_axis(d)
        wob = 1 + (0.03 * np.sin(2 * np.pi * 6 * t) if d > 1 else 0)
        f = glide(f0, f1, d) * wob
        tone = osc(f, "saw") * 0.6 + osc(f * 2, "saw") * 0.2
        cutoff = 500 + 1500 * np.abs(np.sin(np.pi * np.linspace(0, 1, len(t)) * (3 if d > 1 else 1)))
        out.append(lowpass(tone, cutoff) * env(d, 0.03, None, 1, 0.1 if d < 1 else 0.5))
    return reverb(seq(*out, gap=0.04), 0.2)


def warn():
    # Clock tick-tock for the last seconds.
    d = 0.09
    tick = bandpass(noise(d), 2500, 6000) * perc(d, 70) + osc(np.full(int(d * SR), 1800)) * perc(d, 80) * 0.5
    return tick


def click():
    # UI pop: sine blip with a quick pitch drop.
    d = 0.07
    return osc(glide(1300, 700, d, 0.5)) * perc(d, 45) + bandpass(noise(d), 3000, 8000) * perc(d, 120) * 0.2


def drop():
    # Thud + small clink of loot hitting the floor.
    d = 0.3
    thud = osc(glide(160, 70, d, 0.4)) * perc(d, 18)
    clink = bell(2093, 0.25, 14) * 0.35
    return reverb(mix(thud, at(clink, 0.03, d)), 0.12)


def door():
    # Wooden creak (FM rasp) and a soft latch click.
    d = 0.32
    t = t_axis(d)
    f = 260 + 60 * np.sin(2 * np.pi * 3 * t)
    creak = osc(f + 90 * osc(f * 1.5, "saw"), "saw")
    creak = bandpass(creak, 400, 2500) * env(d, 0.03, None, 0.8, 0.12) * (0.6 + 0.4 * (rng.uniform(0, 1, len(t)) > 0.3))
    latch = bandpass(noise(0.05), 1500, 5000) * perc(0.05, 90)
    return reverb(seq(creak * 0.7, latch), 0.12)


def hide():
    # Clothes rustle as the thief slips into or out of a hiding spot.
    d = 0.32
    swish = bandpass(noise(d), 800, glide(5000, 1500, d)) * np.sin(np.linspace(0, np.pi, int(d * SR))) ** 1.5
    thump = osc(glide(140, 80, 0.12)) * perc(0.12, 25) * 0.5
    return mix(swish, at(thump, 0.2, d))


def bark(size, i):
    # Formant-ish bark: buzzy source with a pitch flick, through a band-pass
    # that opens and closes like a mouth; terrier high, doberman deep, basset
    # a lazy low "wuff".
    base = {"small": 620, "big": 240, "low": 300}[size] * (1 + 0.06 * (i - 1))
    d = {"small": 0.13, "big": 0.22, "low": 0.26}[size]
    def woof(scale=1.0):
        t = t_axis(d)
        f = base * scale * (1 + 0.6 * np.exp(-25 * t)) * (1 - 0.25 * t / d)
        src = osc(f, "saw") * 0.7 + noise(d) * 0.35
        lo = {"small": 600, "big": 250, "low": 250}[size]
        hi = glide(base * 7, base * 3, d)
        return bandpass(src, lo, hi) * env(d, 0.006, 0.05, 0.6, d * 0.5, 2)
    if size == "small":
        x = seq(woof(), woof(1.08), gap=0.06)
    elif size == "big":
        x = seq(woof(), woof(0.95), gap=0.09)
    else:
        x = woof(0.9)
    return reverb(x, 0.2, 0.04)


def growl():
    # Pinned: deep growl rattle + struggle.
    d = 0.7
    t = t_axis(d)
    rattle = 0.5 + 0.5 * np.sign(np.sin(2 * np.pi * 28 * t))
    src = (osc(glide(110, 95, d), "saw") + noise(d) * 0.5) * rattle
    g = bandpass(src, 80, 900) * env(d, 0.03, None, 1, 0.2)
    return reverb(mix(g, at(bark("big", 1) * 0.7, 0.35, 1.0)), 0.15)


def siren():
    # Alarm whoop: two rising sweeps of a bright pulse with a little grit.
    d = 0.45
    sweep = lambda: lowpass(osc(glide(650, 1250, d, 0.7), "pulse"), 5000) * env(d, 0.01, None, 1, 0.05)
    return reverb(seq(sweep(), sweep()) * 0.8, 0.15)


def phone():
    # Old telephone bell: 440+480 Hz ring hammered at 20 Hz.
    d = 0.9
    t = t_axis(d)
    tone = osc(np.full(len(t), 440.0)) + osc(np.full(len(t), 480.0)) + 0.4 * osc(np.full(len(t), 1320.0))
    ham = 0.55 + 0.45 * np.sign(np.sin(2 * np.pi * 20 * t))
    return reverb(seq(tone * ham * env(d, 0.01, None, 1, 0.05), np.zeros(int(0.15 * SR))), 0.15)


def doorbell():
    # Ding-dong.
    return reverb(seq(bell(659.3, 0.45, 2.5), bell(523.3, 1.0, 2.0)), 0.25)


def alarm_clock():
    # Twin-bell alarm clock: fast hammered metallic ringing in bursts.
    d = 0.32
    t = t_axis(d)
    tone = bell(2400, d, 1.0, ((1, 1.0), (2.76, 0.5), (5.4, 0.25)))
    ham = 0.5 + 0.5 * np.sign(np.sin(2 * np.pi * 24 * t))
    burst = tone * ham * env(d, 0.005, None, 1, 0.04)
    return reverb(seq(burst, burst, gap=0.08), 0.15)


def power_down():
    # Electrical hum dying down + click of the breaker.
    d = 0.8
    hum = (osc(glide(120, 25, d, 0.6), "saw") * 0.6 + osc(glide(600, 60, d, 0.6)) * 0.4)
    hum = lowpass(hum, glide(3000, 200, d)) * env(d, 0.005, None, 1, 0.3)
    clack = bandpass(noise(0.05), 800, 4000) * perc(0.05, 60)
    return reverb(seq(clack, hum), 0.2)


def camera():
    # Servo whirr with a short electronic chirp when it spots movement.
    d = 0.18
    chirp = osc(glide(1800, 2600, 0.06)) * perc(0.06, 30)
    whirr = bandpass(osc(np.full(int(d * SR), 180.0), "square") + noise(d) * 0.3, 600, 3000) * env(d, 0.02, None, 0.6, 0.06) * 0.4
    return seq(chirp, whirr)


def main():
    os.makedirs(OUT, exist_ok=True)
    for i in range(3):
        write(f"step_{i + 1}", step(i))
        write(f"steal_{i + 1}", steal(i))
        write(f"bark_{i + 1}", bark("small", i))
        write(f"bark_big_{i + 1}", bark("big", i))
        write(f"bark_low_{i + 1}", bark("low", i))
    for name, fn in (("full", full), ("alert", alert), ("suspicious", suspicious), ("caught", caught),
                     ("win", win), ("lose", lose), ("warn", warn), ("click", click), ("drop", drop),
                     ("door", door), ("hide", hide), ("pinned", growl), ("siren", siren), ("phone", phone),
                     ("doorbell", doorbell), ("alarm_clock", alarm_clock), ("power_down", power_down),
                     ("camera", camera)):
        write(name, fn())


if __name__ == "__main__":
    main()
