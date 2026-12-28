-- SPDX-License-Identifier: GPL-3.0-only
module

public import MinorityClean.Theorems

/-! From contracted tests along row directions to a bound on the basis columns. -/

@[expose] public noncomputable section

namespace MinorityClean

open Finset

/-- Coordinates of the samples along the direction of row `i`. -/
def rowDir {N d : ℕ} (u : Fin N → Fin d → ℝ) (x : Fin N → Fin d → ℝ) (i : Fin N) : Fin N → ℝ :=
  fun j => ∑ k, u i k * x j k

/-- Row `i` of the test applied to the `k`-th basis vector, contracted on its output. -/
def colTest {N d : ℕ} (z : Fin N → Fin N → ℝ) (u x : Fin N → Fin d → ℝ) (i : Fin N)
    (l a : ℕ) (k : Fin d) : ℂ :=
  (∑ j, phase (l * z i j) * ((x j k : ℂ) * (rowDir u x i j : ℂ)^a
    - (a : ℂ) * (u i k : ℂ) * (rowDir u x i j : ℂ)^(a-1))) / (N : ℂ)

/-- Squared norm of the `k`-th basis column in row `i`, over all frequencies and degrees. -/
def colEnergy {N d : ℕ} (L m : ℕ) (z : Fin N → Fin N → ℝ) (u x : Fin N → Fin d → ℝ)
    (i : Fin N) (k : Fin d) : ℝ :=
  ∑ l ∈ Finset.range (L+1), ∑ a ∈ Finset.range m, ‖colTest z u x i l a k‖^2

lemma col_contraction {N d : ℕ} (z : Fin N → Fin N → ℝ) (u x : Fin N → Fin d → ℝ) (i : Fin N)
    (l a : ℕ) (hu : ∑ k, (u i k)^2 = 1) :
    ∑ k, (u i k : ℂ) * colTest z u x i l a k
      = defect (moment (z i) (rowDir u x i) l) a := by
  have h1 : ∀ j, ∑ k, (u i k : ℂ) * (x j k : ℂ) = (rowDir u x i j : ℂ) := by
    intro j
    unfold rowDir
    push_cast
    rfl
  have h2 : ∑ k, (u i k : ℂ) * (u i k : ℂ) = 1 := by
    have h := congrArg (fun t : ℝ => (t : ℂ)) hu
    simpa [pow_two] using h
  have hj : ∀ j, ∑ k, (u i k : ℂ) * (phase (l * z i j)
        * ((x j k : ℂ) * (rowDir u x i j : ℂ)^a
          - (a : ℂ) * (u i k : ℂ) * (rowDir u x i j : ℂ)^(a-1)))
      = phase (l * z i j) * (rowDir u x i j : ℂ)^(a+1)
        - (a : ℂ) * (phase (l * z i j) * (rowDir u x i j : ℂ)^(a-1)) := by
    intro j
    calc
      _ = ∑ k, (phase (l * z i j) * (rowDir u x i j : ℂ)^a * ((u i k : ℂ) * (x j k : ℂ))
            - phase (l * z i j) * (a : ℂ) * (rowDir u x i j : ℂ)^(a-1)
              * ((u i k : ℂ) * (u i k : ℂ))) := sum_congr rfl fun k _ => by ring
      _ = phase (l * z i j) * (rowDir u x i j : ℂ)^a * ∑ k, (u i k : ℂ) * (x j k : ℂ)
            - phase (l * z i j) * (a : ℂ) * (rowDir u x i j : ℂ)^(a-1)
              * ∑ k, (u i k : ℂ) * (u i k : ℂ) := by
          rw [sum_sub_distrib, ← mul_sum, ← mul_sum]
      _ = _ := by
          rw [h1, h2, pow_succ]
          ring
  unfold colTest defect moment
  calc
    _ = (∑ k, ∑ j, (u i k : ℂ) * (phase (l * z i j)
          * ((x j k : ℂ) * (rowDir u x i j : ℂ)^a
            - (a : ℂ) * (u i k : ℂ) * (rowDir u x i j : ℂ)^(a-1)))) / (N : ℂ) := by
        rw [sum_div]
        refine sum_congr rfl fun k _ => ?_
        rw [← mul_sum, mul_div_assoc]
    _ = (∑ j, (phase (l * z i j) * (rowDir u x i j : ℂ)^(a+1)
          - (a : ℂ) * (phase (l * z i j) * (rowDir u x i j : ℂ)^(a-1)))) / (N : ℂ) := by
        rw [sum_comm]
        congr 1
        exact sum_congr rfl fun j _ => hj j
    _ = _ := by rw [sum_sub_distrib, ← mul_sum, sub_div, mul_div_assoc]

lemma norm_sq_sum_le_of_unit {d : ℕ} (u : Fin d → ℝ) (b : Fin d → ℂ) (hu : ∑ k, (u k)^2 = 1) :
    ‖∑ k, (u k : ℂ) * b k‖^2 ≤ ∑ k, ‖b k‖^2 := by
  have h1 : ‖∑ k, (u k : ℂ) * b k‖ ≤ ∑ k, |u k| * ‖b k‖ := by
    refine (norm_sum_le _ _).trans (le_of_eq (sum_congr rfl fun k _ => ?_))
    rw [norm_mul, Complex.norm_real, Real.norm_eq_abs]
  have h2 := sum_mul_sq_le_sq_mul_sq univ (fun k => |u k|) (fun k => ‖b k‖)
  simp only [sq_abs] at h2
  rw [hu, one_mul] at h2
  exact (pow_le_pow_left₀ (norm_nonneg _) h1 2).trans h2

theorem surplus_detection_columns (N L m d : ℕ) (r K2 D κ op p : ℝ) (s2 v lam : Fin N → ℝ)
    (C : Fin N → Finset (Fin N)) (z : Fin N → Fin N → ℝ) (u x : Fin N → Fin d → ℝ)
    (hN : 0 < N) (hL : 0 < L) (hm : 0 < m) (heven : Even m) (hp : 0 < p) (hκ : 0 < κ)
    (hgrid : gridOK L p) (hbud : budget L m κ p)
    (hr : 0 < r) (hK : 0 < K2) (hD : 0 < D)
    (hs : ∀ i, s2 i ≤ K2) (hsum : (N : ℝ) ≤ r * ∑ i, s2 i)
    (hv : ∀ i, 0 ≤ v i) (hvsum : 4 * r * K2 * (∑ i, v i) ≤ N)
    (hlam : ∀ i, retained r s2 v i → 1 ≤ lam i ∧ lam i ≤ 2)
    (hatom : ∀ i, retained r s2 v i →
      atom (fun j => z i j + lam i * rowDir u x i j) (C i) L p)
    (hu : ∀ i, retained r s2 v i → ∑ k, (u i k)^2 = 1)
    (hd : (d : ℝ) ≤ D * r)
    (hcol : ∀ k, ∑ i, colEnergy L m z u x i k ≤ (N : ℝ) * op^2) :
    κ^2 ≤ 2 * K2 * D * r^2 * op^2 := by
  refine surplus_detection N L m r K2 D κ op p s2 v
    (fun i => ∑ k, colEnergy L m z u x i k) lam C z (fun i => rowDir u x i)
    hN hL hm heven hp hκ hgrid hbud hr hK hD hs hsum hv hvsum ?_ hlam hatom ?_ ?_
  · intro i
    exact sum_nonneg fun k _ => sum_nonneg fun l _ => sum_nonneg fun a _ => sq_nonneg _
  · intro i hi l hl a ha
    rw [← col_contraction z u x i l a (hu i hi)]
    refine (norm_sq_sum_le_of_unit (u i) _ (hu i hi)).trans (sum_le_sum fun k _ => ?_)
    have h1 : ‖colTest z u x i l a k‖^2 ≤ ∑ a' ∈ range m, ‖colTest z u x i l a' k‖^2 :=
      single_le_sum (f := fun a' => ‖colTest z u x i l a' k‖^2)
        (fun _ _ => sq_nonneg _) (mem_range.mpr ha)
    exact h1.trans (single_le_sum
      (f := fun l' => ∑ a' ∈ range m, ‖colTest z u x i l' a' k‖^2)
      (fun _ _ => sum_nonneg fun _ _ => sq_nonneg _) (mem_range.mpr (Nat.lt_succ_of_le hl)))
  · rw [sum_comm]
    refine (sum_le_sum fun k _ => hcol k).trans ?_
    rw [sum_const, card_univ, Fintype.card_fin, nsmul_eq_mul]
    have h := mul_le_mul_of_nonneg_right hd (show 0 ≤ (N : ℝ) * op^2 by positivity)
    linarith

end MinorityClean
