/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# PPE: history as a slow variable, the record (ISS-176, S1-S3), written by books/T-Theory/ppe/colonial_history.py on
2026-12-14

AJR (2001) base sample: (ISO3, log settler mortality x100 + 300, protection against expropriation 1985-95 x100,
WGI 2026 Rule of Law latest year x100 + 300). Registered in commit 36e0e87f. Generated: do not edit.
-/

namespace TTLib.Books.PPE.ColonialHistory

def colonies : List (String × Nat × Nat × Nat) :=
  [("AGO", 863, 536, 188),
   ("ARG", 723, 639, 290),
   ("AUS", 515, 932, 446),
   ("BFA", 863, 445, 208),
   ("BGD", 727, 514, 209),
   ("BHS", 744, 750, 323),
   ("BOL", 726, 564, 165),
   ("BRA", 726, 791, 251),
   ("CAN", 578, 973, 448),
   ("CHL", 723, 782, 368),
   ("CIV", 950, 700, 248),
   ("CMR", 863, 645, 181),
   ("COG", 848, 468, 175),
   ("COL", 726, 732, 237),
   ("CRI", 736, 705, 360),
   ("DOM", 787, 618, 288),
   ("DZA", 736, 650, 235),
   ("ECU", 726, 655, 197),
   ("EGY", 722, 677, 231),
   ("ETH", 626, 573, 206),
   ("GAB", 863, 782, 198),
   ("GHA", 950, 627, 300),
   ("GIN", 918, 655, 179),
   ("GMB", 1029, 827, 260),
   ("GTM", 726, 514, 197),
   ("GUY", 647, 589, 269),
   ("HKG", 570, 814, 394),
   ("HND", 736, 532, 185),
   ("HTI", 787, 373, 138),
   ("IDN", 814, 759, 275),
   ("IND", 688, 827, 287),
   ("JAM", 787, 709, 297),
   ("KEN", 798, 605, 253),
   ("LKA", 725, 605, 279),
   ("MAR", 736, 709, 266),
   ("MDG", 928, 445, 205),
   ("MEX", 726, 750, 183),
   ("MLI", 1099, 400, 181),
   ("MLT", 579, 723, 367),
   ("MYS", 587, 795, 341),
   ("NER", 899, 500, 187),
   ("NGA", 1060, 555, 205),
   ("NIC", 810, 523, 141),
   ("NZL", 515, 973, 466),
   ("PAK", 661, 605, 193),
   ("PAN", 810, 591, 270),
   ("PER", 726, 577, 234),
   ("PRY", 736, 695, 237),
   ("SDN", 748, 400, 114),
   ("SEN", 810, 600, 281),
   ("SGP", 587, 932, 449),
   ("SLE", 918, 582, 216),
   ("SLV", 736, 500, 229),
   ("TGO", 950, 691, 237),
   ("TTO", 744, 745, 265),
   ("TUN", 714, 645, 261),
   ("TZA", 863, 664, 243),
   ("UGA", 863, 445, 233),
   ("URY", 726, 700, 394),
   ("USA", 571, 1000, 379),
   ("VEN", 736, 714, 80),
   ("VNM", 794, 641, 283),
   ("ZAF", 574, 686, 304),
   ("ZAR", 848, 350, 134)]

end TTLib.Books.PPE.ColonialHistory
