-- SPDX-License-Identifier: GPL-3.0-only
module

public import MinorityClean.Defs

/-! Averaging over rows, and the RMS-to-atom bridge. -/

@[expose] public noncomputable section

namespace MinorityClean

open Finset

/-- A row with enough weight and small error. -/
def retained {N : ℕ} (r : ℝ) (s2 v : Fin N → ℝ) (i : Fin N) : Prop :=
  1 ≤ 4 * r * s2 i ∧ v i ≤ 1

theorem amplify (N : ℕ) (r K2 D κ op : ℝ) (s2 v energy : Fin N → ℝ)
    (hN : 0 < N) (hr : 0 < r) (hK : 0 < K2) (_hD : 0 < D) (hκ : 0 < κ)
    (hs : ∀ i, s2 i ≤ K2) (hsum : (N : ℝ) ≤ r * ∑ i, s2 i)
    (hv : ∀ i, 0 ≤ v i) (hvsum : 4 * r * K2 * (∑ i, v i) ≤ N)
    (he : ∀ i, 0 ≤ energy i)
    (hret : ∀ i, retained r s2 v i → κ^2 ≤ energy i)
    (hE : (∑ i, energy i) ≤ (N : ℝ) * D * r * op^2) :
    κ^2 ≤ 2 * K2 * D * r^2 * op^2 := by
  have hN' : (0:ℝ) < N := by exact_mod_cast hN
  have hκ2 : 0 ≤ κ^2 := sq_nonneg κ
  have hrK : 0 ≤ 4 * r * K2 := by positivity
  have hpt : ∀ i, 4 * r * κ^2 * s2 i
      ≤ κ^2 + 4 * r * K2 * κ^2 * v i + 4 * r * K2 * energy i := by
    intro i
    have h1 : 0 ≤ 4 * r * K2 * κ^2 * v i :=
      mul_nonneg (mul_nonneg hrK hκ2) (hv i)
    have h2 : 0 ≤ 4 * r * K2 * energy i := mul_nonneg hrK (he i)
    have h3 : 4 * r * κ^2 * s2 i ≤ 4 * r * K2 * κ^2 := by
      have h := mul_le_mul_of_nonneg_left (hs i)
        (show 0 ≤ 4 * r * κ^2 by positivity)
      linarith
    by_cases ha : 1 ≤ 4 * r * s2 i
    · by_cases hb : v i ≤ 1
      · have h4 := mul_le_mul_of_nonneg_left (hret i ⟨ha, hb⟩) hrK
        linarith
      · have h4 := mul_le_mul_of_nonneg_left (le_of_lt (not_le.mp hb))
          (mul_nonneg hrK hκ2)
        linarith
    · have h4 := mul_le_mul_of_nonneg_left (le_of_lt (not_le.mp ha)) hκ2
      linarith
  have hS := sum_le_sum (s := (univ : Finset (Fin N))) fun i _ => hpt i
  simp only [sum_add_distrib, ← mul_sum, sum_const, card_univ, Fintype.card_fin,
    nsmul_eq_mul] at hS
  have hA := mul_le_mul_of_nonneg_left hsum (show 0 ≤ 4 * κ^2 by positivity)
  have hB := mul_le_mul_of_nonneg_left hvsum hκ2
  have hC := mul_le_mul_of_nonneg_left hE hrK
  have key : (N:ℝ) * κ^2 ≤ (N:ℝ) * (2 * K2 * D * r^2 * op^2) := by
    have : 0 ≤ (N:ℝ) * κ^2 := mul_nonneg hN'.le hκ2
    linarith
  exact le_of_mul_le_mul_left key hN'

theorem clean_rms_atom (N L : ℕ) (p v : ℝ) (C : Finset (Fin N)) (θ : Fin N → ℝ)
    (hp : 0 < p) (hC : p * N ≤ (C.card : ℝ)) (hv : v ≤ 1)
    (hrms : (∑ j ∈ C, (8 * (L : ℝ) * |θ j|)^2) ≤ (N : ℝ) * p^2 * v) :
    atom θ C L p := by
  refine ⟨hC, ?_⟩
  have h1 : ∑ j ∈ C, 2 * p * (8 * (L : ℝ) * |θ j|)
      ≤ ∑ j ∈ C, (p^2 + (8 * (L : ℝ) * |θ j|)^2) :=
    sum_le_sum fun j _ => two_mul_le_add_sq _ _
  rw [sum_add_distrib, sum_const, nsmul_eq_mul, ← mul_sum, ← mul_sum] at h1
  have hcard : (C.card : ℝ) ≤ (N : ℝ) := by
    exact_mod_cast (card_le_univ C).trans_eq (Fintype.card_fin N)
  have h2 := mul_le_mul_of_nonneg_right hcard (sq_nonneg p)
  have h3 := mul_le_mul_of_nonneg_left hv
    (show 0 ≤ (N : ℝ) * p^2 by positivity)
  have key : p * (16 * (L : ℝ) * ∑ j ∈ C, |θ j|) ≤ p * (2 * (N : ℝ) * p) := by
    linarith
  have h4 := le_of_mul_le_mul_left key hp
  linarith

end MinorityClean
