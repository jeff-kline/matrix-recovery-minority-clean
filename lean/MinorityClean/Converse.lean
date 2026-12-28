-- SPDX-License-Identifier: GPL-3.0-only
module

public import Mathlib

/-! Quantitative consequences of the score identity (Section 2.2 of the paper).
The score identity itself is an input here. -/

@[expose] public noncomputable section

open MeasureTheory
namespace MinorityClean

def tooLarge (C x : ℝ) : ℝ := if 1 < 2*C*x then 1 else 0

def scoreRiskTarget : Prop :=
  ∀ {Ω : Type} [MeasurableSpace Ω] (μ : Measure Ω) [IsProbabilityMeasure μ]
    (X Y Z : Ω → ℝ) (C H : ℝ),
  0 < C → 0 < H →
  Integrable X μ → Integrable Y μ → Integrable Z μ →
  Integrable (fun w => (X w)^2) μ → Integrable (fun w => tooLarge C (X w)) μ →
  (∀ w, 0 ≤ X w ∧ 0 ≤ Y w ∧ (Z w)^2 ≤ X w * Y w) →
  (∫ w, Z w ∂μ) = 1 → (∫ w, Y w ∂μ) ≤ C → (∫ w, (X w)^2 ∂μ) ≤ H →
  1 ≤ C * (∫ w, X w ∂μ) ∧
  1 ≤ 4*C^2*H * (∫ w, tooLarge C (X w) ∂μ)

def clipMomentTarget : Prop :=
  ∀ {Ω : Type} [MeasurableSpace Ω] (μ : Measure Ω) [IsProbabilityMeasure μ]
    (X V : Ω → ℝ),
  Integrable (fun w => (X w)^2) μ → Integrable (fun w => (V w)^2) μ →
  (∀ w, 0 ≤ X w ∧ X w ≤ 8+2*V w) →
  (∫ w, (V w)^2 ∂μ) ≤ 3 → (∫ w, (X w)^2 ∂μ) ≤ 152
theorem score_risk : scoreRiskTarget := by
  intro Ω _ μ _ X Y Z C H hC hH iX iY iZ iX2 iT h hZ hY hX2
  have pt1 : ∀ w, 2 * C * Z w ≤ C^2 * X w + Y w := by
    intro w
    obtain ⟨hx, hy, hz⟩ := h w
    have hs : (2 * C * Z w)^2 ≤ (C^2 * X w + Y w)^2 := by
      nlinarith [sq_nonneg (C^2 * X w - Y w),
        mul_le_mul_of_nonneg_left hz (show 0 ≤ 4 * C^2 by positivity)]
    exact (abs_le_of_sq_le_sq' hs (add_nonneg (mul_nonneg (sq_nonneg _) hx) hy)).2
  have h1 : ∫ w, 2 * C * Z w ∂μ ≤ ∫ w, (C^2 * X w + Y w) ∂μ :=
    integral_mono (iZ.const_mul (2 * C)) ((iX.const_mul (C^2)).add iY) pt1
  rw [integral_add (iX.const_mul (C^2)) iY, integral_const_mul, integral_const_mul, hZ] at h1
  have hEX : 1 ≤ C * (∫ w, X w ∂μ) := by
    refine le_of_mul_le_mul_left ?_ hC
    linarith
  refine ⟨hEX, ?_⟩
  have pt2 : ∀ w, 4 * C * H * X w ≤
      2 * H + (X w)^2 + 4 * C^2 * H^2 * tooLarge C (X w) := by
    intro w
    unfold tooLarge
    split_ifs with hc
    · nlinarith [sq_nonneg (X w - 2 * C * H)]
    · nlinarith [mul_le_mul_of_nonneg_left (not_lt.mp hc) hH.le, sq_nonneg (X w)]
  have i1 : Integrable (fun w => 2 * H + (X w)^2) μ := (integrable_const (2 * H)).add iX2
  have i2 : Integrable (fun w => 4 * C^2 * H^2 * tooLarge C (X w)) μ :=
    iT.const_mul (4 * C^2 * H^2)
  have h2 : ∫ w, 4 * C * H * X w ∂μ ≤
      ∫ w, (2 * H + (X w)^2 + 4 * C^2 * H^2 * tooLarge C (X w)) ∂μ :=
    integral_mono (iX.const_mul (4 * C * H)) (i1.add i2) pt2
  rw [integral_add i1 i2, integral_add (integrable_const (2 * H)) iX2,
    integral_const, probReal_univ, one_smul, integral_const_mul, integral_const_mul] at h2
  refine le_of_mul_le_mul_left ?_ hH
  have h3 := mul_le_mul_of_nonneg_left hEX (show 0 ≤ 4 * H by positivity)
  linarith

theorem clip_moment : clipMomentTarget := by
  intro Ω _ μ _ X V iX iV h hV
  have pt : ∀ w, (X w)^2 ≤ 128 + 8 * (V w)^2 := by
    intro w
    have h1 := pow_le_pow_left₀ (h w).1 (h w).2 2
    nlinarith [sq_nonneg (V w - 4)]
  have h2 : ∫ w, (X w)^2 ∂μ ≤ ∫ w, (128 + 8 * (V w)^2) ∂μ :=
    integral_mono iX ((integrable_const (128 : ℝ)).add (iV.const_mul 8)) pt
  rw [integral_add (integrable_const (128 : ℝ)) (iV.const_mul 8), integral_const_mul,
    integral_const, probReal_univ, one_smul] at h2
  linarith

end MinorityClean
