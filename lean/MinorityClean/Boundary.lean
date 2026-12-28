-- SPDX-License-Identifier: GPL-3.0-only
module

public import Mathlib

/-! Fixed signals: a two-point obstruction and flagging of large errors
(Section 14 and Corollary 8 of the paper). -/

@[expose] public noncomputable section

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

def flaggingTarget : Prop :=
  ∀ (M Mhat Z e w B ε : ℝ), 0 ≤ B → 0 ≤ ε →
  Z = M + e + w → |w| ≤ ε → |Mhat-M| ≤ B*ε →
  (e = 0 → |Z-Mhat| ≤ (1+B)*ε) ∧
  (2*(1+B)*ε < |e| → (1+B)*ε < |Z-Mhat|)

theorem ambiguity : ambiguityTarget := by
  intro n p A B f _ hp hp2 hAB _
  have hmass : ∀ w, 0 ≤ mass p w := by
    intro w
    unfold mass
    split_ifs <;> linarith
  have hsum : ∑ w, mass p w = 1 := by
    simp [mass, Fin.sum_univ_three]
    ring
  have hjoint : ∑ y : Fin n → Fin 3, joint p y = 1 := by
    unfold joint
    rw [← Fintype.prod_sum (fun (_ : Fin n) w => mass p w)]
    simp [hsum]
  have hread : ∀ y, readings A B A y = readings A B B y := by
    intro y
    funext i
    unfold readings offset
    ring
  refine ⟨fun y => prod_nonneg fun i _ => hmass _, hjoint, ?_, hread, ?_⟩
  · intro i
    obtain ⟨hA, hB, hne⟩ := hAB i
    constructor
    · simp [offset, report, mass, Fin.sum_univ_three, sub_eq_zero, hA.symm, hne.symm]
    · simp [offset, report, mass, Fin.sum_univ_three, sub_eq_zero, hB.symm, hne]
  · have h : (∑ y, joint p y * f (readings A B A y)) +
        (∑ y, joint p y * (1 - f (readings A B B y))) = 1 := by
      rw [← sum_add_distrib]
      refine (sum_congr rfl fun y _ => ?_).trans hjoint
      rw [← hread y]
      ring
    by_contra hcon
    rw [not_or, not_le, not_le] at hcon
    linarith [hcon.1, hcon.2]

theorem flagging : flaggingTarget := by
  intro M Mhat Z e w B ε _ _ hZ hw hM
  constructor
  · intro he
    have h : Z - Mhat = (M - Mhat) + w := by rw [hZ, he]; ring
    rw [h]
    refine (abs_add_le _ _).trans ?_
    rw [abs_sub_comm M Mhat]
    linarith
  · intro he
    have h : e = (Z - Mhat) + (Mhat - M) + (-w) := by rw [hZ]; ring
    have h3 := abs_add_three (Z - Mhat) (Mhat - M) (-w)
    rw [← h, abs_neg] at h3
    linarith

end MinorityClean
