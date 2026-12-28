-- SPDX-License-Identifier: GPL-3.0-only
module

public import MinorityClean.Ambient
public import MinorityClean.Stopping

/-! Joint detection implies that the iteration reaches dimension `r`. -/

@[expose] public noncomputable section

namespace MinorityClean

open Finset Matrix

/-- Some step before the horizon has subspace dimension exactly `r`. -/
def detectorStops : Prop :=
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
  ∃ n < J, d n = r

theorem detector_stops : detectorStops := by
  intro p hp
  obtain ⟨L, m, κ, hL, hm, heven, hκ, h⟩ := assembled_surplus_ambient p hp
  refine ⟨L, m, κ, hL, hm, heven, hκ, ?_⟩
  intro N r T J s o K2 D α t0 a U X t E C d V R G B hN hr hK hK2r hD hα hX hC hE hLr ht0 ht0r
    hT ha hsmall hcap hG0 hrd hfacts
  by_contra hne
  have hlt : ∀ n < J, r < d n := fun n hn =>
    lt_of_le_of_ne (hrd n hn) fun e => hne ⟨n, hn, e.symm⟩
  obtain ⟨hstep, ⟨hPSD, hU⟩, hn⟩ := hfacts hlt
  have hv : ∀ n, n < J → ∃ v : Fin s → ℝ, 0 < v ⬝ᵥ (G n *ᵥ v) ∧ v ⬝ᵥ (G n *ᵥ v) ≤ 2 ∧
      2 * a ≤ ∑ j, ((B n *ᵥ v) j)^2 := by
    intro n hnJ
    obtain ⟨hdD, hV, hlev, hΔ, hvec⟩ := hn n hnJ
    obtain ⟨k, hk⟩ := h N r (d n) T K2 D α t0 X (V n) t (R n) E C hN hr (hlt n hnJ) hdD hK
      hK2r hD hα hX hV hlev hC hE hΔ hLr ht0 ht0r hT
    obtain ⟨v, hq0, hq2, hY⟩ := hvec k
    refine ⟨v, hq0, hq2, ?_⟩
    have hN' : (0:ℝ) < N := by exact_mod_cast hN
    have hKD : 0 < 2 * K2 * D := mul_pos (mul_pos two_pos hK) hD
    have h1 := mul_le_mul_of_nonneg_right hsmall hN'.le
    have h2 := mul_le_mul_of_nonneg_right hk (sq_nonneg (r:ℝ))
    have h3 := mul_le_mul_of_nonneg_left hY hKD.le
    refine le_of_mul_le_mul_left ?_ (mul_pos hKD hN')
    linarith
  choose v hv using hv
  obtain ⟨vv, hvv⟩ : ∃ f : ℕ → Fin s → ℝ, ∀ n (hnJ : n < J), f n = v n hnJ :=
    ⟨fun n => if hnJ : n < J then v n hnJ else 0, fun n hnJ => by simp only [hnJ, ↓reduceDIte]⟩
  refine stopping_time J a U ha G B vv hG0 hstep (fun n hnJ => ?_) (fun n hnJ => ?_) hPSD hU hcap
  · rw [hvv n hnJ]
    exact ⟨(hv n hnJ).1, (hv n hnJ).2.1⟩
  · rw [hvv n hnJ]
    exact (hv n hnJ).2.2

end MinorityClean
