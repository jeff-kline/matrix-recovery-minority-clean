/- §14 fixed signals and Corollary 8. Specifications.
   Fin n indexes entries, y is a vector of independent ternary choices. A and B are
   the two different truths. Can specialize to constant 1/4 and 1/2 rank-one matrices.
   f returns probability of deciding for A, allowing randomized procedures. -/
noncomputable section
open Finset
namespace MinorityClean

def mass (p : ℝ) (w : Fin 3) : ℝ := if w = 2 then 1 - 2*p else p
def report (a b : ℝ) (w : Fin 3) : ℝ := if w = 0 then a else if w = 1 then b else 0
def offset (a b truth : ℝ) (w : Fin 3) : ℝ := report a b w - truth
def joint {n : ℕ} (p : ℝ) (y : Fin n → Fin 3) : ℝ := ∏ i, mass p (y i)
def readings {n : ℕ} (A B truth : Fin n → ℝ) (y : Fin n → Fin 3) (i : Fin n) : ℝ :=
  truth i + offset (A i) (B i) (truth i) (y i)

def ambiguityTarget : Prop :=
  ∀ (n : ℕ) (p : ℝ) (A B : Fin n → ℝ) (f : (Fin n → ℝ) → ℝ),
  0 < n → 0 < p → p ≤ 1/2 → (∀ i, A i ≠ 0 ∧ B i ≠ 0 ∧ A i ≠ B i) →
  (∀ x, 0 ≤ f x ∧ f x ≤ 1) →
  (∀ y : Fin n → Fin 3, 0 ≤ joint p y) ∧
  (∑ y : Fin n → Fin 3, joint p y) = 1 ∧
  (∀ i, (∑ w : Fin 3, if offset (A i) (B i) (A i) w = 0 then mass p w else 0) = p ∧
        (∑ w : Fin 3, if offset (A i) (B i) (B i) w = 0 then mass p w else 0) = p) ∧
  (∀ y, readings A B A y = readings A B B y) ∧
  ((∑ y, joint p y * f (readings A B A y)) ≤ 1/2 ∨
   (∑ y, joint p y * (1 - f (readings A B B y))) ≤ 1/2)

/- Compute the three masses (Fin.sum_univ_succ or fin_cases), then Fintype.prod_sum
   applied to fun (_ : Fin n) w => mass p w. Pointwise coupling of the readings
   gives sum of the two success probabilities exactly one. This proves a genuine
   two-point decision obstruction. Do not claim every error law fails. -/

def flaggingTarget : Prop :=
  ∀ (M Mhat Z e w B ε : ℝ), 0 ≤ B → 0 ≤ ε →
  Z = M + e + w → |w| ≤ ε → |Mhat-M| ≤ B*ε →
  (e = 0 → |Z-Mhat| ≤ (1+B)*ε) ∧
  (2*(1+B)*ε < |e| → (1+B)*ε < |Z-Mhat|)

end MinorityClean
