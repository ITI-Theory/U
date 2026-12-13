"""Composition as attractor traversal (ISS-176, Music and Arts; registered in commit 79bb1460 before any code).

Bach's four-part chorales from music21's corpus (public domain scores; music21 is BSD): each chorale's key by music21's
analysis, chordified, one chord a beat (the chord sounding at each whole quarter-note offset), named by its Roman
numeral in that key without inversion or added tones (romanNumeralAlone: V7 -> V); phrases between the soprano's
fermatas (the fermata beat closes its phrase), those of at least 6 beats. Energy E = -log of the figure's frequency over
the whole corpus. Per phrase: the mean energy of its first fifth, middle fifth (40-60%) and last fifth.

Writes TTLib/Books/MusicArts/Chorale.lean (judged in ChoraleJudge.lean). Moves data; decides nothing.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
import math
import warnings
from collections import Counter
from pathlib import Path

from music21 import corpus, expressions, roman

warnings.filterwarnings("ignore")
U = Path(__file__).resolve().parents[3]
OUT = U / "TTLib" / "Books" / "MusicArts" / "Chorale.lean"


def analyse(score):
    key = score.analyze("key")
    sop = score.parts[0].flatten().notes
    ends = sorted({float(n.offset) for n in sop if any(isinstance(e, expressions.Fermata) for e in n.expressions)})
    chords = score.chordify().flatten().getElementsByClass("Chord")
    total = int(score.highestTime)
    figures = []
    for t in range(total):
        c = chords.getElementAtOrBefore(t)
        if c is None:
            figures.append(None)
            continue
        try:
            figures.append(roman.romanNumeralFromChord(c, key).romanNumeralAlone)
        except Exception:
            figures.append(None)
    phrases, start = [], 0
    for e in ends:
        stop = int(math.floor(e)) + 1
        seg = [f for f in figures[start:stop] if f]
        if len(seg) >= 6:
            phrases.append(seg)
        start = stop
    last = next((f for f in reversed(figures) if f), None)
    return phrases, last


def main():
    all_phrases, finals, n = [], [], 0
    for score in corpus.chorales.Iterator():
        try:
            phrases, last = analyse(score)
        except Exception as e:
            print("skipped:", e)
            continue
        n += 1
        all_phrases += phrases
        finals.append(last)
        if n % 50 == 0:
            print(n, "chorales,", len(all_phrases), "phrases", flush=True)
    freq = Counter(f for ph in all_phrases for f in ph)
    tot = sum(freq.values())
    E = {f: -math.log(c / tot) for f, c in freq.items()}

    def fifth(ph, a, b):
        L = len(ph)
        seg = ph[int(math.floor(a * L)):max(int(math.floor(a * L)) + 1, int(math.ceil(b * L)))]
        return sum(E[f] for f in seg) / len(seg)

    rows = [(round(1000 * fifth(ph, 0, 0.2)), round(1000 * fifth(ph, 0.4, 0.6)), round(1000 * fifth(ph, 0.8, 1.0)))
            for ph in all_phrases]
    tonic = sum(1 for f in finals if f in ("I", "i"))
    print(f"{n} chorales, {len(rows)} phrases; final tonic {tonic}/{len(finals)}; top figures {freq.most_common(8)}")
    ms = [sum(r[k] for r in rows) / len(rows) / 1000 for k in range(3)]
    print(f"mean energy: start {ms[0]:.3f} middle {ms[1]:.3f} end {ms[2]:.3f}")
    body = ",\n   ".join(f"⟨{a}, {b}, {c}⟩" for a, b, c in rows)
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Music and Arts: composition as attractor traversal, the record (ISS-176), written by books/T-Theory/music-arts/chorale_energy.py on {datetime.date.today()}

Bach's chorales in music21's corpus ({n} analysed): per phrase (between the soprano's fermatas, at least 6 beats), the
mean energy (-log corpus frequency of the beat's Roman-numeral figure, thousandths) of its first, middle and last
fifth; and how many chorales end on I or i. Registered before any code (ISSUES.md, ISS-176, commit 79bb1460); judged in
`ChoraleJudge`. Generated: do not edit.
-/

namespace TTLib.Books.MusicArts.Chorale

structure Phrase where
  start : Nat
  middle : Nat
  finish : Nat
  deriving Repr, Inhabited

def phrases : List Phrase :=
  [{body}]

def chorales : Nat := {len(finals)}
def tonicEndings : Nat := {tonic}

end TTLib.Books.MusicArts.Chorale
""", encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
