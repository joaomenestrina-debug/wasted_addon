"""Korum Wasted - the bodies of the voices: a race and a sex of WoW Forever, each with the race's touch.

ref: the reference voice of the body (arquivo/chatterbox/refs/<body>_<lang>.wav, made once with Kokoro, which is no longer
used); speed and fx: how the line is played after it is said (pedalboard). Approved by the owner on 29/11.
"""
from pedalboard import (PitchShift, Distortion, Reverb, Chorus, LowpassFilter, HighpassFilter,  # noqa: F401
                        Compressor, Gain, Delay)

BODIES = {
    # --- approved ---
    "orc-male": {
        "speed": 0.92,
        "fx": [PitchShift(-4), Distortion(drive_db=9), LowpassFilter(5500), Compressor(-18, 4), Gain(-4)],
    },
    "gnome-female": {
        "speed": 1.12,
        "fx": [PitchShift(5), HighpassFilter(180), Compressor(-18, 3)],
    },
    "scourge-male": {
        "speed": 0.9,
        "fx": [PitchShift(-2), Distortion(drive_db=14), HighpassFilter(250), LowpassFilter(4500),
               Chorus(rate_hz=0.8, depth=0.35, mix=0.4), Reverb(room_size=0.55, wet_level=0.25, dry_level=0.85), Gain(-7)],
    },
    "nightelf-female": {
        "speed": 0.94,
        "fx": [PitchShift(-0.5), Delay(delay_seconds=0.09, feedback=0.15, mix=0.12),
               Reverb(room_size=0.7, wet_level=0.22, dry_level=0.9)],
    },
    # --- the others, in the same style ---
    "orc-female": {
        "speed": 0.95,
        "fx": [PitchShift(-2), Distortion(drive_db=6), LowpassFilter(6500), Compressor(-18, 3), Gain(-3)],
    },
    "gnome-male": {
        "speed": 1.14,
        "fx": [PitchShift(4), HighpassFilter(200), Compressor(-18, 3)],
    },
    "scourge-female": {
        "speed": 0.9,
        "fx": [PitchShift(-1.5), Distortion(drive_db=12), HighpassFilter(280), LowpassFilter(4800),
               Chorus(rate_hz=0.9, depth=0.35, mix=0.4), Reverb(room_size=0.55, wet_level=0.25, dry_level=0.85), Gain(-6)],
    },
    "nightelf-male": {
        "speed": 0.93,
        "fx": [PitchShift(-1), Delay(delay_seconds=0.09, feedback=0.15, mix=0.12),
               Reverb(room_size=0.7, wet_level=0.22, dry_level=0.9)],
    },
    "human-male": {
        "speed": 1.0,
        "fx": [Compressor(-18, 2)],
    },
    "human-female": {
        "speed": 1.0,
        "fx": [Compressor(-18, 2)],
    },
    "dwarf-male": {
        "speed": 1.04,
        "fx": [PitchShift(-2.5), Distortion(drive_db=5), LowpassFilter(6000), Compressor(-18, 4), Gain(-2)],
    },
    "dwarf-female": {
        "speed": 1.04,
        "fx": [PitchShift(-1), Distortion(drive_db=3), Compressor(-18, 3)],
    },
    "troll-male": {
        "speed": 0.94,
        "fx": [PitchShift(-1.5), Chorus(rate_hz=0.5, depth=0.2, mix=0.25), Reverb(room_size=0.4, wet_level=0.12, dry_level=0.95)],
    },
    "troll-female": {
        "speed": 0.95,
        "fx": [PitchShift(-1), Chorus(rate_hz=0.5, depth=0.2, mix=0.25), Reverb(room_size=0.4, wet_level=0.12, dry_level=0.95)],
    },
    "tauren-male": {
        "speed": 0.86,
        "fx": [PitchShift(-5), LowpassFilter(5000), Compressor(-18, 3), Reverb(room_size=0.5, wet_level=0.12, dry_level=0.95)],
    },
    "tauren-female": {
        "speed": 0.9,
        "fx": [PitchShift(-3), LowpassFilter(6000), Compressor(-18, 3), Reverb(room_size=0.5, wet_level=0.12, dry_level=0.95)],
    },
}
