-- SPDX-License-Identifier: GPL-3.0-only
module

public import MinorityClean.Huber

/-! The uniform clipped score bound (Section 4.2 of the paper). -/

@[expose] public noncomputable section

open Finset
namespace MinorityClean

def clipBreakpoints : Prop :=
  ∀ {ι : Type} [Fintype ι] (E Δ : ι → ℝ) (K : ℝ), 0 ≤ K →
  (∀ j, (∑ i, clip |E j| (E i)*Δ i) ≤ |E j| * K) →
  ∀ τ : ℝ, 0 ≤ τ → (∑ i, clip τ (E i)*Δ i) ≤ τ*K

def clipProjectionTarget : Prop :=
  ∀ {ι : Type} [Fintype ι] (E Δ : ι → ℝ) (K A : ℝ), 0 ≤ K → 0 ≤ A →
  (∑ i, (Δ i)^2) = (Fintype.card ι:ℝ)*A^2 →
  (∀ j, ∃ G : ι → ℝ,
    (∑ i, clip |E j| (E i)*Δ i) = (∑ i, G i * Δ i) ∧
    (∑ i, (G i)^2) ≤ (Fintype.card ι:ℝ)*(|E j| * K)^2) →
  ∀ τ : ℝ, 0 ≤ τ → (∑ i, clip τ (E i)*Δ i) ≤ (Fintype.card ι:ℝ)*(τ*K)*A

theorem clip_breakpoints : clipBreakpoints := by
  intro ι _ E Δ K hK h τ hτ
  obtain ⟨S, hSdef⟩ : ∃ S : Finset ℝ, S = insert 0 (univ.image fun i => |E i|) := ⟨_, rfl⟩
  have h0S : (0 : ℝ) ∈ S := hSdef ▸ mem_insert_self _ _
  have hmemE : ∀ i, |E i| ∈ S := fun i =>
    hSdef ▸ mem_insert_of_mem (mem_image_of_mem _ (mem_univ i))
  have hS : ∀ s ∈ S, (∑ i, clip s (E i) * Δ i) ≤ s * K := by
    intro s hs
    rw [hSdef, mem_insert, mem_image] at hs
    rcases hs with rfl | ⟨j, _, rfl⟩
    · have hz : ∀ x : ℝ, clip 0 x = 0 := by
        intro x
        unfold clip
        rw [neg_zero]
        exact max_eq_left (min_le_left _ _)
      simp [hz]
    · exact h j
  by_cases hex : (S.filter fun s => τ ≤ s).Nonempty
  · have hT : (S.filter fun s => s ≤ τ).Nonempty := ⟨0, mem_filter.mpr ⟨h0S, hτ⟩⟩
    obtain ⟨a, ha⟩ : ∃ a, a = (S.filter fun s => s ≤ τ).max' hT := ⟨_, rfl⟩
    obtain ⟨b, hb⟩ : ∃ b, b = (S.filter fun s => τ ≤ s).min' hex := ⟨_, rfl⟩
    have haT := mem_filter.mp (ha ▸ (S.filter fun s => s ≤ τ).max'_mem hT)
    have hbT := mem_filter.mp (hb ▸ (S.filter fun s => τ ≤ s).min'_mem hex)
    have ha0 : 0 ≤ a := ha ▸ le_max' _ _ (mem_filter.mpr ⟨h0S, hτ⟩)
    rcases (haT.2.trans hbT.2).lt_or_eq with hab | hab
    swap
    · have e : τ = a := le_antisymm (hab ▸ hbT.2) haT.2
      rw [e]
      exact hS a haT.1
    have key : ∀ i, |E i| ≤ a ∨ b ≤ |E i| := by
      intro i
      rcases le_total |E i| τ with h1 | h1
      · exact Or.inl (ha ▸ le_max' _ _ (mem_filter.mpr ⟨hmemE i, h1⟩))
      · exact Or.inr (hb ▸ min'_le _ _ (mem_filter.mpr ⟨hmemE i, h1⟩))
    have ident : ∀ i, (b - a) * clip τ (E i) =
        (b - τ) * clip a (E i) + (τ - a) * clip b (E i) := by
      intro i
      rcases key i with h1 | h1
      · rw [clip_of_abs_le h1, clip_of_abs_le (h1.trans haT.2),
          clip_of_abs_le (h1.trans hab.le)]
        ring
      have hpos : ∀ t, 0 ≤ t → t ≤ E i → clip t (E i) = t := by
        intro t ht htx
        unfold clip
        rw [min_eq_left htx, max_eq_right (by linarith)]
      have hneg : ∀ t, 0 ≤ t → E i ≤ -t → clip t (E i) = -t := by
        intro t ht htx
        unfold clip
        rw [min_eq_right (by linarith), max_eq_left htx]
      have hb0 : 0 ≤ b := hτ.trans hbT.2
      rcases le_abs.mp h1 with h2 | h2
      · rw [hpos τ hτ (hbT.2.trans h2), hpos a ha0 (hab.le.trans h2), hpos b hb0 h2]
        ring
      · have h3 : E i ≤ -b := by linarith
        rw [hneg τ hτ (by linarith [hbT.2]), hneg a ha0 (by linarith), hneg b hb0 h3]
        ring
    have hsum : (b - a) * (∑ i, clip τ (E i) * Δ i) =
        (b - τ) * (∑ i, clip a (E i) * Δ i) + (τ - a) * (∑ i, clip b (E i) * Δ i) := by
      simp only [mul_sum, ← sum_add_distrib]
      refine sum_congr rfl fun i _ => ?_
      rw [← mul_assoc, ident i]
      ring
    have h1 := mul_le_mul_of_nonneg_left (hS a haT.1) (sub_nonneg.mpr hbT.2)
    have h2 := mul_le_mul_of_nonneg_left (hS b hbT.1) (sub_nonneg.mpr haT.2)
    refine le_of_mul_le_mul_left ?_ (sub_pos.mpr hab)
    rw [hsum]
    refine (add_le_add h1 h2).trans (le_of_eq ?_)
    ring
  · have hne : S.Nonempty := ⟨0, h0S⟩
    obtain ⟨a, ha⟩ : ∃ a, a = S.max' hne := ⟨_, rfl⟩
    have haS : a ∈ S := ha ▸ S.max'_mem hne
    have haτ : a ≤ τ := by
      by_contra hcon
      exact hex ⟨a, mem_filter.mpr ⟨haS, (not_le.mp hcon).le⟩⟩
    have e : ∀ i, clip τ (E i) = clip a (E i) := by
      intro i
      have h1 : |E i| ≤ a := ha ▸ le_max' _ _ (hmemE i)
      rw [clip_of_abs_le h1, clip_of_abs_le (h1.trans haτ)]
    simp only [e]
    exact (hS a haS).trans (mul_le_mul_of_nonneg_right haτ hK)

theorem clip_projection : clipProjectionTarget := by
  intro ι _ E Δ K A hK hA hΔ hG τ hτ
  have hn : (0 : ℝ) ≤ (Fintype.card ι : ℝ) := Nat.cast_nonneg _
  have h := clip_breakpoints E Δ ((Fintype.card ι : ℝ) * K * A)
    (mul_nonneg (mul_nonneg hn hK) hA) (fun j => by
      obtain ⟨G, he, hG2⟩ := hG j
      rw [he]
      have hcs := sum_mul_sq_le_sq_mul_sq univ G Δ
      rw [hΔ] at hcs
      have h1 := mul_le_mul_of_nonneg_right hG2 (mul_nonneg hn (sq_nonneg A))
      have h2 : (∑ i, G i * Δ i)^2 ≤ (|E j| * ((Fintype.card ι : ℝ) * K * A))^2 :=
        (hcs.trans h1).trans (le_of_eq (by ring))
      exact (abs_le_of_sq_le_sq' h2
        (mul_nonneg (abs_nonneg _) (mul_nonneg (mul_nonneg hn hK) hA))).2) τ hτ
  exact h.trans (le_of_eq (by ring))

end MinorityClean
