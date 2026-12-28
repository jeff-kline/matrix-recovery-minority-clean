/- Specifications. Section 11, “Scoring rule” and “From observed products to all products”.
ι indexes observed edges; outside = complement of I × J within the observed edges.
chosen, rival are level scores (0 or 1, [0,1] also allowed).
missed = clean inside edges missed at the loosest tolerance.
large l is the set of inside edges with offset ≥ a_l on which chosen earns positive score.
A, B are upper bounds on the score gap and count of large gains per level respectively.
Use A=B=ζND. -/
noncomputable section
open Finset
namespace MinorityClean

def intermediate {ι : Type} (e : ι → ℝ) (lo hi : ℝ) (i : ι) : Prop :=
  lo < e i ∧ e i < hi

def scoringTarget : Prop :=
  ∀ {ι : Type} [Fintype ι] [DecidableEq ι] (m : ℕ)
    (lo hi : Fin m → ℝ) (e : ι → ℝ) (chosen rival : Fin m → ι → ℝ)
    (outside missed : Finset ι) (large : Fin m → Finset ι) (A B : ℝ),
  0 < m →
  (∀ j k, j < k → hi k ≤ lo j) →
  (∀ l i, 0 ≤ chosen l i ∧ chosen l i ≤ 1 ∧ 0 ≤ rival l i ∧ rival l i ≤ 1) →
  (∀ l i, i ∈ missed → chosen l i = 0 ∧ rival l i = 1) →
  (∀ l i, i ∉ outside → e i ≤ lo l → rival l i = 1) →
  (∀ l i, i ∉ outside → hi l ≤ e i → 0 < chosen l i → i ∈ large l) →
  (∀ l, ((large l).card : ℝ) ≤ B) →
  (∑ l, ∑ i, (rival l i - chosen l i)) ≤ (m:ℝ)*A →
  (m:ℝ) * (missed.card:ℝ) ≤
    (m:ℝ) * (A+B+(outside.card:ℝ)) + (Fintype.card ι:ℝ)

/- Proof: 1_missed ≤ rival−chosen+1_outside+1_large+1_band pointwise.
   For fixed i at most one l has lo l < e i < hi l by trichotomy, so the count
   via filter.card_le_one is ≤ 1. Sum and commute.
   Optional product bridge: ι can be all N² entries for the next lemma.
   W is the squared normalized error, F the clean edge set, missed ⊆ F.
   c=4θ₁², b=C₅², denom=ND, coeff=p/N². The input mix is an external
   spectral discrepancy bound. -/

def scoreProductTarget : Prop :=
  ∀ {ι : Type} [Fintype ι] [DecidableEq ι]
    (W : ι → ℝ) (F missed : Finset ι) (c b denom coeff mix : ℝ),
  0 ≤ c → 0 ≤ b → 0 < denom →
  (∀ i ∈ F, W i ≤ b) → (∀ i ∈ F, i ∉ missed → W i ≤ c) →
  coeff * (∑ i, W i) ≤ (∑ i ∈ F, W i) / denom + mix →
  coeff * (∑ i, W i) ≤ ((F.card:ℝ)*c + (missed.card:ℝ)*b) / denom + mix

end MinorityClean
