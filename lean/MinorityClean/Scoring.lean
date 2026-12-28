-- SPDX-License-Identifier: GPL-3.0-only
module

public import Mathlib

/-! The scoring rule and the passage from observed products to all products
(Section 11 of the paper). `ι` indexes observed edges or all entries. -/

@[expose] public noncomputable section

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

def scoreProductTarget : Prop :=
  ∀ {ι : Type} [Fintype ι] [DecidableEq ι]
    (W : ι → ℝ) (F missed : Finset ι) (c b denom coeff mix : ℝ),
  0 ≤ c → 0 ≤ b → 0 < denom →
  (∀ i ∈ F, W i ≤ b) → (∀ i ∈ F, i ∉ missed → W i ≤ c) →
  coeff * (∑ i, W i) ≤ (∑ i ∈ F, W i) / denom + mix →
  coeff * (∑ i, W i) ≤ ((F.card:ℝ)*c + (missed.card:ℝ)*b) / denom + mix

theorem scoring_count : scoringTarget := by
  intro ι _ _ m lo hi e chosen rival outside missed large A B _ hsep hbnd hmiss hlow hlarge
    hB hgap
  classical
  have hpt : ∀ l i, (if i ∈ missed then (1 : ℝ) else 0) ≤
      (rival l i - chosen l i) + (if i ∈ outside then 1 else 0) +
      (if i ∈ large l then 1 else 0) + (if intermediate e (lo l) (hi l) i then 1 else 0) := by
    intro l i
    have ind : ∀ (P : Prop) [Decidable P], (0 : ℝ) ≤ if P then 1 else 0 := by
      intro P _
      split_ifs <;> norm_num
    have h1 := ind (i ∈ outside)
    have h2 := ind (i ∈ large l)
    have h3 := ind (intermediate e (lo l) (hi l) i)
    obtain ⟨c0, c1, r0, _⟩ := hbnd l i
    by_cases hm : i ∈ missed
    · obtain ⟨hc, hr⟩ := hmiss l i hm
      rw [ite_eq_left hm, hc, hr]
      linarith
    rw [ite_eq_right hm]
    by_cases ho : i ∈ outside
    · rw [ite_eq_left ho]
      linarith
    by_cases hl : e i ≤ lo l
    · have hr := hlow l i ho hl
      linarith
    by_cases hh : hi l ≤ e i
    · by_cases hc : 0 < chosen l i
      · rw [ite_eq_left (hlarge l i ho hh hc)]
        linarith
      · linarith [not_lt.mp hc]
    have hb : intermediate e (lo l) (hi l) i := ⟨not_le.mp hl, not_le.mp hh⟩
    rw [ite_eq_left hb]
    linarith
  have hsum := sum_le_sum (s := univ) fun l _ => sum_le_sum (s := univ) fun i _ => hpt l i
  simp only [sum_add_distrib] at hsum
  have hc : ∀ S : Finset ι, ∑ i, (if i ∈ S then (1 : ℝ) else 0) = (S.card : ℝ) := by
    intro S
    rw [sum_ite_mem, univ_inter, sum_const, nsmul_eq_mul, mul_one]
  simp only [hc, sum_const, card_univ, Fintype.card_fin, nsmul_eq_mul] at hsum
  have hlargeSum : ∑ l, ((large l).card : ℝ) ≤ (m : ℝ) * B := by
    refine (sum_le_sum fun l _ => hB l).trans (le_of_eq ?_)
    rw [sum_const, card_univ, Fintype.card_fin, nsmul_eq_mul]
  have hband : ∑ l, ∑ i, (if intermediate e (lo l) (hi l) i then (1 : ℝ) else 0) ≤
      (Fintype.card ι : ℝ) := by
    rw [sum_comm]
    have h1 : ∀ i, ∑ l, (if intermediate e (lo l) (hi l) i then (1 : ℝ) else 0) ≤ 1 := by
      intro i
      rw [sum_boole]
      have h : (univ.filter fun l => intermediate e (lo l) (hi l) i).card ≤ 1 := by
        refine card_le_one.mpr fun j hj k hk => ?_
        have hj' := (mem_filter.mp hj).2
        have hk' := (mem_filter.mp hk).2
        unfold intermediate at hj' hk'
        rcases lt_trichotomy j k with h | h | h
        · have := hsep j k h
          linarith [hj'.1, hk'.2]
        · exact h
        · have := hsep k j h
          linarith [hk'.1, hj'.2]
      exact_mod_cast h
    refine (sum_le_sum fun i _ => h1 i).trans (le_of_eq ?_)
    rw [sum_const, card_univ, nsmul_eq_mul, mul_one]
  simp only [sum_sub_distrib] at hsum hgap
  linarith

theorem score_product : scoreProductTarget := by
  intro ι _ _ W F missed c b denom coeff mix hc hb hd hWb hWc hmix
  have h : ∑ i ∈ F, W i ≤ (F.card : ℝ) * c + (missed.card : ℝ) * b := by
    rw [← sum_filter_add_sum_filter_not F (fun i => i ∈ missed), add_comm ((F.card : ℝ) * c)]
    refine add_le_add ?_ ?_
    · refine (sum_le_card_nsmul _ _ b fun i hi => hWb i (mem_filter.mp hi).1).trans ?_
      rw [nsmul_eq_mul]
      refine mul_le_mul_of_nonneg_right ?_ hb
      exact_mod_cast card_le_card fun i hi => (mem_filter.mp hi).2
    · refine (sum_le_card_nsmul _ _ c fun i hi =>
        hWc i (mem_filter.mp hi).1 (mem_filter.mp hi).2).trans ?_
      rw [nsmul_eq_mul]
      refine mul_le_mul_of_nonneg_right ?_ hc
      exact_mod_cast card_filter_le _ _
  exact hmix.trans (add_le_add (div_le_div_of_nonneg_right h hd.le) le_rfl)

end MinorityClean
