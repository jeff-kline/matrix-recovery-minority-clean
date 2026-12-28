/- §12. Exact specs, not a compiled file. Use Bool for the two graph sides.
Side s uses neighbors in side !s. Set q=4 L²/(c²D), M=bN, h=h_*.
The only graph input is a deterministic bound for all small sets.
bad t s j = errors strictly above level j after t terminal-scale steps. -/
noncomputable section
open Finset
namespace MinorityClean

def exceed {N : ℕ} (e : Fin N → ℝ) (A h : ℝ) (j : ℕ) : Finset (Fin N) :=
  univ.filter (fun i => A^j * h < e i)

def tailTarget : Prop :=
  ∀ {N : ℕ} (A h M q : ℝ) (e : ℕ → Bool → Fin N → ℝ)
    (expand : Bool → Finset (Fin N) → Finset (Fin N)),
  1 ≤ A → 0 < h → 0 ≤ M → 0 ≤ q → q ≤ 1 →
  (∀ s S, (S.card:ℝ) ≤ M → ((expand s S).card:ℝ) ≤ q * S.card) →
  (∀ t s, ((exceed (e t s) A h 0).card:ℝ) ≤ M) →
  (∀ t s j, exceed (e (t+1) s) A h (j+1) ⊆ expand s (exceed (e t (!s)) A h j)) →
  ∀ (t : ℕ) (s : Bool) (j : ℕ), j ≤ t →
    ((exceed (e t s) A h j).card:ℝ) ≤ M*q^j

/- For the step inclusion one can also derive the needed inequality from
   C3(h + A^j*h) ≤ A^(j+1)*h for A ≥ 1+2C3. -/

def finalRiskTarget : Prop :=
  ∀ {N : ℕ} (A h M q : ℝ) (e : Fin N → ℝ) (t : ℕ),
  1 ≤ A → 0 < h → 0 ≤ M → 0 ≤ q → (∀ i, 0 ≤ e i) →
  (∀ j ≤ t, ((exceed e A h j).card:ℝ) ≤ M*q^j) → M*q^t < 1 →
  (∀ i, e i ≤ A^t*h) ∧
  (∑ i, (e i)^2) ≤ h^2*((N:ℝ) + M*A^2*∑ j ∈ range t, (A^2*q)^j)

/- Proof. Induct on t for tailTarget. Bound M*q^j ≤ M at each step.
   For finalRiskTarget the integer count at t is zero. For 0≤x≤A^t h prove
   x² ≤ h² + ∑ j<t, if A^j*h < x then (A^(j+1)*h)² else 0.
   Induct on t and split at A^t*h. Below use IH, above the new summand suffices.
   Sum over i, commute sums, each level contributes card(exceed j)*(A^(j+1)*h)².
   This gives the exact finite geometric sum without limits. -/

def productRiskTarget : Prop :=
  ∀ {N : ℕ} (e f : Fin N → ℝ) (err : Fin N → Fin N → ℝ) (S B R : ℝ),
  0 ≤ S → (∀ i j, |err i j| ≤ S*(e i+f j)) →
  (∀ i, e i ≤ B) → (∀ j, f j ≤ B) →
  (∑ i, (e i)^2) ≤ N*R^2 → (∑ j, (f j)^2) ≤ N*R^2 →
  (∀ i j, |err i j| ≤ 2*S*B) ∧
  (∑ i, ∑ j, (err i j)^2) ≤ (N:ℝ)^2*(2*S*R)^2

end MinorityClean
