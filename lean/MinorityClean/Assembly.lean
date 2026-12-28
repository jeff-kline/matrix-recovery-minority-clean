-- SPDX-License-Identifier: GPL-3.0-only
module

public import MinorityClean.Parameters
public import MinorityClean.Frames
public import MinorityClean.Residuals
public import MinorityClean.Tensor

/-! Surplus detection assembled from two orthonormal frames. -/

@[expose] public noncomputable section

namespace MinorityClean

open Finset

/-- The part of the scaled column of `V` orthogonal to the columns of `X`. -/
def frameWitness {N r d : ℕ} (X : Fin N → Fin r → ℝ) (V : Fin N → Fin d → ℝ)
    (α : ℝ) (i : Fin N) (k : Fin d) : ℝ :=
  α * (V i k - ∑ a, X i a * (∑ j, X j a * V j k))

/-- Squared norm of the `k`-th basis column of the raw tensor stack over all scales. -/
def rawColumn {N d : ℕ} (L m T : ℕ) (t0 : ℝ)
    (R : Fin N → Fin N → ℝ) (x : Fin N → Fin d → ℝ) (k : Fin d) : ℝ :=
  ∑ i, ∑ n ∈ range (T+1), ∑ l ∈ range (L+1), ∑ a ∈ range m,
    ∑ w : Fin a → Fin d, ‖rawTest (fun i j => R i j / (t0 * 2^n)) x i l a k w‖^2

/-- Projected surplus detection under explicit frame, leverage, scale and residual bounds. -/
def assembledSurplus : Prop :=
  ∀ (p : ℝ), 0 < p →
  ∃ (L m : ℕ) (κ : ℝ), 0 < L ∧ 0 < m ∧ Even m ∧ 0 < κ ∧
  ∀ (N r d T : ℕ) (K2 D α t0 : ℝ) (X : Fin N → Fin r → ℝ) (V x : Fin N → Fin d → ℝ)
    (R E : Fin N → Fin N → ℝ) (C : Fin N → Finset (Fin N)),
  0 < N → 0 < r → r + 1 ≤ d → (d:ℝ) ≤ D*r →
  0 < K2 → K2 ≤ (r:ℝ)^2 → 0 < D → α^2 * r = (N : ℝ) →
  IsOrthonormalCols X → IsOrthonormalCols V →
  (∀ i, 2 * α^2 * (∑ k, (V i k)^2 + ∑ a, (X i a)^2) ≤ K2) →
  (∀ i, p * N ≤ ((C i).card : ℝ)) → (∀ i, ∀ j ∈ C i, E i j = 0) →
  4 * K2 * (r:ℝ)^5 * (∑ i, ∑ j,
    (R i j + ∑ k, frameWitness X V α i k * x j k - E i j)^2) ≤ (N:ℝ)^2 →
  1024 * (L:ℝ)^2 ≤ p^2 * (r:ℝ)^3 →
  0 < t0 → 16 * (r:ℝ) * t0^2 = 1 → (r:ℝ) < t0 * 2^T →
  ∃ k : Fin d, κ^2 * N ≤ 2 * K2 * D * (r:ℝ)^2 * rawColumn L m T t0 R x k

lemma colTest_le_raw_of_le {N d : ℕ} (z : Fin N → Fin N → ℝ) (u x : Fin N → Fin d → ℝ)
    (i : Fin N) (l a : ℕ) (k : Fin d) (hu : ∑ k, (u i k)^2 ≤ 1) :
    ‖colTest z u x i l a k‖^2 ≤ ∑ w : Fin a → Fin d, ‖rawTest z x i l a k w‖^2 := by
  rw [← raw_contraction]
  have h1 : ‖∑ w : Fin a → Fin d, (wordProd w (u i) : ℂ) * rawTest z x i l a k w‖
      ≤ ∑ w : Fin a → Fin d, |wordProd w (u i)| * ‖rawTest z x i l a k w‖ := by
    refine (norm_sum_le _ _).trans (le_of_eq (sum_congr rfl fun w _ => ?_))
    rw [norm_mul, Complex.norm_real, Real.norm_eq_abs]
  have h2 := sum_mul_sq_le_sq_mul_sq univ (fun w : Fin a → Fin d => |wordProd w (u i)|)
    (fun w => ‖rawTest z x i l a k w‖)
  simp only [sq_abs] at h2
  have hP : ∑ w : Fin a → Fin d, (wordProd w (u i))^2 ≤ 1 := by
    have h := word_prod_sum (a := a) (u i) (u i)
    simp only [← pow_two] at h
    rw [h]
    exact pow_le_one₀ (sum_nonneg fun _ _ => sq_nonneg _) hu
  exact (pow_le_pow_left₀ (norm_nonneg _) h1 2).trans
    (h2.trans (mul_le_of_le_one_left (sum_nonneg fun _ _ => sq_nonneg _) hP))

theorem assembled_surplus : assembledSurplus := by
  intro p hp
  obtain ⟨L, m, hL, hm, heven, κ, hκ, hgrid, hbud⟩ := detection_parameters p hp
  refine ⟨L, m, κ, hL, hm, heven, hκ, ?_⟩
  intro N r d T K2 D α t0 X V x R E C hN hr hrd hd hK hK2r hD hα hX hV hlev hC hE hΔ hLr
    ht0 ht0r hT
  have hN' : (0:ℝ) < N := by exact_mod_cast hN
  have hs : ∀ i, ∑ k, (frameWitness X V α i k)^2 ≤ K2 := fun i =>
    (witness_leverage X V hX hV α i).trans (hlev i)
  have hsum : (N : ℝ) ≤ (r:ℝ) * ∑ i, ∑ k, (frameWitness X V α i k)^2 := by
    have hmass : α^2 ≤ ∑ i, ∑ k, (frameWitness X V α i k)^2 :=
      surplus_witness_mass X V hX hV α hrd
    rw [← hα, mul_comm]
    exact mul_le_mul_of_nonneg_left hmass (Nat.cast_nonneg r)
  have hd0 : 0 < d := by omega
  obtain ⟨k0, _, hk⟩ := exists_max_image (univ : Finset (Fin d))
    (fun k => rawColumn L m T t0 R x k) ⟨⟨0, hd0⟩, mem_univ _⟩
  refine ⟨k0, ?_⟩
  obtain ⟨M, hM⟩ : ∃ M : ℝ, M = rawColumn L m T t0 R x k0 := ⟨_, rfl⟩
  have hM0 : 0 ≤ M := by
    rw [hM]
    unfold rawColumn
    exact sum_nonneg fun _ _ => sum_nonneg fun _ _ => sum_nonneg fun _ _ =>
      sum_nonneg fun _ _ => sum_nonneg fun _ _ => sq_nonneg _
  have hop : (Real.sqrt (M / N))^2 = M / N := Real.sq_sqrt (div_nonneg hM0 hN'.le)
  have hu : ∀ i, ∑ k, (frameWitness X V α i k
      / Real.sqrt (∑ k', (frameWitness X V α i k')^2))^2 ≤ 1 := by
    intro i
    have hS : 0 ≤ ∑ k', (frameWitness X V α i k')^2 := sum_nonneg fun _ _ => sq_nonneg _
    simp only [div_pow]
    rw [← sum_div, Real.sq_sqrt hS]
    exact div_self_le_one _
  have hcol : ∀ k, ∑ i, ∑ n ∈ Finset.range (T+1),
      colEnergy L m (fun i j => R i j / (t0 * 2^n))
        (fun i k => frameWitness X V α i k
          / Real.sqrt (∑ k', (frameWitness X V α i k')^2)) x i k
      ≤ (N : ℝ) * (Real.sqrt (M / N))^2 := by
    intro k
    rw [hop, mul_div_cancel₀ _ hN'.ne', hM]
    refine le_trans ?_ (hk k (mem_univ _))
    unfold rawColumn colEnergy
    exact sum_le_sum fun i _ => sum_le_sum fun n _ => sum_le_sum fun l _ =>
      sum_le_sum fun a _ => colTest_le_raw_of_le _ _ _ i l a k (hu i)
  have h := surplus_detection_residuals N L m d T (r:ℝ) K2 D κ (Real.sqrt (M / N)) p t0
    (frameWitness X V α) x R E C hN hL hm heven hp hκ hgrid hbud (by exact_mod_cast hr) hK hD
    hK2r hs hsum hC hE hΔ hLr ht0 ht0r hT hd hcol
  rw [hop] at h
  have h2 := mul_le_mul_of_nonneg_right h hN'.le
  rw [mul_assoc (2 * K2 * D * (r:ℝ)^2), div_mul_cancel₀ _ hN'.ne', hM] at h2
  exact h2

end MinorityClean
