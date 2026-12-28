-- SPDX-License-Identifier: GPL-3.0-only
module

public import Mathlib

/-! Tail counts over the error levels, and the resulting risk bounds. -/

@[expose] public noncomputable section

namespace MinorityClean

open Finset

/-- Indices whose error is strictly above level `j`. -/
def exceed {N : ℕ} (e : Fin N → ℝ) (A h : ℝ) (j : ℕ) : Finset (Fin N) :=
  univ.filter (fun i => A^j * h < e i)

/-- Level counts decay geometrically when small sets expand into few errors. -/
def tailTarget : Prop :=
  ∀ {N : ℕ} (A h M q : ℝ) (e : ℕ → Bool → Fin N → ℝ)
    (expand : Bool → Finset (Fin N) → Finset (Fin N)),
  1 ≤ A → 0 < h → 0 ≤ M → 0 ≤ q → q ≤ 1 →
  (∀ s S, (S.card:ℝ) ≤ M → ((expand s S).card:ℝ) ≤ q * S.card) →
  (∀ t s, ((exceed (e t s) A h 0).card:ℝ) ≤ M) →
  (∀ t s j, exceed (e (t+1) s) A h (j+1) ⊆ expand s (exceed (e t (!s)) A h j)) →
  ∀ (t : ℕ) (s : Bool) (j : ℕ), j ≤ t →
    ((exceed (e t s) A h j).card:ℝ) ≤ M*q^j

/-- Geometric level counts give a maximum bound and a mean square bound. -/
def finalRiskTarget : Prop :=
  ∀ {N : ℕ} (A h M q : ℝ) (e : Fin N → ℝ) (t : ℕ),
  1 ≤ A → 0 < h → 0 ≤ M → 0 ≤ q → (∀ i, 0 ≤ e i) →
  (∀ j ≤ t, ((exceed e A h j).card:ℝ) ≤ M*q^j) → M*q^t < 1 →
  (∀ i, e i ≤ A^t*h) ∧
  (∑ i, (e i)^2) ≤ h^2*((N:ℝ) + M*A^2*∑ j ∈ range t, (A^2*q)^j)

/-- Row and column error bounds control the entrywise error. -/
def productRiskTarget : Prop :=
  ∀ {N : ℕ} (e f : Fin N → ℝ) (err : Fin N → Fin N → ℝ) (S B R : ℝ),
  0 ≤ S → (∀ i j, |err i j| ≤ S*(e i+f j)) →
  (∀ i, e i ≤ B) → (∀ j, f j ≤ B) →
  (∑ i, (e i)^2) ≤ N*R^2 → (∑ j, (f j)^2) ≤ N*R^2 →
  (∀ i j, |err i j| ≤ 2*S*B) ∧
  (∑ i, ∑ j, (err i j)^2) ≤ (N:ℝ)^2*(2*S*R)^2

theorem tail_count : tailTarget := by
  intro N A h M q e expand _ _ hM hq hq1 hexp h0 hstep t
  induction t with
  | zero =>
    intro s j hj
    obtain rfl : j = 0 := Nat.le_zero.mp hj
    rw [pow_zero, mul_one]
    exact h0 0 s
  | succ t ih =>
    intro s j hj
    cases j with
    | zero =>
      rw [pow_zero, mul_one]
      exact h0 (t+1) s
    | succ j =>
      have hS := ih (!s) j (by omega)
      have hSM : ((exceed (e t (!s)) A h j).card:ℝ) ≤ M :=
        hS.trans (mul_le_of_le_one_right hM (pow_le_one₀ hq hq1))
      have h1 : ((exceed (e (t+1) s) A h (j+1)).card:ℝ)
          ≤ ((expand s (exceed (e t (!s)) A h j)).card:ℝ) := by
        exact_mod_cast card_le_card (hstep t s j)
      refine h1.trans ((hexp s _ hSM).trans ?_)
      refine (mul_le_mul_of_nonneg_left hS hq).trans (le_of_eq ?_)
      rw [pow_succ]
      ring

theorem final_risk : finalRiskTarget := by
  intro N A h M q e t _ hh _ _ he0 hcount hsmall
  have hzero : exceed e A h t = ∅ := by
    rw [← card_eq_zero]
    have h1 : ((exceed e A h t).card:ℝ) < 1 := lt_of_le_of_lt (hcount t le_rfl) hsmall
    have h2 : (exceed e A h t).card < 1 := by exact_mod_cast h1
    omega
  have hmax : ∀ i, e i ≤ A^t*h := by
    intro i
    refine le_of_not_gt fun hc => ?_
    have hi : i ∈ exceed e A h t := mem_filter.mpr ⟨mem_univ _, hc⟩
    rw [hzero] at hi
    exact absurd hi (notMem_empty i)
  have hpt : ∀ n : ℕ, ∀ x : ℝ, 0 ≤ x → x ≤ A^n*h →
      x^2 ≤ h^2 + ∑ j ∈ range n, (if A^j*h < x then (A^(j+1)*h)^2 else 0) := by
    intro n
    induction n with
    | zero =>
      intro x hx0 hx
      rw [pow_zero, one_mul] at hx
      rw [sum_range_zero, add_zero]
      exact pow_le_pow_left₀ hx0 hx 2
    | succ n ih =>
      intro x hx0 hx
      rw [sum_range_succ]
      by_cases hc : A^n*h < x
      · simp only [hc, ↓reduceIte]
        have h1 := pow_le_pow_left₀ hx0 hx 2
        have h2 : 0 ≤ ∑ j ∈ range n, (if A^j*h < x then (A^(j+1)*h)^2 else 0) :=
          sum_nonneg fun j _ => by
            split_ifs
            · exact sq_nonneg _
            · exact le_rfl
        have h3 := sq_nonneg h
        linarith
      · have h1 := ih x hx0 (not_lt.mp hc)
        simp only [hc, ↓reduceIte, add_zero]
        exact h1
  have hlev : ∀ j ∈ range t, ∑ i, (if A^j*h < e i then (A^(j+1)*h)^2 else 0)
      ≤ h^2*M*A^2*(A^2*q)^j := by
    intro j hj
    rw [← sum_filter, sum_const, nsmul_eq_mul]
    have hc := hcount j (mem_range.mp hj).le
    unfold exceed at hc
    refine (mul_le_mul_of_nonneg_right hc (sq_nonneg _)).trans (le_of_eq ?_)
    ring
  refine ⟨hmax, ?_⟩
  calc ∑ i, (e i)^2
      ≤ ∑ i, (h^2 + ∑ j ∈ range t, (if A^j*h < e i then (A^(j+1)*h)^2 else 0)) :=
        sum_le_sum fun i _ => hpt t (e i) (he0 i) (hmax i)
    _ = (N:ℝ)*h^2 + ∑ j ∈ range t, ∑ i, (if A^j*h < e i then (A^(j+1)*h)^2 else 0) := by
        rw [sum_add_distrib, sum_comm, sum_const, card_univ, Fintype.card_fin, nsmul_eq_mul]
    _ ≤ (N:ℝ)*h^2 + ∑ j ∈ range t, h^2*M*A^2*(A^2*q)^j :=
        add_le_add le_rfl (sum_le_sum hlev)
    _ = h^2*((N:ℝ) + M*A^2*∑ j ∈ range t, (A^2*q)^j) := by
        rw [← mul_sum]
        ring

theorem product_risk : productRiskTarget := by
  intro N e f err S B R hS herr heB hfB he hf
  constructor
  · intro i j
    refine (herr i j).trans ?_
    have h := mul_le_mul_of_nonneg_left (add_le_add (heB i) (hfB j)) hS
    linarith
  · have hpt : ∀ i j, (err i j)^2 ≤ 2*S^2*((e i)^2 + (f j)^2) := by
      intro i j
      have h2 := pow_le_pow_left₀ (abs_nonneg _) (herr i j) 2
      rw [sq_abs, mul_pow] at h2
      have h3 := mul_le_mul_of_nonneg_left (add_sq_le (a := e i) (b := f j)) (sq_nonneg S)
      linarith
    refine (sum_le_sum fun i _ => sum_le_sum fun j _ => hpt i j).trans ?_
    have e1 : ∑ i, ∑ j, 2*S^2*((e i)^2 + (f j)^2)
        = 2*S^2*((N:ℝ)*∑ i, (e i)^2 + (N:ℝ)*∑ j, (f j)^2) := by
      simp only [← mul_sum, sum_add_distrib, sum_const, card_univ, Fintype.card_fin,
        nsmul_eq_mul]
    rw [e1]
    have h1 := mul_le_mul_of_nonneg_left he (Nat.cast_nonneg (α := ℝ) N)
    have h2 := mul_le_mul_of_nonneg_left hf (Nat.cast_nonneg (α := ℝ) N)
    have h3 := mul_le_mul_of_nonneg_left (add_le_add h1 h2) (show 0 ≤ 2*S^2 by positivity)
    exact h3.trans (le_of_eq (by ring))

end MinorityClean
