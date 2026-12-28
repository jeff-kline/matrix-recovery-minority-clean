/- §4.1 joint detection ⇒ termination. Use MinorityClean.Ambient, Stopping.
   Separate finite iteration horizon J (paper: r²) and last scale T.
   All step assumptions are implications, so do not require any updates after stopping.
   G, B use coordinates of the fixed S, not the changing W. -/
noncomputable section
open Finset Matrix
namespace MinorityClean

def detectorStops : Prop :=
  ∀ (p : ℝ), 0 < p →
  ∃ (L m : ℕ) (κ : ℝ), 0 < L ∧ 0 < m ∧ Even m ∧ 0 < κ ∧
  ∀ (N r T J s o : ℕ) (K2 D α t0 a U : ℝ) (X : Fin N → Fin r → ℝ)
    (t E : Fin N → Fin N → ℝ) (C : Fin N → Finset (Fin N))
    (d : ℕ → ℕ) (V : ∀ n, Fin N → Fin (d n) → ℝ)
    (R : ℕ → Fin N → Fin N → ℝ)
    (G : ℕ → Matrix (Fin s) (Fin s) ℝ) (B : ℕ → Matrix (Fin o) (Fin s) ℝ),
  0 < N → 0 < r → 0 < K2 → K2 ≤ (r:ℝ)^2 → 0 < D → α^2*r = (N:ℝ) →
  IsOrthonormalCols X →
  (∀ i, p*N ≤ ((C i).card:ℝ)) → (∀ i, ∀ j ∈ C i, E i j = 0) →
  1024*(L:ℝ)^2 ≤ p^2*(r:ℝ)^3 →
  0 < t0 → 16*(r:ℝ)*t0^2 = 1 → (r:ℝ) < t0*2^T →
  0 ≤ a → 4*K2*D*a ≤ κ^2*(r:ℝ)^2 → U^s < (1+a)^J →
  G 0 = 1 → (∀ n < J, r ≤ d n) →
  ((∀ n < J, r < d n) →
    (∀ n < J, G (n+1) = G n + (B n)ᵀ * B n) ∧
    (∃ h : (G J).PosSemidef, ∀ i, h.isHermitian.eigenvalues i ≤ U) ∧
    (∀ n < J, (d n:ℝ) ≤ D*r ∧ IsOrthonormalCols (V n) ∧
      (∀ i, 2*α^2*((∑ k, (V n i k)^2) + ∑ b, (X i b)^2) ≤ K2) ∧
      4*K2*(r:ℝ)^5*(∑ i, ∑ j, (R n i j +
        ∑ k, frameWitness X (V n) α i k * coord (V n) (t j) k - E i j)^2) ≤ (N:ℝ)^2 ∧
      (∀ k : Fin (d n), ∃ v : Fin s → ℝ,
        0 < v ⬝ᵥ (G n *ᵥ v) ∧ v ⬝ᵥ (G n *ᵥ v) ≤ 2 ∧
        (r:ℝ)^4 * ambientColumn L m T t0 (R n) t (V n) k ≤
          (N:ℝ) * ∑ j, ((B n *ᵥ v) j)^2))) →
  ∃ n < J, d n = r

/- Proof: obtain L,m,κ from assembled_surplus_ambient BEFORE the dataset.
   Assume no equality, so all d n>r for n<J. At each n get k, then v as above.
   Put P=ambientColumn ..., Y=∑ (B v)². Chain
     4 K2 D a N ≤ κ²r²N ≤ 2 K2 D r⁴ P ≤ 2 K2 D N Y.
   Cancel 2 K2 D N>0 for 2a≤Y. Define v(n)=0 outside n<J (by_cases and
   classical choice), apply stopping_time. No gain hypothesis.
   The last displayed bound encodes the stacking definition at input basis
   column k (v its coordinates in S), B=r²D(W), 1/√N normalization.
   Remaining inputs include the small q spectral condition, stacking representation,
   leverage, residual, terminal growth cap and rank lower bound. -/
end MinorityClean
