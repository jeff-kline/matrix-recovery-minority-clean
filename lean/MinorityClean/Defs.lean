-- SPDX-License-Identifier: GPL-3.0-only
module

public import Mathlib

/-! Definitions for surplus-direction detection (Section 4.1 of the paper). -/

@[expose] public noncomputable section

namespace MinorityClean

open Finset

/-- The unit complex number `exp (i x)`. -/
def phase (x : ℝ) : ℂ := Complex.exp (Complex.I * (x : ℂ))

/-- Empirical weighted moment at frequency `l`. -/
def moment {N : ℕ} (z g : Fin N → ℝ) (l a : ℕ) : ℂ :=
  (∑ j, phase (l * z j) * (g j : ℂ) ^ a) / (N : ℂ)

/-- Contracted scalar Stein test. -/
def defect (M : ℕ → ℂ) (a : ℕ) : ℂ :=
  M (a+1) - (a : ℂ) * M (a-1)

/-- Moments of the standard normal distribution. -/
def mu : ℕ → ℝ
  | 0 => 1
  | 1 => 0
  | a+2 => ((a+1 : ℕ) : ℝ) * mu a

/-- Error amplification factors of the recursion. -/
def loss : ℕ → ℝ
  | 0 => 0
  | 1 => 1
  | a+2 => 1 + ((a+1 : ℕ) : ℝ) * loss a

/-- Gaussian envelope. -/
def envelope (x : ℝ) : ℝ := Real.exp (-(x^2)/2)

/-- The frequency grid is large enough for the mass `p`. -/
def gridOK (L : ℕ) (p : ℝ) : Prop :=
  (∑ k : Fin (L+1), ∑ h : Fin (L+1),
    envelope ((k.val : ℝ) - h.val)) ≤ p/4 * ((L : ℝ)+1)^2

/-- A set of mass at least `p` carries near-zero phases. -/
def atom {N : ℕ} (θ : Fin N → ℝ) (C : Finset (Fin N)) (L : ℕ) (p : ℝ) : Prop :=
  p * N ≤ (C.card : ℝ) ∧
  2 * (L : ℝ) * (∑ j ∈ C, |θ j|) ≤ p * N / 4

/-- Numerical budget for the Taylor truncation. -/
def budget (L m : ℕ) (κ p : ℝ) : Prop :=
  (2 * (L : ℝ))^m / (m.factorial : ℝ) * (2 * mu m + κ * loss m) +
    κ * (∑ a ∈ range m, (2 * (L : ℝ))^a / (a.factorial : ℝ) * loss a) ≤ p/8

lemma phase_zero : phase 0 = 1 := by simp [phase]

lemma phase_add (a b : ℝ) : phase (a+b) = phase a * phase b := by
  unfold phase
  rw [← Complex.exp_add, Complex.ofReal_add, mul_add]

lemma norm_phase (x : ℝ) : ‖phase x‖ = 1 := by
  unfold phase
  exact Complex.norm_exp_I_mul_ofReal x

lemma conj_phase (x : ℝ) : (starRingEnd ℂ) (phase x) = phase (-x) := by
  unfold phase
  rw [← Complex.exp_conj, map_mul, Complex.conj_I, Complex.conj_ofReal, Complex.ofReal_neg,
    neg_mul, mul_neg]

end MinorityClean
