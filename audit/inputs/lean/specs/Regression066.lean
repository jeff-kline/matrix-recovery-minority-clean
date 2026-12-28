/- §4.2 “Restoring row accuracy”, absolute regression. One column or row.
   Index ι=Fin N. d i is the ideal change in fitted value due to the coefficient
   displacement. dist is its coefficient norm. y0,y1 are the prediction errors
   relative to the TRUE signal of the feasible comparator and the fit using the
   estimated design. Thus y0, y1−d encode design change at the two coefficients.
   E is arbitrary and may have additional zero coordinates outside C. -/
noncomputable section
open Finset
namespace MinorityClean

def subgrad (x : ℝ) : ℝ := if x > 0 then 1 else if x < 0 then -1 else 0

def absoluteFitTarget : Prop :=
  ∀ {ι : Type} [Fintype ι] [DecidableEq ι] (C : Finset ι)
    (E noise d y0 y1 : ι → ℝ) (dist a b ε design tol : ℝ),
  0 < Fintype.card ι → 0 ≤ dist → b < a →
  (∀ i ∈ C, E i = 0) → (∀ i, |noise i| ≤ ε) →
  (Fintype.card ι:ℝ) * (a*dist) ≤ ∑ i ∈ C, |d i| →
  (∑ i, subgrad (E i) * d i) ≤ (Fintype.card ι:ℝ) * (b*dist) →
  (∑ i, |y0 i|) ≤ (Fintype.card ι:ℝ)*design →
  (∑ i, |y1 i - d i|) ≤ (Fintype.card ι:ℝ)*design →
  (∑ i, |E i + noise i - y1 i|) ≤
    (∑ i, |E i + noise i - y0 i|) + (Fintype.card ι:ℝ)*tol →
  dist ≤ (2*ε + 2*design + tol) / (a-b)

/- Proof: for each i
   |E_i+noise_i−y1_i| − |E_i+noise_i−y0_i|
    ≥ (if i∈C then |d_i| else 0) − subgrad(E_i)*d_i − 2ε − |y1_i−d_i| − |y0_i|.
   First remove noise and design discrepancy by triangle inequalities.
   For C equality in the ideal difference; otherwise |E−d|≥|E|−subgrad(E)d.
   Sum. In the manuscript a~c_p/√r, b=o(1/√r), design=O(√r δ) or O_p(rδ),
   tol≤δ. No dependence on signs in C, no claim of a deterministic clean majority.
   This theorem explicitly handles a comparison at a feasible ideal coefficient.
   The probabilistic bounds a and b and design comparison are hypotheses. -/

/- Optional comparison-point identity. With x,y and xp,yp true and estimated
   factor rows respectively, M−Q0 is the product of the two factor errors. -/
def comparisonTarget : Prop :=
  ∀ {r : ℕ} (x y xp yp : Fin r → ℝ) (B : ℝ),
  (∑ k, (x k-xp k)^2) ≤ B^2 → (∑ k, (y k-yp k)^2) ≤ B^2 →
  |(∑ k, x k*y k) -
    (∑ k, xp k*yp k + (x k-xp k)*yp k + xp k*(y k-yp k))| ≤ B^2
/- Finite Cauchy or 2|uv| ≤ u²+v². Divide by √r externally. -/
end MinorityClean
