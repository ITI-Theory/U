/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Theories.LimbicGain

/-!
# Certificate chains of boxes (the Computer Science and Neuroscience volumes)

A long certified run cannot be decided as one computation: each box's ends refer back to the box before, and the
kernel re-derives the history at every read (a first attempt, 123 steps at once, used 8.5 GB in 15 minutes and was
stopped). The standard repair is a certificate: the intermediate boxes are written out as numbers, the kernel checks
each single step locally (`chainCheck`), and one theorem by induction (`chain_sound`) carries the real model from the
first box to the last. The step here is the repaired model at gain 1 and `dt = 1/20`, with a constant bias (zero for
the plain model, `Learning.bstep`).
-/

namespace TTLib.Theories.BoxChain

open Finset TTLib EightMechanisms CertifiedSoftmax LimbicGain

/-- The `k`-th number packed in `n`: base `2⁴⁸`, each shifted by `2⁴⁷`. -/
def unpack (n k : ℕ) : ℤ := ((n / 2 ^ (48 * k)) % 2 ^ 48 : ℕ) - 2 ^ 47

/-- A certificate entry: a box, and bounds of `tanh` at its lower and upper ends. -/
structure Cert where
  box : Box 8
  tl : Fin 8 → ℚ
  th : Fin 8 → ℚ

/-- An entry packed as one natural number: thirty-two numerators over `2⁴⁰` (lower ends, upper ends, `tanh` below,
`tanh` above). -/
def ofPacked (n : ℕ) : Cert :=
  ⟨⟨fun i => (unpack n i : ℚ) / 2 ^ 40, fun i => (unpack n (i + 8) : ℚ) / 2 ^ 40⟩,
    fun i => (unpack n (i + 16) : ℚ) / 2 ^ 40, fun i => (unpack n (i + 24) : ℚ) / 2 ^ 40⟩

/-- The real step with a bias, at gain 1 and `dt = 1/20`. -/
noncomputable def bstep1 (bias : Fin 8 → ℚ) (e : Fin 8 → ℝ) : Fin 8 → ℝ :=
  fun i => tstep 1 (1 / 20) e i + 1 / 20 * (bias i : ℝ)

theorem bstep1_zero : bstep1 0 = tstep 1 (1 / 20) := by
  funext e i
  simp [bstep1]

/-- The entry's `tanh` bounds are wider than the certified enclosures (each checked once), and `expHi` is certified. -/
def tanhOK (c : Cert) : Bool :=
  (List.finRange 8).all fun j =>
    decide (|2 * c.box.hi j| ≤ 16) && decide (c.tl j ≤ thLo (c.box.lo j)) && decide (thHi (c.box.hi j) ≤ c.th j)

/-- One step on the entry's box, with its `tanh` bounds. -/
def tBoxT (bias : Fin 8 → ℚ) (c : Cert) : Box 8 where
  lo i := down (19 / 20 * c.box.lo i + 1 / 20 * ∑ j, mulLo (W i j) (c.tl j) (c.th j) + 1 / 20 * bias i)
  hi i := up (19 / 20 * c.box.hi i + 1 / 20 * ∑ j, mulHi (W i j) (c.tl j) (c.th j) + 1 / 20 * bias i)

theorem tBoxT_mem (bias : Fin 8 → ℚ) {c : Cert} (hc : tanhOK c = true) {e : Fin 8 → ℝ} (he : c.box.Holds e) :
    (tBoxT bias c).Holds (bstep1 bias e) := by
  simp only [tanhOK, List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq] at hc
  intro i
  have ht : ∀ j, ((c.tl j : ℚ) : ℝ) ≤ Real.tanh (e j) ∧ Real.tanh (e j) ≤ ((c.th j : ℚ) : ℝ) := by
    intro j
    obtain ⟨⟨hb, hl⟩, hh⟩ := hc j (List.mem_finRange j)
    have hl' : ((c.tl j : ℚ) : ℝ) ≤ ((thLo (c.box.lo j) : ℚ) : ℝ) := by exact_mod_cast hl
    have hh' : ((thHi (c.box.hi j) : ℚ) : ℝ) ≤ ((c.th j : ℚ) : ℝ) := by exact_mod_cast hh
    exact ⟨hl'.trans ((thLo_le _).trans (tanh_mono (he j).1)),
      ((tanh_mono (he j).2).trans (le_thHi hb)).trans hh'⟩
  have hd := dot_mem (fun j => W i j) c.tl c.th (fun j => Real.tanh (e j)) (fun j => (ht j).1) (fun j => (ht j).2)
  have hx : bstep1 bias e i =
      19 / 20 * e i + 1 / 20 * ∑ j, (W i j : ℝ) * Real.tanh (e j) + 1 / 20 * (bias i : ℝ) := by
    unfold bstep1 tstep; simp only [one_mul]; ring
  rw [hx]
  have hi1 := (he i).1
  have hi2 := (he i).2
  have hd1 := hd.1
  have hd2 := hd.2
  rw [CertifiedSoftmax.cast_sum] at hd1 hd2
  constructor
  · refine (cast_down_le _).trans ?_
    push_cast
    linarith
  · refine le_trans ?_ (cast_le_up _)
    push_cast
    linarith

/-- `b` lies inside `c`. -/
def insideB (b c : Box 8) : Bool :=
  (List.finRange 8).all fun i => decide (c.lo i ≤ b.lo i) && decide (b.hi i ≤ c.hi i)

theorem insideB_spec {b c : Box 8} (h : insideB b c = true) {e : Fin 8 → ℝ} (he : b.Holds e) : c.Holds e := by
  intro i
  simp only [insideB, List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq] at h
  have hi := h i (List.mem_finRange i)
  have lo : ((c.lo i : ℚ) : ℝ) ≤ (b.lo i : ℝ) := by exact_mod_cast hi.1
  have up' : ((b.hi i : ℚ) : ℝ) ≤ (c.hi i : ℝ) := by exact_mod_cast hi.2
  exact ⟨lo.trans (he i).1, (he i).2.trans up'⟩

/-- Each entry's box, stepped once with its `tanh` bounds, lies inside the next entry's box. -/
def chainCheck (bias : Fin 8 → ℚ) : List Cert → Bool
  | c :: d :: rest => tanhOK c && insideB (tBoxT bias c) d.box && chainCheck bias (d :: rest)
  | _ => true

/-- A checked chain carries every state of its first box, after as many steps as the chain has links, into its last
box. -/
theorem chain_sound (bias : Fin 8 → ℚ) :
    ∀ (l : List Cert) (c : Cert), chainCheck bias (c :: l) = true → ∀ {e : Fin 8 → ℝ}, c.box.Holds e →
      ((c :: l).getLast (List.cons_ne_nil c l)).box.Holds ((bstep1 bias)^[l.length] e)
  | [], c, _, e, he => by simpa using he
  | d :: rest, c, h, e, he => by
    simp only [chainCheck, Bool.and_eq_true] at h
    obtain ⟨⟨hok, hin⟩, hrest⟩ := h
    have h1 := insideB_spec hin (tBoxT_mem bias hok he)
    have := chain_sound bias rest d hrest h1
    rw [List.getLast_cons (List.cons_ne_nil d rest), List.length_cons, Function.iterate_succ_apply]
    exact this

/-- The signs of fear's valley, mechanism by mechanism. -/
def fearSigns : Fin 8 → ℚ := ![1, 1, 1, 1, -1, -1, -1, -1]

/-- Learned fear without learned safety: a constant pull of `3/5` towards fear's signs. -/
def lossBias : Fin 8 → ℚ := fun i => 3 / 5 * fearSigns i

/-- A default entry, for `getD`. -/
def dflt : Cert := ofPacked 0

/-- A checked chain carries every state of its first box, after `m` steps, into its `m`-th box. -/
theorem chain_sound_idx (bias : Fin 8 → ℚ) :
    ∀ (l : List Cert) (m : ℕ), m < l.length → chainCheck bias l = true → ∀ {e : Fin 8 → ℝ},
      (l.getD 0 dflt).box.Holds e → (l.getD m dflt).box.Holds ((bstep1 bias)^[m] e)
  | [], m, hm, _, _, _ => absurd hm (Nat.not_lt_zero m)
  | [_], 0, _, _, _, he => he
  | [_], m + 1, hm, _, _, _ => absurd hm (by simp)
  | _ :: _ :: _, 0, _, _, _, he => he
  | c :: d :: rest, m + 1, hm, h, e, he => by
    simp only [chainCheck, Bool.and_eq_true] at h
    obtain ⟨⟨hok, hin⟩, hrest⟩ := h
    have h1 := insideB_spec hin (tBoxT_mem bias hok he)
    have := chain_sound_idx bias (d :: rest) m (by simpa using hm) hrest (e := bstep1 bias e) (by simpa using h1)
    rw [Function.iterate_succ_apply]
    simpa using this

theorem getD_seg (ns : List ℕ) (i L j : ℕ) (hj : j ≤ L) :
    ((ns.drop i).take (L + 1)).getD j 0 = ns.getD (i + j) 0 := by
  simp only [List.getD_eq_getElem?_getD, List.getElem?_take, List.getElem?_drop, Nat.lt_succ_of_le hj, if_true]

/-- One segment: entries `i` to `i + L` of a packed chain, checked, carry entry `i`'s box to entry `i + L`'s. -/
theorem seg_sound (bias : Fin 8 → ℚ) (ns : List ℕ) (i L : ℕ) (hlen : i + L < ns.length)
    (h : chainCheck bias (((ns.drop i).take (L + 1)).map ofPacked) = true) {e : Fin 8 → ℝ}
    (he : (ofPacked (ns.getD i 0)).box.Holds e) : (ofPacked (ns.getD (i + L) 0)).box.Holds ((bstep1 bias)^[L] e) := by
  have hl : L < (((ns.drop i).take (L + 1)).map ofPacked).length := by
    simp only [List.length_map, List.length_take, List.length_drop]
    omega
  have h0 : ((((ns.drop i).take (L + 1)).map ofPacked).getD 0 dflt) = ofPacked (ns.getD i 0) := by
    rw [dflt, List.getD_map, getD_seg ns i L 0 (Nat.zero_le _), Nat.add_zero]
  have hL : ((((ns.drop i).take (L + 1)).map ofPacked).getD L dflt) = ofPacked (ns.getD (i + L) 0) := by
    rw [dflt, List.getD_map, getD_seg ns i L L le_rfl]
  have := chain_sound_idx bias _ L hl h (e := e) (by rw [h0]; exact he)
  rwa [hL] at this

/-- Checked segments of length `L`, overlapping at their ends, compose: entry `0`'s box is carried to entry `L k`'s
after `L k` steps. -/
theorem chain_segs (bias : Fin 8 → ℚ) (ns : List ℕ) (L K : ℕ) (hK : L * K < ns.length)
    (hseg : ∀ k < K, chainCheck bias (((ns.drop (L * k)).take (L + 1)).map ofPacked) = true)
    {e : Fin 8 → ℝ} (he : (ofPacked (ns.getD 0 0)).box.Holds e) :
    ∀ k ≤ K, (ofPacked (ns.getD (L * k) 0)).box.Holds ((bstep1 bias)^[L * k] e) := by
  intro k
  induction k with
  | zero => intro _; simpa using he
  | succ k ih =>
    intro hk
    have h1 := ih (by omega)
    have hlen : L * k + L < ns.length := by
      have : L * k + L ≤ L * K := by rw [← Nat.mul_succ]; exact Nat.mul_le_mul_left L hk
      omega
    have := seg_sound bias ns (L * k) L hlen (hseg k (by omega)) h1
    rw [Nat.mul_succ, Nat.add_comm (L * k) L, Function.iterate_add_apply]
    rwa [Nat.add_comm L (L * k)]

end TTLib.Theories.BoxChain
