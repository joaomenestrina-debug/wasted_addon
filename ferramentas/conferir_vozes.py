"""Korum Wasted - every voice checked

Goes through every line of the addon's lists (Locales.lua) and its file in each body (arquivo/chatterbox/Voices, the
ones that become Voices/), and tells what is wrong:

    falta      the line has no file
    sobra      a file with no line (a list got shorter)
    ilegivel   the file cannot be read
    curta      under a quarter of a second
    cortada    it reached the 8 seconds cap (the line was cut)
    longa      far longer than the line needs (the model goes on babbling after it)
    muda       nearly silent
    texto      what is heard is far from what is written (Whisper listens; the race's effects make it a little deaf,
               so these are looked at by ear before anything is done)

    arquivo/chatterbox/venv/Scripts/python ferramentas/conferir_vozes.py            check, write the report
    ... --refazer                                                                   and delete the bad ones, so that
                                                                                    gerar_vozes.py says them again
    ... --so=drunk,sober                                                            only those moments
    ... --aparar                                                                    first cut what is said after the
                                                                                    line (the model often says a piece of
                                                                                    it again, or babbles): the file is
                                                                                    kept when the line itself is right
The report goes to arquivo/chatterbox/conferencia.csv.
"""
import csv
import difflib
import os
import re
import sys
import unicodedata
import numpy as np
import soundfile as sf

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, "ferramentas"))
import gerar_vozes as gv  # noqa: E402
import vozes_corpos as vc  # noqa: E402

REPORT = os.path.join(gv.CB, "conferencia.csv")
CAP = 8.0
LIMIT = 0.55  # below this likeness the line is looked at


def plain(text):
    """only the letters and the spaces, lower case, no accents"""
    text = unicodedata.normalize("NFKD", text.lower())
    text = "".join(c for c in text if not unicodedata.combining(c))
    return re.sub(r"\s+", " ", re.sub(r"[^a-z0-9 ]", " ", text)).strip()


def likeness(a, b):
    a, b = plain(a), plain(b)
    if not a or not b:
        return 0.0
    return difflib.SequenceMatcher(None, a, b).ratio()


def cut_after(model, audio, sr, code, said):
    """the audio up to the end of the line (Whisper's word times); None when the line itself is not there"""
    import librosa
    wav16 = librosa.resample(audio, orig_sr=sr, target_sr=16000)
    out = model.transcribe(wav16, language=code, fp16=True, condition_on_previous_text=False, word_timestamps=True)
    words = [w for seg in out["segments"] for w in seg.get("words", [])]
    best, at, text = 0.0, None, ""
    for k, w in enumerate(words):
        text += w["word"]
        like = likeness(said, text)
        if like > best:
            best, at = like, k
    if at is None or best < 0.8:
        return None
    end = words[at]["end"] + 0.15
    if at + 1 < len(words):
        end = min(end, (words[at]["end"] + words[at + 1]["start"]) / 2 + 0.05)
    n = min(len(audio), int(end * sr))
    if n >= len(audio) - int(0.05 * sr):
        return None
    piece = audio[:n].copy()
    fade = min(len(piece), int(0.04 * sr))
    piece[-fade:] *= np.linspace(1.0, 0.0, fade, dtype=np.float32)
    return piece


def main(args):
    import librosa
    import whisper
    redo = "--refazer" in args
    trim = "--aparar" in args
    only = {m for a in args if a.startswith("--so=") for m in a[5:].split(",")}
    cut = 0
    lines = gv.quip_lines()
    model = whisper.load_model("medium", device="cuda")
    rows, bad = [], []
    for lang, (_, code) in gv.LANGS.items():
        for body in vc.BODIES:
            folder = os.path.join(gv.WORK, lang, body)
            wanted = set()
            for moment, texts in lines[lang].items():
                for n, text in enumerate(texts, 1):
                    if "%s" in text:
                        continue
                    name = f"{moment}_{n}.ogg"
                    wanted.add(name)
                    if only and moment not in only:
                        continue
                    path = os.path.join(folder, name)
                    said = gv.SAY[lang].get(text, text)
                    problem, heard, like, secs = "", "", 1.0, 0.0
                    if not os.path.exists(path):
                        problem = "falta"
                    else:
                        try:
                            audio, sr = sf.read(path, dtype="float32")
                        except Exception as err:  # noqa: BLE001
                            audio, problem, heard = None, "ilegivel", str(err)
                        if audio is not None:
                            if audio.ndim > 1:
                                audio = audio.mean(axis=1)
                            secs = len(audio) / sr
                            rms = float(np.sqrt(np.mean(audio ** 2))) if len(audio) else 0.0
                            if secs < 0.25:
                                problem = "curta"
                            elif secs >= CAP - 0.05:
                                problem = "cortada"
                            elif secs > (1.8 + 0.11 * len(said)) / gv.SLOW.get(moment, 1.0):
                                problem = "longa"
                            elif rms < 0.01:
                                problem = "muda"
                            else:
                                wav16 = librosa.resample(audio, orig_sr=sr, target_sr=16000)
                                heard = model.transcribe(wav16, language=code, fp16=True,
                                                         condition_on_previous_text=False)["text"].strip()
                                like = max(likeness(said, heard), likeness(text, heard))
                                extra = len(plain(heard)) > 1.3 * len(plain(said)) + 4
                                if (like < LIMIT or extra) and trim:
                                    piece = cut_after(model, audio, sr, code, said)
                                    if piece is not None:
                                        sf.write(path, piece, sr, format="OGG", subtype="VORBIS")
                                        cut += 1
                                        secs = len(piece) / sr
                                        heard = model.transcribe(librosa.resample(piece, orig_sr=sr, target_sr=16000),
                                                                 language=code, fp16=True,
                                                                 condition_on_previous_text=False)["text"].strip()
                                        like = max(likeness(said, heard), likeness(text, heard))
                                        extra = len(plain(heard)) > 1.3 * len(plain(said)) + 4
                                if like < LIMIT or extra:
                                    problem = "texto"
                    rows.append([lang, body, moment, n, text, heard, f"{like:.2f}", f"{secs:.2f}", problem])
                    if problem:
                        bad.append((path, problem))
            if os.path.isdir(folder) and not only:
                for name in os.listdir(folder):
                    if name.endswith(".ogg") and name not in wanted:
                        rows.append([lang, body, name, "", "", "", "", "", "sobra"])
                        bad.append((os.path.join(folder, name), "sobra"))
            print(lang, body, "conferido", flush=True)
    with open(REPORT, "w", newline="", encoding="utf-8-sig") as f:
        w = csv.writer(f, delimiter=";")
        w.writerow(["lingua", "corpo", "momento", "n", "escrito", "ouvido", "semelhanca", "segundos", "problema"])
        w.writerows(rows)
    count = {}
    for _, problem in bad:
        count[problem] = count.get(problem, 0) + 1
    print("conferidas", len(rows), "aparadas", cut, "problemas", count or "nenhum", flush=True)
    if redo:
        gone = 0
        for path, problem in bad:
            if problem != "falta" and os.path.exists(path):
                os.remove(path)
                gone += 1
        print("apagadas para refazer", gone, flush=True)


if __name__ == "__main__":
    main(sys.argv[1:])
