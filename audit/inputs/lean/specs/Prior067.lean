/- Section 2.2. Inside [-b,b] these functions are the prior and the continuous
   extension of (ρ')²/ρ. Outside, no meaning as a probability density is asserted.
   The endpoints have zero mass. The derivative sign is for the noise variable. -/
noncomputable section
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

/- Route: prove locArg b (±b)=±π/2 and use Real.cos_pos_of_mem_Ioo inside.
   To integrate cos² and sin² set a=π/(2b); use primitive
   x/2 ± sin(2ax)/(4a). Alternative avoiding division by a: use the primitive
   x/2 ± (sin(ax)*cos(ax))/(2a), differentiate by product rule then
   Real.sin_sq_add_cos_sq. intervalIntegral.integral_eq_sub_of_hasDerivAt
   with continuous derivative. Integrate constants outside at the end.
   The pointwise identity is deliberately on Ioo, NOT at the endpoints. -/

def scoreSliceTarget : Prop :=
  ∀ (l u c : ℝ) (ρ ρ' : ℝ → ℝ),
  ρ l = 0 → ρ u = 0 → Continuous ρ' →
  (∀ x, HasDerivAt ρ (ρ' x) x) →
  (∫ x in l..u, (c-x)*ρ' x) = ∫ x in l..u, ρ x

/- FTC on (c-x)ρ(x). Here c is an estimate fixed after observations and all
   other unknown coordinates are fixed. ρ is the unnormalized joint-density slice.
   Valid on a finite interval containing its support with ρ=0 at both endpoints.
   This is the one-dimensional integration-by-parts mechanism, not a proof of
   Fubini, nor of the Gaussian-prior unbounded-domain or zero-design case.
   Keep score_risk conditional on the joint moment identity. -/
end MinorityClean
