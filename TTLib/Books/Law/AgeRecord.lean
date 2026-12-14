/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Law: age against record, the record (ISS-176, A1-A3), written by books/T-Theory/law/age_record.py on
2026-12-14

NIJ Georgia parole releases: per age band at release, youngest first, (released, re-arrested within three years) for
all, for the lightest record (0-2 prior felony arrests) and for the heaviest (10 or more). Registered in commit
50bb1a7d. Generated: do not edit.
-/

namespace TTLib.Books.Law.AgeRecord

def bands : List (String × (Nat × Nat) × (Nat × Nat) × (Nat × Nat)) :=
  [("18-22", (2066, 1487), (883, 543), (17, 16)),
   ("23-27", (5176, 3438), (1427, 711), (231, 196)),
   ("28-32", (4982, 3062), (843, 323), (781, 642)),
   ("33-37", (4271, 2445), (601, 192), (1117, 856)),
   ("38-42", (2993, 1585), (436, 103), (1071, 768)),
   ("43-47", (2620, 1326), (364, 77), (1183, 777)),
   ("48 or older", (3727, 1561), (551, 99), (1740, 987))]

end TTLib.Books.Law.AgeRecord
