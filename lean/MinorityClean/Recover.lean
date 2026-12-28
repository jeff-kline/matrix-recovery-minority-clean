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

open Matrix

/-- Entries of a matrix as a vector indexed by pairs. -/
def pairData {N : ℕ} (F : Fin N → Fin N → ℝ) (u : Fin N × Fin N) : ℝ := F u.1 u.2

/-- Clean entries as a set of pairs. -/
def pairClean {N : ℕ} (C : Fin N → Finset (Fin N)) : Finset (Fin N × Fin N) :=
  univ.filter (fun u => u.2 ∈ C u.1)

/-- Detection, initialization and refinement joined along a trace. -/
def conditionalRecovery : Prop :=
  ∀ (p : ℝ), 0 < p →
  ∃ (L m : ℕ) (κ : ℝ), 0 < L ∧ 0 < m ∧ Even m ∧ 0 < κ ∧
  ∀ (N r T J s o : ℕ) (K2 D α t0 a U : ℝ) (X : Fin N → Fin r → ℝ)
    (t E : Fin N → Fin N → ℝ) (C : Fin N → Finset (Fin N))
    (d : ℕ → ℕ) (V : ∀ n, Fin N → Fin (d n) → ℝ)
    (R : ℕ → Fin N → Fin N → ℝ)
    (G : ℕ → Matrix (Fin s) (Fin s) ℝ) (B : ℕ → Matrix (Fin o) (Fin s) ℝ),
  0 < N → 0 < r → 0 < K2 → K2 ≤ (r:ℝ)^2 → 0 < D → α^2*r = (N:ℝ) →
  IsOrthonormalCols X →
  (∀ i, p*N ≤ ((C i).card:ℝ)) → (∀ i, ∀ j ∈ C i, E i j = 0) →
  1024*(L:ℝ)^2 ≤ p^2*(r:ℝ)^3 →
  0 < t0 → 16*(r:ℝ)*t0^2 = 1 → (r:ℝ) < t0*2^T →
  0 ≤ a → 4*K2*D*a ≤ κ^2*(r:ℝ)^2 → U^s < (1+a)^J →
  G 0 = 1 → (∀ n < J, r ≤ d n) →
  ((∀ n < J, r < d n) →
    (∀ n < J, G (n+1) = G n + (B n)ᵀ * B n) ∧
    (∃ h : (G J).PosSemidef, ∀ i, h.isHermitian.eigenvalues i ≤ U) ∧
    (∀ n < J, (d n:ℝ) ≤ D*r ∧ IsOrthonormalCols (V n) ∧
      (∀ i, 2*α^2*((∑ k, (V n i k)^2) + ∑ b, (X i b)^2) ≤ K2) ∧
      4*K2*(r:ℝ)^5*(∑ i, ∑ j, (R n i j +
        ∑ k, frameWitness X (V n) α i k * coord (V n) (t j) k - E i j)^2) ≤ (N:ℝ)^2 ∧
      (∀ k : Fin (d n), ∃ v : Fin s → ℝ,
        0 < v ⬝ᵥ (G n *ᵥ v) ∧ v ⬝ᵥ (G n *ᵥ v) ≤ 2 ∧
        (r:ℝ)^4 * ambientColumn L m T t0 (R n) t (V n) k ≤
          (N:ℝ) * ∑ j, ((B n *ᵥ v) j)^2))) →
  ∀ (γ δ ε η : ℝ) (M w : Fin N → Fin N → ℝ)
    (Q : ℕ → (Fin N × Fin N) → ℝ),
  0 < γ → γ ≤ 1 → 0 < δ → 0 ≤ ε → 0 < η →
  (∀ i j, |w i j| ≤ ε) →
  (∀ i j, α*t j i = M i j + E i j + w i j) →
  (∀ n < J, d n = r → (∀ b < n, d b ≠ r) →
    IsOrthonormalCols (V n) ∧
    (∀ i j, Q 0 (i,j) = projectRow (V n) (fun u => α*t j u) i) ∧
    (∑ j, (2 * (∑ i, (projectRow X (fun u => α*t j u) i - M i j)^2)
      + 4 * leak X (V n) * ∑ i, (α*t j i)^2)) ≤ (N:ℝ)^2*δ^2) →
  traceFits γ δ ε η (pairData M) (pairData E) (pairData w) (pairClean C) Q →
  ∃ n < J, d n = r ∧ (∀ b < n, d b ≠ r) ∧
    ∃ k, radiusAt δ k ≤ threshold ε η γ ∧
      (∀ j < k, threshold ε η γ < radiusAt δ j) ∧
      inBall (Q k) (pairData M) (threshold ε η γ)

theorem conditional_recovery : conditionalRecovery := by
  intro p hp
  obtain ⟨L, m, κ, hL, hm, heven, hκ, h⟩ := detector_stops p hp
  refine ⟨L, m, κ, hL, hm, heven, hκ, ?_⟩
  intro N r T J s o K2 D α t0 a U X t E C d V R G B hN hr hK hK2r hD hα hX hC hE hLr ht0 ht0r
    hT ha hsmall hcap hG0 hrd hfacts γ δ ε η M w Q hγ0 hγ1 hδ hε0 hη hw _ hfirst htrace
  have hex : ∃ n, n < J ∧ d n = r :=
    h N r T J s o K2 D α t0 a U X t E C d V R G B hN hr hK hK2r hD hα hX hC hE hLr ht0 ht0r
      hT ha hsmall hcap hG0 hrd hfacts
  classical
  obtain ⟨hlt, hd⟩ := Nat.find_spec hex
  have hmin : ∀ b < Nat.find hex, d b ≠ r := fun b hb e =>
    Nat.find_min hex hb ⟨hb.trans hlt, e⟩
  obtain ⟨hV, hQ0, hsum⟩ := hfirst (Nat.find hex) hlt hd hmin
  have hcard : Fintype.card (Fin N × Fin N) = N * N := by
    rw [Fintype.card_prod, Fintype.card_fin]
  have h0 : inBall (Q 0) (pairData M) δ := by
    unfold inBall
    rw [hcard, Fintype.sum_prod_type, sum_comm]
    have hcol : ∀ j, ∑ i, (Q 0 (i,j) - pairData M (i,j))^2
        ≤ 2 * (∑ i, (projectRow X (fun u => α*t j u) i - M i j)^2)
          + 4 * leak X (V (Nat.find hex)) * ∑ i, (α*t j i)^2 := by
      intro j
      simp only [hQ0]
      exact initialization X (V (Nat.find hex)) (fun u => α*t j u) (fun i => M i j) hX hV hd
    refine (sum_le_sum fun j _ => hcol j).trans (hsum.trans (le_of_eq ?_))
    push_cast
    ring
  have hn : 0 < Fintype.card (Fin N × Fin N) := by
    rw [hcard]
    exact Nat.mul_pos hN hN
  obtain ⟨k, h1, h2, _, h4⟩ := refine_to_tolerance γ δ ε η (pairData M) (pairData E)
    (pairData w) (pairClean C) Q hn hγ0 hγ1 hδ hε0 hη (fun u => hw u.1 u.2)
    (fun u hu => hE u.1 u.2 (mem_filter.mp hu).2) h0 htrace
  exact ⟨Nat.find hex, hlt, hd, hmin, k, h1, h2, h4⟩

end MinorityClean
