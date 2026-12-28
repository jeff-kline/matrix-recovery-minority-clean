/- Target only. Use the public definitions in MinorityClean. -/
noncomputable section
open Finset
namespace MinorityClean

def frameWitness {N r d : ℕ} (X : Fin N → Fin r → ℝ) (V : Fin N → Fin d → ℝ)
    (α : ℝ) (i : Fin N) (k : Fin d) : ℝ :=
  α * (V i k - ∑ a, X i a * (∑ j, X j a * V j k))

def rawColumn {N d : ℕ} (L m T : ℕ) (t0 : ℝ)
    (R : Fin N → Fin N → ℝ) (x : Fin N → Fin d → ℝ) (k : Fin d) : ℝ :=
  ∑ i, ∑ n ∈ range (T+1), ∑ l ∈ range (L+1), ∑ a ∈ range m,
    ∑ w : Fin a → Fin d, ‖rawTest (fun i j => R i j / (t0 * 2^n)) x i l a k w‖^2

def assembledSurplus : Prop :=
  ∀ (p : ℝ), 0 < p →
  ∃ (L m : ℕ) (κ : ℝ), 0 < L ∧ 0 < m ∧ Even m ∧ 0 < κ ∧
  ∀ (N r d T : ℕ) (K2 D α t0 : ℝ) (X : Fin N → Fin r → ℝ) (V x : Fin N → Fin d → ℝ)
    (R E : Fin N → Fin N → ℝ) (C : Fin N → Finset (Fin N)),
  0 < N → 0 < r → r + 1 ≤ d → (d:ℝ) ≤ D*r →
  0 < K2 → K2 ≤ (r:ℝ)^2 → 0 < D → α^2 * r = (N : ℝ) →
  IsOrthonormalCols X → IsOrthonormalCols V →
  (∀ i, 2 * α^2 * (∑ k, (V i k)^2 + ∑ a, (X i a)^2) ≤ K2) →
  (∀ i, p * N ≤ ((C i).card : ℝ)) → (∀ i, ∀ j ∈ C i, E i j = 0) →
  4 * K2 * (r:ℝ)^5 * (∑ i, ∑ j,
    (R i j + ∑ k, frameWitness X V α i k * x j k - E i j)^2) ≤ (N:ℝ)^2 →
  1024 * (L:ℝ)^2 ≤ p^2 * (r:ℝ)^3 →
  0 < t0 → 16 * (r:ℝ) * t0^2 = 1 → (r:ℝ) < t0 * 2^T →
  ∃ k : Fin d, κ^2 * N ≤ 2 * K2 * D * (r:ℝ)^2 * rawColumn L m T t0 R x k

end MinorityClean
