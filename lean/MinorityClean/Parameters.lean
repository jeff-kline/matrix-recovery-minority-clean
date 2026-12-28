-- SPDX-License-Identifier: GPL-3.0-only
module

public import MinorityClean.Scalar

/-! For every mass `p > 0` there are detection parameters meeting the grid and budget conditions. -/

@[expose] public noncomputable section

namespace MinorityClean

open Finset Filter

/-- Telescoping primitive dominating the Gaussian envelope. -/
def primitive (x : ℝ) : ℝ := if x ≤ 0 then 4/(1-x) else 9 - 4/x

lemma inv_sq_le (d : ℝ) (hd : 1 ≤ d) : 1/(d^2/2+1) ≤ 4/(d*(d+1)) := by
  have h0 : 0 < d := by linarith
  rw [div_le_div_iff₀ (by positivity) (by positivity)]
  nlinarith [sq_nonneg (d - 1/2)]

lemma envelope_le_inv (x : ℝ) : envelope x ≤ 1/(x^2/2+1) := by
  unfold envelope
  rw [neg_div, Real.exp_neg, one_div]
  exact inv_anti₀ (by positivity) (Real.add_one_le_exp _)

lemma envelope_le_step (x : ℝ) (hx : x ≤ -1 ∨ x = 0 ∨ 1 ≤ x) :
    envelope x ≤ primitive (x+1) - primitive x := by
  rcases hx with h | h | h
  · have h1 : x + 1 ≤ 0 := by linarith
    have h2 : x ≤ 0 := by linarith
    have hb := inv_sq_le (-x) (by linarith)
    rw [neg_sq] at hb
    have e : primitive (x+1) - primitive x = 4/((-x)*((-x)+1)) := by
      unfold primitive
      simp only [h1, h2, ↓reduceIte]
      have a1 : -x ≠ 0 := by linarith
      have a2 : -x + 1 ≠ 0 := by linarith
      have a3 : 1 - x ≠ 0 := by linarith
      have a4 : 1 - (x+1) = -x := by ring
      have a5 : 1 - x = -x + 1 := by ring
      rw [a4, a5, div_sub_div _ _ a1 a2]
      congr 1
      ring
    rw [e]
    exact (envelope_le_inv x).trans hb
  · subst h
    have e : primitive (0+1) - primitive 0 = 1 := by
      norm_num [primitive]
    rw [e]
    simp [envelope]
  · have h1 : ¬ x + 1 ≤ 0 := by linarith
    have h2 : ¬ x ≤ 0 := by linarith
    have e : primitive (x+1) - primitive x = 4/(x*(x+1)) := by
      unfold primitive
      simp only [h1, h2, ↓reduceIte]
      have a1 : x ≠ 0 := by linarith
      have a2 : x + 1 ≠ 0 := by linarith
      field_simp
      ring
    rw [e]
    exact (envelope_le_inv x).trans (inv_sq_le x h)

lemma primitive_le (x : ℝ) : primitive x ≤ 9 := by
  unfold primitive
  split_ifs with h
  · have h1 : 0 < 1 - x := by linarith
    rw [div_le_iff₀ h1]
    linarith
  · have h1 : 0 ≤ 4/x := div_nonneg (by norm_num) (le_of_lt (not_le.mp h))
    linarith

lemma primitive_nonneg_of_nonpos (x : ℝ) (hx : x ≤ 0) : 0 ≤ primitive x := by
  unfold primitive
  simp only [hx, ↓reduceIte]
  exact div_nonneg (by norm_num) (by linarith)

lemma sum_envelope_le (n h : ℕ) :
    ∑ k ∈ range n, envelope ((k:ℝ) - h) ≤ 9 := by
  have hstep : ∀ k ∈ range n, envelope ((k:ℝ) - h)
      ≤ primitive (((k+1 : ℕ) : ℝ) - h) - primitive ((k:ℝ) - h) := by
    intro k _
    have e : ((k+1 : ℕ) : ℝ) - h = ((k:ℝ) - h) + 1 := by
      push_cast
      ring
    rw [e]
    apply envelope_le_step
    rcases Nat.lt_trichotomy k h with hlt | heq | hgt
    · left
      have : (k:ℝ) + 1 ≤ h := by exact_mod_cast hlt
      linarith
    · right; left
      rw [heq, sub_self]
    · right; right
      have : (h:ℝ) + 1 ≤ k := by exact_mod_cast hgt
      linarith
  refine (sum_le_sum hstep).trans ?_
  rw [sum_range_sub (fun k : ℕ => primitive ((k:ℝ) - h))]
  have h1 := primitive_le ((n:ℝ) - h)
  have h2 := primitive_nonneg_of_nonpos (((0:ℕ):ℝ) - h) (by simp)
  linarith

lemma gridOK_of_large (L : ℕ) (p : ℝ) (h : 36 ≤ p * ((L:ℝ)+1)) : gridOK L p := by
  unfold gridOK
  have hrow : ∀ j : Fin (L+1),
      ∑ k : Fin (L+1), envelope ((k.val : ℝ) - j.val) ≤ 9 := by
    intro j
    rw [Fin.sum_univ_eq_sum_range (fun k : ℕ => envelope ((k : ℝ) - j.val))]
    exact sum_envelope_le _ _
  rw [sum_comm]
  refine (sum_le_sum fun j _ => hrow j).trans ?_
  rw [sum_const, card_univ, Fintype.card_fin, nsmul_eq_mul]
  push_cast
  have h1 := mul_le_mul_of_nonneg_right h (show 0 ≤ (L:ℝ)+1 by positivity)
  linarith

theorem detection_parameters (p : ℝ) (hp : 0 < p) :
    ∃ L m : ℕ, 0 < L ∧ 0 < m ∧ Even m ∧ ∃ κ : ℝ, 0 < κ ∧ gridOK L p ∧ budget L m κ p := by
  obtain ⟨L, hL⟩ := exists_nat_ge (36/p)
  have h36 : (0:ℝ) < 36/p := by positivity
  have hLpos : 0 < L := by exact_mod_cast lt_of_lt_of_le h36 hL
  have hgrid : gridOK L p := by
    apply gridOK_of_large
    rw [div_le_iff₀ hp] at hL
    linarith
  have ht := (Real.summable_pow_div_factorial (2 * (L:ℝ)^2)).tendsto_atTop_zero
  have hsmall := ht.eventually (gt_mem_nhds (show (0:ℝ) < p/32 by positivity))
  obtain ⟨n, hn, hn1⟩ := (hsmall.and (eventually_ge_atTop 1)).exists
  have hmu : mu (2*n) ≠ 0 := by
    intro h
    have h2 := mu_even_factorial n
    rw [h, mul_zero] at h2
    exact Nat.cast_ne_zero.mpr (Nat.factorial_ne_zero _) h2
  have hid : (2 * (L:ℝ))^(2*n) / ((2*n).factorial : ℝ) * mu (2*n)
      = (2 * (L:ℝ)^2)^n / (n.factorial : ℝ) := by
    rw [div_mul_eq_mul_div, mu_even_factorial n, mul_div_mul_right _ _ hmu, pow_mul,
      show (2 * (L:ℝ))^2 = 2 * (2 * (L:ℝ)^2) by ring, mul_pow,
      mul_div_mul_left _ _ (pow_ne_zero n (two_ne_zero' ℝ))]
  obtain ⟨A, hA⟩ : ∃ A : ℝ, A = (2 * (L:ℝ))^(2*n) / ((2*n).factorial : ℝ) * loss (2*n)
      + ∑ a ∈ range (2*n), (2 * (L:ℝ))^a / (a.factorial : ℝ) * loss a := ⟨_, rfl⟩
  obtain ⟨κ, hκdef⟩ : ∃ κ : ℝ, κ = (p/16) / (1 + |A|) := ⟨_, rfl⟩
  have hden : 0 < 1 + |A| := by positivity
  have hκ : 0 < κ := by
    rw [hκdef]
    positivity
  have hκA : κ * A ≤ p/16 := by
    have h1 : κ * (1 + |A|) = p/16 := by
      rw [hκdef, div_mul_cancel₀ _ hden.ne']
    have h2 : κ * A ≤ κ * (1 + |A|) :=
      mul_le_mul_of_nonneg_left (by linarith [le_abs_self A]) hκ.le
    linarith
  refine ⟨L, 2*n, hLpos, by omega, even_two_mul n, κ, hκ, hgrid, ?_⟩
  unfold budget
  have e : (2 * (L:ℝ))^(2*n) / ((2*n).factorial : ℝ) * (2 * mu (2*n) + κ * loss (2*n))
        + κ * (∑ a ∈ range (2*n), (2 * (L:ℝ))^a / (a.factorial : ℝ) * loss a)
      = 2 * ((2 * (L:ℝ))^(2*n) / ((2*n).factorial : ℝ) * mu (2*n)) + κ * A := by
    rw [hA]
    ring
  rw [e, hid]
  linarith

theorem scalar_detection_uniform (p : ℝ) (hp : 0 < p) :
    ∃ L m : ℕ, ∃ κ : ℝ, 0 < L ∧ 0 < m ∧ 0 < κ ∧
      ∀ (N : ℕ) (lam : ℝ) (C : Finset (Fin N)) (z g : Fin N → ℝ),
        0 < N → 1 ≤ lam → lam ≤ 2 → atom (fun j => z j + lam * g j) C L p →
        ∃ l ≤ L, ∃ a < m, κ < ‖defect (moment z g l) a‖ := by
  obtain ⟨L, m, hL, hm, heven, κ, hκ, hgrid, hbud⟩ := detection_parameters p hp
  exact ⟨L, m, κ, hL, hm, hκ, fun N lam C z g hN h1 h2 ha =>
    scalar_detection N L m p κ lam C z g hN hL hm heven hp hκ h1 h2 hgrid hbud ha⟩

end MinorityClean
