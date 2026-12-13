/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Complex Systems: the phantom jam as a pole, its record (ISS-176), written by books/T-Theory/complex-systems/traffic_ov.py on 2026-12-13

Bando's optimal-velocity model on a ring of 50 cars, V(h) = tanh(h - 2) + tanh 2, a = 1, h = 0.8 ... 3.4; one car's
headway set to 0.99 h (kick 0) or 0.1 h (kick 1); RK4 to t = 5000. Per run: the kick, h (hundredths), mode 1's linear
margin 2 V'(h) cos^2(pi/N) - a (millionths; unstable iff positive), the final speed spread (ten-thousandths), the
smallest headway seen (ten-thousandths). Registered before any code was written (ISSUES.md, ISS-176, commit c53e97c6);
judged in `TrafficJudge`. Generated: do not edit.
-/

namespace TTLib.Books.ComplexSystems.Traffic

/-- One run: the kick (0 small, 1 large), h, the linear margin, the final speed spread, the smallest headway. -/
structure Run where
  kick : Nat
  h : Nat
  margin : Int
  spread : Nat
  minHeadway : Int
  deriving Repr, Inhabited

def runs : List Run :=
  [⟨0, 80, -392365, 0, 7920⟩,
   ⟨0, 90, -284430, 0, 8910⟩,
   ⟨0, 100, -163363, 0, 9900⟩,
   ⟨0, 110, -30005, 0, 10890⟩,
   ⟨0, 120, 113702, 7829, 3227⟩,
   ⟨0, 130, 264474, 8132, 3227⟩,
   ⟨0, 140, 417545, 8019, 3228⟩,
   ⟨0, 150, 566694, 8241, 3227⟩,
   ⟨0, 160, 704531, 8397, 3227⟩,
   ⟨0, 170, 823058, 8531, 3227⟩,
   ⟨0, 180, 914508, 8616, 3227⟩,
   ⟨0, 190, 972326, 8657, 3227⟩,
   ⟨0, 200, 992115, 8679, 3227⟩,
   ⟨0, 210, 972326, 8320, 3229⟩,
   ⟨0, 220, 914508, 8278, 3230⟩,
   ⟨0, 230, 823058, 8521, 3228⟩,
   ⟨0, 240, 704531, 8398, 3228⟩,
   ⟨0, 250, 566694, 8232, 3228⟩,
   ⟨0, 260, 417545, 8026, 3230⟩,
   ⟨0, 270, 264474, 7758, 3231⟩,
   ⟨0, 280, 113702, 7842, 3227⟩,
   ⟨0, 290, -30005, 0, 28710⟩,
   ⟨0, 300, -163363, 0, 29700⟩,
   ⟨0, 310, -284430, 0, 30690⟩,
   ⟨0, 320, -392365, 0, 31680⟩,
   ⟨0, 330, -487164, 0, 32670⟩,
   ⟨0, 340, -569400, 0, 33660⟩,
   ⟨1, 80, -392365, 0, 800⟩,
   ⟨1, 90, -284430, 1, 900⟩,
   ⟨1, 100, -163363, 6, 1000⟩,
   ⟨1, 110, -30005, 7490, 1100⟩,
   ⟨1, 120, 113702, 7831, 1200⟩,
   ⟨1, 130, 264474, 8125, 1300⟩,
   ⟨1, 140, 417545, 8363, 1400⟩,
   ⟨1, 150, 566694, 8572, 1500⟩,
   ⟨1, 160, 704531, 8394, 1600⟩,
   ⟨1, 170, 823058, 8532, 1700⟩,
   ⟨1, 180, 914508, 8617, 1800⟩,
   ⟨1, 190, 972326, 8660, 1900⟩,
   ⟨1, 200, 992115, 8689, 2000⟩,
   ⟨1, 210, 972326, 8674, 2100⟩,
   ⟨1, 220, 914508, 8614, 2200⟩,
   ⟨1, 230, 823058, 8526, 2300⟩,
   ⟨1, 240, 704531, 8727, 2400⟩,
   ⟨1, 250, 566694, 8572, 2500⟩,
   ⟨1, 260, 417545, 8374, 2600⟩,
   ⟨1, 270, 264474, 8128, 2700⟩,
   ⟨1, 280, 113702, 7832, 2800⟩,
   ⟨1, 290, -30005, 25, 2900⟩,
   ⟨1, 300, -163363, 1, 3000⟩,
   ⟨1, 310, -284430, 0, 3100⟩,
   ⟨1, 320, -392365, 0, 3200⟩,
   ⟨1, 330, -487164, 0, 3300⟩,
   ⟨1, 340, -569400, 0, 3400⟩]

end TTLib.Books.ComplexSystems.Traffic
