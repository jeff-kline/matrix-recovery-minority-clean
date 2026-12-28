-- SPDX-License-Identifier: GPL-3.0-only
module

public import Mathlib

/-! Orthonormal columns: norm and projection identities, and the mass and leverage
of a surplus witness. -/

@[expose] public section

namespace MinorityClean

open Finset

/-- The columns of `F` are orthonormal. -/
def IsOrthonormalCols {N r : ℕ} (F : Fin N → Fin r → ℝ) : Prop :=
  ∀ a b, ∑ i, F i a * F i b = if a = b then 1 else 0

theorem frame_norm {N r : ℕ} (F : Fin N → Fin r → ℝ) (hF : IsOrthonormalCols F)
    (w : Fin r → ℝ) :
    ∑ i, (∑ a, F i a * w a)^2 = ∑ a, (w a)^2 := by
  calc ∑ i, (∑ a, F i a * w a)^2
      = ∑ i, ∑ a, ∑ b, (w a * w b) * (F i a * F i b) := by
        refine sum_congr rfl fun i _ => ?_
        rw [sq, sum_mul_sum]
        exact sum_congr rfl fun a _ => sum_congr rfl fun b _ => by ring
    _ = ∑ a, ∑ b, (w a * w b) * ∑ i, F i a * F i b := by
        rw [sum_comm]
        refine sum_congr rfl fun a _ => ?_
        rw [sum_comm]
        exact sum_congr rfl fun b _ => (mul_sum _ _ _).symm
    _ = ∑ a, (w a)^2 := by
        refine sum_congr rfl fun a _ => ?_
        simp [hF a, sq]

theorem projection_identity {N r : ℕ} (F : Fin N → Fin r → ℝ) (hF : IsOrthonormalCols F)
    (y : Fin N → ℝ) :
    ∑ i, (y i - ∑ a, F i a * (∑ j, F j a * y j))^2 =
      ∑ i, (y i)^2 - ∑ a, (∑ j, F j a * y j)^2 := by
  obtain ⟨c, hc⟩ : ∃ c : Fin r → ℝ, ∀ a, c a = ∑ j, F j a * y j := ⟨_, fun _ => rfl⟩
  simp only [← hc]
  have h1 : ∑ i, y i * (∑ a, F i a * c a) = ∑ a, (c a)^2 := by
    simp only [mul_sum]
    rw [sum_comm]
    refine sum_congr rfl fun a _ => ?_
    calc ∑ i, y i * (F i a * c a) = (∑ i, F i a * y i) * c a := by
          rw [sum_mul]
          exact sum_congr rfl fun i _ => by ring
      _ = (c a)^2 := by rw [← hc a, sq]
  have h2 : ∑ i, (∑ a, F i a * c a)^2 = ∑ a, (c a)^2 := frame_norm F hF c
  calc ∑ i, (y i - ∑ a, F i a * c a)^2
      = ∑ i, ((y i)^2 - 2 * (y i * ∑ a, F i a * c a) + (∑ a, F i a * c a)^2) :=
        sum_congr rfl fun i _ => by ring
    _ = ∑ i, (y i)^2 - ∑ a, (c a)^2 := by
        rw [sum_add_distrib, sum_sub_distrib, ← mul_sum, h1, h2]
        ring

theorem bessel {N r : ℕ} (F : Fin N → Fin r → ℝ) (hF : IsOrthonormalCols F) (y : Fin N → ℝ) :
    ∑ a, (∑ j, F j a * y j)^2 ≤ ∑ i, (y i)^2 := by
  have h := projection_identity F hF y
  have h0 : 0 ≤ ∑ i, (y i - ∑ a, F i a * (∑ j, F j a * y j))^2 :=
    sum_nonneg fun i _ => sq_nonneg _
  linarith

theorem surplus_witness_mass {N r d : ℕ} (X : Fin N → Fin r → ℝ) (V : Fin N → Fin d → ℝ)
    (hX : IsOrthonormalCols X) (hV : IsOrthonormalCols V) (α : ℝ) (hrd : r + 1 ≤ d) :
    α^2 ≤ ∑ i, ∑ k, (α * (V i k - ∑ a, X i a * (∑ j, X j a * V j k)))^2 := by
  have e : ∑ i, ∑ k, (α * (V i k - ∑ a, X i a * (∑ j, X j a * V j k)))^2 =
      α^2 * ∑ k, ∑ i, (V i k - ∑ a, X i a * (∑ j, X j a * V j k))^2 := by
    rw [sum_comm, mul_sum]
    refine sum_congr rfl fun k _ => ?_
    rw [mul_sum]
    exact sum_congr rfl fun i _ => by rw [mul_pow]
  have col : ∀ k, ∑ i, (V i k - ∑ a, X i a * (∑ j, X j a * V j k))^2 =
      1 - ∑ a, (∑ j, X j a * V j k)^2 := by
    intro k
    have h1 : ∑ i, (V i k)^2 = 1 := by simpa [sq] using hV k k
    refine (projection_identity X hX (fun i => V i k)).trans ?_
    exact congrArg (fun t => t - ∑ a, (∑ j, X j a * V j k)^2) h1
  have hG : ∑ k, ∑ a, (∑ j, X j a * V j k)^2 ≤ (r : ℝ) := by
    rw [sum_comm]
    calc ∑ a, ∑ k, (∑ j, X j a * V j k)^2 ≤ ∑ _a : Fin r, (1 : ℝ) := by
          refine sum_le_sum fun a _ => ?_
          have h1 : ∑ j, (X j a)^2 = 1 := by simpa [sq] using hX a a
          refine le_trans (le_of_eq ?_) ((bessel V hV (fun j => X j a)).trans_eq h1)
          refine sum_congr rfl fun k _ => ?_
          congr 1
          exact sum_congr rfl fun j _ => mul_comm _ _
      _ = (r : ℝ) := by simp
  have hd : (r : ℝ) + 1 ≤ (d : ℝ) := by exact_mod_cast hrd
  rw [e]
  refine le_mul_of_one_le_right (sq_nonneg α) ?_
  simp only [col]
  rw [sum_sub_distrib]
  simp only [sum_const, card_univ, Fintype.card_fin, nsmul_eq_mul, mul_one]
  linarith

theorem witness_leverage {N r d : ℕ} (X : Fin N → Fin r → ℝ) (V : Fin N → Fin d → ℝ)
    (hX : IsOrthonormalCols X) (hV : IsOrthonormalCols V) (α : ℝ) (i : Fin N) :
    ∑ k, (α * (V i k - ∑ a, X i a * (∑ j, X j a * V j k)))^2 ≤
      2 * α^2 * (∑ k, (V i k)^2 + ∑ a, (X i a)^2) := by
  obtain ⟨c, hc⟩ : ∃ c : Fin d → ℝ, ∀ k, c k = ∑ a, X i a * (∑ j, X j a * V j k) :=
    ⟨_, fun _ => rfl⟩
  simp only [← hc]
  have hc' : ∀ k, c k = ∑ j, V j k * (∑ a, X i a * X j a) := by
    intro k
    rw [hc k]
    simp only [mul_sum]
    rw [sum_comm]
    exact sum_congr rfl fun j _ => sum_congr rfl fun a _ => by ring
  have hS : ∑ k, (c k)^2 ≤ ∑ a, (X i a)^2 := by
    simp only [hc']
    refine (bessel V hV (fun j => ∑ a, X i a * X j a)).trans (le_of_eq ?_)
    refine Eq.trans ?_ (frame_norm X hX (fun a => X i a))
    refine sum_congr rfl fun j _ => ?_
    congr 1
    exact sum_congr rfl fun a _ => mul_comm _ _
  have hterm : ∀ k, (α * (V i k - c k))^2 ≤ 2 * α^2 * (V i k)^2 + 2 * α^2 * (c k)^2 := by
    intro k
    nlinarith [mul_nonneg (sq_nonneg α) (sq_nonneg (V i k + c k))]
  refine (sum_le_sum fun k _ => hterm k).trans ?_
  rw [sum_add_distrib, ← mul_sum, ← mul_sum, mul_add]
  have h2 : 0 ≤ 2 * α^2 := by positivity
  linarith [mul_le_mul_of_nonneg_left hS h2]

end MinorityClean
