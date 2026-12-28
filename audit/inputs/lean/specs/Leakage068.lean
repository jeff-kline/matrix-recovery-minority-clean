/- §4.1 Signal retention and initialization. X is an orthonormal basis of P.
   Linking the operator with actual data, rather than taking the corrected
   residual smallness premise as a black box. Import Frames and Ambient. -/
noncomputable section
open Finset
namespace MinorityClean

def projectRow {N r : ℕ} (X : Fin N → Fin r → ℝ) (y : Fin N → ℝ) (i : Fin N) : ℝ :=
  ∑ a, X i a * coord X y a

def leak {N r d : ℕ} (X : Fin N → Fin r → ℝ) (V : Fin N → Fin d → ℝ) : ℝ :=
  ∑ a, ∑ i, (X i a - projectRow V (fun j => X j a) i)^2

def leakRankTarget : Prop :=
  ∀ {N r d : ℕ} (X : Fin N → Fin r → ℝ) (V : Fin N → Fin d → ℝ),
  IsOrthonormalCols X → IsOrthonormalCols V →
  leak X V + (d:ℝ) = leak V X + (r:ℝ) ∧
  (leak X V < 1 → r ≤ d) ∧
  (d = r → leak V X = leak X V)

/- Expand via projection_identity and swap the identical squared Gram sums.
   The leaked energy outside W is <1 exactly when needed for the rank argument
   (sufficient, not necessary). -/

def projectLossTarget : Prop :=
  ∀ {N r d : ℕ} (X : Fin N → Fin r → ℝ) (V : Fin N → Fin d → ℝ)
    (z : Fin N → ℝ), IsOrthonormalCols X → IsOrthonormalCols V →
  (∑ i, (projectRow X z i - projectRow X (projectRow V z) i)^2) ≤
    leak X V * ∑ i, (z i)^2

/- Apply frame_norm with coefficients coord X z a − coord X (projectRow V z) a.
   Rewrite each coefficient as ∑ i, (X i a − projectRow V (fun j=>X j a) i)*z i
   by swapping sums (self-adjoint projector). Apply ordinary finite Cauchy per a. -/

def correctedResidualTarget : Prop :=
  ∀ {N r d : ℕ} (X : Fin N → Fin r → ℝ) (V : Fin N → Fin d → ℝ)
    (t M E w : Fin N → ℝ) (α : ℝ),
  IsOrthonormalCols X → IsOrthonormalCols V →
  (∀ i, α*t i = M i + E i + w i) →
  (∑ i, (α*t i - α*projectRow V t i +
    ∑ k, frameWitness X V α i k * coord V t k - E i)^2) ≤
  3 * ((∑ i, (w i)^2) + (∑ i, (α*projectRow X t i - M i)^2)
         + α^2 * leak X V * ∑ i, (t i)^2)

/- Per column, expand frameWitness. The sum inside the squared residual equals
   w + (M−αPt) + α(Pt−PWt). Use projectLossTarget. This gives hΔ of 052/063 after
   summing over j whenever the RHS meets the stated budget. The second term is
   the small projection of E+w for signals in P. -/

def initializationTarget : Prop :=
  ∀ {N r d : ℕ} (X : Fin N → Fin r → ℝ) (V : Fin N → Fin d → ℝ)
    (z M : Fin N → ℝ), IsOrthonormalCols X → IsOrthonormalCols V → d = r →
  (∑ i, (projectRow V z i - M i)^2) ≤
  2 * (∑ i, (projectRow X z i - M i)^2) + 4 * leak X V * ∑ i, (z i)^2

/- For P=X Xᵀ, W=V Vᵀ, apply Cauchy rowwise to (W−P)z. The squared Frobenius
   norm of W−P is d+r−2∑ₐₖ (∑ᵢ Xᵢₐ Vᵢₖ)² = 2 leak X V by projection_identity.
   Expand ∑ᵢⱼ Wᵢⱼ Pᵢⱼ by swapping sums; pure squares use frame_norm.
   Lastly split Wz−M into (W−P)z and Pz−M. Sum over observed columns externally.
   Remains conditional on the true-span estimate, noise and leakage. -/
end MinorityClean
