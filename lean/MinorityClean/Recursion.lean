-- SPDX-License-Identifier: GPL-3.0-only
module

public import MinorityClean.Defs

/-! Passing scalar tests force approximately normal weighted moments. -/

@[expose] public section

namespace MinorityClean

theorem normal_recursion (M : ℕ → ℂ) {m : ℕ} {κ : ℝ}
    (pass : ∀ a < m, ‖defect M a‖ ≤ κ) :
    ∀ a ≤ m, ‖M a - (mu a : ℂ) * M 0‖ ≤ κ * loss a := by
  intro a
  induction a using Nat.strong_induction_on with
  | _ a ih =>
    intro ha
    match a, ih, ha with
    | 0, _, _ => simp [mu, loss]
    | 1, _, ha => simpa [mu, loss, defect] using pass 0 (by omega)
    | b+2, ih, ha =>
      have hs := pass (b+1) (by omega)
      have hb := ih b (by omega) (by omega)
      have he : M (b+2) - (mu (b+2) : ℂ) * M 0 =
          defect M (b+1) + ((b+1 : ℕ) : ℂ) * (M b - (mu b : ℂ) * M 0) := by
        rw [mu, defect, Nat.add_sub_cancel, Complex.ofReal_mul, Complex.ofReal_natCast]
        ring
      rw [he, loss]
      refine (norm_add_le _ _).trans ?_
      rw [norm_mul, Complex.norm_natCast]
      calc
        _ ≤ κ + ((b+1 : ℕ) : ℝ) * (κ * loss b) :=
          add_le_add hs (mul_le_mul_of_nonneg_left hb (Nat.cast_nonneg _))
        _ = _ := by ring

end MinorityClean
