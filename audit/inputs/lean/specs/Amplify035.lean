/- Proposed targets for MinorityClean, §4.1, after scalar_detection.
   Paste in a module importing the actual definitions. These are specifications.
   All energy quantities are squared.  K2 is K squared. -/
noncomputable section
open Finset
namespace MinorityClean

def retained {N : ℕ} (r : ℝ) (s2 v : Fin N → ℝ) (i : Fin N) : Prop :=
  1 ≤ 4 * r * s2 i ∧ v i ≤ 1

/-- Pure averaging version. May be proved first, independently of the Fourier files. -/
def amplifyTarget : Prop :=
  ∀ (N : ℕ) (r K2 D κ op : ℝ) (s2 v energy : Fin N → ℝ),
  0 < N → 0 < r → 0 < K2 → 0 < D → 0 < κ →
  (∀ i, s2 i ≤ K2) → (N : ℝ) ≤ r * ∑ i, s2 i →
  (∀ i, 0 ≤ v i) → 4 * r * K2 * (∑ i, v i) ≤ N →
  (∀ i, 0 ≤ energy i) →
  (∀ i, retained r s2 v i → κ^2 ≤ energy i) →
  (∑ i, energy i) ≤ (N : ℝ) * D * r * op^2 →
  κ^2 ≤ 2 * K2 * D * r^2 * op^2

/-- Optional RMS-to-atom bridge. The set can be strictly smaller than univ. -/
def cleanRmsTarget : Prop :=
  ∀ (N L : ℕ) (p v : ℝ) (C : Finset (Fin N)) (θ : Fin N → ℝ),
  0 < p → p * N ≤ (C.card : ℝ) → v ≤ 1 →
  (∑ j ∈ C, (8 * (L : ℝ) * |θ j|)^2) ≤ (N : ℝ) * p^2 * v →
  atom θ C L p

/-- Join the actual scalar result to the energy estimate. No common scale,
    direction, test degree, frequency or clean set across rows. -/
def surplusTarget : Prop :=
  ∀ (N L m : ℕ) (r K2 D κ op p : ℝ) (s2 v energy lam : Fin N → ℝ)
    (C : Fin N → Finset (Fin N)) (z g : Fin N → Fin N → ℝ),
  0 < N → 0 < L → 0 < m → Even m → 0 < p → 0 < κ →
  gridOK L p → budget L m κ p →
  0 < r → 0 < K2 → 0 < D →
  (∀ i, s2 i ≤ K2) → (N : ℝ) ≤ r * ∑ i, s2 i →
  (∀ i, 0 ≤ v i) → 4 * r * K2 * (∑ i, v i) ≤ N →
  (∀ i, 0 ≤ energy i) →
  (∀ i, retained r s2 v i → 1 ≤ lam i ∧ lam i ≤ 2) →
  (∀ i, retained r s2 v i →
    atom (fun j => z i j + lam i * g i j) (C i) L p) →
  (∀ i, retained r s2 v i → ∀ l ≤ L, ∀ a < m,
    ‖defect (moment (z i) (g i) l) a‖^2 ≤ energy i) →
  (∑ i, energy i) ≤ (N : ℝ) * D * r * op^2 →
  κ^2 ≤ 2 * K2 * D * r^2 * op^2

end MinorityClean
