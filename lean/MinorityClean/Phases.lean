-- SPDX-License-Identifier: GPL-3.0-only
module

public import MinorityClean.Defs

/-! Selecting frequencies (Section 2.1 of the paper). -/

@[expose] public noncomputable section

namespace MinorityClean

open MeasureTheory Finset

/-- Mean cosine of the phases of a row at frequency `t`. -/
def rowCos {N : ℕ} (E : Fin N → ℝ) (t : ℝ) : ℝ :=
  (∑ j, (phase (t * E j)).re) / N

/-- Indicator of a small frequency. -/
def smallFreq (p T t : ℝ) : ℝ := if |t| < p*T/8 then 1 else 0

/-- Indicator of a useful frequency. -/
def goodFreq {N : ℕ} (E : Fin N → ℝ) (p T t : ℝ) : ℝ :=
  if p*T/8 ≤ |t| ∧ p/2 ≤ rowCos E t then 1 else 0

/-- Useful frequencies have mass at least `p/4`. -/
def frequencyTarget : Prop :=
  ∀ {N : ℕ} (μ : Measure ℝ) [IsProbabilityMeasure μ]
    (E : Fin N → ℝ) (C : Finset (Fin N)) (p T : ℝ),
  0 < N → 0 < p → 0 < T → p*N ≤ (C.card:ℝ) → (∀ j ∈ C, E j = 0) →
  (∀ x : ℝ, Integrable (fun t => (phase (t*x)).re) μ) →
  (∀ x : ℝ, 0 ≤ ∫ t, (phase (t*x)).re ∂μ) →
  Integrable (smallFreq p T) μ → Integrable (goodFreq E p T) μ →
  (∫ t, smallFreq p T t ∂μ) ≤ p/4 →
  p/4 ≤ ∫ t, goodFreq E p T t ∂μ

/-- The difference of two independent draws has nonnegative characteristic function. -/
def differenceLawTarget : Prop :=
  ∀ (ν : Measure ℝ) [IsProbabilityMeasure ν] (x : ℝ),
  Integrable (fun t => (phase (t*x)).re) ν →
  Integrable (fun t => (phase (t*x)).im) ν →
  0 ≤ ∫ s, (∫ t, (phase ((s-t)*x)).re ∂ν) ∂ν

/-- The empirical selection rule accepts and certifies the right frequencies. -/
def selectionTarget : Prop :=
  ∀ (p H scale damp : ℝ) (φ u : ℂ),
  0 < p → 1 ≤ H → 1 ≤ scale → scale ≤ H →
  3/4 ≤ scale * damp → scale * damp ≤ 5/4 →
  ‖u - (damp:ℂ)*φ‖ ≤ p/(16*H) →
  (p/2 ≤ φ.re → p/4 ≤ scale * ‖u‖) ∧
  (p/4 ≤ scale * ‖u‖ → p/8 ≤ ‖φ‖ ∧ p/(8*H) ≤ ‖(damp:ℂ)*φ‖)

theorem frequency : frequencyTarget := by
  intro N μ _ E C p T hN hp _ hC hE hint hpos hs hg hsmall
  have hN' : (0:ℝ) < N := by exact_mod_cast hN
  have hrowint : Integrable (rowCos E) μ := by
    unfold rowCos
    exact (integrable_finsetSum univ fun j _ => hint (E j)).div_const _
  have hrow : p ≤ ∫ t, rowCos E t ∂μ := by
    have e : ∫ t, rowCos E t ∂μ = (∑ j, ∫ t, (phase (t * E j)).re ∂μ) / N := by
      unfold rowCos
      rw [integral_div, integral_finsetSum univ fun j _ => hint (E j)]
    have h1 : (C.card:ℝ) = ∑ j ∈ C, ∫ t, (phase (t * E j)).re ∂μ := by
      have h : ∀ j ∈ C, ∫ t, (phase (t * E j)).re ∂μ = 1 := by
        intro j hj
        simp [hE j hj, phase_zero]
      rw [sum_congr rfl h]
      simp
    have h2 : (C.card:ℝ) ≤ ∑ j, ∫ t, (phase (t * E j)).re ∂μ := by
      rw [h1]
      exact sum_le_sum_of_subset_of_nonneg (subset_univ C) fun j _ _ => hpos (E j)
    rw [e, le_div_iff₀ hN']
    exact hC.trans h2
  have hle1 : ∀ t, rowCos E t ≤ 1 := by
    intro t
    unfold rowCos
    rw [div_le_one hN']
    have h : ∀ j ∈ (univ : Finset (Fin N)), (phase (t * E j)).re ≤ 1 := fun j _ =>
      (Complex.re_le_norm _).trans_eq (norm_phase _)
    exact (sum_le_sum h).trans_eq (by simp)
  have hpt : ∀ t, rowCos E t ≤ p/2 + smallFreq p T t + goodFreq E p T t := by
    intro t
    have hr := hle1 t
    by_cases h1 : |t| < p*T/8
    · have h2 : ¬ (p*T/8 ≤ |t| ∧ p/2 ≤ rowCos E t) := fun h => absurd h1 (not_lt.mpr h.1)
      have hsm : smallFreq p T t = 1 := by
        unfold smallFreq
        simp only [h1, ↓reduceIte]
      have hgood : goodFreq E p T t = 0 := by
        unfold goodFreq
        simp only [h2, ↓reduceIte]
      rw [hsm, hgood]
      linarith
    · have hsm : smallFreq p T t = 0 := by
        unfold smallFreq
        simp only [h1, ↓reduceIte]
      by_cases h2 : p/2 ≤ rowCos E t
      · have h3 : p*T/8 ≤ |t| ∧ p/2 ≤ rowCos E t := ⟨not_lt.mp h1, h2⟩
        have hgood : goodFreq E p T t = 1 := by
          unfold goodFreq
          simp only [h3, and_self, ↓reduceIte]
        rw [hsm, hgood]
        linarith
      · have h3 : ¬ (p*T/8 ≤ |t| ∧ p/2 ≤ rowCos E t) := fun h => h2 h.2
        have hgood : goodFreq E p T t = 0 := by
          unfold goodFreq
          simp only [h3, ↓reduceIte]
        rw [hsm, hgood]
        linarith
  have h12 : Integrable (fun t => p/2 + smallFreq p T t) μ := (integrable_const _).add hs
  have hint2 : ∫ t, (p/2 + smallFreq p T t + goodFreq E p T t) ∂μ
      = p/2 + (∫ t, smallFreq p T t ∂μ) + ∫ t, goodFreq E p T t ∂μ := by
    rw [integral_add h12 hg, integral_add (integrable_const _) hs]
    simp
  have h : ∫ t, rowCos E t ∂μ
      ≤ ∫ t, (p/2 + smallFreq p T t + goodFreq E p T t) ∂μ :=
    integral_mono hrowint (h12.add hg) hpt
  rw [hint2] at h
  linarith

theorem difference_law : differenceLawTarget := by
  intro ν _ x hc hs
  obtain ⟨A, hA⟩ : ∃ A : ℝ, A = ∫ t, (phase (t*x)).re ∂ν := ⟨_, rfl⟩
  obtain ⟨B, hB⟩ : ∃ B : ℝ, B = ∫ t, (phase (t*x)).im ∂ν := ⟨_, rfl⟩
  have e : ∀ s t : ℝ, (phase ((s-t)*x)).re
      = (phase (s*x)).re * (phase (t*x)).re + (phase (s*x)).im * (phase (t*x)).im := by
    intro s t
    have h : (s-t)*x = s*x + -(t*x) := by ring
    rw [h, phase_add, ← conj_phase, Complex.mul_re, Complex.conj_re, Complex.conj_im]
    ring
  have inner : ∀ s : ℝ, ∫ t, (phase ((s-t)*x)).re ∂ν
      = (phase (s*x)).re * A + (phase (s*x)).im * B := by
    intro s
    simp only [e s]
    rw [integral_add (hc.const_mul _) (hs.const_mul _), integral_const_mul, integral_const_mul,
      hA, hB]
  simp only [inner]
  rw [integral_add (hc.mul_const _) (hs.mul_const _), integral_mul_const, integral_mul_const,
    ← hA, ← hB]
  exact add_nonneg (mul_self_nonneg A) (mul_self_nonneg B)

theorem selection : selectionTarget := by
  intro p H scale damp φ u hp hH hs1 hsH hlo hhi herr
  have hs0 : 0 ≤ scale := zero_le_one.trans hs1
  have hH0 : 0 < H := lt_of_lt_of_le one_pos hH
  have hd : 0 < damp := by
    by_contra h
    have := mul_nonpos_of_nonneg_of_nonpos hs0 (not_lt.mp h)
    linarith
  have hnorm : ‖(damp:ℂ)*φ‖ = damp*‖φ‖ := by
    rw [norm_mul, Complex.norm_real, Real.norm_eq_abs, abs_of_pos hd]
  have herr' : scale * ‖u - (damp:ℂ)*φ‖ ≤ p/16 := by
    have e : H * (p/(16*H)) = p/16 := by
      rw [← mul_div_assoc, mul_comm H p, mul_div_mul_right _ _ hH0.ne']
    exact (mul_le_mul_of_nonneg_left herr hs0).trans
      ((mul_le_mul_of_nonneg_right hsH (div_nonneg hp.le (by positivity))).trans_eq e)
  constructor
  · intro h
    have hφ : p/2 ≤ ‖φ‖ := h.trans (Complex.re_le_norm φ)
    have tri := norm_sub_norm_le ((damp:ℂ)*φ) u
    rw [norm_sub_rev, hnorm] at tri
    have h1 := mul_le_mul_of_nonneg_left tri hs0
    have h2 := mul_le_mul hlo hφ (by positivity) (le_trans (by norm_num) hlo)
    linarith
  · intro h
    have tri := norm_sub_norm_le u ((damp:ℂ)*φ)
    have h1 := mul_le_mul_of_nonneg_left tri hs0
    rw [hnorm] at h1 herr'
    have h2 : 3*p/16 ≤ scale * (damp*‖φ‖) := by linarith
    have h3 := mul_le_mul_of_nonneg_right hhi (norm_nonneg φ)
    refine ⟨by linarith, ?_⟩
    have h4 := mul_le_mul_of_nonneg_right hsH (mul_nonneg hd.le (norm_nonneg φ))
    rw [hnorm, div_le_iff₀ (by positivity)]
    linarith

end MinorityClean
