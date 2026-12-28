-- SPDX-License-Identifier: GPL-3.0-only
module

public import MinorityClean.Defs

/-! Taylor remainder for the exponential on the closed left half plane. -/

@[expose] public noncomputable section

namespace MinorityClean

open Finset

/-- Remainder along the segment from `0` to `w`. -/
def expRem (w : ℂ) (m : ℕ) (t : ℝ) : ℂ :=
  Complex.exp ((t:ℂ) * w) - ∑ a ∈ range m, ((t:ℂ) * w)^a / (a.factorial : ℂ)

lemma hasDerivAt_lin (w : ℂ) (t : ℝ) : HasDerivAt (fun s : ℝ => (s:ℂ) * w) w t := by
  simpa using ((hasDerivAt_id t).ofReal_comp).mul_const w

lemma hasDerivAt_partial (w : ℂ) (m : ℕ) (t : ℝ) :
    HasDerivAt (fun s : ℝ => ∑ a ∈ range (m+1), ((s:ℂ) * w)^a / (a.factorial : ℂ))
      (w * ∑ a ∈ range m, ((t:ℂ) * w)^a / (a.factorial : ℂ)) t := by
  induction m with
  | zero => simpa using hasDerivAt_const t (1:ℂ)
  | succ n ih =>
    have hterm : HasDerivAt (fun s : ℝ => ((s:ℂ) * w)^(n+1) / ((n+1).factorial : ℂ))
        (w * (((t:ℂ) * w)^n / (n.factorial : ℂ))) t := by
      refine (((hasDerivAt_lin w t).pow (n+1)).div_const _).congr_deriv ?_
      have h2 : ((n+1 : ℕ) : ℂ) ≠ 0 := by exact_mod_cast n.succ_ne_zero
      rw [Nat.factorial_succ, Nat.cast_mul, Nat.add_sub_cancel, mul_assoc,
        mul_div_mul_left _ _ h2]
      ring
    have e : (fun s : ℝ => ∑ a ∈ range (n+1+1), ((s:ℂ) * w)^a / (a.factorial : ℂ))
        = fun s : ℝ => (∑ a ∈ range (n+1), ((s:ℂ) * w)^a / (a.factorial : ℂ))
            + ((s:ℂ) * w)^(n+1) / ((n+1).factorial : ℂ) :=
      funext fun s => sum_range_succ _ _
    rw [e, sum_range_succ _ n, mul_add]
    exact ih.add hterm

lemma hasDerivAt_expRem (w : ℂ) (m : ℕ) (t : ℝ) :
    HasDerivAt (expRem w (m+1)) (w * expRem w m t) t := by
  have h := ((hasDerivAt_lin w t).cexp).sub (hasDerivAt_partial w m t)
  refine h.congr_deriv ?_
  unfold expRem
  ring

lemma norm_expRem_le (w : ℂ) (hw : w.re ≤ 0) (m : ℕ) :
    ∀ t ∈ Set.Icc (0:ℝ) 1, ‖expRem w m t‖ ≤ ‖w‖^m * t^m / (m.factorial : ℝ) := by
  induction m with
  | zero =>
    intro t ht
    have h : ‖Complex.exp ((t:ℂ) * w)‖ ≤ 1 := by
      rw [Complex.norm_exp, Real.exp_le_one_iff, Complex.re_ofReal_mul]
      exact mul_nonpos_of_nonneg_of_nonpos ht.1 hw
    simpa [expRem] using h
  | succ n ih =>
    intro t ht
    have hd : ∀ s, HasDerivAt (expRem w (n+1)) (w * expRem w n s) s :=
      hasDerivAt_expRem w n
    have hB : ∀ s : ℝ,
        HasDerivAt (fun s : ℝ => ‖w‖^(n+1) * s^(n+1) / ((n+1).factorial : ℝ))
          (‖w‖ * (‖w‖^n * s^n / (n.factorial : ℝ))) s := by
      intro s
      refine (((hasDerivAt_pow (n+1) s).const_mul _).div_const _).congr_deriv ?_
      have h2 : ((n+1 : ℕ) : ℝ) ≠ 0 := by exact_mod_cast n.succ_ne_zero
      rw [Nat.factorial_succ, Nat.cast_mul, Nat.add_sub_cancel,
        show ‖w‖^(n+1) * (((n+1 : ℕ) : ℝ) * s^n) = ((n+1 : ℕ) : ℝ) * (‖w‖^(n+1) * s^n) by ring,
        mul_div_mul_left _ _ h2, pow_succ]
      ring
    have h0 : expRem w (n+1) 0 = 0 := by simp [expRem, sum_range_succ']
    refine image_norm_le_of_norm_deriv_right_le_deriv_boundary (a := (0:ℝ)) (b := 1)
      (f := expRem w (n+1)) (f' := fun s => w * expRem w n s)
      (B := fun s : ℝ => ‖w‖^(n+1) * s^(n+1) / ((n+1).factorial : ℝ))
      (B' := fun s : ℝ => ‖w‖ * (‖w‖^n * s^n / (n.factorial : ℝ)))
      (fun s _ => (hd s).continuousAt.continuousWithinAt)
      (fun s _ => (hd s).hasDerivWithinAt) ?_ hB ?_ ht
    · rw [h0, norm_zero]
      positivity
    · intro s hs
      show ‖w * expRem w n s‖ ≤ ‖w‖ * (‖w‖^n * s^n / (n.factorial : ℝ))
      rw [norm_mul]
      exact mul_le_mul_of_nonneg_left (ih s (Set.Ico_subset_Icc_self hs)) (norm_nonneg _)

theorem exp_remainder (w : ℂ) (m : ℕ) (hw : w.re ≤ 0) :
    ‖Complex.exp w - ∑ a ∈ range m, w^a / (a.factorial : ℂ)‖ ≤
      ‖w‖^m / (m.factorial : ℝ) := by
  have h := norm_expRem_le w hw m 1 ⟨zero_le_one, le_rfl⟩
  simpa [expRem] using h

end MinorityClean
