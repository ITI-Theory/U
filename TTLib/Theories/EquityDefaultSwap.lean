/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.Order.Field.Rat
import TTLib.Core.Claims

/-!
# The equity default swap as a model (ISS-176, the Economics volume; ISS-141, a quant as the DSL's outside user)

The equity default swap (EDS), introduced by JPMorgan around 2003: the protection buyer pays a periodic premium until
the reference stock first falls to a barrier, usually 30% of its price at the start, and then receives a fixed payout,
usually 50% of the notional. Its credit cousin, the credit default swap (CDS), pays at default, `1 - R` of the notional
for a recovery `R`. Public sources only (Medova and Smith's structural pricing of the EDS; the instrument's market
descriptions); nothing here comes from any bank's internal model.

The contracts plug into a market model: finitely many scenarios, each a weight and an equity price path. A contract
paying `L` at the first time the price touches a level `b` has a fair spread per period: `L` times the chance it pays
by the horizon, over the premium leg (the expected number of periods the premium is paid). The structural premise is
that default is the equity price reaching zero. Then the EDS trigger contains default: a path that reaches zero has
passed the barrier first. Proved here: a higher level is touched no later, so at equal payout (the CDS's recovery
`R = 1 - L`) the EDS pays at least as often, its premium leg is no longer, and its fair spread is at least the CDS's.
-/

namespace TTLib.Theories.EquityDefaultSwap

/-- The equity default swap's terms, as fractions: the barrier of the start price, the payout of the notional. -/
structure EDS where
  barrier : ℚ
  payout : ℚ

/-- JPMorgan's usual terms: a 30% barrier, a 50% payout. -/
def standard : EDS := ⟨3 / 10, 1 / 2⟩

/-- The credit default swap's terms: the recovery rate. -/
structure CDS where
  recovery : ℚ

/-- A market: finitely many scenarios, each a weight and an equity price path. -/
structure Market (Ω : Type) [Fintype Ω] where
  weight : Ω → ℚ
  price : Ω → ℕ → ℚ
  weight_nonneg : ∀ ω, 0 ≤ weight ω

variable {Ω : Type} [Fintype Ω]

/-- The path has touched or crossed down through level `b` by time `t`. -/
def HitBy (S : ℕ → ℚ) (b : ℚ) (t : ℕ) : Prop := ∃ n ∈ Finset.range (t + 1), S n ≤ b

instance (S : ℕ → ℚ) (b : ℚ) (t : ℕ) : Decidable (HitBy S b t) := by
  unfold HitBy; infer_instance

/-- The chance that level `b` is touched by the horizon `T`. -/
def probHit (m : Market Ω) (b : ℚ) (T : ℕ) : ℚ := ∑ ω, if HitBy (m.price ω) b T then m.weight ω else 0

/-- The premium leg: the expected number of periods before `T` in which `b` has not yet been touched. -/
def annuity (m : Market Ω) (b : ℚ) (T : ℕ) : ℚ :=
  ∑ t ∈ Finset.range T, ∑ ω, if HitBy (m.price ω) b t then 0 else m.weight ω

/-- The fair spread per period of a contract paying `L` at the first touch of `b` by `T`. -/
def spread (m : Market Ω) (b : ℚ) (T : ℕ) (L : ℚ) : ℚ := L * probHit m b T / annuity m b T

/-- A higher level is touched no later. -/
theorem hitBy_mono {S : ℕ → ℚ} {b b' : ℚ} {t : ℕ} (h : b ≤ b') : HitBy S b t → HitBy S b' t :=
  fun ⟨n, hn, hs⟩ => ⟨n, hn, hs.trans h⟩

theorem probHit_nonneg (m : Market Ω) (b : ℚ) (T : ℕ) : 0 ≤ probHit m b T :=
  Finset.sum_nonneg fun ω _ => by split_ifs <;> simp [m.weight_nonneg ω]

/-- A higher level pays at least as often. -/
theorem probHit_mono (m : Market Ω) {b b' : ℚ} (h : b ≤ b') (T : ℕ) : probHit m b T ≤ probHit m b' T := by
  unfold probHit
  refine Finset.sum_le_sum fun ω _ => ?_
  by_cases h1 : HitBy (m.price ω) b T
  · simp [h1, hitBy_mono h h1]
  · by_cases h2 : HitBy (m.price ω) b' T <;> simp [h1, h2, m.weight_nonneg ω]

/-- A higher level's premium leg is no longer. -/
theorem annuity_anti (m : Market Ω) {b b' : ℚ} (h : b ≤ b') (T : ℕ) : annuity m b' T ≤ annuity m b T := by
  unfold annuity
  refine Finset.sum_le_sum fun t _ => Finset.sum_le_sum fun ω _ => ?_
  by_cases h2 : HitBy (m.price ω) b' t
  · by_cases h1 : HitBy (m.price ω) b t <;> simp [h1, h2, m.weight_nonneg ω]
  · have h1 : ¬ HitBy (m.price ω) b t := fun h1 => h2 (hitBy_mono h h1)
    simp [h1, h2]

/-- At equal payout, a higher level's fair spread is at least a lower one's. -/
theorem spread_mono (m : Market Ω) {b b' : ℚ} (h : b ≤ b') (T : ℕ) {L : ℚ} (hL : 0 ≤ L)
    (hA : 0 < annuity m b' T) : spread m b T L ≤ spread m b' T L :=
  div_le_div₀ (mul_nonneg hL (probHit_nonneg m b' T)) (mul_le_mul_of_nonneg_left (probHit_mono m h T) hL) hA
    (annuity_anti m h T)

/-- The EDS against the CDS on the same stock: default is the price reaching zero, the EDS barrier is a nonnegative
fraction of a positive start price, the payouts equal (`1 - R = payout`). -/
theorem eds_contains_default (m : Market Ω) (e : EDS) (s0 : ℚ) (hs0 : 0 < s0) (he : 0 ≤ e.barrier) (T : ℕ)
    (hA : 0 < annuity m (e.barrier * s0) T) (hL : 0 ≤ e.payout) :
    probHit m 0 T ≤ probHit m (e.barrier * s0) T ∧
      spread m 0 T e.payout ≤ spread m (e.barrier * s0) T e.payout := by
  have hb : (0 : ℚ) ≤ e.barrier * s0 := mul_nonneg he hs0.le
  exact ⟨probHit_mono m hb T, spread_mono m hb T hL hA⟩

def cContains : Claim where
  id := "EquityDefaultSwap.contains-default"
  text := "In any finite structural market (default is the equity price reaching zero), the equity default swap's \
    trigger contains default: at equal payout, it pays at least as often as the credit default swap and its fair \
    spread is at least the CDS's."
  statement := ∀ (Ω : Type) [Fintype Ω] (m : Market Ω) (e : EDS) (s0 : ℚ), 0 < s0 → 0 ≤ e.barrier → ∀ T : ℕ,
    0 < annuity m (e.barrier * s0) T → 0 ≤ e.payout →
    probHit m 0 T ≤ probHit m (e.barrier * s0) T ∧ spread m 0 T e.payout ≤ spread m (e.barrier * s0) T e.payout

instance : Witness cContains := .of fun _ _ m e s0 hs0 he T hA hL => eds_contains_default m e s0 hs0 he T hA hL

/-- The structural premise, about the world: firms default only when their equity is (near) worthless. Open: jumps to
default with equity above the barrier would break the containment. -/
opaque structuralPremise : Prop

def cStructural : Claim where
  id := "EquityDefaultSwap.structural-premise"
  text := "Premise: a firm's equity falls below 30% of its earlier price before the firm defaults. Open: the model \
    records no default data."
  statement := structuralPremise

def claims : List Claim := [cContains, cStructural]

end TTLib.Theories.EquityDefaultSwap
