/- Final T4 target. Import MinorityClean.Stop, Leakage and the generic
   refinement definitions and theorem in Recover083.lean. -/
noncomputable section
open Matrix Finset
namespace MinorityClean

def pairData {N : ℕ} (F : Fin N → Fin N → ℝ) (u : Fin N × Fin N) : ℝ := F u.1 u.2

def pairClean {N : ℕ} (C : Fin N → Finset (Fin N)) : Finset (Fin N × Fin N) :=
  univ.filter (fun u => u.2 ∈ C u.1)

def conditionalRecovery : Prop :=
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
  ∀ (γ δ ε η : ℝ) (M w : Fin N → Fin N → ℝ)
    (Q : ℕ → (Fin N × Fin N) → ℝ),
  0 < γ → γ ≤ 1 → 0 < δ → 0 ≤ ε → 0 < η →
  (∀ i j, |w i j| ≤ ε) →
  (∀ i j, α*t j i = M i j + E i j + w i j) →
  (∀ n < J, d n = r → (∀ b < n, d b ≠ r) →
    IsOrthonormalCols (V n) ∧
    (∀ i j, Q 0 (i,j) = projectRow (V n) (fun u => α*t j u) i) ∧
    (∑ j, (2 * (∑ i, (projectRow X (fun u => α*t j u) i - M i j)^2)
      + 4 * leak X (V n) * ∑ i, (α*t j i)^2)) ≤ (N:ℝ)^2*δ^2) →
  traceFits γ δ ε η (pairData M) (pairData E) (pairData w) (pairClean C) Q →
  ∃ n < J, d n = r ∧ (∀ b < n, d b ≠ r) ∧
    ∃ k, radiusAt δ k ≤ threshold ε η γ ∧
      (∀ j < k, threshold ε η γ < radiusAt δ j) ∧
      inBall (Q k) (pairData M) (threshold ε η γ)

end MinorityClean
