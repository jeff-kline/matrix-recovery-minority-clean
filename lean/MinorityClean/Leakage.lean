-- SPDX-License-Identifier: GPL-3.0-only
module

public import MinorityClean.Frames
public import MinorityClean.Ambient
public import MinorityClean.Assembly

/-! Signal retention and initialization (Section 4.1 of the paper). -/

@[expose] public noncomputable section

open Finset
namespace MinorityClean

def projectRow {N r : ℕ} (X : Fin N → Fin r → ℝ) (y : Fin N → ℝ) (i : Fin N) : ℝ :=
  ∑ a, X i a * coord X y a

def leak {N r d : ℕ} (X : Fin N → Fin r → ℝ) (V : Fin N → Fin d → ℝ) : ℝ :=
  ∑ a, ∑ i, (X i a - projectRow V (fun j => X j a) i)^2

def leakRankTarget : Prop :=
  ∀ {N r d : ℕ} (X : Fin N → Fin r → ℝ) (V : Fin N → Fin d → ℝ),
  IsOrthonormalCols X → IsOrthonormalCols V →
  leak X V + (d:ℝ) = leak V X + (r:ℝ) ∧
  (leak X V < 1 → r ≤ d) ∧
  (d = r → leak V X = leak X V)

def projectLossTarget : Prop :=
  ∀ {N r d : ℕ} (X : Fin N → Fin r → ℝ) (V : Fin N → Fin d → ℝ)
    (z : Fin N → ℝ), IsOrthonormalCols X → IsOrthonormalCols V →
  (∑ i, (projectRow X z i - projectRow X (projectRow V z) i)^2) ≤
    leak X V * ∑ i, (z i)^2

def correctedResidualTarget : Prop :=
  ∀ {N r d : ℕ} (X : Fin N → Fin r → ℝ) (V : Fin N → Fin d → ℝ)
    (t M E w : Fin N → ℝ) (α : ℝ),
  IsOrthonormalCols X → IsOrthonormalCols V →
  (∀ i, α*t i = M i + E i + w i) →
  (∑ i, (α*t i - α*projectRow V t i +
    ∑ k, frameWitness X V α i k * coord V t k - E i)^2) ≤
  3 * ((∑ i, (w i)^2) + (∑ i, (α*projectRow X t i - M i)^2)
         + α^2 * leak X V * ∑ i, (t i)^2)

def initializationTarget : Prop :=
  ∀ {N r d : ℕ} (X : Fin N → Fin r → ℝ) (V : Fin N → Fin d → ℝ)
    (z M : Fin N → ℝ), IsOrthonormalCols X → IsOrthonormalCols V → d = r →
  (∑ i, (projectRow V z i - M i)^2) ≤
  2 * (∑ i, (projectRow X z i - M i)^2) + 4 * leak X V * ∑ i, (z i)^2

lemma leak_eq {N r d : ℕ} (X : Fin N → Fin r → ℝ) (V : Fin N → Fin d → ℝ)
    (hX : IsOrthonormalCols X) (hV : IsOrthonormalCols V) :
    leak X V = (r : ℝ) - ∑ a, ∑ k, (∑ j, V j k * X j a)^2 := by
  have h : ∀ a, ∑ i, (X i a - projectRow V (fun j => X j a) i)^2 =
      1 - ∑ k, (∑ j, V j k * X j a)^2 := by
    intro a
    have h1 : ∑ i, (X i a)^2 = 1 := by simpa [sq] using hX a a
    refine (projection_identity V hV (fun j => X j a)).trans ?_
    exact congrArg (fun t => t - ∑ k, (∑ j, V j k * X j a)^2) h1
  unfold leak
  simp only [h]
  rw [sum_sub_distrib]
  simp

lemma sum_mul_projectRow {N d : ℕ} (V : Fin N → Fin d → ℝ) (y z : Fin N → ℝ) :
    ∑ i, y i * projectRow V z i = ∑ k, coord V y k * coord V z k := by
  calc ∑ i, y i * projectRow V z i
      = ∑ i, ∑ k, (V i k * y i) * coord V z k := by
        unfold projectRow
        refine sum_congr rfl fun i _ => ?_
        rw [mul_sum]
        exact sum_congr rfl fun k _ => by ring
    _ = ∑ k, ∑ i, (V i k * y i) * coord V z k := sum_comm
    _ = ∑ k, coord V y k * coord V z k := by
        refine sum_congr rfl fun k _ => ?_
        rw [← sum_mul]
        rfl

lemma projectRow_eq_kernel {N d : ℕ} (V : Fin N → Fin d → ℝ) (y : Fin N → ℝ) (i : Fin N) :
    projectRow V y i = ∑ j, (∑ k, V i k * V j k) * y j := by
  unfold projectRow coord
  simp only [mul_sum, sum_mul]
  rw [sum_comm]
  exact sum_congr rfl fun j _ => sum_congr rfl fun k _ => by ring

lemma sum_kernel_sq {N d : ℕ} (V : Fin N → Fin d → ℝ) (hV : IsOrthonormalCols V) :
    ∑ i, ∑ j, (∑ k, V i k * V j k)^2 = (d : ℝ) := by
  rw [sum_comm]
  have h : ∀ j, ∑ i, (∑ k, V i k * V j k)^2 = ∑ k, (V j k)^2 :=
    fun j => frame_norm V hV (fun k => V j k)
  simp only [h]
  rw [sum_comm]
  have h1 : ∀ k, ∑ j, (V j k)^2 = 1 := fun k => by simpa [sq] using hV k k
  simp [h1]

theorem leak_rank : leakRankTarget := by
  intro N r d X V hX hV
  have e1 := leak_eq X V hX hV
  have e2 := leak_eq V X hV hX
  have hs : ∑ k, ∑ a, (∑ j, X j a * V j k)^2 = ∑ a, ∑ k, (∑ j, V j k * X j a)^2 := by
    rw [sum_comm]
    refine sum_congr rfl fun a _ => sum_congr rfl fun k _ => ?_
    congr 1
    exact sum_congr rfl fun j _ => mul_comm _ _
  rw [hs] at e2
  have first : leak X V + (d:ℝ) = leak V X + (r:ℝ) := by linarith
  have h0 : 0 ≤ leak V X := sum_nonneg fun _ _ => sum_nonneg fun _ _ => sq_nonneg _
  refine ⟨first, fun h => ?_, fun h => ?_⟩
  · have h1 : (r : ℝ) < (d : ℝ) + 1 := by linarith
    have h2 : r < d + 1 := by exact_mod_cast h1
    omega
  · have hd : (d : ℝ) = (r : ℝ) := by rw [h]
    linarith

theorem project_loss : projectLossTarget := by
  intro N r d X V z hX _
  obtain ⟨c, hc⟩ : ∃ c : Fin r → ℝ, ∀ a, c a = coord X z a - coord X (projectRow V z) a :=
    ⟨_, fun _ => rfl⟩
  have h1 : ∀ i, projectRow X z i - projectRow X (projectRow V z) i = ∑ a, X i a * c a := by
    intro i
    simp only [hc, mul_sub, sum_sub_distrib]
    rfl
  have h2 : ∀ a, c a = ∑ i, (X i a - projectRow V (fun j => X j a) i) * z i := by
    intro a
    have hadj : ∑ i, X i a * projectRow V z i =
        ∑ i, projectRow V (fun j => X j a) i * z i := by
      rw [sum_mul_projectRow V (fun j => X j a) z]
      have h := sum_mul_projectRow V z (fun j => X j a)
      simp only [mul_comm (z _)] at h
      rw [h]
      exact sum_congr rfl fun k _ => mul_comm _ _
    rw [hc]
    simp only [sub_mul, sum_sub_distrib]
    rw [← hadj]
    rfl
  simp only [h1]
  rw [frame_norm X hX c]
  unfold leak
  rw [sum_mul]
  refine sum_le_sum fun a _ => ?_
  rw [h2 a]
  exact sum_mul_sq_le_sq_mul_sq univ _ _

theorem corrected_residual : correctedResidualTarget := by
  intro N r d X V t M E w α hX hV ht
  have hco : ∀ (c : Fin d → ℝ) (a : Fin r), ∑ i, X i a * (∑ k, V i k * c k) =
      ∑ k, (∑ j, X j a * V j k) * c k := by
    intro c a
    simp only [mul_sum, sum_mul]
    rw [sum_comm]
    exact sum_congr rfl fun k _ => sum_congr rfl fun j _ => by ring
  have hk : ∀ i, ∑ k, frameWitness X V α i k * coord V t k =
      α * (projectRow V t i - projectRow X (projectRow V t) i) := by
    intro i
    have h : projectRow X (projectRow V t) i =
        ∑ k, (∑ a, X i a * (∑ j, X j a * V j k)) * coord V t k := by
      have h' : ∀ a, coord X (projectRow V t) a =
          ∑ k, (∑ j, X j a * V j k) * coord V t k := fun a => hco (coord V t) a
      unfold projectRow at h' ⊢
      simp only [h', mul_sum, sum_mul]
      rw [sum_comm]
      exact sum_congr rfl fun k _ => sum_congr rfl fun a _ =>
        sum_congr rfl fun j _ => by ring
    rw [h]
    unfold projectRow frameWitness
    rw [← sum_sub_distrib, mul_sum]
    exact sum_congr rfl fun k _ => by ring
  have hpt : ∀ i, (α*t i - α*projectRow V t i +
        ∑ k, frameWitness X V α i k * coord V t k - E i)^2 ≤
      3 * ((w i)^2 + (α*projectRow X t i - M i)^2 +
        α^2 * (projectRow X t i - projectRow X (projectRow V t) i)^2) := by
    intro i
    have e : α*t i - α*projectRow V t i + ∑ k, frameWitness X V α i k * coord V t k - E i =
        w i - (α*projectRow X t i - M i) +
          α * (projectRow X t i - projectRow X (projectRow V t) i) := by
      rw [hk i]
      linear_combination ht i
    rw [e]
    nlinarith [sq_nonneg (w i + (α*projectRow X t i - M i)),
      sq_nonneg (w i - α * (projectRow X t i - projectRow X (projectRow V t) i)),
      sq_nonneg ((α*projectRow X t i - M i) +
        α * (projectRow X t i - projectRow X (projectRow V t) i))]
  refine (sum_le_sum fun i _ => hpt i).trans ?_
  rw [← mul_sum, sum_add_distrib, sum_add_distrib, ← mul_sum]
  have h := mul_le_mul_of_nonneg_left (project_loss X V t hX hV) (sq_nonneg α)
  linarith

theorem initialization : initializationTarget := by
  intro N r d X V z M hX hV hdr
  have e1 := leak_eq X V hX hV
  have hcross : ∑ i, ∑ j, (∑ k, V i k * V j k) * (∑ a, X i a * X j a) =
      ∑ a, ∑ k, (∑ j, V j k * X j a)^2 := by
    calc ∑ i, ∑ j, (∑ k, V i k * V j k) * (∑ a, X i a * X j a)
        = ∑ i, ∑ a, ∑ j, X i a * ((∑ k, V i k * V j k) * X j a) := by
          refine sum_congr rfl fun i _ => ?_
          rw [sum_comm]
          refine sum_congr rfl fun j _ => ?_
          rw [mul_sum]
          exact sum_congr rfl fun a _ => by ring
      _ = ∑ a, ∑ i, ∑ j, X i a * ((∑ k, V i k * V j k) * X j a) := sum_comm
      _ = ∑ a, ∑ k, (∑ j, V j k * X j a)^2 := by
          refine sum_congr rfl fun a _ => ?_
          simp only [← mul_sum _ _ (X _ a), ← projectRow_eq_kernel V (fun j => X j a)]
          rw [sum_mul_projectRow V (fun j => X j a) (fun j => X j a)]
          exact sum_congr rfl fun k _ => (sq _).symm
  have hfrob : ∑ i, ∑ j, ((∑ k, V i k * V j k) - (∑ a, X i a * X j a))^2 = 2 * leak X V := by
    have e : ∑ i, ∑ j, ((∑ k, V i k * V j k) - (∑ a, X i a * X j a))^2 =
        ∑ i, ∑ j, (∑ k, V i k * V j k)^2 -
        2 * (∑ i, ∑ j, (∑ k, V i k * V j k) * (∑ a, X i a * X j a)) +
        ∑ i, ∑ j, (∑ a, X i a * X j a)^2 := by
      simp only [mul_sum _ _ (2 : ℝ), ← sum_sub_distrib, ← sum_add_distrib]
      exact sum_congr rfl fun i _ => sum_congr rfl fun j _ => by ring
    have hd : (d : ℝ) = (r : ℝ) := by rw [hdr]
    rw [e, hcross, sum_kernel_sq V hV, sum_kernel_sq X hX, e1, hd]
    ring
  have hdiff : ∑ i, (projectRow V z i - projectRow X z i)^2 ≤
      2 * leak X V * ∑ i, (z i)^2 := by
    rw [← hfrob, sum_mul]
    refine sum_le_sum fun i _ => ?_
    have e : projectRow V z i - projectRow X z i =
        ∑ j, ((∑ k, V i k * V j k) - (∑ a, X i a * X j a)) * z j := by
      rw [projectRow_eq_kernel, projectRow_eq_kernel, ← sum_sub_distrib]
      exact sum_congr rfl fun j _ => by ring
    rw [e]
    exact sum_mul_sq_le_sq_mul_sq univ _ _
  have hpt : ∀ i, (projectRow V z i - M i)^2 ≤
      2 * (projectRow X z i - M i)^2 + 2 * (projectRow V z i - projectRow X z i)^2 := by
    intro i
    nlinarith [sq_nonneg ((projectRow X z i - M i) - (projectRow V z i - projectRow X z i))]
  refine (sum_le_sum fun i _ => hpt i).trans ?_
  rw [sum_add_distrib, ← mul_sum, ← mul_sum]
  linarith

end MinorityClean
