"""Korum Wasted - the voices of the quips

Says every line of the addon's lists (Locales.lua, KW.QUIP_LINES) in the voice of each "body" (a race and a sex of WoW
Forever), into Voices/<lang>/<body>/<moment>_<n>.ogg, n being the line's place in its list. Quips.lua plays them.

The lines are said with feeling by Chatterbox (Resemble AI, MIT licence), in the voice of the body's reference
(arquivo/chatterbox/refs/<body>_<lang>.wav, made once with Kokoro; nobody's voice is copied); then the race's touch of
ferramentas/vozes_corpos.py goes on top (pedalboard). Chatterbox lives in its own environment:

    cd arquivo/chatterbox
    python -m venv venv
    venv/Scripts/pip install chatterbox-tts pedalboard soundfile
    venv/Scripts/pip install --force-reinstall --no-deps torch==2.6.0 torchaudio==2.6.0 --index-url https://download.pytorch.org/whl/cu124

    arquivo/chatterbox/venv/Scripts/python ferramentas/gerar_vozes.py            every body (what is done is kept)
    arquivo/chatterbox/venv/Scripts/python ferramentas/gerar_vozes.py orc-male   only those bodies
    ... --de-novo                                                                 say them all again
    ... --calmo                                                                   less feeling, closer to the text (for the
                                                                                  few lines that keep babbling)

The lines go to arquivo/chatterbox/Voices first (the process sometimes falls on Windows: run it again and it goes on from
where it stopped); when every body is done they replace Voices/. Lines with "%s" (the zone's name) have no voice.
"""
import os
import re
import shutil
import sys
import numpy as np
import soundfile as sf

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, "ferramentas"))
import vozes_corpos as vc  # noqa: E402
from pedalboard import Pedalboard  # noqa: E402

CB = os.path.join(ROOT, "arquivo", "chatterbox")
REFS = os.path.join(CB, "refs")
WORK = os.path.join(CB, "Voices")
LANGS = {"enUS": ("en-us", "en"), "ptBR": ("pt-br", "pt")}

# how much feeling each moment gets (times MORE); the owner chose the "mais" level (29/11)
FEEL = {"lowhp": 1.0, "deaths": 0.8, "partydeath": 0.8, "wipe": 0.8, "revive": 1.0, "breath": 0.9, "fall": 1.2,
        "loot": 1.1, "spend": 0.9, "bagsfull": 0.7, "login": 0.9, "dungeon": 1.2, "highzone": 0.7, "hearth": 0.7,
        "mount": 1.1, "afk": 0.6,
        "rest": 0.6, "gather": 0.9, "random": 0.9,
        "buff": 1.2, "potion": 1.0, "profup": 1.1, "lowmana": 1.0, "bank": 0.9, "vendor": 0.9, "city": 1.1, "inn": 1.1,
        "drunk": 1.3, "sober": 0.6,
        "mycrit": 1.4, "mymiss": 1.0, "foeblock": 1.2, "foemiss": 1.1, "myblock": 1.1, "foecrit": 1.4}
# the drunk lines are played slower (and a touch lower): dragged, but still clear
SLOW = {"drunk": 0.85}
MORE, CFG, TEMP = 1.6, 0.15, 0.9

# how a line is said, when the written one would be read wrong or flat
SAY = {
    "enUS": {"+1000 aura.": "Plus one thousand aura!", "-1000 aura.": "Minus one thousand aura.",
             "Brb, touching grass.": "Be right back, touching grass.", "GG, go next.": "G G, go next.",
             "6 7.": "Six... seven!", "Ight, imma head out.": "Aight, I'mma head out.", "NPC mode on.": "N P C mode on.",
             "This is fine.": "This is fine...", "Leeroy Jenkins!": "LEEROY JENKINS!!!", "F.": "Press F.",
             "Get rekt.": "Get wrecked!", "Air ball.": "Air... ball."},
    "ptBR": {"+1000 de aura.": "Mais mil de aura!", "-1000 de aura.": "Menos mil de aura.", "GG, próxima.": "Gê gê, próxima.",
             "6 7.": "Seis... sete!", "F.": "Éfe.", "Modo NPC.": "Modo ene pê cê.", "Leeroy Jenkins!": "LÍROI DJÉNKINS!!!",
             "Kachow!": "Catchau!", "Tá tudo bem.": "Tá tudo bem...",
             # open vowels the voice reads closed (verbs read as nouns): said with the accent
             "Aposto que o Ragnaros nunca tira folga.": "Apósto que o Ragnaros nunca tira folga.",
             "Amanhã eu paro de beber. E começo a dieta.": "Amanhã eu paro de beber. E comésso a dieta.",
             "Pera, eu sou da Aliança ou da Horda?": "Péra, eu sou da Aliança ou da Horda?",
             "Acorda, Pedrinho!": "Acórda, Pedrinho!",
             "Desce redondo.": "Déssi redondo.",
             "Desce mais uma, taberneiro!": "Déssi mais uma, taberneiro!",
             "Trabalhe enquanto eles dormem.": "Trabalhe enquanto eles dórmem.",
             "Ah, para né.": "Ah, pára, né.",
             "Ele tá de hack.": "Ele tá de réqui.", "O lag, foi o lag!": "O légui, foi o légui!",
             "Matrix.": "Méitrix.", "CRITOU!": "Critôu!"},
}


def quip_lines():
    """{"enUS": {moment: [line, ...]}, "ptBR": {...}} from Locales.lua"""
    src = open(os.path.join(ROOT, "Locales.lua"), encoding="utf-8").read()
    out = {}
    for lang in LANGS:
        block = re.search(r"KW\.QUIP_LINES\." + lang + r" = \{\n(.*?)\n\}", src, re.S).group(1)
        out[lang] = {m.group(1): re.findall(r'"((?:[^"\\]|\\.)*)"', m.group(2))
                     for m in re.finditer(r"^\s+(\w+) = \{(.*)\},\s*$", block, re.M)}
    return out


def trim(audio, sr, floor=0.02, pad=0.08):
    """the silence before and after the line away (a little kept)"""
    loud = np.where(np.abs(audio) > floor * (float(np.max(np.abs(audio))) or 1.0))[0]
    if len(loud) == 0:
        return audio
    a, b = max(0, loud[0] - int(sr * pad)), min(len(audio), loud[-1] + int(sr * pad))
    return audio[a:b]


def main(args):
    from chatterbox.mtl_tts import ChatterboxMultilingualTTS
    again = "--de-novo" in args
    more, cfg_base = (1.0, 0.5) if "--calmo" in args else (MORE, CFG)
    bodies = [a for a in args if a in vc.BODIES] or list(vc.BODIES)
    lines = quip_lines()
    model = ChatterboxMultilingualTTS.from_pretrained(device="cuda")
    for body in bodies:
        board = Pedalboard([fx for fx in vc.BODIES[body]["fx"] if type(fx).__name__ != "Compressor"])
        made = 0
        for lang, (ref_lang, code) in LANGS.items():
            ref = os.path.join(REFS, f"{body}_{ref_lang}.wav")
            folder = os.path.join(WORK, lang, body)
            os.makedirs(folder, exist_ok=True)
            for moment, texts in lines[lang].items():
                for n, text in enumerate(texts, 1):
                    path = os.path.join(folder, f"{moment}_{n}.ogg")
                    if "%s" in text or (os.path.exists(path) and not again):
                        continue
                    said = SAY[lang].get(text, text)
                    feel = min(2.0, FEEL.get(moment, 1.0) * more)
                    wav = None
                    # a very short line can break the model (an empty alignment): then it is said a little longer, calmer
                    for attempt, (words, ex, cfg) in enumerate([(said, feel, cfg_base), (said + "..", feel, max(0.3, cfg_base)),
                                                                (said.rstrip(".!") + ("... né." if lang == "ptBR" else "... yeah."), 0.8, 0.5)]):
                        try:
                            wav = model.generate(words, language_id=code, audio_prompt_path=ref, exaggeration=ex,
                                                 cfg_weight=cfg, temperature=TEMP)
                            break
                        except (IndexError, RuntimeError) as err:
                            print("  falhou", body, lang, moment, n, attempt, err, flush=True)
                    if wav is None:
                        continue
                    audio = trim(wav.squeeze().cpu().numpy().astype(np.float32), model.sr)[: model.sr * 8]
                    if moment in SLOW:
                        from pedalboard import time_stretch
                        audio = time_stretch(audio[None, :], model.sr, stretch_factor=SLOW[moment],
                                             pitch_shift_in_semitones=-0.7)[0].astype(np.float32)
                    audio = board(audio, model.sr)
                    audio *= 0.9 / (float(np.max(np.abs(audio))) or 1.0)
                    sf.write(path, audio, model.sr, format="OGG", subtype="VORBIS")
                    made += 1
        print(body, made, flush=True)
    # every body done: they take the place of the old ones
    wanted = sum(1 for lang in LANGS for texts in lines[lang].values() for t in texts if "%s" not in t) * len(vc.BODIES)
    have = sum(len(fs) for _, _, fs in os.walk(WORK))
    print("feitas", have, "de", wanted, flush=True)
    if have >= wanted:
        target = os.path.join(ROOT, "Voices")
        shutil.rmtree(target, ignore_errors=True)
        shutil.copytree(WORK, target)
        print("Voices/ trocada", flush=True)


if __name__ == "__main__":
    main(sys.argv[1:])
