-- SPDX-License-Identifier: GPL-3.0-only
module

public import Mathlib

/-! The Huber correction step (Section 4.2 of the paper). -/

@[expose] public noncomputable section

namespace MinorityClean

open Finset

/-- Truncation of `x` to `[-τ, τ]`. -/
def clip (τ x : ℝ) : ℝ := max (-τ) (min τ x)

/-- The Huber loss at threshold `τ`. -/
def hub (τ x : ℝ) : ℝ := x * clip τ x - (clip τ x)^2/2

lemma clip_lip (τ x y : ℝ) : |clip τ x - clip τ y| ≤ |x - y| := by
  unfold clip
  rw [max_comm (-τ), max_comm (-τ)]
  refine (abs_max_sub_max_le_abs _ _ _).trans ((abs_min_sub_min_le_max _ _ _ _).trans ?_)
  simp

lemma clip_of_abs_le {τ x : ℝ} (h : |x| ≤ τ) : clip τ x = x := by
  rw [abs_le] at h
  unfold clip
  rw [min_eq_right h.2, max_eq_right h.1]

lemma abs_clip_le {τ : ℝ} (hτ : 0 ≤ τ) (x : ℝ) : |clip τ x| ≤ τ := by
  rw [abs_le]
  exact ⟨le_max_left _ _, max_le (by linarith) (min_le_left _ _)⟩

lemma le_hub {τ y : ℝ} (hτ : 0 ≤ τ) (hy : |y| ≤ τ) (x : ℝ) : x * y - y^2/2 ≤ hub τ x := by
  have hy' := abs_le.mp hy
  unfold hub
  rcases le_total x (-τ) with h1 | h1
  · have hc : clip τ x = -τ := by
      unfold clip
      rw [min_eq_right (by linarith), max_eq_left h1]
    rw [hc]
    nlinarith [mul_nonneg (show 0 ≤ τ + y by linarith) (show 0 ≤ -x - τ by linarith),
      sq_nonneg (τ + y)]
  rcases le_total x τ with h2 | h2
  · rw [clip_of_abs_le (abs_le.mpr ⟨h1, h2⟩)]
    nlinarith [sq_nonneg (x - y)]
  · have hc : clip τ x = τ := by
      unfold clip
      rw [min_eq_left h2, max_eq_right (by linarith)]
    rw [hc]
    nlinarith [mul_nonneg (show 0 ≤ τ - y by linarith) (show 0 ≤ x - τ by linarith),
      sq_nonneg (τ - y)]

lemma hub_support {τ : ℝ} (hτ : 0 ≤ τ) (x d : ℝ) :
    hub τ x - clip τ x * d ≤ hub τ (x - d) := by
  refine le_trans (le_of_eq ?_) (le_hub hτ (abs_clip_le hτ x) (x - d))
  unfold hub
  ring

lemma hub_quad {τ x d : ℝ} (hx : |x| ≤ τ) (hxd : |x - d| ≤ τ) :
    hub τ (x - d) = hub τ x - clip τ x * d + d^2/2 := by
  unfold hub
  rw [clip_of_abs_le hx, clip_of_abs_le hxd]
  ring

theorem huber_step {ι : Type*} [Fintype ι] (τ γ δ ε A : ℝ) (M E w Q₀ Q M' : ι → ℝ)
    (C : Finset ι)
    (hn : 0 < Fintype.card ι) (hγ0 : 0 < γ) (hγ1 : γ ≤ 1) (hδ : 0 < δ) (hε0 : 0 ≤ ε)
    (hε : ε ≤ γ * δ / 16) (hτ : δ ≤ τ)
    (hw : ∀ i, |w i| ≤ ε) (hQ₀ : ∀ i, |Q₀ i - M i| ≤ γ * δ / 256) (hE : ∀ i ∈ C, E i = 0)
    (hbox : ∀ i, |Q i - M' i| ≤ τ / 4) (hbox₀ : ∀ i, |Q₀ i - M' i| ≤ τ / 4)
    (hA0 : 0 ≤ A) (hA : ∑ i, (Q i - Q₀ i)^2 = (Fintype.card ι : ℝ) * A^2)
    (htan : γ / 2 * ∑ i, (Q i - Q₀ i)^2 ≤ ∑ i ∈ C, (Q i - Q₀ i)^2)
    (hscore : ∑ i, clip τ (E i) * (Q i - Q₀ i) ≤ (Fintype.card ι : ℝ) * (γ * δ / 256) * A)
    (hopt : ∑ i, hub τ (M i + E i + w i - Q i) ≤
      ∑ i, hub τ (M i + E i + w i - Q₀ i) + γ * (Fintype.card ι : ℝ) * δ^2 / 4096) :
    A ≤ 4 * ε / γ + δ / 16 ∧ ∑ i, (Q i - M i)^2 ≤ (Fintype.card ι : ℝ) * (δ / 2)^2 := by
  classical
  have hn' : (0 : ℝ) < (Fintype.card ι : ℝ) := by exact_mod_cast hn
  have hτ0 : 0 ≤ τ := by linarith
  have hγδ : γ * δ ≤ δ := mul_le_of_le_one_left hδ.le hγ1
  have hγδ0 : 0 ≤ γ * δ := (mul_pos hγ0 hδ).le
  obtain ⟨d, hd⟩ : ∃ d : ι → ℝ, ∀ i, d i = Q i - Q₀ i := ⟨_, fun _ => rfl⟩
  obtain ⟨x, hx⟩ : ∃ x : ι → ℝ, ∀ i, x i = M i + E i + w i - Q₀ i := ⟨_, fun _ => rfl⟩
  have hxd : ∀ i, M i + E i + w i - Q i = x i - d i := fun i => by rw [hx, hd]; ring
  simp only [← hd] at hA htan hscore
  simp only [hxd] at hopt
  simp only [← hx] at hopt
  have hxE : ∀ i, |x i - E i| ≤ ε + γ * δ / 256 := by
    intro i
    have e : x i - E i = w i - (Q₀ i - M i) := by rw [hx]; ring
    rw [e]
    exact (abs_sub _ _).trans (add_le_add (hw i) (hQ₀ i))
  have hpt : ∀ i, hub τ (x i) - clip τ (x i) * d i + (if i ∈ C then (d i)^2/2 else 0) ≤
      hub τ (x i - d i) := by
    intro i
    split_ifs with hi
    · have h1 : |x i| ≤ 17 * τ / 256 := by
        have := hxE i
        rw [hE i hi, sub_zero] at this
        linarith
      have h2 : |d i| ≤ τ / 2 := by
        have e : d i = (Q i - M' i) - (Q₀ i - M' i) := by rw [hd]; ring
        rw [e]
        exact (abs_sub _ _).trans (by linarith [hbox i, hbox₀ i])
      have h3 : |x i - d i| ≤ τ := (abs_sub _ _).trans (by linarith)
      exact (hub_quad (h1.trans (by linarith)) h3).ge
    · rw [add_zero]
      exact hub_support hτ0 _ _
  have hsum := sum_le_sum (s := univ) fun i _ => hpt i
  rw [sum_add_distrib, sum_sub_distrib, sum_ite_mem, univ_inter, ← sum_div] at hsum
  have h2 : γ / 4 * ((Fintype.card ι : ℝ) * A^2) ≤
      ∑ i, clip τ (x i) * d i + γ * (Fintype.card ι : ℝ) * δ^2 / 4096 := by
    rw [hA] at htan
    linarith
  have h3 : ∑ i, clip τ (x i) * d i ≤
      ∑ i, clip τ (E i) * d i + (ε + γ * δ / 256) * ∑ i, |d i| := by
    rw [mul_sum, ← sum_add_distrib]
    refine sum_le_sum fun i _ => ?_
    have h : (clip τ (x i) - clip τ (E i)) * d i ≤ (ε + γ * δ / 256) * |d i| := by
      refine (le_abs_self _).trans ?_
      rw [abs_mul]
      exact mul_le_mul_of_nonneg_right ((clip_lip _ _ _).trans (hxE i)) (abs_nonneg _)
    linarith
  have h4 : ∑ i, |d i| ≤ (Fintype.card ι : ℝ) * A := by
    have h := sq_sum_le_card_mul_sum_sq (s := (univ : Finset ι)) (f := fun i => |d i|)
    simp only [sq_abs, card_univ] at h
    rw [hA] at h
    refine (sq_le_sq₀ (sum_nonneg fun i _ => abs_nonneg _) (mul_nonneg hn'.le hA0)).mp ?_
    refine h.trans (le_of_eq ?_)
    ring
  have h5 : γ / 4 * A^2 ≤ (ε + γ * δ / 128) * A + γ * δ^2 / 4096 := by
    refine le_of_mul_le_mul_left ?_ hn'
    have h6 := mul_le_mul_of_nonneg_left h4 (show 0 ≤ ε + γ * δ / 256 by linarith)
    linarith
  have h7 : A ≤ 4 * ε / γ + δ / 16 := by
    by_contra hcon
    rw [not_le] at hcon
    have e : γ * (4 * ε / γ + δ / 16) = 4 * ε + γ * δ / 16 := by
      field_simp
    have h8 : 4 * ε + γ * δ / 16 < γ * A := e ▸ mul_lt_mul_of_pos_left hcon hγ0
    have h9 : δ / 16 ≤ A := by
      have : 0 ≤ 4 * ε / γ := div_nonneg (by linarith) hγ0.le
      linarith
    have hApos : 0 < A := lt_of_lt_of_le (by linarith) h9
    have h10 : γ * δ / 128 < γ / 4 * A - ε - γ * δ / 128 := by linarith
    have h11 := mul_lt_mul_of_pos_right h10 hApos
    have h12 := mul_le_mul_of_nonneg_left h9 (show 0 ≤ γ * δ / 128 by linarith)
    have h13 : 0 ≤ γ * δ^2 := mul_nonneg hγ0.le (sq_nonneg _)
    nlinarith
  refine ⟨h7, ?_⟩
  have h14 : 4 * ε / γ ≤ δ / 4 := by
    rw [div_le_iff₀ hγ0]
    linarith
  have hA5 : A ≤ 5 * δ / 16 := by linarith
  have hpt2 : ∀ i, (Q i - M i)^2 ≤ 2 * (d i)^2 + 2 * (δ / 256)^2 := by
    intro i
    have e : Q i - M i = d i + (Q₀ i - M i) := by rw [hd]; ring
    have h : (Q₀ i - M i)^2 ≤ (δ / 256)^2 := by
      rw [← sq_abs]
      exact pow_le_pow_left₀ (abs_nonneg _) ((hQ₀ i).trans (by linarith)) 2
    rw [e]
    nlinarith [sq_nonneg (d i - (Q₀ i - M i))]
  refine (sum_le_sum fun i _ => hpt2 i).trans ?_
  rw [sum_add_distrib, ← mul_sum, hA, sum_const, card_univ, nsmul_eq_mul]
  have h15 : A^2 ≤ (5 * δ / 16)^2 := pow_le_pow_left₀ hA0 hA5 2
  have h16 := mul_le_mul_of_nonneg_left h15 hn'.le
  have h17 : 0 ≤ (Fintype.card ι : ℝ) * δ^2 := mul_nonneg hn'.le (sq_nonneg _)
  linarith

end MinorityClean
