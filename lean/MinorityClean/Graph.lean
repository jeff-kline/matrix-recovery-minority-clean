-- SPDX-License-Identifier: GPL-3.0-only
module

public import MinorityClean.Tail

/-! Graph expansion from a centered spectral bound, and the resulting tail counts. -/

@[expose] public noncomputable section

namespace MinorityClean

open Finset

/-- Vertices with many neighbors in `S`. -/
def crowded {N : ℕ} (nbr : Bool → Fin N → Finset (Fin N)) (c D : ℝ)
    (s : Bool) (S : Finset (Fin N)) : Finset (Fin N) :=
  univ.filter fun i => c*D ≤ (((nbr s i) ∩ S).card:ℝ)

/-- A small set is crowded for few vertices. -/
def graphExpansionTarget : Prop :=
  ∀ {N : ℕ} (nbr : Bool → Fin N → Finset (Fin N)) (c D L M : ℝ),
  0 < N → 0 < c → 0 < D → 2*M ≤ c*N →
  (∀ s (S : Finset (Fin N)),
    (∑ i, ((((nbr s i) ∩ S).card:ℝ) / D - (S.card:ℝ) / N)^2) ≤ L^2/D * S.card) →
  ∀ s (S : Finset (Fin N)), (S.card:ℝ) ≤ M →
    ((crowded nbr c D s S).card:ℝ) ≤ 4*L^2/(c^2*D) * S.card

/-- Level counts decay geometrically on an expanding graph. -/
def graphTailTarget : Prop :=
  ∀ {N : ℕ} (nbr : Bool → Fin N → Finset (Fin N)) (c D L M A h C : ℝ)
    (e qOld : ℕ → Bool → Fin N → ℝ),
  0 < N → 0 < c → 0 < D → 0 ≤ M → 2*M ≤ c*N → 4*L^2/(c^2*D) ≤ 1 →
  0 ≤ C → 1 + 2*C ≤ A → 0 < h →
  (∀ s (S : Finset (Fin N)),
    (∑ i, ((((nbr s i) ∩ S).card:ℝ) / D - (S.card:ℝ) / N)^2) ≤ L^2/D * S.card) →
  (∀ t s, ((exceed (e t s) A h 0).card:ℝ) ≤ M) →
  (∀ t s i, e (t+1) s i ≤ C*(h+qOld t s i)) →
  (∀ t s i, c*D ≤ (((nbr s i).filter (fun j => qOld t s i ≤ e t (!s) j)).card:ℝ)) →
  ∀ (t : ℕ) (s : Bool) (j : ℕ), j ≤ t →
    ((exceed (e t s) A h j).card:ℝ) ≤ M*(4*L^2/(c^2*D))^j

theorem graph_expansion : graphExpansionTarget := by
  intro N nbr c D L M hN hc hD hM hspec s S hS
  have hN' : (0:ℝ) < N := by exact_mod_cast hN
  have hSN : (S.card:ℝ) / N ≤ c/2 := by
    rw [div_le_iff₀ hN']
    linarith
  have hterm : ∀ i ∈ crowded nbr c D s S,
      (c/2)^2 ≤ ((((nbr s i) ∩ S).card:ℝ) / D - (S.card:ℝ) / N)^2 := by
    intro i hi
    have h1 : c*D ≤ (((nbr s i) ∩ S).card:ℝ) := (mem_filter.mp hi).2
    have h2 : c ≤ (((nbr s i) ∩ S).card:ℝ) / D := (le_div_iff₀ hD).mpr h1
    exact pow_le_pow_left₀ (by positivity) (by linarith) 2
  have h1 : ((crowded nbr c D s S).card:ℝ) * (c/2)^2 ≤ L^2/D * S.card := by
    calc ((crowded nbr c D s S).card:ℝ) * (c/2)^2
        = ∑ _i ∈ crowded nbr c D s S, (c/2)^2 := by rw [sum_const, nsmul_eq_mul]
      _ ≤ ∑ i ∈ crowded nbr c D s S,
            ((((nbr s i) ∩ S).card:ℝ) / D - (S.card:ℝ) / N)^2 := sum_le_sum hterm
      _ ≤ ∑ i, ((((nbr s i) ∩ S).card:ℝ) / D - (S.card:ℝ) / N)^2 :=
          sum_le_sum_of_subset_of_nonneg (subset_univ _) fun _ _ _ => sq_nonneg _
      _ ≤ L^2/D * S.card := hspec s S
  have h2 := mul_le_mul_of_nonneg_right h1 (show 0 ≤ 4*D by positivity)
  have e : L^2/D * (S.card:ℝ) * (4*D) = 4*L^2 * S.card := by
    rw [show L^2/D * (S.card:ℝ) * (4*D) = (L^2/D * D) * (4 * S.card) by ring,
      div_mul_cancel₀ _ hD.ne']
    ring
  rw [div_mul_eq_mul_div, le_div_iff₀ (by positivity)]
  linarith

theorem graph_tail : graphTailTarget := by
  intro N nbr c D L M A h C e qOld hN hc hD hM h2M hq1 hC hA hh hspec h0 hstep hqold
  have hA1 : 1 ≤ A := by linarith
  refine tail_count A h M (4*L^2/(c^2*D)) e (fun s S => crowded nbr c D s S) hA1 hh hM
    (div_nonneg (by positivity) (by positivity)) hq1
    (fun s S hS => graph_expansion nbr c D L M hN hc hD h2M hspec s S hS) h0 ?_
  intro t s j i hi
  have hi' : A^(j+1)*h < e (t+1) s i := (mem_filter.mp hi).2
  have hx : 0 ≤ A^j*h := mul_nonneg (pow_nonneg (zero_le_one.trans hA1) _) hh.le
  have hhj : h ≤ A^j*h := le_mul_of_one_le_left hh.le (one_le_pow₀ hA1)
  have hq : A^j*h < qOld t s i := by
    by_contra hcon
    have hle := not_lt.mp hcon
    have h1 := hstep t s i
    have h2 : C*(h+qOld t s i) ≤ C*(2*(A^j*h)) := mul_le_mul_of_nonneg_left (by linarith) hC
    have h3 : (1+2*C)*(A^j*h) ≤ A*(A^j*h) := mul_le_mul_of_nonneg_right hA hx
    have h4 : A^(j+1)*h = A*(A^j*h) := by
      rw [pow_succ]
      ring
    linarith
  refine mem_filter.mpr ⟨mem_univ _, (hqold t s i).trans ?_⟩
  exact_mod_cast card_le_card (fun k hk => mem_inter.mpr ⟨(mem_filter.mp hk).1,
    mem_filter.mpr ⟨mem_univ _, lt_of_lt_of_le hq (mem_filter.mp hk).2⟩⟩)

end MinorityClean
