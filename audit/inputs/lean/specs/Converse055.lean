/- §2.2. A quantitative implication of the paper's score identity.
   A real probability measure is essential: do not substitute finite support for the
   continuous prior. Normalize X=‖vHat-v‖²/k, Y=‖S‖²/k, Z=⟨vHat-v,S⟩/k.
   C=1+π² D/(b²r), H is a normalized fourth-moment bound after clipping.
   Inputs include integration by parts, not the desired risk bound. -/
noncomputable section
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

/- Pointwise 2CZ ≤ C²X + Y by positivity and squaring (difference of the
   two squares is (C²X-Y)² + 4C²(XY-Z²)). Integrate with integral_mono,
   integral_const_mul, integral_add. Cancel C to get C E X ≥ 1.
   Next use the polynomial minorant of the indicator:
   4 C H X ≤ 2 H + X² + 4 C² H² tooLarge(C,X).
   If 2CX≤1 immediate, else use (X−2CH)²≥0. Integrate. Cancel H.
   This converts the moment inequality directly into a probability obstruction
   without requiring a uniform integrability theorem. It is a consequence of the
   score calculation, not an assertion the latter has been formalized. -/

def clipMomentTarget : Prop :=
  ∀ {Ω : Type} [MeasurableSpace Ω] (μ : Measure Ω) [IsProbabilityMeasure μ]
    (X V : Ω → ℝ),
  Integrable (fun w => (X w)^2) μ → Integrable (fun w => (V w)^2) μ →
  (∀ w, 0 ≤ X w ∧ X w ≤ 8+2*V w) →
  (∫ w, (V w)^2 ∂μ) ≤ 3 → (∫ w, (X w)^2 ∂μ) ≤ 152
/- V=‖v‖²/k, Gaussian fourth moment ≤3, X from clipping the estimate to radius
   2 sqrt k. (8+2V)² ≤128+8V². Optional. -/

end MinorityClean
