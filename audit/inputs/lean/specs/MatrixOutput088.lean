/- Final join for the 084 deliverable. Actual N×N prediction error.
   j indexes columns, i indexes entries of a column. fit includes the disclosed
   contribution added back. ι : Fin m ↪ Fin N selects corrupted columns. -/
noncomputable section
open MeasureTheory Finset
namespace MinorityClean

def matrixMSE {N : ℕ} (truth est : Fin N → Fin N → ℝ) : ℝ :=
  (∑ j, ∑ i, (truth j i - est j i)^2) / (N:ℝ)^2

def matrixOutputTarget : Prop :=
  ∀ {Ω : Type} [MeasurableSpace Ω] (μ : Measure Ω) [IsProbabilityMeasure μ]
    {N m : ℕ} (ι : Fin m ↪ Fin N) (C H q c L : ℝ)
    (X Y Z bad : Fin m → Ω → ℝ) (truth est : Ω → Fin N → Fin N → ℝ)
    (fit : Ω → Fin m → Fin N → ℝ),
  0 < N → 0 < m → c*N ≤ (m:ℝ) →
  0 < C → 0 < H → 0 < q → 4*C^2*H*q ≤ 1 → 0 < c → 0 < L →
  (∀ j, Integrable (X j) μ ∧ Integrable (Y j) μ ∧ Integrable (Z j) μ ∧
    Integrable (fun w => (X j w)^2) μ ∧ Integrable (fun w => tooLarge C (X j w)) μ ∧
    Integrable (bad j) μ) →
  (∀ j w, 0 ≤ X j w ∧ 0 ≤ Y j w ∧ (Z j w)^2 ≤ X j w * Y j w) →
  (∀ j, (∫ w, Z j w ∂μ) = 1 ∧ (∫ w, Y j w ∂μ) ≤ C ∧
    (∫ w, (X j w)^2 ∂μ) ≤ H ∧ (∫ w, bad j w ∂μ) ≤ q/4) →
  (∀ j w, 0 ≤ bad j w ∧ (bad j w < 1 →
    L * X j w * N ≤ (∑ i, (fit w j i - truth w (ι j) i)^2) ∧
    (∑ i, (fit w j i - est w (ι j) i)^2) ≤ (∑ i, (truth w (ι j) i - est w (ι j) i)^2))) →
  Integrable (fun w => failAt (c*L*q/(32*C)) (matrixMSE (truth w) (est w))) μ →
  q/2 ≤ ∫ w, failAt (c*L*q/(32*C)) (matrixMSE (truth w) (est w)) ∂μ

/- Apply matrix_risk with e j w = (∑i, (truth w (ι j) i−est w (ι j) i)²)/N.
   Use regression_transfer on bad<1. For c ∑ e ≤ m R, Finset.sum_map or
   Finset.sum_image gives the selected sum as a subsum of the full column sum.
   Multiply by N², using 0<N, and c*N≤m. No random-matrix norm bound assumed.
   Inputs still include the score and design estimates, and LS optimality. -/
end MinorityClean
