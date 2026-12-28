/- §4.2 Uniform clipped score; import Huber. The finite test set suffices even
   though both τ and the displacement may depend on the observations. -/
noncomputable section
open Finset
namespace MinorityClean

def clipBreakpoints : Prop :=
  ∀ {ι : Type} [Fintype ι] (E Δ : ι → ℝ) (K : ℝ), 0 ≤ K →
  (∀ j, (∑ i, clip |E j| (E i)*Δ i) ≤ |E j|*K) →
  ∀ τ : ℝ, 0 ≤ τ → (∑ i, clip τ (E i)*Δ i) ≤ τ*K

/- Proof: interpolate the UNNORMALIZED inequality, avoiding division by τ.
   S = insert 0 (univ.image (fun i => |E i|)).
   At 0, clip is 0; other points are the given bounds.
   If no value in S is ≥ τ, use its maximum a. All coordinates saturated,
   clip τ E_i = clip a E_i, aK ≤ τK. Covers S={0}.
   Else take a=max(S.filter (·≤τ)), b=min(S.filter (τ≤·)).
   If a=b use endpoint. Else ∀i, |E i| ≤ a or b ≤ |E i|; elementary split on sign:
     (b-a)clip τ x = (b-τ)clip a x + (τ-a)clip b x.
   Multiply by Δ i before summing. No assumption about the sign of Δ.
   Bound at a,b and divide by b-a>0. This is exactly the paper's finite
   uniformity argument in homogeneous form. -/

def clipProjectionTarget : Prop :=
  ∀ {ι : Type} [Fintype ι] (E Δ : ι → ℝ) (K A : ℝ), 0 ≤ K → 0 ≤ A →
  (∑ i, (Δ i)^2) = (Fintype.card ι:ℝ)*A^2 →
  (∀ j, ∃ G : ι → ℝ,
    (∑ i, clip |E j| (E i)*Δ i) = (∑ i, G i * Δ i) ∧
    (∑ i, (G i)^2) ≤ (Fintype.card ι:ℝ)*(|E j|*K)^2) →
  ∀ τ : ℝ, 0 ≤ τ → (∑ i, clip τ (E i)*Δ i) ≤ (Fintype.card ι:ℝ)*(τ*K)*A

/- For the projection target apply finite Cauchy at the endpoints, use
   clipBreakpoints with K' = card ι * K * A. At τ K ≤ γ δ/256 get huber_step's
   hscore. Combine this and tangent_transfer with huber_step for a one-step
   theorem depending only on endpoint projected energies, the approximation
   of the tangent and the original clean inequality rather than hscore/htan.
   Uniformity does not need independent E_i or finitely many choices of Δ.
   G represents the projection of the clipped error onto the approximate tangent.
   The probability and subspace perturbation bounds for G remain inputs. -/
end MinorityClean
