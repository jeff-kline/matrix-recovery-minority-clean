/- §2.2. Quantitative reduction from regression to *probability of matrix error*.
   Use MinorityClean.Converse. Let m be the number of corrupted columns; after
   relabeling take j:Fin m. e j = mean squared output error of column j and
   R = squared Frobenius error of the whole matrix divided by N². c ≤ m/N.
   X is the normalized clipped-coefficient squared error, Y the normalized squared
   score, Z the normalized inner product as in scoreRiskTarget. L is a lower bound
   on the squared least singular value of design X_{:k}/√r, multiplied by k/N.
   bad is the event of a failing singular value estimate or truth outside the ball.
   No moments of R or independence across columns. -/
noncomputable section
open MeasureTheory Finset
namespace MinorityClean

def failAt (u x : ℝ) : ℝ := if u < x then 1 else 0

def regressionTransfer : Prop :=
  ∀ {N : ℕ} (L X e : ℝ) (truth fit est : Fin N → ℝ),
  0 < N →
  L * X * N ≤ (∑ i, (fit i - truth i)^2) →
  (∑ i, (fit i - est i)^2) ≤ (∑ i, (truth i - est i)^2) →
  (∑ i, (truth i - est i)^2) = (N:ℝ)*e →
  L * X ≤ 4*e
/- truth and fit are true and LS fitted predictions after subtracting the disclosed
   contribution. est is the proposed recovered column, with that same subtraction.
   First inequality from the design bound + contraction by clipping when true v
   lies in the ball. Second is LS optimality. Two squares pointwise, cancel N. -/

def matrixRiskTarget : Prop :=
  ∀ {Ω : Type} [MeasurableSpace Ω] (μ : Measure Ω) [IsProbabilityMeasure μ]
    {m : ℕ} (C H q c L : ℝ) (X Y Z e bad : Fin m → Ω → ℝ) (R : Ω → ℝ),
  0 < m → 0 < C → 0 < H → 0 < q → 4*C^2*H*q ≤ 1 → 0 < c → 0 < L →
  (∀ j, Integrable (X j) μ ∧ Integrable (Y j) μ ∧ Integrable (Z j) μ ∧
    Integrable (fun w => (X j w)^2) μ ∧ Integrable (fun w => tooLarge C (X j w)) μ ∧
    Integrable (bad j) μ) →
  (∀ j w, 0 ≤ X j w ∧ 0 ≤ Y j w ∧ (Z j w)^2 ≤ X j w * Y j w) →
  (∀ j, (∫ w, Z j w ∂μ) = 1 ∧ (∫ w, Y j w ∂μ) ≤ C ∧
    (∫ w, (X j w)^2 ∂μ) ≤ H ∧ (∫ w, bad j w ∂μ) ≤ q/4) →
  (∀ j w, 0 ≤ e j w ∧ 0 ≤ bad j w ∧ (bad j w < 1 → L*X j w ≤ 4*e j w)) →
  (∀ w, c * (∑ j, e j w) ≤ (m:ℝ)*R w) →
  Integrable (fun w => failAt (c*L*q/(32*C)) (R w)) μ →
  q/2 ≤ ∫ w, failAt (c*L*q/(32*C)) (R w) ∂μ

/- Proof plan. For each j, use score_risk with the supplied hypotheses to get
   q ≤ E tooLarge_j. For each w, prove
      ∑ⱼ tooLarge_j ≤ ∑ⱼ bad_j + m*q/4 + m*failAt(...,R).
   If R exceeds cLq/(32C), trivial because each indicator ≤1.
   Otherwise prove L*tooLarge_j ≤ L*bad_j + 8*C*e_j pointwise. Sum, multiply by c,
   and use c∑ e ≤ mR and 32 C R ≤ c L q. Cancel cL.
   Integrate only the displayed sum of indicators (integral_finsetSum) via
   integral_mono. The possibly unbounded errors e and R never need integration.
   Cancel m to finish. The quantitative statement yields a contradiction to
   convergence in probability without needing a uniform-integrability argument.
   No claim of formalizing joint score calculation, design probability, clipping
   geometry, or the reduction from the random prior to fixed offsets. If time,
   strengthen the transfer premise by instantiating regressionTransfer with actual
   fitted, estimated and truth vectors rather than assuming L*X ≤4*e directly. -/
end MinorityClean
