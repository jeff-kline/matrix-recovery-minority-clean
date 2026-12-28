/- §4.2 Clean tangent bound. Use the centered operator hypothesis in the equivalent
   quadratic form below. L=AYᵀ+XDᵀ, XᵀA=0. H is 0/1 for the paper. -/
noncomputable section
open Finset
namespace MinorityClean

def ipRows {N r : ℕ} (A B : Fin N → Fin r → ℝ) (i j : Fin N) : ℝ :=
  ∑ a, A i a * B j a

def cleanTangentTarget : Prop :=
  ∀ {N r : ℕ} (A X Y D : Fin N → Fin r → ℝ)
    (H : Fin N → Fin N → ℝ) (ρ σ R w K : ℝ),
  0 ≤ σ → 0 ≤ w → 0 < K → 2*σ*R ≤ w →
  (∀ a b, ∑ i, X i b * A i a = 0) →
  (∀ i, ∑ b, (X i b)^2 ≤ R) → (∀ j, ∑ a, (Y j a)^2 ≤ R) →
  (∀ u v : Fin N → ℝ, -(σ*((∑ i, (u i)^2) + ∑ j, (v j)^2)) ≤
     2 * ∑ i, ∑ j, (H i j - ρ) * u i * v j) →
  (∀ i, w * (∑ a, (A i a)^2) ≤ ∑ j, H i j * (ipRows A Y i j)^2) →
  (∀ j, w * (∑ b, (D j b)^2) ≤ ∑ i, H i j * (ipRows X D i j)^2) →
  (∀ i, (∑ j, (ipRows A Y i j)^2) ≤ K * ∑ a, (A i a)^2) →
  (∀ j, (∑ i, (ipRows X D i j)^2) ≤ K * ∑ b, (D j b)^2) →
  w/(2*K) * (∑ i, ∑ j, (ipRows A Y i j + ipRows X D i j)^2) ≤
    ∑ i, ∑ j, H i j * (ipRows A Y i j + ipRows X D i j)^2

/- Proof: write U=ipRows A Y, V=ipRows X D.
   A reusable mixed-term identity for weight J i j by expanding products:
      ∑ᵢⱼ Jᵢⱼ Uᵢⱼ Vᵢⱼ = ∑ₐᵦ ∑ᵢⱼ Jᵢⱼ (Aᵢₐ Xᵢᵦ)(Yⱼₐ Dⱼᵦ).
   At J=1 each summand is zero by XᵀA=0. Thus replace H by H−ρ in the mixed term.
   Apply the spectral bound per pair a,b. The two summed squared norms are
   ∑ᵢ (∑ₐ Aᵢₐ²)(∑ᵦ Xᵢᵦ²) and ∑ⱼ (∑ₐ Yⱼₐ²)(∑ᵦ Dⱼᵦ²). Bound each via R.
   For S=‖A‖²+‖D‖², masked energy ≥ (w−σR)S ≥ wS/2. Unmasked ≤ KS.
   σ=‖H−ρJ‖op, R=O(r), w=c pN, K=O(N). This quadratic version of the
   paper's Cauchy estimate costs no extra asymptotic factor. -/

/- Projection transfer to the approximate tangent. F is Δ from huber_step,
   G is its orthogonal projection onto the true tangent. -/
def tangentTransferTarget : Prop :=
  ∀ {ι : Type} [Fintype ι] (C : Finset ι) (F G : ι → ℝ) (γ : ℝ),
  0 < γ → γ ≤ 1 →
  γ * (∑ i, (G i)^2) ≤ ∑ i ∈ C, (G i)^2 →
  (∑ i, (F i-G i)^2) ≤ γ/64 * ∑ i, (F i)^2 →
  γ / 2 * (∑ i, (F i)^2) ≤ ∑ i ∈ C, (F i)^2
/- Use 4 y² ≤ 5 x² + 20 (x−y)² twice, since the difference is (5x−4y)².
   Thus ∑G² ≥ 4/5 ∑F²−4∑diff² globally, ∑_C F² ≥4/5 ∑_C G²−4∑diff² on C.
   This gives 16/25 − (16/5+4)/64 > 1/2. No actual projection operator required. -/
end MinorityClean
