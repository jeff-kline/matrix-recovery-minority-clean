-- SPDX-License-Identifier: GPL-3.0-only
module

public import Mathlib

/-! The localized prior and the one-dimensional score identity
(Section 2.2 of the paper). -/

@[expose] public noncomputable section

open Real MeasureTheory
namespace MinorityClean

def locArg (b x : ℝ) : ℝ := Real.pi/(2*b)*x
def locDensity (b x : ℝ) : ℝ := Real.cos (locArg b x)^2 / b
def locDeriv (b x : ℝ) : ℝ :=
  -(Real.pi / b^2) * Real.cos (locArg b x) * Real.sin (locArg b x)
def locInfo (b x : ℝ) : ℝ := Real.pi^2 / b^3 * Real.sin (locArg b x)^2

def priorTarget : Prop :=
  ∀ b : ℝ, 0 < b →
  locDensity b (-b) = 0 ∧ locDensity b b = 0 ∧
  (∀ x, 0 ≤ locDensity b x) ∧
  (∀ x, HasDerivAt (locDensity b) (locDeriv b x) x) ∧
  (∀ x ∈ Set.Ioo (-b) b, 0 < locDensity b x ∧
    (locDeriv b x)^2 / locDensity b x = locInfo b x) ∧
  (∫ x in (-b)..b, locDensity b x) = 1 ∧
  (∫ x in (-b)..b, locInfo b x) = Real.pi^2 / b^2

def scoreSliceTarget : Prop :=
  ∀ (l u c : ℝ) (ρ ρ' : ℝ → ℝ),
  ρ l = 0 → ρ u = 0 → Continuous ρ' →
  (∀ x, HasDerivAt ρ (ρ' x) x) →
  (∫ x in l..u, (c-x)*ρ' x) = ∫ x in l..u, ρ x

theorem prior : priorTarget := by
  intro b hb
  obtain ⟨a, ha⟩ : ∃ a, a = Real.pi / (2 * b) := ⟨_, rfl⟩
  have ha0 : 0 < a := ha ▸ div_pos Real.pi_pos (by linarith)
  have hab : a * b = Real.pi / 2 := by
    rw [ha]
    field_simp
  have harg : ∀ x, locArg b x = a * x := fun x => by rw [ha]; rfl
  have hlin : ∀ x : ℝ, HasDerivAt (fun y => a * y) a x := fun x => by
    simpa using (hasDerivAt_id x).const_mul a
  have hFc : ∀ x : ℝ, HasDerivAt (fun y => y / 2 + Real.sin (a * y) * Real.cos (a * y) / (2 * a))
      (Real.cos (a * x)^2) x := by
    intro x
    have h := ((hasDerivAt_id x).div_const 2).add
      (((hlin x).sin.mul (hlin x).cos).div_const (2 * a))
    refine h.congr_deriv ?_
    field_simp
    linear_combination -(Real.sin_sq_add_cos_sq (a * x))
  have hFs : ∀ x : ℝ, HasDerivAt (fun y => y / 2 - Real.sin (a * y) * Real.cos (a * y) / (2 * a))
      (Real.sin (a * x)^2) x := by
    intro x
    have h := ((hasDerivAt_id x).div_const 2).sub
      (((hlin x).sin.mul (hlin x).cos).div_const (2 * a))
    refine h.congr_deriv ?_
    field_simp
    linear_combination -(Real.sin_sq_add_cos_sq (a * x))
  have hIc : ∫ x in (-b)..b, Real.cos (a * x)^2 = b := by
    rw [intervalIntegral.integral_eq_sub_of_hasDerivAt (fun x _ => hFc x)
      ((by fun_prop : Continuous fun x => Real.cos (a * x)^2).intervalIntegrable _ _)]
    simp only [mul_neg, hab, Real.cos_neg, Real.cos_pi_div_two]
    ring
  have hIs : ∫ x in (-b)..b, Real.sin (a * x)^2 = b := by
    rw [intervalIntegral.integral_eq_sub_of_hasDerivAt (fun x _ => hFs x)
      ((by fun_prop : Continuous fun x => Real.sin (a * x)^2).intervalIntegrable _ _)]
    simp only [mul_neg, hab, Real.cos_neg, Real.cos_pi_div_two]
    ring
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · simp [locDensity, harg, hab, Real.cos_pi_div_two]
  · simp [locDensity, harg, hab, Real.cos_pi_div_two]
  · intro x
    exact div_nonneg (sq_nonneg _) hb.le
  · intro x
    have h := (((hlin x).cos).pow 2).div_const b
    have e : locDensity b = fun y => Real.cos (a * y)^2 / b := by
      funext y
      rw [locDensity, harg]
    rw [e]
    refine h.congr_deriv ?_
    rw [locDeriv, harg, ha]
    push_cast
    ring
  · intro x hx
    have h1 : -(Real.pi / 2) < a * x := by
      rw [← hab, ← mul_neg]
      exact mul_lt_mul_of_pos_left hx.1 ha0
    have h2 : a * x < Real.pi / 2 := by
      rw [← hab]
      exact mul_lt_mul_of_pos_left hx.2 ha0
    have hc : 0 < Real.cos (locArg b x) := by
      rw [harg]
      exact Real.cos_pos_of_mem_Ioo ⟨h1, h2⟩
    have hpos : 0 < locDensity b x := div_pos (pow_pos hc 2) hb
    refine ⟨hpos, ?_⟩
    rw [div_eq_iff hpos.ne']
    unfold locDeriv locInfo locDensity
    ring
  · simp only [locDensity, harg]
    rw [intervalIntegral.integral_div, hIc, div_self hb.ne']
  · simp only [locInfo, harg]
    rw [intervalIntegral.integral_const_mul, hIs]
    field_simp

theorem score_slice : scoreSliceTarget := by
  intro l u c ρ ρ' hl hu hc h
  have hρ : Continuous ρ := continuous_iff_continuousAt.mpr fun x => (h x).continuousAt
  have hd : ∀ x : ℝ, HasDerivAt (fun y => (c - y) * ρ y) (-ρ x + (c - x) * ρ' x) x := by
    intro x
    refine (((hasDerivAt_id x).const_sub c).mul (h x)).congr_deriv ?_
    simp
  have i1 : IntervalIntegrable (fun x => -ρ x) volume l u := hρ.neg.intervalIntegrable _ _
  have i2 : IntervalIntegrable (fun x => (c - x) * ρ' x) volume l u :=
    ((continuous_const.sub continuous_id).mul hc).intervalIntegrable _ _
  have key := intervalIntegral.integral_eq_sub_of_hasDerivAt (fun x _ => hd x) (i1.add i2)
  rw [intervalIntegral.integral_add i1 i2, intervalIntegral.integral_neg, hl, hu] at key
  linarith

end MinorityClean
