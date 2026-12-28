-- SPDX-License-Identifier: GPL-3.0-only
module

public import Mathlib

/-! Absolute regression for one row or column (Section 4.2 of the paper). -/

@[expose] public noncomputable section

namespace MinorityClean

open Finset

/-- A subgradient of the absolute value. -/
def subgrad (x : ℝ) : ℝ := if x > 0 then 1 else if x < 0 then -1 else 0

/-- A near minimizer of the absolute loss is close to the ideal coefficient. -/
def absoluteFitTarget : Prop :=
  ∀ {ι : Type} [Fintype ι] [DecidableEq ι] (C : Finset ι)
    (E noise d y0 y1 : ι → ℝ) (dist a b ε design tol : ℝ),
  0 < Fintype.card ι → 0 ≤ dist → b < a →
  (∀ i ∈ C, E i = 0) → (∀ i, |noise i| ≤ ε) →
  (Fintype.card ι:ℝ) * (a*dist) ≤ ∑ i ∈ C, |d i| →
  (∑ i, subgrad (E i) * d i) ≤ (Fintype.card ι:ℝ) * (b*dist) →
  (∑ i, |y0 i|) ≤ (Fintype.card ι:ℝ)*design →
  (∑ i, |y1 i - d i|) ≤ (Fintype.card ι:ℝ)*design →
  (∑ i, |E i + noise i - y1 i|) ≤
    (∑ i, |E i + noise i - y0 i|) + (Fintype.card ι:ℝ)*tol →
  dist ≤ (2*ε + 2*design + tol) / (a-b)

/-- The product of the two factor errors is small. -/
def comparisonTarget : Prop :=
  ∀ {r : ℕ} (x y xp yp : Fin r → ℝ) (B : ℝ),
  (∑ k, (x k-xp k)^2) ≤ B^2 → (∑ k, (y k-yp k)^2) ≤ B^2 →
  |(∑ k, x k*y k) -
    (∑ k, (xp k*yp k + (x k-xp k)*yp k + xp k*(y k-yp k)))| ≤ B^2

theorem absolute_fit : absoluteFitTarget := by
  intro ι _ _ C E noise d y0 y1 dist a b ε design tol hn _ hab hE hnoise hC hsub h0 h1 hfit
  have hpt : ∀ i, (if i ∈ C then |d i| else 0) - subgrad (E i) * d i - 2*ε - |y1 i - d i|
      - |y0 i| ≤ |E i + noise i - y1 i| - |E i + noise i - y0 i| := by
    intro i
    have t1 : |E i - d i| ≤ |E i + noise i - y1 i| + |noise i| + |y1 i - d i| := by
      have e : E i - d i = (E i + noise i - y1 i - noise i) + (y1 i - d i) := by ring
      rw [e]
      exact (abs_add_le _ _).trans (add_le_add (abs_sub _ _) le_rfl)
    have t2 : |E i + noise i - y0 i| ≤ |E i| + |noise i| + |y0 i| :=
      (abs_sub _ _).trans (add_le_add (abs_add_le _ _) le_rfl)
    have t3 : (if i ∈ C then |d i| else 0) - subgrad (E i) * d i ≤ |E i - d i| - |E i| := by
      by_cases hi : i ∈ C
      · simp [hi, hE i hi, subgrad]
      · simp only [hi, ↓reduceIte, zero_sub]
        unfold subgrad
        split_ifs with hp hm
        · have := le_abs_self (E i - d i)
          rw [abs_of_pos hp]
          linarith
        · have := neg_le_abs (E i - d i)
          rw [abs_of_neg hm]
          linarith
        · have hz : E i = 0 := le_antisymm (not_lt.mp hp) (not_lt.mp hm)
          simp [hz]
    have t4 := hnoise i
    linarith
  have hs := sum_le_sum (s := (univ : Finset ι)) fun i _ => hpt i
  simp only [sum_sub_distrib, sum_const, card_univ, nsmul_eq_mul] at hs
  rw [sum_ite_mem, univ_inter] at hs
  have hn' : (0:ℝ) < Fintype.card ι := by exact_mod_cast hn
  have key : (Fintype.card ι:ℝ) * (dist * (a-b))
      ≤ (Fintype.card ι:ℝ) * (2*ε + 2*design + tol) := by
    linarith
  rw [le_div_iff₀ (sub_pos.mpr hab)]
  exact le_of_mul_le_mul_left key hn'

theorem comparison : comparisonTarget := by
  intro r x y xp yp B hx hy
  have e : (∑ k, x k*y k) - (∑ k, (xp k*yp k + (x k-xp k)*yp k + xp k*(y k-yp k)))
      = ∑ k, (x k - xp k) * (y k - yp k) := by
    rw [← sum_sub_distrib]
    exact sum_congr rfl fun k _ => by ring
  rw [e]
  have hpt : ∀ k, |(x k - xp k) * (y k - yp k)|
      ≤ ((x k - xp k)^2 + (y k - yp k)^2) / 2 := by
    intro k
    refine abs_le.mpr ⟨?_, ?_⟩
    · nlinarith [sq_nonneg ((x k - xp k) + (y k - yp k))]
    · nlinarith [sq_nonneg ((x k - xp k) - (y k - yp k))]
  refine (abs_sum_le_sum_abs _ _).trans ((sum_le_sum fun k _ => hpt k).trans ?_)
  rw [← sum_div, sum_add_distrib]
  linarith

end MinorityClean
