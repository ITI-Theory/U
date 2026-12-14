"""The cadence as a basin's floor: melodic surprisal in Bach's chorale phrases (ISS-176, Music and Arts; registered in
commit 42942ce1 before any code).

Bach's chorales from music21's corpus (public domain scores), read as chorale_energy.py reads them: the key by music21's
analysis, phrases between the soprano's fermatas (the fermata note closes its phrase), at least 6 notes. Each soprano
note as its pitch class relative to the tonic; a bigram model of successive relative pitch classes trained on every
other chorale (leave one chorale out), add-one smoothing; each note's surprisal from the second of its phrase,
-log2 P(note | previous). Per phrase: the mean surprisal of its last two notes, of its other notes, and whether the last
note's is the phrase's lowest. Writes TTLib/Books/MusicArts/Cadence.lean (judged in CadenceJudge.lean). Measures;
decides nothing.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
import math
from pathlib import Path

import numpy as np
from music21 import corpus, expressions

U = Path(__file__).resolve().parents[3]
OUT = U / "TTLib" / "Books" / "MusicArts" / "Cadence.lean"


def read(score):
    key = score.analyze("key")
    tonic = key.tonic.pitchClass
    notes = [n for n in score.parts[0].flatten().notes if n.isNote]
    seq = [(n.pitch.pitchClass - tonic) % 12 for n in notes]
    phrases, cur = [], []
    for n, pc in zip(notes, seq):
        cur.append(pc)
        if any(isinstance(e, expressions.Fermata) for e in n.expressions):
            if len(cur) >= 6:
                phrases.append(cur)
            cur = []
    return seq, phrases


def main():
    pieces = []
    for score in corpus.chorales.Iterator():
        try:
            seq, phrases = read(score)
        except Exception as e:
            print("skipped:", e)
            continue
        if phrases:
            pieces.append((seq, phrases))
    total = np.zeros((12, 12))
    counts = []
    for seq, _ in pieces:
        c = np.zeros((12, 12))
        for a, b in zip(seq, seq[1:]):
            c[a, b] += 1
        counts.append(c)
        total += c
    rows = []
    for (seq, phrases), c in zip(pieces, counts):
        model = total - c + 1.0
        model /= model.sum(axis=1, keepdims=True)
        for ph in phrases:
            s = [-math.log2(model[a, b]) for a, b in zip(ph, ph[1:])]
            last2 = (s[-1] + s[-2]) / 2
            rest = sum(s[:-2]) / len(s[:-2])
            rows.append((round(1000 * last2), round(1000 * rest), bool(s[-1] <= min(s))))
    s1 = sum(a < b for a, b, _ in rows)
    s2 = sum(m for _, _, m in rows)
    print(f"chorales {len(pieces)}, phrases {len(rows)}: last two below the rest in {s1}; last the lowest in {s2}")
    body = ",\n   ".join(f"⟨{a}, {b}, {str(m).lower()}⟩" for a, b, m in rows)
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Music and Arts: the cadence as a basin's floor, the record (ISS-176), written by
books/T-Theory/music-arts/cadence_surprisal.py on {datetime.date.today()}

Bach's chorales in music21's corpus ({len(pieces)} read): per phrase (between the soprano's fermatas, at least 6 notes), the
mean surprisal of its last two notes and of its other notes (millibits, under a leave-one-chorale-out bigram model of
pitch classes relative to the tonic), and whether its last note's surprisal is the phrase's lowest. Registered in
commit 42942ce1; judged in `CadenceJudge`. Generated: do not edit.
-/

namespace TTLib.Books.MusicArts.Cadence

structure Phrase where
  lastTwo : Nat
  rest : Nat
  lastLowest : Bool
  deriving Repr

def phrases : List Phrase :=
  [{body}]

end TTLib.Books.MusicArts.Cadence
""", encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
