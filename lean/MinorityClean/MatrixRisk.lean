-- SPDX-License-Identifier: GPL-3.0-only
module

public import MinorityClean.Converse

/-! From regression error to a probability of matrix error
(Section 2.2 of the paper). -/

@[expose] public noncomputable section

open MeasureTheory Finset
namespace MinorityClean

def failAt (u x : ℝ) : ℝ := if u < x then 1 else 0

def regressionTransfer : Prop :=
  ∀ {N : ℕ} (L X e : ℝ) (truth fit est : Fin N → ℝ),
  0 < N →
  L * X * N ≤ (∑ i, (fit i - truth i)^2) →
  (∑ i, (fit i - est i)^2) ≤ (∑ i, (truth i - est i)^2) →
  (∑ i, (truth i - est i)^2) = (N:ℝ)*e →
  L * X ≤ 4*e
def matrixRiskTarget : Prop :=
  ∀ {Ω : Type} [MeasurableSpace Ω] (μ : Measure Ω) [IsProbabilityMeasure μ]
    {m : ℕ} (C H q c L : ℝ) (X Y Z e bad : Fin m → Ω → ℝ) (R : Ω → ℝ),
  0 < m → 0 < C → 0 < H → 0 < q → 4*C^2*H*q ≤ 1 → 0 < c → 0 < L →
  (∀ j, Integrable (X j) μ ∧ Integrable (Y j) μ ∧ Integrable (Z j) μ ∧
    Integrable (fun w => (X j w)^2) μ ∧ Integrable (fun w => tooLarge C (X j w)) μ ∧
    Integrable (bad j) μ) →
  (∀ j w, 0 ≤ X j w ∧ 0 ≤ Y j w ∧ (Z j w)^2 ≤ X j w * Y j w) →
  (∀ j, (∫ w, Z j w ∂μ) = 1 ∧ (∫ w, Y j w ∂μ) ≤ C ∧
    (∫ w, (X j w)^2 ∂μ) ≤ H ∧ (∫ w, bad j w ∂μ) ≤ q/4) →
  (∀ j w, 0 ≤ e j w ∧ 0 ≤ bad j w ∧ (bad j w < 1 → L*X j w ≤ 4*e j w)) →
  (∀ w, c * (∑ j, e j w) ≤ (m:ℝ)*R w) →
  Integrable (fun w => failAt (c*L*q/(32*C)) (R w)) μ →
  q/2 ≤ ∫ w, failAt (c*L*q/(32*C)) (R w) ∂μ

theorem regression_transfer : regressionTransfer := by
  intro N L X e truth fit est hN hdesign hls he
  have h : ∑ i, (fit i - truth i)^2 ≤
      2 * ∑ i, (fit i - est i)^2 + 2 * ∑ i, (truth i - est i)^2 := by
    rw [mul_sum, mul_sum, ← sum_add_distrib]
    refine sum_le_sum fun i _ => ?_
    nlinarith [sq_nonneg ((fit i - est i) + (truth i - est i))]
  have hN' : (0 : ℝ) < (N : ℝ) := by exact_mod_cast hN
  refine le_of_mul_le_mul_right ?_ hN'
  linarith

theorem matrix_risk : matrixRiskTarget := by
  intro Ω _ μ _ m C H q c L X Y Z e bad R hm hC hH hq hCHq hc hL hint hpos hmom he hR hF
  have hm' : (0 : ℝ) < (m : ℝ) := by exact_mod_cast hm
  have hT : ∀ j, q ≤ ∫ w, tooLarge C (X j w) ∂μ := by
    intro j
    obtain ⟨iX, iY, iZ, iX2, iT, _⟩ := hint j
    obtain ⟨hZ, hY, hX2, _⟩ := hmom j
    have h := (score_risk μ (X j) (Y j) (Z j) C H hC hH iX iY iZ iX2 iT (hpos j) hZ hY hX2).2
    have h4 : 0 < 4 * C^2 * H := by positivity
    exact le_of_mul_le_mul_left (hCHq.trans h) h4
  have hind : ∀ x : ℝ, 0 ≤ tooLarge C x ∧ tooLarge C x ≤ 1 := by
    intro x
    unfold tooLarge
    split_ifs <;> norm_num
  have hpt : ∀ w, ∑ j, tooLarge C (X j w) ≤
      ∑ j, bad j w + (m : ℝ) * q / 4 + (m : ℝ) * failAt (c*L*q/(32*C)) (R w) := by
    intro w
    have hbad : 0 ≤ ∑ j, bad j w := sum_nonneg fun j _ => (he j w).2.1
    have hmq : 0 ≤ (m : ℝ) * q / 4 := by positivity
    obtain ⟨u, hu⟩ : ∃ u, u = c*L*q/(32*C) := ⟨_, rfl⟩
    rw [← hu]
    unfold failAt
    split_ifs with hlt
    · have h1 : ∑ j, tooLarge C (X j w) ≤ (m : ℝ) := by
        refine (sum_le_sum fun j _ => (hind (X j w)).2).trans (le_of_eq ?_)
        simp
      linarith
    · have hj : ∀ j, L * tooLarge C (X j w) ≤ L * bad j w + 8 * C * e j w := by
        intro j
        obtain ⟨he0, hb0, himp⟩ := he j w
        have hCe : 0 ≤ 8 * C * e j w := mul_nonneg (by positivity) he0
        rcases le_or_gt 1 (bad j w) with hb | hb
        · have h1 := mul_le_mul_of_nonneg_left ((hind (X j w)).2.trans hb) hL.le
          linarith
        · have h1 := himp hb
          have h2 := mul_nonneg hL.le hb0
          unfold tooLarge
          split_ifs with hc2
          · have h3 := mul_le_mul_of_nonneg_left hc2.le hL.le
            have h4 := mul_le_mul_of_nonneg_left h1 (show 0 ≤ 2 * C by positivity)
            linarith
          · linarith
      have hsum := sum_le_sum (s := univ) fun j _ => hj j
      rw [sum_add_distrib, ← mul_sum, ← mul_sum, ← mul_sum] at hsum
      have h32 : 32 * C * u = c * L * q := by
        rw [hu]
        exact mul_div_cancel₀ _ (by positivity)
      have h1 := mul_le_mul_of_nonneg_left hsum hc.le
      have h2 := mul_le_mul_of_nonneg_left (hR w) (show 0 ≤ 8 * C by positivity)
      have h3 := mul_le_mul_of_nonneg_left (not_lt.mp hlt)
        (show 0 ≤ 8 * C * (m : ℝ) by positivity)
      have h5 : 8 * C * (m : ℝ) * u = c * L * ((m : ℝ) * q / 4) := by
        linear_combination (m : ℝ) / 4 * h32
      have h6 : c * L * (∑ j, tooLarge C (X j w)) ≤
          c * L * (∑ j, bad j w + (m : ℝ) * q / 4) := by
        linarith
      have h7 := le_of_mul_le_mul_left h6 (mul_pos hc hL)
      linarith
  have iT : ∀ j, Integrable (fun w => tooLarge C (X j w)) μ := fun j => (hint j).2.2.2.2.1
  have iB : ∀ j, Integrable (bad j) μ := fun j => (hint j).2.2.2.2.2
  have i1 : Integrable (fun w => ∑ j, tooLarge C (X j w)) μ :=
    integrable_finsetSum univ fun j _ => iT j
  have i2 : Integrable (fun w => ∑ j, bad j w) μ := integrable_finsetSum univ fun j _ => iB j
  have i3 : Integrable (fun w => ∑ j, bad j w + (m : ℝ) * q / 4) μ :=
    i2.add (integrable_const _)
  have i4 : Integrable (fun w => (m : ℝ) * failAt (c*L*q/(32*C)) (R w)) μ := hF.const_mul _
  have h := integral_mono (μ := μ) i1 (i3.add i4) hpt
  rw [integral_add' i3 i4, integral_add i2 (integrable_const _), integral_const_mul,
    integral_const, probReal_univ, one_smul, integral_finsetSum univ (fun j _ => iT j),
    integral_finsetSum univ (fun j _ => iB j)] at h
  have h1 : (m : ℝ) * q ≤ ∑ j, ∫ w, tooLarge C (X j w) ∂μ := by
    refine le_trans (le_of_eq ?_) (sum_le_sum fun j _ => hT j)
    simp
  have h2 : ∑ j, ∫ w, bad j w ∂μ ≤ (m : ℝ) * q / 4 := by
    refine (sum_le_sum fun j _ => (hmom j).2.2.2).trans (le_of_eq ?_)
    simp
    ring
  refine le_of_mul_le_mul_left ?_ hm'
  linarith

def matrixMSE {N : ℕ} (truth est : Fin N → Fin N → ℝ) : ℝ :=
  (∑ j, ∑ i, (truth j i - est j i)^2) / (N:ℝ)^2

def matrixOutputTarget : Prop :=
  ∀ {Ω : Type} [MeasurableSpace Ω] (μ : Measure Ω) [IsProbabilityMeasure μ]
    {N m : ℕ} (ι : Fin m ↪ Fin N) (C H q c L : ℝ)
    (X Y Z bad : Fin m → Ω → ℝ) (truth est : Ω → Fin N → Fin N → ℝ)
    (fit : Ω → Fin m → Fin N → ℝ),
  0 < N → 0 < m → c*N ≤ (m:ℝ) →
  0 < C → 0 < H → 0 < q → 4*C^2*H*q ≤ 1 → 0 < c → 0 < L →
  (∀ j, Integrable (X j) μ ∧ Integrable (Y j) μ ∧ Integrable (Z j) μ ∧
    Integrable (fun w => (X j w)^2) μ ∧ Integrable (fun w => tooLarge C (X j w)) μ ∧
    Integrable (bad j) μ) →
  (∀ j w, 0 ≤ X j w ∧ 0 ≤ Y j w ∧ (Z j w)^2 ≤ X j w * Y j w) →
  (∀ j, (∫ w, Z j w ∂μ) = 1 ∧ (∫ w, Y j w ∂μ) ≤ C ∧
    (∫ w, (X j w)^2 ∂μ) ≤ H ∧ (∫ w, bad j w ∂μ) ≤ q/4) →
  (∀ j w, 0 ≤ bad j w ∧ (bad j w < 1 →
    L * X j w * N ≤ (∑ i, (fit w j i - truth w (ι j) i)^2) ∧
    (∑ i, (fit w j i - est w (ι j) i)^2) ≤ (∑ i, (truth w (ι j) i - est w (ι j) i)^2))) →
  Integrable (fun w => failAt (c*L*q/(32*C)) (matrixMSE (truth w) (est w))) μ →
  q/2 ≤ ∫ w, failAt (c*L*q/(32*C)) (matrixMSE (truth w) (est w)) ∂μ

theorem matrix_output : matrixOutputTarget := by
  intro Ω _ μ _ N m ι C H q c L X Y Z bad truth est fit hN hm hcN hC hH hq hCHq hc hL
    hint hpos hmom hfit hF
  have hN' : (0 : ℝ) < (N : ℝ) := by exact_mod_cast hN
  obtain ⟨e, he⟩ : ∃ e : Fin m → Ω → ℝ, ∀ j w,
      e j w = (∑ i, (truth w (ι j) i - est w (ι j) i)^2) / (N : ℝ) := ⟨_, fun _ _ => rfl⟩
  have hecond : ∀ j w, 0 ≤ e j w ∧ 0 ≤ bad j w ∧ (bad j w < 1 → L * X j w ≤ 4 * e j w) := by
    intro j w
    refine ⟨?_, (hfit j w).1, fun hb => ?_⟩
    · rw [he]
      exact div_nonneg (sum_nonneg fun _ _ => sq_nonneg _) hN'.le
    · have h := (hfit j w).2 hb
      refine regression_transfer L (X j w) (e j w) (truth w (ι j)) (fit w j) (est w (ι j))
        hN h.1 h.2 ?_
      rw [he]
      exact (mul_div_cancel₀ _ hN'.ne').symm
  have hR : ∀ w, c * (∑ j, e j w) ≤ (m : ℝ) * matrixMSE (truth w) (est w) := by
    intro w
    obtain ⟨S, hS⟩ : ∃ S : Fin N → ℝ, ∀ k, S k = ∑ i, (truth w k i - est w k i)^2 :=
      ⟨_, fun _ => rfl⟩
    have hS0 : ∀ k, 0 ≤ S k := fun k => by
      rw [hS]
      exact sum_nonneg fun _ _ => sq_nonneg _
    have hsel : ∑ j : Fin m, S (ι j) ≤ ∑ k, S k := by
      rw [← sum_map univ ι S]
      exact sum_le_sum_of_subset_of_nonneg (subset_univ _) fun k _ _ => hS0 k
    have hM : matrixMSE (truth w) (est w) = (∑ k, S k) / (N : ℝ)^2 := by
      simp only [matrixMSE, hS]
    have hE : ∑ j, e j w = (∑ j : Fin m, S (ι j)) / (N : ℝ) := by
      simp only [he, hS, sum_div]
    have h1 : c * ((∑ j : Fin m, S (ι j)) / (N : ℝ)) =
        (c * N * ∑ j : Fin m, S (ι j)) / (N : ℝ)^2 := by
      field_simp
    rw [hM, hE, h1, ← mul_div_assoc]
    exact div_le_div_of_nonneg_right
      (mul_le_mul hcN hsel (sum_nonneg fun j _ => hS0 _) (Nat.cast_nonneg _)) (sq_nonneg _)
  exact matrix_risk μ C H q c L X Y Z e bad (fun w => matrixMSE (truth w) (est w))
    hm hC hH hq hCHq hc hL hint hpos hmom hecond hR hF

end MinorityClean
