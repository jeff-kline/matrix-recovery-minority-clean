/- Exact target for the extra Theorem 4 pass. Use MinorityClean.Huber,
   Leakage and Stop. First prove the generic refinement. Second, splice the
   end below into detectorStops and prove that joint statement. -/
noncomputable section
open Finset
namespace MinorityClean

def inBall {ι : Type} [Fintype ι] (Q M : ι → ℝ) (δ : ℝ) : Prop :=
  (∑ i, (Q i - M i)^2) ≤ (Fintype.card ι : ℝ)*δ^2

def fitsAt {ι : Type} [Fintype ι] (γ δ : ℝ) (M E w Q : ι → ℝ)
    (C : Finset ι) : Prop :=
  ∃ (τ A : ℝ) (Q₀ M' : ι → ℝ), δ ≤ τ ∧
    (∀ i, |Q₀ i - M i| ≤ γ * δ / 256) ∧
    (∀ i, |Q i - M' i| ≤ τ / 4) ∧ (∀ i, |Q₀ i - M' i| ≤ τ / 4) ∧
    0 ≤ A ∧ (∑ i, (Q i - Q₀ i)^2) = (Fintype.card ι:ℝ)*A^2 ∧
    γ / 2 * (∑ i, (Q i - Q₀ i)^2) ≤ (∑ i ∈ C, (Q i - Q₀ i)^2) ∧
    (∑ i, clip τ (E i) * (Q i - Q₀ i)) ≤ (Fintype.card ι:ℝ)*(γ*δ/256)*A ∧
    (∑ i, hub τ (M i + E i + w i - Q i)) ≤
      (∑ i, hub τ (M i + E i + w i - Q₀ i)) + γ*(Fintype.card ι:ℝ)*δ^2/4096

def radiusAt (δ : ℝ) (j : ℕ) : ℝ := δ * ((1:ℝ)/2)^j
def threshold (ε η γ : ℝ) : ℝ := 16 * max ε η / γ

def traceFits {ι : Type} [Fintype ι] (γ δ ε η : ℝ)
    (M E w : ι → ℝ) (C : Finset ι) (Q : ℕ → ι → ℝ) : Prop :=
  ∀ j, threshold ε η γ < radiusAt δ j → inBall (Q j) M (radiusAt δ j) →
    fitsAt γ (radiusAt δ j) M E w (Q (j+1)) C

def refineToTolerance : Prop :=
  ∀ {ι : Type} [Fintype ι] (γ δ ε η : ℝ)
    (M E w : ι → ℝ) (C : Finset ι) (Q : ℕ → ι → ℝ),
  0 < Fintype.card ι → 0 < γ → γ ≤ 1 → 0 < δ → 0 ≤ ε → 0 < η →
  (∀ i, |w i| ≤ ε) → (∀ i ∈ C, E i = 0) →
  inBall (Q 0) M δ → traceFits γ δ ε η M E w C Q →
  ∃ k : ℕ, radiusAt δ k ≤ threshold ε η γ ∧
    (∀ j < k, threshold ε η γ < radiusAt δ j) ∧
    (∀ j ≤ k, inBall (Q j) M (radiusAt δ j)) ∧
    inBall (Q k) M (threshold ε η γ)

/- Choose k least with δ (1/2)^k ≤ threshold. Use tendsto_pow_atTop_nhds_zero_of_lt_one
   then Nat.find. Induct j≤k. At j<k, 16 ε/γ < radius, destruct fitsAt, apply
   huber_step, radiusAt δ (j+1) = radiusAt δ j / 2. k=0 allowed. No assumption
   that the next step is closer. The concrete point is that a fit with tolerances
   and certified tangent/score inequalities suffices.

   Joint target: copy detectorStops through the final stacking inequality.
   Immediately before its final ∃ n < J, d n = r conclusion add binders:
      ∀ (γ δ ε η : ℝ) (M w : Fin N → Fin N → ℝ)
        (Q : ℕ → (Fin N × Fin N) → ℝ),
      0<γ → γ≤1 → 0<δ → 0≤ε → 0<η →
      (∀ i j, |w i j| ≤ ε) →
      (∀ i j, α*t j i = M i j + E i j + w i j) →
   Set Z j i = α*t j i. Let flat M (i,j)=M i j, flat E and flat w likewise.
   Cflat = univ.filter (fun u => u.2 ∈ C u.1). Fix data for the FIRST terminal n:
      (∀ n<J, d n = r → (∀ b<n, d b ≠ r) →
       IsOrthonormalCols (V n) ∧
       (∀ i j, Q 0 (i,j) = projectRow (V n) (Z j) i) ∧
       (∑ j, (2 * (∑ i, (projectRow X (Z j) i - M i j)^2)
              + 4 * leak X (V n) * ∑ i, (Z j i)^2)) ≤ (N:ℝ)^2*δ^2) →
      traceFits γ δ ε η (flat M) (flat E) (flat w) Cflat Q →
      ∃ n < J, d n = r ∧ (∀ b<n, d b ≠ r) ∧
       ∃ k, radiusAt δ k ≤ threshold ε η γ ∧
         (∀ j<k, threshold ε η γ < radiusAt δ j) ∧
         inBall (Q k) (flat M) (threshold ε η γ)

   Proof: detector_stops → least terminal index via Nat.find; apply initialization
   columnwise and Fintype.sum_prod_type, Finset.sum_comm. Then refineToTolerance.
   This is a conditional *trace* theorem. A real algorithm trace supplies Q, the
   fit predicates, detector facts and true-projection energy. No per-step
   contraction, warm-start error bound on VZ, termination or final accuracy is an
   input. Please retain this exact boundary and report it in the prose. -/
end MinorityClean
