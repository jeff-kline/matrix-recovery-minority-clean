-- SPDX-License-Identifier: GPL-3.0-only
module

public import Mathlib

/-! The clean tangent bound and its transfer to the approximate tangent
(Section 4.2 of the paper). -/

@[expose] public noncomputable section

open Finset
namespace MinorityClean

def ipRows {N r : ℕ} (A B : Fin N → Fin r → ℝ) (i j : Fin N) : ℝ :=
  ∑ a, A i a * B j a

def cleanTangentTarget : Prop :=
  ∀ {N r : ℕ} (A X Y D : Fin N → Fin r → ℝ)
    (H : Fin N → Fin N → ℝ) (ρ σ R w K : ℝ),
  0 ≤ σ → 0 ≤ w → 0 < K → 2*σ*R ≤ w →
  (∀ a b, ∑ i, X i b * A i a = 0) →
  (∀ i, ∑ b, (X i b)^2 ≤ R) → (∀ j, ∑ a, (Y j a)^2 ≤ R) →
  (∀ u v : Fin N → ℝ, -(σ*((∑ i, (u i)^2) + ∑ j, (v j)^2)) ≤
     2 * ∑ i, ∑ j, (H i j - ρ) * u i * v j) →
  (∀ i, w * (∑ a, (A i a)^2) ≤ ∑ j, H i j * (ipRows A Y i j)^2) →
  (∀ j, w * (∑ b, (D j b)^2) ≤ ∑ i, H i j * (ipRows X D i j)^2) →
  (∀ i, (∑ j, (ipRows A Y i j)^2) ≤ K * ∑ a, (A i a)^2) →
  (∀ j, (∑ i, (ipRows X D i j)^2) ≤ K * ∑ b, (D j b)^2) →
  w/(2*K) * (∑ i, ∑ j, (ipRows A Y i j + ipRows X D i j)^2) ≤
    ∑ i, ∑ j, H i j * (ipRows A Y i j + ipRows X D i j)^2

def tangentTransferTarget : Prop :=
  ∀ {ι : Type} [Fintype ι] (C : Finset ι) (F G : ι → ℝ) (γ : ℝ),
  0 < γ → γ ≤ 1 →
  γ * (∑ i, (G i)^2) ≤ ∑ i ∈ C, (G i)^2 →
  (∑ i, (F i-G i)^2) ≤ γ/64 * ∑ i, (F i)^2 →
  γ / 2 * (∑ i, (F i)^2) ≤ ∑ i ∈ C, (F i)^2
lemma ipRows_mixed {N r : ℕ} (A X Y D : Fin N → Fin r → ℝ) (J : Fin N → Fin N → ℝ) :
    ∑ i, ∑ j, J i j * ipRows A Y i j * ipRows X D i j =
      ∑ a, ∑ b, ∑ i, ∑ j, J i j * (A i a * X i b) * (Y j a * D j b) := by
  calc ∑ i, ∑ j, J i j * ipRows A Y i j * ipRows X D i j
      = ∑ p : Fin N × Fin N, ∑ q : Fin r × Fin r,
          J p.1 p.2 * (A p.1 q.1 * X p.1 q.2) * (Y p.2 q.1 * D p.2 q.2) := by
        rw [Fintype.sum_prod_type]
        refine sum_congr rfl fun i _ => sum_congr rfl fun j _ => ?_
        rw [Fintype.sum_prod_type]
        unfold ipRows
        rw [mul_assoc, sum_mul_sum, mul_sum]
        refine sum_congr rfl fun a _ => ?_
        rw [mul_sum]
        exact sum_congr rfl fun b _ => by ring
    _ = ∑ q : Fin r × Fin r, ∑ p : Fin N × Fin N,
          J p.1 p.2 * (A p.1 q.1 * X p.1 q.2) * (Y p.2 q.1 * D p.2 q.2) := sum_comm
    _ = ∑ a, ∑ b, ∑ i, ∑ j, J i j * (A i a * X i b) * (Y j a * D j b) := by
        rw [Fintype.sum_prod_type]
        refine sum_congr rfl fun a _ => sum_congr rfl fun b _ => ?_
        rw [Fintype.sum_prod_type]

lemma sum_sq_prod_rows {N r : ℕ} (A X : Fin N → Fin r → ℝ) :
    ∑ a, ∑ b, ∑ i, (A i a * X i b)^2 = ∑ i, (∑ a, (A i a)^2) * (∑ b, (X i b)^2) := by
  calc ∑ a, ∑ b, ∑ i, (A i a * X i b)^2
      = ∑ a, ∑ i, ∑ b, (A i a * X i b)^2 := sum_congr rfl fun a _ => sum_comm
    _ = ∑ i, ∑ a, ∑ b, (A i a * X i b)^2 := sum_comm
    _ = ∑ i, (∑ a, (A i a)^2) * (∑ b, (X i b)^2) := by
        refine sum_congr rfl fun i _ => ?_
        rw [sum_mul_sum]
        exact sum_congr rfl fun a _ => sum_congr rfl fun b _ => mul_pow _ _ _

theorem clean_tangent : cleanTangentTarget := by
  intro N r A X Y D H ρ σ R w K hσ hw hK hσR hXA hXR hYR hspec hA hD hKA hKD
  have huv : ∑ i, ∑ j, ipRows A Y i j * ipRows X D i j = 0 := by
    have h := ipRows_mixed A X Y D (fun _ _ => 1)
    simp only [one_mul] at h
    rw [h]
    refine sum_eq_zero fun a _ => sum_eq_zero fun b _ => ?_
    have h0 : ∑ i, A i a * X i b = 0 := by
      rw [← hXA a b]
      exact sum_congr rfl fun i _ => mul_comm _ _
    rw [← sum_mul_sum, h0, zero_mul]
  have hshift : ∑ i, ∑ j, (H i j - ρ) * ipRows A Y i j * ipRows X D i j =
      ∑ i, ∑ j, H i j * ipRows A Y i j * ipRows X D i j := by
    have e : ∑ i, ∑ j, (H i j - ρ) * ipRows A Y i j * ipRows X D i j =
        ∑ i, ∑ j, H i j * ipRows A Y i j * ipRows X D i j -
          ρ * ∑ i, ∑ j, ipRows A Y i j * ipRows X D i j := by
      rw [mul_sum, ← sum_sub_distrib]
      refine sum_congr rfl fun i _ => ?_
      rw [mul_sum, ← sum_sub_distrib]
      exact sum_congr rfl fun j _ => by ring
    rw [e, huv, mul_zero, sub_zero]
  have hsp : -(σ * ((∑ a, ∑ b, ∑ i, (A i a * X i b)^2) +
        ∑ a, ∑ b, ∑ j, (Y j a * D j b)^2)) ≤
      2 * ∑ i, ∑ j, H i j * ipRows A Y i j * ipRows X D i j := by
    have h := sum_le_sum (s := univ) fun a (_ : a ∈ univ) =>
      sum_le_sum (s := univ) fun b (_ : b ∈ univ) =>
        hspec (fun i => A i a * X i b) (fun j => Y j a * D j b)
    simp only [sum_neg_distrib, ← mul_sum _ _ (2 : ℝ), ← mul_sum _ _ σ,
      sum_add_distrib] at h
    rw [← ipRows_mixed A X Y D (fun i j => H i j - ρ), hshift] at h
    exact h
  rw [sum_sq_prod_rows A X, sum_sq_prod_rows Y D] at hsp
  obtain ⟨SA, hSA⟩ : ∃ s, s = ∑ i, ∑ a, (A i a)^2 := ⟨_, rfl⟩
  obtain ⟨SD, hSD⟩ : ∃ s, s = ∑ j, ∑ b, (D j b)^2 := ⟨_, rfl⟩
  have hP : ∑ i, (∑ a, (A i a)^2) * (∑ b, (X i b)^2) ≤ R * SA := by
    rw [hSA, mul_sum]
    refine sum_le_sum fun i _ => ?_
    rw [mul_comm R]
    exact mul_le_mul_of_nonneg_left (hXR i) (sum_nonneg fun _ _ => sq_nonneg _)
  have hQ : ∑ j, (∑ a, (Y j a)^2) * (∑ b, (D j b)^2) ≤ R * SD := by
    rw [hSD, mul_sum]
    refine sum_le_sum fun j _ => ?_
    exact mul_le_mul_of_nonneg_right (hYR j) (sum_nonneg fun _ _ => sq_nonneg _)
  have hUU : w * SA ≤ ∑ i, ∑ j, H i j * (ipRows A Y i j)^2 := by
    rw [hSA, mul_sum]
    exact sum_le_sum fun i _ => hA i
  have hVV : w * SD ≤ ∑ i, ∑ j, H i j * (ipRows X D i j)^2 := by
    rw [hSD, mul_sum, sum_comm (f := fun i j => H i j * (ipRows X D i j)^2)]
    exact sum_le_sum fun j _ => hD j
  have hKU : ∑ i, ∑ j, (ipRows A Y i j)^2 ≤ K * SA := by
    rw [hSA, mul_sum]
    exact sum_le_sum fun i _ => hKA i
  have hKV : ∑ i, ∑ j, (ipRows X D i j)^2 ≤ K * SD := by
    rw [hSD, mul_sum, sum_comm]
    exact sum_le_sum fun j _ => hKD j
  have hSA0 : 0 ≤ SA := hSA ▸ sum_nonneg fun _ _ => sum_nonneg fun _ _ => sq_nonneg _
  have hSD0 : 0 ≤ SD := hSD ▸ sum_nonneg fun _ _ => sum_nonneg fun _ _ => sq_nonneg _
  have eH : ∑ i, ∑ j, H i j * (ipRows A Y i j + ipRows X D i j)^2 =
      ∑ i, ∑ j, H i j * (ipRows A Y i j)^2 +
      2 * (∑ i, ∑ j, H i j * ipRows A Y i j * ipRows X D i j) +
      ∑ i, ∑ j, H i j * (ipRows X D i j)^2 := by
    simp only [mul_sum _ _ (2 : ℝ), ← sum_add_distrib]
    exact sum_congr rfl fun i _ => sum_congr rfl fun j _ => by ring
  have e1 : ∑ i, ∑ j, (ipRows A Y i j + ipRows X D i j)^2 =
      ∑ i, ∑ j, (ipRows A Y i j)^2 +
      2 * (∑ i, ∑ j, ipRows A Y i j * ipRows X D i j) +
      ∑ i, ∑ j, (ipRows X D i j)^2 := by
    simp only [mul_sum _ _ (2 : ℝ), ← sum_add_distrib]
    exact sum_congr rfl fun i _ => sum_congr rfl fun j _ => by ring
  have hT : ∑ i, ∑ j, (ipRows A Y i j + ipRows X D i j)^2 ≤ K * (SA + SD) := by
    rw [e1, huv]
    linarith
  have h1 := mul_le_mul_of_nonneg_left hT (show 0 ≤ w / (2 * K) by positivity)
  have h2 : w / (2 * K) * (K * (SA + SD)) = w * (SA + SD) / 2 := by
    field_simp
  have h3 := mul_le_mul_of_nonneg_left (add_le_add hP hQ) hσ
  have h4 := mul_le_mul_of_nonneg_right hσR (add_nonneg hSA0 hSD0)
  rw [eH]
  linarith

theorem tangent_transfer : tangentTransferTarget := by
  intro ι _ C F G γ hγ0 hγ1 hG hdiff
  have pt : ∀ x y : ℝ, 4 * y^2 ≤ 5 * x^2 + 20 * (x - y)^2 := by
    intro x y
    nlinarith [sq_nonneg (5 * x - 4 * y)]
  have hglob : 4 * ∑ i, (F i)^2 ≤ 5 * ∑ i, (G i)^2 + 20 * ∑ i, (F i - G i)^2 := by
    simp only [mul_sum, ← sum_add_distrib]
    refine sum_le_sum fun i _ => ?_
    have := pt (G i) (F i)
    linarith [show (G i - F i)^2 = (F i - G i)^2 by ring]
  have hC : 4 * ∑ i ∈ C, (G i)^2 ≤
      5 * ∑ i ∈ C, (F i)^2 + 20 * ∑ i ∈ C, (F i - G i)^2 := by
    simp only [mul_sum, ← sum_add_distrib]
    exact sum_le_sum fun i _ => pt (F i) (G i)
  have hsub : ∑ i ∈ C, (F i - G i)^2 ≤ ∑ i, (F i - G i)^2 :=
    sum_le_sum_of_subset_of_nonneg (subset_univ C) fun _ _ _ => sq_nonneg _
  have hD0 : 0 ≤ ∑ i, (F i - G i)^2 := sum_nonneg fun _ _ => sq_nonneg _
  have hS0 : 0 ≤ ∑ i, (F i)^2 := sum_nonneg fun _ _ => sq_nonneg _
  have h1 := mul_le_mul_of_nonneg_left hglob hγ0.le
  have h2 := mul_le_of_le_one_left hD0 hγ1
  have h3 := mul_nonneg hγ0.le hS0
  linarith

end MinorityClean
