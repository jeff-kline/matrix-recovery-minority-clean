import Mathlib

/- Local design and proof draft for Claude. Not yet elaborated.
   Theorem 4, §4.1, “Why extra dimensions are detectable”.
   The Props below are proposed targets, not declarations of proofs. -/
set_option autoImplicit false
noncomputable section
open Finset
namespace SurplusDraft

def phase (x : ℝ) : ℂ := Complex.exp (Complex.I * (x : ℂ))

def moment {N : ℕ} (z g : Fin N → ℝ) (l a : ℕ) : ℂ :=
  (∑ j, phase (l * z j) * (g j : ℂ) ^ a) / (N : ℂ)

def defect (M : ℕ → ℂ) (a : ℕ) : ℂ :=
  M (a+1) - (a : ℂ) * M (a-1)

def mu : ℕ → ℝ
  | 0 => 1
  | 1 => 0
  | a+2 => ((a+1 : ℕ) : ℝ) * mu a

def loss : ℕ → ℝ
  | 0 => 0
  | 1 => 1
  | a+2 => 1 + ((a+1 : ℕ) : ℝ) * loss a

theorem normal_recursion (M : ℕ → ℂ) {m : ℕ} {κ : ℝ}
    (pass : ∀ a < m, ‖defect M a‖ ≤ κ) :
    ∀ a ≤ m, ‖M a - (mu a : ℂ) * M 0‖ ≤ κ * loss a := by
  intro a
  induction a using Nat.strong_induction_on with
  | _ a ih =>
    intro ha
    match a with
    | 0 => simp [mu, loss]
    | 1 => simpa [mu, loss, defect] using pass 0 (by omega)
    | b+2 =>
      have hs := pass (b+1) (by omega)
      have hb := ih b (by omega) (by omega)
      have he : M (b+2) - (mu (b+2) : ℂ) * M 0 =
          defect M (b+1) + ((b+1 : ℕ) : ℂ) * (M b - (mu b : ℂ) * M 0) := by
        rw [mu, defect, Nat.add_sub_cancel, Complex.ofReal_mul, Complex.ofReal_natCast]
        ring
      rw [he, loss]
      refine (norm_add_le _ _).trans ?_
      rw [norm_mul, Complex.norm_natCast]
      calc
        _ ≤ κ + ((b+1 : ℕ) : ℝ) * (κ * loss b) :=
          add_le_add hs (mul_le_mul_of_nonneg_left hb (Nat.cast_nonneg _))
        _ = _ := by ring

def envelope (x : ℝ) : ℝ := Real.exp (-(x^2)/2)

def gridOK (L : ℕ) (p : ℝ) : Prop :=
  (∑ k : Fin (L+1), ∑ h : Fin (L+1),
    envelope ((k.val : ℝ) - h.val)) ≤ p/4 * ((L : ℝ)+1)^2

def atom {N : ℕ} (θ : Fin N → ℝ) (C : Finset (Fin N)) (L : ℕ) (p : ℝ) : Prop :=
  p * N ≤ (C.card : ℝ) ∧
  2 * (L : ℝ) * (∑ j ∈ C, |θ j|) ≤ p * N / 4

def fourierTarget : Prop :=
  ∀ (N L : ℕ) (p : ℝ) (C : Finset (Fin N)) (θ : Fin N → ℝ),
  0 < N → 0 < L → 0 < p → gridOK L p → atom θ C L p →
  ∃ l : ℕ, 1 ≤ l ∧ l ≤ L ∧
    envelope l + p/8 < ‖(∑ j, phase (l * θ j)) / (N : ℂ)‖

def budget (L m : ℕ) (κ p : ℝ) : Prop :=
  (2 * (L : ℝ))^m / (m.factorial : ℝ) * (2 * mu m + κ * loss m) +
    κ * (∑ a ∈ range m, (2 * (L : ℝ))^a / (a.factorial : ℝ) * loss a) ≤ p/8

def scalarTarget : Prop :=
  ∀ (N L m : ℕ) (p κ lam : ℝ) (C : Finset (Fin N)) (z g : Fin N → ℝ),
  0 < N → 0 < L → 0 < m → Even m → 0 < p → 0 < κ →
  1 ≤ lam → lam ≤ 2 → gridOK L p → budget L m κ p →
  atom (fun j => z j + lam * g j) C L p →
  ∃ l ≤ L, ∃ a < m, κ < ‖defect (moment z g l) a‖

/-- The same scalar estimate serves cis and the real Gaussian series. -/
def remainderTarget : Prop :=
  ∀ (w : ℂ) (m : ℕ), w.re ≤ 0 →
    ‖Complex.exp w - ∑ a ∈ range m, w^a / (a.factorial : ℂ)‖ ≤
      ‖w‖^m / (m.factorial : ℝ)

end SurplusDraft
