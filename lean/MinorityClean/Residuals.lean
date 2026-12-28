-- SPDX-License-Identifier: GPL-3.0-only
module

public import MinorityClean.Columns

/-! Surplus detection from residuals, clean entries and row vectors. -/

@[expose] public section

namespace MinorityClean

open Finset

theorem surplus_column_exists (N L m d : ℕ) (r K2 D κ p : ℝ) (s2 v lam : Fin N → ℝ)
    (C : Fin N → Finset (Fin N)) (z : Fin N → Fin N → ℝ) (u x : Fin N → Fin d → ℝ)
    (hN : 0 < N) (hL : 0 < L) (hm : 0 < m) (heven : Even m) (hp : 0 < p) (hκ : 0 < κ)
    (hgrid : gridOK L p) (hbud : budget L m κ p)
    (hr : 0 < r) (hK : 0 < K2) (hD : 0 < D) (hd0 : 0 < d)
    (hs : ∀ i, s2 i ≤ K2) (hsum : (N : ℝ) ≤ r * ∑ i, s2 i)
    (hv : ∀ i, 0 ≤ v i) (hvsum : 4 * r * K2 * (∑ i, v i) ≤ N)
    (hlam : ∀ i, retained r s2 v i → 1 ≤ lam i ∧ lam i ≤ 2)
    (hatom : ∀ i, retained r s2 v i →
      atom (fun j => z i j + lam i * rowDir u x i j) (C i) L p)
    (hu : ∀ i, retained r s2 v i → ∑ k, (u i k)^2 = 1)
    (hd : (d : ℝ) ≤ D * r) :
    ∃ k : Fin d, κ^2 * N ≤ 2 * K2 * D * r^2 * ∑ i, colEnergy L m z u x i k := by
  have hN' : (0:ℝ) < N := by exact_mod_cast hN
  obtain ⟨k, _, hk⟩ := exists_max_image (univ : Finset (Fin d))
    (fun k => ∑ i, colEnergy L m z u x i k) ⟨⟨0, hd0⟩, mem_univ _⟩
  refine ⟨k, ?_⟩
  obtain ⟨M, hM⟩ : ∃ M : ℝ, M = ∑ i, colEnergy L m z u x i k := ⟨_, rfl⟩
  have hM0 : 0 ≤ M := by
    rw [hM]
    exact sum_nonneg fun i _ => sum_nonneg fun l _ => sum_nonneg fun a _ => sq_nonneg _
  have hop : (Real.sqrt (M / N))^2 = M / N := Real.sq_sqrt (div_nonneg hM0 hN'.le)
  have hcol : ∀ k', ∑ i, colEnergy L m z u x i k' ≤ (N : ℝ) * (Real.sqrt (M / N))^2 := by
    intro k'
    rw [hop, mul_div_cancel₀ _ hN'.ne', hM]
    exact hk k' (mem_univ _)
  have h := surplus_detection_columns N L m d r K2 D κ (Real.sqrt (M / N)) p s2 v lam C z u x
    hN hL hm heven hp hκ hgrid hbud hr hK hD hs hsum hv hvsum hlam hatom hu hd hcol
  rw [hop] at h
  have h2 := mul_le_mul_of_nonneg_right h hN'.le
  rw [mul_assoc (2 * K2 * D * r^2), div_mul_cancel₀ _ hN'.ne', hM] at h2
  exact h2

lemma dyadic_scale (t0 s : ℝ) (h0 : t0 ≤ s) (T : ℕ) (hT : s < t0 * 2^T) :
    ∃ n ≤ T, t0 * 2^n ≤ s ∧ s < 2 * (t0 * 2^n) := by
  induction T with
  | zero =>
    rw [pow_zero, mul_one] at hT
    exact absurd h0 (not_le.mpr hT)
  | succ T ih =>
    by_cases h : s < t0 * 2^T
    · obtain ⟨n, hn, h'⟩ := ih h
      exact ⟨n, Nat.le_succ_of_le hn, h'⟩
    · refine ⟨T, Nat.le_succ T, not_lt.mp h, ?_⟩
      rw [pow_succ] at hT
      linarith

theorem surplus_detection_residuals (N L m d T : ℕ) (r K2 D κ op p t0 : ℝ)
    (b x : Fin N → Fin d → ℝ) (R E : Fin N → Fin N → ℝ) (C : Fin N → Finset (Fin N))
    (hN : 0 < N) (hL : 0 < L) (hm : 0 < m) (heven : Even m) (hp : 0 < p) (hκ : 0 < κ)
    (hgrid : gridOK L p) (hbud : budget L m κ p)
    (hr : 0 < r) (hK : 0 < K2) (hD : 0 < D) (hK2r : K2 ≤ r^2)
    (hs : ∀ i, ∑ k, (b i k)^2 ≤ K2)
    (hsum : (N : ℝ) ≤ r * ∑ i, ∑ k, (b i k)^2)
    (hC : ∀ i, p * N ≤ ((C i).card : ℝ)) (hE : ∀ i, ∀ j ∈ C i, E i j = 0)
    (hΔ : 4 * K2 * r^5 * ∑ i, ∑ j, (R i j + ∑ k, b i k * x j k - E i j)^2 ≤ (N : ℝ)^2)
    (hLr : 1024 * (L : ℝ)^2 ≤ p^2 * r^3)
    (ht0 : 0 < t0) (ht0r : 16 * r * t0^2 = 1) (hT : r < t0 * 2^T)
    (hd : (d : ℝ) ≤ D * r)
    (hcol : ∀ k, ∑ i, ∑ n ∈ Finset.range (T+1),
        colEnergy L m (fun i j => R i j / (t0 * 2^n))
          (fun i k => b i k / Real.sqrt (∑ k', (b i k')^2)) x i k ≤ (N : ℝ) * op^2) :
    κ^2 ≤ 2 * K2 * D * r^2 * op^2 := by
  have hN' : (0:ℝ) < N := by exact_mod_cast hN
  obtain ⟨s2, hs2⟩ : ∃ f : Fin N → ℝ, f = fun i => ∑ k, (b i k)^2 := ⟨_, rfl⟩
  obtain ⟨v, hvdef⟩ : ∃ f : Fin N → ℝ,
      f = fun i => r^4 * (∑ j, (R i j + ∑ k, b i k * x j k - E i j)^2) / N := ⟨_, rfl⟩
  have hs2i : ∀ i, s2 i = ∑ k, (b i k)^2 := fun i => by rw [hs2]
  have hvi : ∀ i, v i = r^4 * (∑ j, (R i j + ∑ k, b i k * x j k - E i j)^2) / N :=
    fun i => by rw [hvdef]
  have hbig : ∀ i, retained r s2 v i → 4 * t0^2 ≤ s2 i := by
    intro i hi
    have h : 4 * r * (4 * t0^2) ≤ 4 * r * s2 i := by
      have := hi.1
      linarith
    exact le_of_mul_le_mul_left h (by positivity)
  have hscale : ∀ i, ∃ n, n ≤ T ∧ (retained r s2 v i →
      t0 * 2^n ≤ Real.sqrt (s2 i) ∧ Real.sqrt (s2 i) < 2 * (t0 * 2^n)) := by
    intro i
    by_cases hi : retained r s2 v i
    · have h2 : 2 * t0 ≤ Real.sqrt (s2 i) := by
        apply Real.le_sqrt_of_sq_le
        have := hbig i hi
        linarith
      have h3 : Real.sqrt (s2 i) ≤ r := by
        have h4 : s2 i ≤ r^2 := by
          rw [hs2i]
          exact (hs i).trans hK2r
        exact (Real.sqrt_le_sqrt h4).trans_eq (Real.sqrt_sq hr.le)
      obtain ⟨n, hn, h⟩ := dyadic_scale t0 (Real.sqrt (s2 i)) (by linarith) T
        (lt_of_le_of_lt h3 hT)
      exact ⟨n, hn, fun _ => h⟩
    · exact ⟨0, Nat.zero_le _, fun h => absurd h hi⟩
  choose n hnT hn using hscale
  have hpos : ∀ i, retained r s2 v i → 0 < s2 i := by
    intro i hi
    have h1 : 0 < 4 * t0^2 := by positivity
    exact lt_of_lt_of_le h1 (hbig i hi)
  refine surplus_detection_columns N L m d r K2 D κ op p s2 v
    (fun i => Real.sqrt (s2 i) / (t0 * 2^(n i))) C
    (fun i j => R i j / (t0 * 2^(n i)))
    (fun i k => b i k / Real.sqrt (∑ k', (b i k')^2)) x
    hN hL hm heven hp hκ hgrid hbud hr hK hD ?_ ?_ ?_ ?_ ?_ ?_ ?_ hd ?_
  · intro i
    rw [hs2i]
    exact hs i
  · simp only [hs2i]
    exact hsum
  · intro i
    rw [hvi]
    exact div_nonneg (mul_nonneg (by positivity) (sum_nonneg fun _ _ => sq_nonneg _)) hN'.le
  · simp only [hvi]
    rw [← sum_div, ← mul_sum]
    obtain ⟨S, hS⟩ : ∃ S : ℝ,
        S = ∑ i, ∑ j, (R i j + ∑ k, b i k * x j k - E i j)^2 := ⟨_, rfl⟩
    rw [← hS] at hΔ ⊢
    rw [show 4 * r * K2 * (r^4 * S / N) = 4 * K2 * r^5 * S / N by ring, div_le_iff₀ hN', ← sq]
    exact hΔ
  · intro i hi
    have ht : 0 < t0 * 2^(n i) := by positivity
    obtain ⟨h1, h2⟩ := hn i hi
    constructor
    · rw [le_div_iff₀ ht, one_mul]
      exact h1
    · rw [div_le_iff₀ ht]
      exact h2.le
  · intro i hi
    have ht : 0 < t0 * 2^(n i) := by positivity
    have hs0 : 0 < Real.sqrt (s2 i) := Real.sqrt_pos.mpr (hpos i hi)
    have h16 : 1 ≤ 16 * r * (t0 * 2^(n i))^2 := by
      have h1 : t0 ≤ t0 * 2^(n i) :=
        le_mul_of_one_le_right ht0.le (one_le_pow₀ one_le_two)
      have h2 := mul_le_mul_of_nonneg_left (pow_le_pow_left₀ ht0.le h1 2)
        (show 0 ≤ 16 * r by positivity)
      linarith
    have hL2 : 64 * (L:ℝ)^2 ≤ p^2 * r^4 * (t0 * 2^(n i))^2 := by
      have h := mul_le_mul_of_nonneg_left h16 (show 0 ≤ p^2 * r^3 by positivity)
      linarith
    have hθ : ∀ j ∈ C i, R i j / (t0 * 2^(n i))
        + Real.sqrt (s2 i) / (t0 * 2^(n i))
          * rowDir (fun i k => b i k / Real.sqrt (∑ k', (b i k')^2)) x i j
        = (R i j + ∑ k, b i k * x j k - E i j) / (t0 * 2^(n i)) := by
      intro j hj
      have hrow : Real.sqrt (s2 i)
          * rowDir (fun i k => b i k / Real.sqrt (∑ k', (b i k')^2)) x i j
          = ∑ k, b i k * x j k := by
        unfold rowDir
        rw [mul_sum]
        refine sum_congr rfl fun k _ => ?_
        dsimp only
        rw [← hs2i, ← mul_assoc, mul_div_cancel₀ _ hs0.ne']
      rw [hE i j hj, sub_zero, div_mul_eq_mul_div, hrow, add_div]
    refine clean_rms_atom N L p (v i) (C i) _ hp (hC i) hi.2 ?_
    have hterm : ∀ j ∈ C i, (8 * (L:ℝ) * |R i j / (t0 * 2^(n i))
        + Real.sqrt (s2 i) / (t0 * 2^(n i))
          * rowDir (fun i k => b i k / Real.sqrt (∑ k', (b i k')^2)) x i j|)^2
        ≤ p^2 * r^4 * (R i j + ∑ k, b i k * x j k - E i j)^2 := by
      intro j hj
      rw [hθ j hj, mul_pow, sq_abs, div_pow, ← mul_div_assoc, div_le_iff₀ (pow_pos ht 2)]
      have h := mul_le_mul_of_nonneg_right hL2
        (sq_nonneg (R i j + ∑ k, b i k * x j k - E i j))
      linarith
    refine (sum_le_sum hterm).trans ?_
    refine (sum_le_sum_of_subset_of_nonneg (subset_univ (C i))
      fun _ _ _ => mul_nonneg (by positivity) (sq_nonneg _)).trans (le_of_eq ?_)
    have e : (N:ℝ) * v i = r^4 * ∑ j, (R i j + ∑ k, b i k * x j k - E i j)^2 := by
      rw [hvi, mul_div_cancel₀ _ hN'.ne']
    rw [← mul_sum, show (N:ℝ) * p^2 * v i = p^2 * ((N:ℝ) * v i) by ring, e, mul_assoc]
  · intro i hi
    have h := hpos i hi
    rw [hs2i] at h
    simp only [div_pow]
    rw [← sum_div, Real.sq_sqrt h.le, div_self h.ne']
  · intro k
    refine (sum_le_sum fun i _ => ?_).trans (hcol k)
    exact single_le_sum
      (f := fun n' => colEnergy L m (fun i j => R i j / (t0 * 2^n'))
        (fun i k => b i k / Real.sqrt (∑ k', (b i k')^2)) x i k)
      (fun _ _ => sum_nonneg fun _ _ => sum_nonneg fun _ _ => sq_nonneg _)
      (mem_range.mpr (Nat.lt_succ_of_le (hnT i)))

end MinorityClean
