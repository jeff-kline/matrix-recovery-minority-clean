-- SPDX-License-Identifier: GPL-3.0-only
module

public import Mathlib

/-! The determinant argument bounding the number of accumulated tests
(Section 4.1 of the paper). -/

@[expose] public section

namespace MinorityClean

open Finset Matrix

lemma one_add_sum_le_prod_one_add {t : ℕ} (l : Fin t → ℝ) (hl : ∀ i, 0 ≤ l i) :
    1 + ∑ i, l i ≤ ∏ i, (1 + l i) := by
  have key : ∀ S : Finset (Fin t), 1 + ∑ i ∈ S, l i ≤ ∏ i ∈ S, (1 + l i) := by
    intro S
    induction S using Finset.induction with
    | empty => simp
    | insert a S ha ih =>
      rw [sum_insert ha, prod_insert ha]
      have h0 : 0 ≤ 1 + l a := by linarith [hl a]
      nlinarith [mul_le_mul_of_nonneg_left ih h0,
        mul_nonneg (hl a) (sum_nonneg fun i (_ : i ∈ S) => hl i)]
  exact key univ

lemma one_add_trace_le_det_one_add {t : ℕ} (H : Matrix (Fin t) (Fin t) ℝ)
    (hH : H.PosSemidef) : 1 + H.trace ≤ (1 + H).det := by
  have htr : H.trace = ∑ i, hH.isHermitian.eigenvalues i := by
    simpa using hH.isHermitian.trace_eq_sum_eigenvalues
  have hch : H.charpoly.eval (-1) = ∏ i, (-1 - hH.isHermitian.eigenvalues i) := by
    rw [hH.isHermitian.charpoly_eq, Polynomial.eval_prod]
    simp
  have hdet : (1 + H).det = ∏ i, (1 + hH.isHermitian.eigenvalues i) := by
    have e : Matrix.scalar (Fin t) (-1 : ℝ) - H = -(1 + H) := by
      rw [map_neg, map_one, neg_add']
    have e2 : ∏ i, (-1 - hH.isHermitian.eigenvalues i) =
        (-1 : ℝ)^t * ∏ i, (1 + hH.isHermitian.eigenvalues i) := by
      calc ∏ i, (-1 - hH.isHermitian.eigenvalues i)
          = ∏ i, ((-1 : ℝ) * (1 + hH.isHermitian.eigenvalues i)) :=
            prod_congr rfl fun i _ => by ring
        _ = _ := by rw [prod_mul_distrib, prod_const, card_univ, Fintype.card_fin]
    rw [Matrix.eval_charpoly, e, det_neg, Fintype.card_fin, e2] at hch
    exact mul_left_cancel₀ (pow_ne_zero t (by norm_num : (-1 : ℝ) ≠ 0)) hch
  rw [htr, hdet]
  exact one_add_sum_le_prod_one_add _ fun i => hH.eigenvalues_nonneg i

theorem det_update {s t : ℕ} (G : Matrix (Fin s) (Fin s) ℝ) (B : Matrix (Fin t) (Fin s) ℝ)
    (v : Fin s → ℝ) (hG : G.PosDef) (hq : 0 < v ⬝ᵥ (G *ᵥ v)) :
    G.det * (v ⬝ᵥ (G *ᵥ v) + ∑ j, ((B *ᵥ v) j)^2) ≤
      (v ⬝ᵥ (G *ᵥ v)) * (G + Bᵀ * B).det := by
  have hu : IsUnit G.det := isUnit_iff_ne_zero.mpr hG.det_pos.ne'
  have hH : (B * G⁻¹ * Bᵀ).PosSemidef := by
    have h := hG.inv.posSemidef.mul_mul_conjTranspose_same B
    rwa [conjTranspose_eq_transpose_of_trivial] at h
  have hsym : Gᵀ = G := by
    have h : Gᴴ = G := hG.isHermitian
    rwa [conjTranspose_eq_transpose_of_trivial] at h
  have hrow : ∀ j, ((B *ᵥ v) j)^2 ≤ (v ⬝ᵥ (G *ᵥ v)) * (B * G⁻¹ * Bᵀ) j j := by
    intro j
    have hjj : (B * G⁻¹ * Bᵀ) j j = B j ⬝ᵥ (G⁻¹ *ᵥ B j) := by
      rw [Matrix.mul_assoc]
      rfl
    have hbv : (B *ᵥ v) j = B j ⬝ᵥ v := rfl
    rw [hjj, hbv]
    obtain ⟨y, hy⟩ : ∃ y, y = G⁻¹ *ᵥ B j := ⟨_, rfl⟩
    rw [← hy]
    have hGy : G *ᵥ y = B j := by
      rw [hy, mulVec_mulVec, mul_nonsing_inv G hu, one_mulVec]
    have hyGv : y ⬝ᵥ (G *ᵥ v) = B j ⬝ᵥ v := by
      rw [dotProduct_mulVec, ← mulVec_transpose, hsym, hGy]
    obtain ⟨q, hqd⟩ : ∃ q, q = v ⬝ᵥ (G *ᵥ v) := ⟨_, rfl⟩
    obtain ⟨c, hc⟩ : ∃ c, c = B j ⬝ᵥ v := ⟨_, rfl⟩
    rw [← hqd] at hq ⊢
    rw [← hc] at hyGv ⊢
    have h0 := hG.posSemidef.dotProduct_mulVec_nonneg (c • v - q • y)
    have hvb : v ⬝ᵥ B j = c := by rw [dotProduct_comm, hc]
    have hyb : y ⬝ᵥ B j = B j ⬝ᵥ y := dotProduct_comm _ _
    have e : star (c • v - q • y) ⬝ᵥ (G *ᵥ (c • v - q • y)) =
        q * (q * (B j ⬝ᵥ y) - c^2) := by
      rw [star_trivial, mulVec_sub, mulVec_smul, mulVec_smul, hGy]
      simp only [sub_dotProduct, dotProduct_sub, smul_dotProduct, dotProduct_smul,
        smul_eq_mul, ← hqd, hvb, hyGv, hyb]
      ring
    rw [e] at h0
    have h1 := nonneg_of_mul_nonneg_right h0 hq
    linarith
  have hsum : ∑ j, ((B *ᵥ v) j)^2 ≤ (v ⬝ᵥ (G *ᵥ v)) * (B * G⁻¹ * Bᵀ).trace := by
    refine (sum_le_sum fun j _ => hrow j).trans (le_of_eq ?_)
    rw [← mul_sum]
    rfl
  rw [det_add_mul Bᵀ B hu]
  have h1 := one_add_trace_le_det_one_add _ hH
  have h2 : v ⬝ᵥ (G *ᵥ v) + ∑ j, ((B *ᵥ v) j)^2 ≤
      (v ⬝ᵥ (G *ᵥ v)) * (1 + B * G⁻¹ * Bᵀ).det := by
    have h3 := mul_le_mul_of_nonneg_left h1 hq.le
    linarith
  refine (mul_le_mul_of_nonneg_left h2 hG.det_pos.le).trans (le_of_eq ?_)
  ring

theorem det_growth {s t : ℕ} (T : ℕ) (a : ℝ) (ha : 0 ≤ a)
    (G : ℕ → Matrix (Fin s) (Fin s) ℝ) (B : ℕ → Matrix (Fin t) (Fin s) ℝ)
    (v : ℕ → Fin s → ℝ)
    (h0 : G 0 = 1) (hstep : ∀ n < T, G (n+1) = G n + (B n)ᵀ * B n)
    (hq : ∀ n < T, 0 < v n ⬝ᵥ (G n *ᵥ v n) ∧ v n ⬝ᵥ (G n *ᵥ v n) ≤ 2)
    (hgain : ∀ n < T, 2 * a ≤ ∑ j, ((B n *ᵥ v n) j)^2) :
    (1 + a)^T ≤ (G T).det := by
  have key : ∀ n ≤ T, (G n).PosDef ∧ (1 + a)^n ≤ (G n).det := by
    intro n
    induction n with
    | zero =>
      intro _
      rw [h0]
      exact ⟨PosDef.one, by simp⟩
    | succ n ih =>
      intro hn
      have hlt : n < T := hn
      obtain ⟨hpd, hdet⟩ := ih hlt.le
      have hpsd : ((B n)ᵀ * B n).PosSemidef := by
        have h := posSemidef_conjTranspose_mul_self (B n)
        rwa [conjTranspose_eq_transpose_of_trivial] at h
      rw [hstep n hlt]
      refine ⟨hpd.add_posSemidef hpsd, ?_⟩
      obtain ⟨hq0, hq2⟩ := hq n hlt
      have hu := det_update (G n) (B n) (v n) hpd hq0
      have h1 : (v n ⬝ᵥ (G n *ᵥ v n)) * (1 + a) ≤
          v n ⬝ᵥ (G n *ᵥ v n) + ∑ j, ((B n *ᵥ v n) j)^2 := by
        have := mul_le_mul_of_nonneg_left hq2 ha
        linarith [hgain n hlt]
      have h2 := (mul_le_mul_of_nonneg_left h1 hpd.det_pos.le).trans hu
      have h3 : (G n).det * (1 + a) ≤ (G n + (B n)ᵀ * B n).det := by
        refine le_of_mul_le_mul_left ?_ hq0
        linarith
      rw [pow_succ]
      exact (mul_le_mul_of_nonneg_right hdet (by linarith)).trans h3
  exact (key T le_rfl).2

theorem det_le_pow_of_eigenvalues_le {s : ℕ} (G : Matrix (Fin s) (Fin s) ℝ)
    (hG : G.PosSemidef) (U : ℝ) (hU : ∀ i, hG.isHermitian.eigenvalues i ≤ U) :
    G.det ≤ U^s := by
  have h : G.det = ∏ i, hG.isHermitian.eigenvalues i := by
    simpa using hG.isHermitian.det_eq_prod_eigenvalues
  rw [h]
  refine (prod_le_prod₀ (fun i _ => hG.eigenvalues_nonneg i) (fun i _ => hU i)).trans ?_
  rw [prod_const, card_univ, Fintype.card_fin]

theorem stopping_time {s t : ℕ} (T : ℕ) (a U : ℝ) (ha : 0 ≤ a)
    (G : ℕ → Matrix (Fin s) (Fin s) ℝ) (B : ℕ → Matrix (Fin t) (Fin s) ℝ)
    (v : ℕ → Fin s → ℝ)
    (h0 : G 0 = 1) (hstep : ∀ n < T, G (n+1) = G n + (B n)ᵀ * B n)
    (hq : ∀ n < T, 0 < v n ⬝ᵥ (G n *ᵥ v n) ∧ v n ⬝ᵥ (G n *ᵥ v n) ≤ 2)
    (hgain : ∀ n < T, 2 * a ≤ ∑ j, ((B n *ᵥ v n) j)^2)
    (hPSD : (G T).PosSemidef) (hU : ∀ i, hPSD.isHermitian.eigenvalues i ≤ U)
    (hcap : U^s < (1 + a)^T) : False := by
  have h1 := det_growth T a ha G B v h0 hstep hq hgain
  have h2 := det_le_pow_of_eigenvalues_le (G T) hPSD U hU
  exact absurd (h1.trans h2) (not_le.mpr hcap)

end MinorityClean
