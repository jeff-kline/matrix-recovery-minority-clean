-- SPDX-License-Identifier: GPL-3.0-only
module

public import MinorityClean.Defs

/-! A positive mass of near-zero phases forces a low frequency above the Gaussian envelope. -/

@[expose] public noncomputable section

namespace MinorityClean

open Finset

/-- Unnormalized frequency kernel. -/
def kernel (L : ℕ) (x : ℝ) : ℂ := ∑ k : Fin (L+1), phase ((k.val : ℝ) * x)

lemma kernel_lower (L : ℕ) (x : ℝ) :
    ((L:ℝ)+1)^2 * (1 - 2 * (L:ℝ) * |x|) ≤ ‖kernel L x‖^2 := by
  have hterm : ∀ k : Fin (L+1), ‖phase ((k.val : ℝ) * x) - 1‖ ≤ (L:ℝ) * |x| := by
    intro k
    refine le_trans (Real.norm_exp_I_mul_ofReal_sub_one_le) ?_
    rw [Real.norm_eq_abs, abs_mul, Nat.abs_cast]
    have hk : (k.val : ℝ) ≤ (L:ℝ) := by exact_mod_cast Nat.le_of_lt_succ k.isLt
    exact mul_le_mul_of_nonneg_right hk (abs_nonneg _)
  have hdiff : ‖kernel L x - ((L:ℂ)+1)‖ ≤ ((L:ℝ)+1) * ((L:ℝ) * |x|) := by
    have e : kernel L x - ((L:ℂ)+1) = ∑ k : Fin (L+1), (phase ((k.val : ℝ) * x) - 1) := by
      rw [kernel, sum_sub_distrib]
      simp
    rw [e]
    refine (norm_sum_le _ _).trans ?_
    refine (sum_le_sum fun k _ => hterm k).trans ?_
    exact le_of_eq (by simp)
  have hq : ‖(L:ℂ)+1‖ = (L:ℝ)+1 := by exact_mod_cast Complex.norm_natCast (L+1)
  have htri := norm_sub_norm_le ((L:ℂ)+1) (kernel L x)
  rw [norm_sub_rev, hq] at htri
  have hlow : ((L:ℝ)+1) * (1 - (L:ℝ) * |x|) ≤ ‖kernel L x‖ := by linarith
  by_cases h : 0 ≤ 1 - (L:ℝ) * |x|
  · have h0 : 0 ≤ ((L:ℝ)+1) * (1 - (L:ℝ) * |x|) := mul_nonneg (by positivity) h
    have hsq := pow_le_pow_left₀ h0 hlow 2
    have hx : 0 ≤ ((L:ℝ)+1)^2 * ((L:ℝ) * |x|)^2 := by positivity
    nlinarith
  · have h1 : 1 - 2 * (L:ℝ) * |x| ≤ 0 := by
      have : 0 ≤ (L:ℝ) * |x| := by positivity
      linarith
    exact (mul_nonpos_of_nonneg_of_nonpos (sq_nonneg _) h1).trans (sq_nonneg _)

lemma norm_sq_kernel (L : ℕ) (x : ℝ) :
    ‖kernel L x‖^2 =
      ∑ k : Fin (L+1), ∑ h : Fin (L+1), (phase (((k.val : ℝ) - h.val) * x)).re := by
  have e : ((‖kernel L x‖^2 : ℝ) : ℂ) =
      ∑ k : Fin (L+1), ∑ h : Fin (L+1), phase (((k.val : ℝ) - h.val) * x) := by
    rw [Complex.ofReal_pow, ← Complex.mul_conj']
    unfold kernel
    rw [map_sum, sum_mul_sum]
    refine sum_congr rfl fun k _ => sum_congr rfl fun h _ => ?_
    rw [conj_phase, ← phase_add]
    congr 1
    ring
  have e' := congrArg Complex.re e
  rw [Complex.ofReal_re] at e'
  rw [e', Complex.re_sum]
  exact sum_congr rfl fun k _ => Complex.re_sum _ _

theorem atom_fourier (N L : ℕ) (p : ℝ) (C : Finset (Fin N)) (θ : Fin N → ℝ)
    (hN : 0 < N) (_hL : 0 < L) (hp : 0 < p) (hgrid : gridOK L p) (hatom : atom θ C L p) :
    ∃ l : ℕ, 1 ≤ l ∧ l ≤ L ∧
      envelope l + p/8 < ‖(∑ j, phase (l * θ j)) / (N : ℂ)‖ := by
  by_contra hcon
  have hN' : (0:ℝ) < N := by exact_mod_cast hN
  have hsmall : ∀ d : ℕ, 1 ≤ d → d ≤ L →
      ‖∑ j, phase ((d:ℝ) * θ j)‖ ≤ (N:ℝ) * (envelope d + p/8) := by
    intro d h1 h2
    have h : ‖(∑ j, phase ((d:ℝ) * θ j)) / (N : ℂ)‖ ≤ envelope d + p/8 :=
      le_of_not_gt fun hc => hcon ⟨d, h1, h2, hc⟩
    rw [norm_div, Complex.norm_natCast, div_le_iff₀ hN'] at h
    linarith
  have hpair : ∀ k h : Fin (L+1),
      (∑ j, phase (((k.val : ℝ) - h.val) * θ j)).re
        ≤ (N:ℝ) * (envelope ((k.val : ℝ) - h.val) + p/8) := by
    intro k h
    have hk := k.isLt
    have hh := h.isLt
    rcases lt_trichotomy k.val h.val with hlt | heq | hgt
    · have hd : (k.val : ℝ) - h.val = -(((h.val - k.val : ℕ)) : ℝ) := by
        rw [Nat.cast_sub hlt.le]
        ring
      have hc : ∑ j, phase (-(((h.val - k.val : ℕ)) : ℝ) * θ j)
          = (starRingEnd ℂ) (∑ j, phase ((((h.val - k.val : ℕ)) : ℝ) * θ j)) := by
        rw [map_sum]
        refine sum_congr rfl fun j _ => ?_
        rw [conj_phase, neg_mul]
      have he : envelope (-(((h.val - k.val : ℕ)) : ℝ))
          = envelope (((h.val - k.val : ℕ)) : ℝ) := by
        unfold envelope
        rw [neg_sq]
      rw [hd, hc, he, Complex.conj_re]
      exact (Complex.re_le_norm _).trans (hsmall _ (by omega) (by omega))
    · have hd : (k.val : ℝ) - h.val = 0 := by rw [heq, sub_self]
      have hs : ∑ j, phase (0 * θ j) = (N:ℂ) := by simp [phase_zero]
      have he : envelope 0 = 1 := by simp [envelope]
      rw [hd, hs, he, Complex.natCast_re]
      have : 0 ≤ (N:ℝ) * (p/8) := by positivity
      linarith
    · have hd : (k.val : ℝ) - h.val = (((k.val - h.val : ℕ)) : ℝ) := by
        rw [Nat.cast_sub hgt.le]
      rw [hd]
      exact (Complex.re_le_norm _).trans (hsmall _ (by omega) (by omega))
  have hlower : ((L:ℝ)+1)^2 * ((C.card : ℝ) - 2 * (L:ℝ) * ∑ j ∈ C, |θ j|)
      ≤ ∑ j, ‖kernel L (θ j)‖^2 := by
    have e : ∑ j ∈ C, ((L:ℝ)+1)^2 * (1 - 2 * (L:ℝ) * |θ j|)
        = ((L:ℝ)+1)^2 * ((C.card : ℝ) - 2 * (L:ℝ) * ∑ j ∈ C, |θ j|) := by
      rw [← mul_sum, sum_sub_distrib, sum_const, nsmul_eq_mul, mul_one, ← mul_sum]
    rw [← e]
    exact (sum_le_sum fun j _ => kernel_lower L (θ j)).trans
      (sum_le_sum_of_subset_of_nonneg (subset_univ C) fun _ _ _ => sq_nonneg _)
  have hexpand : ∑ j, ‖kernel L (θ j)‖^2
      = ∑ k : Fin (L+1), ∑ h : Fin (L+1),
          (∑ j, phase (((k.val : ℝ) - h.val) * θ j)).re := by
    simp only [norm_sq_kernel]
    rw [sum_comm]
    refine sum_congr rfl fun k _ => ?_
    rw [sum_comm]
    exact sum_congr rfl fun h _ => (Complex.re_sum _ _).symm
  have hupper : ∑ j, ‖kernel L (θ j)‖^2
      ≤ (N:ℝ) * (∑ k : Fin (L+1), ∑ h : Fin (L+1), envelope ((k.val : ℝ) - h.val))
        + (N:ℝ) * ((L:ℝ)+1)^2 * (p/8) := by
    rw [hexpand]
    refine (sum_le_sum fun k _ => sum_le_sum fun h _ => hpair k h).trans (le_of_eq ?_)
    simp only [mul_add, sum_add_distrib, ← mul_sum, sum_const, card_univ, Fintype.card_fin,
      nsmul_eq_mul]
    push_cast
    ring
  obtain ⟨hcard, hsum⟩ := hatom
  have h34 : p * N * (3/4) ≤ (C.card : ℝ) - 2 * (L:ℝ) * ∑ j ∈ C, |θ j| := by linarith
  have h1 := mul_le_mul_of_nonneg_left h34 (sq_nonneg ((L:ℝ)+1))
  unfold gridOK at hgrid
  have h2 := mul_le_mul_of_nonneg_left hgrid hN'.le
  have hpos : 0 < p * (N:ℝ) * ((L:ℝ)+1)^2 := by positivity
  linarith

end MinorityClean
