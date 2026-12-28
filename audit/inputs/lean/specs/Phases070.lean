/- §2.1 Selecting frequencies. Import Defs. Work over any frequency law with
   nonnegative real characteristic function. The triangular draw is a difference
   of two independent uniform draws on [0,T]. -/
noncomputable section
open MeasureTheory Finset
namespace MinorityClean

def rowCos {N : ℕ} (E : Fin N → ℝ) (t : ℝ) : ℝ :=
  (∑ j, (phase (t * E j)).re) / N
def smallFreq (p T t : ℝ) : ℝ := if |t| < p*T/8 then 1 else 0
def goodFreq {N : ℕ} (E : Fin N → ℝ) (p T t : ℝ) : ℝ :=
  if p*T/8 ≤ |t| ∧ p/2 ≤ rowCos E t then 1 else 0

def frequencyTarget : Prop :=
  ∀ {N : ℕ} (μ : Measure ℝ) [IsProbabilityMeasure μ]
    (E : Fin N → ℝ) (C : Finset (Fin N)) (p T : ℝ),
  0 < N → 0 < p → 0 < T → p*N ≤ (C.card:ℝ) → (∀ j ∈ C, E j = 0) →
  (∀ x : ℝ, Integrable (fun t => (phase (t*x)).re) μ) →
  (∀ x : ℝ, 0 ≤ ∫ t, (phase (t*x)).re ∂μ) →
  Integrable (smallFreq p T) μ → Integrable (goodFreq E p T) μ →
  (∫ t, smallFreq p T t ∂μ) ≤ p/4 →
  p/4 ≤ ∫ t, goodFreq E p T t ∂μ

/- Sum integrals of the individual cosines, lower bound by summing over C.
   Then integrate rowCos E t ≤ p/2 + smallFreq p T t + goodFreq E p T t
   using rowCos ≤ 1. No independence of row selections. -/

def differenceLawTarget : Prop :=
  ∀ (ν : Measure ℝ) [IsProbabilityMeasure ν] (x : ℝ),
  Integrable (fun t => (phase (t*x)).re) ν →
  Integrable (fun t => (phase (t*x)).im) ν →
  0 ≤ ∫ s, (∫ t, (phase ((s-t)*x)).re ∂ν) ∂ν

/- Expand re phase((s−t)x) as c(s)c(t)+d(s)d(t) via phase_add and conj_phase.
   Iterate integrals to get (∫ c)²+(∫ d)². No Fubini or triangular-density
   identification is claimed. The interval mass bound is an external input. -/

def selectionTarget : Prop :=
  ∀ (p H scale damp : ℝ) (φ u : ℂ),
  0 < p → 1 ≤ H → 1 ≤ scale → scale ≤ H →
  3/4 ≤ scale * damp → scale * damp ≤ 5/4 →
  ‖u - (damp:ℂ)*φ‖ ≤ p/(16*H) →
  (p/2 ≤ φ.re → p/4 ≤ scale * ‖u‖) ∧
  (p/4 ≤ scale * ‖u‖ → p/8 ≤ ‖φ‖ ∧ p/(8*H) ≤ ‖(damp:ℂ)*φ‖)

/- scale=exp(t²/2), damp=exp(−t²‖b‖²/2). Reverse triangle inequality, multiply
   error by scale ≤ H. A selected frequency gives scaled mean norm ≥ 3p/16.
   3p/16 divided by 5/4 is 3p/20 ≥ p/8. -/
end MinorityClean
