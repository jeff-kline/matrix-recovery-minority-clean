-- SPDX-License-Identifier: GPL-3.0-only
module

public import MinorityClean.Scalar
public import MinorityClean.Amplify

/-! Surplus detection: scalar detection on each retained row, aggregated over rows. -/

@[expose] public section

namespace MinorityClean

open Finset

theorem surplus_detection (N L m : ℕ) (r K2 D κ op p : ℝ) (s2 v energy lam : Fin N → ℝ)
    (C : Fin N → Finset (Fin N)) (z g : Fin N → Fin N → ℝ)
    (hN : 0 < N) (hL : 0 < L) (hm : 0 < m) (heven : Even m) (hp : 0 < p) (hκ : 0 < κ)
    (hgrid : gridOK L p) (hbud : budget L m κ p)
    (hr : 0 < r) (hK : 0 < K2) (hD : 0 < D)
    (hs : ∀ i, s2 i ≤ K2) (hsum : (N : ℝ) ≤ r * ∑ i, s2 i)
    (hv : ∀ i, 0 ≤ v i) (hvsum : 4 * r * K2 * (∑ i, v i) ≤ N)
    (he : ∀ i, 0 ≤ energy i)
    (hlam : ∀ i, retained r s2 v i → 1 ≤ lam i ∧ lam i ≤ 2)
    (hatom : ∀ i, retained r s2 v i →
      atom (fun j => z i j + lam i * g i j) (C i) L p)
    (htest : ∀ i, retained r s2 v i → ∀ l ≤ L, ∀ a < m,
      ‖defect (moment (z i) (g i) l) a‖^2 ≤ energy i)
    (hE : (∑ i, energy i) ≤ (N : ℝ) * D * r * op^2) :
    κ^2 ≤ 2 * K2 * D * r^2 * op^2 := by
  refine amplify N r K2 D κ op s2 v energy hN hr hK hD hκ hs hsum hv hvsum he ?_ hE
  intro i hi
  obtain ⟨l, hl, a, ha, h⟩ :=
    scalar_detection N L m p κ (lam i) (C i) (z i) (g i) hN hL hm heven hp hκ
      (hlam i hi).1 (hlam i hi).2 hgrid hbud (hatom i hi)
  exact (pow_le_pow_left₀ hκ.le h.le 2).trans (htest i hi l hl a ha)

end MinorityClean
