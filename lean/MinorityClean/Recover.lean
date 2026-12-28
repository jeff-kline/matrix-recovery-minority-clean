-- SPDX-License-Identifier: GPL-3.0-only
module

public import MinorityClean.Huber
public import MinorityClean.Leakage
public import MinorityClean.Stop

/-! Refinement of a fit to the noise tolerance, along a trace of Huber steps. -/

@[expose] public noncomputable section

namespace MinorityClean

open Finset

/-- Mean squared distance of `Q` from `M` is at most `δ^2`. -/
def inBall {ι : Type} [Fintype ι] (Q M : ι → ℝ) (δ : ℝ) : Prop :=
  (∑ i, (Q i - M i)^2) ≤ (Fintype.card ι : ℝ)*δ^2

/-- The inputs of one Huber step at radius `δ` for the next fit `Q`. -/
def fitsAt {ι : Type} [Fintype ι] (γ δ : ℝ) (M E w Q : ι → ℝ)
    (C : Finset ι) : Prop :=
  ∃ (τ A : ℝ) (Q₀ M' : ι → ℝ), δ ≤ τ ∧
    (∀ i, |Q₀ i - M i| ≤ γ * δ / 256) ∧
    (∀ i, |Q i - M' i| ≤ τ / 4) ∧ (∀ i, |Q₀ i - M' i| ≤ τ / 4) ∧
    0 ≤ A ∧ (∑ i, (Q i - Q₀ i)^2) = (Fintype.card ι:ℝ)*A^2 ∧
    γ / 2 * (∑ i, (Q i - Q₀ i)^2) ≤ (∑ i ∈ C, (Q i - Q₀ i)^2) ∧
    (∑ i, clip τ (E i) * (Q i - Q₀ i)) ≤ (Fintype.card ι:ℝ)*(γ*δ/256)*A ∧
    (∑ i, hub τ (M i + E i + w i - Q i)) ≤
      (∑ i, hub τ (M i + E i + w i - Q₀ i)) + γ*(Fintype.card ι:ℝ)*δ^2/4096

/-- Radius after `j` halvings. -/
def radiusAt (δ : ℝ) (j : ℕ) : ℝ := δ * ((1:ℝ)/2)^j

/-- Radius below which the noise or the tolerance dominates. -/
def threshold (ε η γ : ℝ) : ℝ := 16 * max ε η / γ

/-- A trace whose every step above the threshold satisfies the step inputs. -/
def traceFits {ι : Type} [Fintype ι] (γ δ ε η : ℝ)
    (M E w : ι → ℝ) (C : Finset ι) (Q : ℕ → ι → ℝ) : Prop :=
  ∀ j, threshold ε η γ < radiusAt δ j → inBall (Q j) M (radiusAt δ j) →
    fitsAt γ (radiusAt δ j) M E w (Q (j+1)) C

/-- Such a trace reaches the threshold. -/
def refineToTolerance : Prop :=
  ∀ {ι : Type} [Fintype ι] (γ δ ε η : ℝ)
    (M E w : ι → ℝ) (C : Finset ι) (Q : ℕ → ι → ℝ),
  0 < Fintype.card ι → 0 < γ → γ ≤ 1 → 0 < δ → 0 ≤ ε → 0 < η →
  (∀ i, |w i| ≤ ε) → (∀ i ∈ C, E i = 0) →
  inBall (Q 0) M δ → traceFits γ δ ε η M E w C Q →
  ∃ k : ℕ, radiusAt δ k ≤ threshold ε η γ ∧
    (∀ j < k, threshold ε η γ < radiusAt δ j) ∧
    (∀ j ≤ k, inBall (Q j) M (radiusAt δ j)) ∧
    inBall (Q k) M (threshold ε η γ)

theorem refine_to_tolerance : refineToTolerance := by
  intro ι _ γ δ ε η M E w C Q hn hγ0 hγ1 hδ hε0 hη hw hE h0 htrace
  have hmax : 0 < max ε η := lt_of_lt_of_le hη (le_max_right _ _)
  have hth : 0 < threshold ε η γ := div_pos (mul_pos (by norm_num) hmax) hγ0
  have hex : ∃ k, radiusAt δ k ≤ threshold ε η γ := by
    obtain ⟨n, hn'⟩ := exists_pow_lt_of_lt_one (div_pos hth hδ)
      (show (1:ℝ)/2 < 1 by norm_num)
    refine ⟨n, ?_⟩
    rw [lt_div_iff₀ hδ] at hn'
    unfold radiusAt
    linarith
  classical
  have hmin : ∀ j < Nat.find hex, threshold ε η γ < radiusAt δ j := fun j hj =>
    not_le.mp (Nat.find_min hex hj)
  have hpos : ∀ j, 0 < radiusAt δ j := fun j => mul_pos hδ (pow_pos (by norm_num) j)
  have hball : ∀ j ≤ Nat.find hex, inBall (Q j) M (radiusAt δ j) := by
    intro j
    induction j with
    | zero =>
      intro _
      have e : radiusAt δ 0 = δ := by simp [radiusAt]
      rw [e]
      exact h0
    | succ j ih =>
      intro hj
      have hlt : j < Nat.find hex := hj
      have hb := ih hlt.le
      have hbig := hmin j hlt
      obtain ⟨τ, A, Q₀, M', hτ, hQ₀, hbox, hbox₀, hA0, hA, htan, hscore, hopt⟩ :=
        htrace j hbig hb
      have hε : ε ≤ γ * radiusAt δ j / 16 := by
        unfold threshold at hbig
        rw [div_lt_iff₀ hγ0] at hbig
        have := le_max_left ε η
        linarith
      have h := (huber_step τ γ (radiusAt δ j) ε A M E w Q₀ (Q (j+1)) M' C hn hγ0 hγ1 (hpos j)
        hε0 hε hτ hw hQ₀ hE hbox hbox₀ hA0 hA htan hscore hopt).2
      have e : radiusAt δ (j+1) = radiusAt δ j / 2 := by
        unfold radiusAt
        rw [pow_succ]
        ring
      rw [e]
      exact h
  refine ⟨Nat.find hex, Nat.find_spec hex, hmin, hball, ?_⟩
  exact (hball _ le_rfl).trans (mul_le_mul_of_nonneg_left
    (pow_le_pow_left₀ (hpos _).le (Nat.find_spec hex) 2) (Nat.cast_nonneg _))

end MinorityClean
