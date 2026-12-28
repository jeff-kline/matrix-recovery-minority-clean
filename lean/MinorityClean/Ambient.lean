-- SPDX-License-Identifier: GPL-3.0-only
module

public import MinorityClean.Assembly

/-! From tests in the coordinates of a subspace to the ambient tensors. -/

@[expose] public noncomputable section

namespace MinorityClean

open Finset

/-- Coordinate `(w, v)` of the tensor power of the frame `V`. -/
def basisWord {N d a : ℕ} (V : Fin N → Fin d → ℝ)
    (w : Fin a → Fin N) (v : Fin a → Fin d) : ℝ :=
  ∏ h, V (w h) (v h)

/-- Coordinates of `t` in the frame `V`. -/
def coord {N d : ℕ} (V : Fin N → Fin d → ℝ) (t : Fin N → ℝ) (k : Fin d) : ℝ :=
  ∑ i, V i k * t i

/-- Derivative of the word product at `t` along the `k`-th column of `V`. -/
def directional {N d a : ℕ} (V : Fin N → Fin d → ℝ)
    (w : Fin a → Fin N) (t : Fin N → ℝ) (k : Fin d) : ℝ :=
  ∑ b, V (w b) k * ∏ c ∈ univ.erase b, t (w c)

/-- The tensor test at the input `V k`. -/
def ambientTest {N d : ℕ} (z t : Fin N → Fin N → ℝ) (V : Fin N → Fin d → ℝ) (i : Fin N)
    (l a : ℕ) (k : Fin d) (w : Fin a → Fin N) : ℂ :=
  (∑ j, phase (l*z i j) * ((coord V (t j) k : ℂ) * (wordProd w (t j) : ℂ)
    - (directional V w (t j) k : ℂ))) / (N:ℂ)

/-- Projected tests are images of ambient tests, with no larger norm. -/
def ambientProjectionTarget : Prop :=
  ∀ {N d : ℕ} (V : Fin N → Fin d → ℝ), IsOrthonormalCols V →
  ∀ (z t : Fin N → Fin N → ℝ) (i : Fin N) (l a : ℕ) (k : Fin d),
  (∀ v : Fin a → Fin d,
    (∑ w : Fin a → Fin N, (basisWord V w v : ℂ) * ambientTest z t V i l a k w)
      = rawTest z (fun j => coord V (t j)) i l a k v) ∧
  (∑ v : Fin a → Fin d, ‖rawTest z (fun j => coord V (t j)) i l a k v‖^2) ≤
    ∑ w : Fin a → Fin N, ‖ambientTest z t V i l a k w‖^2

lemma bessel_fintype_real {ι κ : Type*} [Fintype ι] [Fintype κ] [DecidableEq κ]
    (F : ι → κ → ℝ) (hF : ∀ a b, ∑ i, F i a * F i b = if a = b then 1 else 0) (y : ι → ℝ) :
    ∑ a, (∑ i, F i a * y i)^2 ≤ ∑ i, (y i)^2 := by
  obtain ⟨e, -⟩ : ∃ e : ι ≃ Fin (Fintype.card ι), True := ⟨Fintype.equivFin ι, trivial⟩
  obtain ⟨f, -⟩ : ∃ f : κ ≃ Fin (Fintype.card κ), True := ⟨Fintype.equivFin κ, trivial⟩
  have hF' : IsOrthonormalCols (fun i a => F (e.symm i) (f.symm a)) := by
    intro a b
    rw [Equiv.sum_comp e.symm (fun i => F i (f.symm a) * F i (f.symm b)), hF]
    simp only [f.symm.injective.eq_iff]
  have h := bessel _ hF' (fun i => y (e.symm i))
  have h1 : ∀ a, ∑ j, F (e.symm j) a * y (e.symm j) = ∑ i, F i a * y i :=
    fun a => Equiv.sum_comp e.symm (fun i => F i a * y i)
  simp only [h1] at h
  rw [Equiv.sum_comp f.symm (fun a => (∑ i, F i a * y i)^2),
    Equiv.sum_comp e.symm (fun i => (y i)^2)] at h
  exact h

lemma bessel_fintype {ι κ : Type*} [Fintype ι] [Fintype κ] [DecidableEq κ]
    (F : ι → κ → ℝ) (hF : ∀ a b, ∑ i, F i a * F i b = if a = b then 1 else 0) (y : ι → ℂ) :
    ∑ a, ‖∑ i, (F i a : ℂ) * y i‖^2 ≤ ∑ i, ‖y i‖^2 := by
  have hn : ∀ z : ℂ, ‖z‖^2 = z.re^2 + z.im^2 := fun z => by
    rw [Complex.sq_norm, Complex.normSq_apply, pow_two, pow_two]
  have hre : ∀ a, (∑ i, (F i a : ℂ) * y i).re = ∑ i, F i a * (y i).re := fun a => by
    rw [Complex.re_sum]
    exact sum_congr rfl fun i _ => Complex.re_ofReal_mul _ _
  have him : ∀ a, (∑ i, (F i a : ℂ) * y i).im = ∑ i, F i a * (y i).im := fun a => by
    rw [Complex.im_sum]
    exact sum_congr rfl fun i _ => Complex.im_ofReal_mul _ _
  simp only [hn, hre, him, sum_add_distrib]
  exact add_le_add (bessel_fintype_real F hF fun i => (y i).re)
    (bessel_fintype_real F hF fun i => (y i).im)

lemma basisWord_orthonormal {N d a : ℕ} (V : Fin N → Fin d → ℝ) (hV : IsOrthonormalCols V)
    (v v' : Fin a → Fin d) :
    ∑ w : Fin a → Fin N, basisWord V w v * basisWord V w v' = if v = v' then 1 else 0 := by
  unfold basisWord
  simp only [← prod_mul_distrib]
  rw [← Fintype.prod_sum (fun (h : Fin a) (i : Fin N) => V i (v h) * V i (v' h))]
  simp only [hV _ _]
  split_ifs with h
  · subst h
    simp
  · obtain ⟨h0, hne⟩ := Function.ne_iff.mp h
    exact prod_eq_zero (mem_univ h0) (by simp [hne])

lemma sum_basisWord_wordProd {N d a : ℕ} (V : Fin N → Fin d → ℝ) (t : Fin N → ℝ)
    (v : Fin a → Fin d) :
    ∑ w : Fin a → Fin N, basisWord V w v * wordProd w t = wordProd v (coord V t) := by
  unfold basisWord wordProd coord
  simp only [← prod_mul_distrib]
  rw [← Fintype.prod_sum (fun (h : Fin a) (i : Fin N) => V i (v h) * t i)]

lemma sum_basisWord_directional {N d a : ℕ} (V : Fin N → Fin d → ℝ)
    (hV : IsOrthonormalCols V) (t : Fin N → ℝ) (v : Fin a → Fin d) (k : Fin d) :
    ∑ w : Fin a → Fin N, basisWord V w v * directional V w t k
      = wordDeriv v (coord V t) k := by
  unfold directional wordDeriv
  simp only [mul_sum]
  rw [sum_comm]
  refine sum_congr rfl fun b _ => ?_
  obtain ⟨f, hf⟩ : ∃ f : Fin a → Fin N → ℝ, f = fun h i =>
      V i (v h) * (if h = b then V i k else t i) := ⟨_, rfl⟩
  have h1 : ∀ w : Fin a → Fin N,
      basisWord V w v * (V (w b) k * ∏ c ∈ univ.erase b, t (w c)) = ∏ h, f h (w h) := by
    intro w
    unfold basisWord
    rw [← mul_prod_erase univ (fun h => V (w h) (v h)) (mem_univ b),
      ← mul_prod_erase univ (fun h => f h (w h)) (mem_univ b)]
    have e : ∏ c ∈ univ.erase b, f c (w c)
        = (∏ c ∈ univ.erase b, V (w c) (v c)) * ∏ c ∈ univ.erase b, t (w c) := by
      rw [← prod_mul_distrib]
      refine prod_congr rfl fun c hc => ?_
      rw [hf]
      simp [ne_of_mem_erase hc]
    have e' : f b (w b) = V (w b) (v b) * V (w b) k := by
      rw [hf]
      simp
    rw [e, e']
    ring
  have h2 : ∑ i, f b i = if v b = k then 1 else 0 := by
    rw [hf]
    simp only [↓reduceIte]
    exact hV _ _
  have h3 : ∀ c ∈ univ.erase b, ∑ i, f c i = coord V t (v c) := by
    intro c hc
    unfold coord
    refine sum_congr rfl fun i _ => ?_
    rw [hf]
    simp [ne_of_mem_erase hc]
  rw [sum_congr rfl fun w _ => h1 w, ← Fintype.prod_sum f,
    ← mul_prod_erase univ (fun h => ∑ i, f h i) (mem_univ b), h2, prod_congr rfl h3]

theorem ambient_projection : ambientProjectionTarget := by
  intro N d V hV z t i l a k
  have first : ∀ v : Fin a → Fin d,
      (∑ w : Fin a → Fin N, (basisWord V w v : ℂ) * ambientTest z t V i l a k w)
        = rawTest z (fun j => coord V (t j)) i l a k v := by
    intro v
    have hc : ∀ j, ∑ w : Fin a → Fin N, (basisWord V w v : ℂ)
          * ((coord V (t j) k : ℂ) * (wordProd w (t j) : ℂ) - (directional V w (t j) k : ℂ))
        = (coord V (t j) k : ℂ) * (wordProd v (coord V (t j)) : ℂ)
          - (wordDeriv v (coord V (t j)) k : ℂ) := by
      intro j
      have hreal : ∑ w : Fin a → Fin N, basisWord V w v
            * (coord V (t j) k * wordProd w (t j) - directional V w (t j) k)
          = coord V (t j) k * wordProd v (coord V (t j)) - wordDeriv v (coord V (t j)) k := by
        have e : ∀ w : Fin a → Fin N, basisWord V w v
              * (coord V (t j) k * wordProd w (t j) - directional V w (t j) k)
            = coord V (t j) k * (basisWord V w v * wordProd w (t j))
              - basisWord V w v * directional V w (t j) k := fun w => by ring
        rw [sum_congr rfl fun w _ => e w, sum_sub_distrib, ← mul_sum, sum_basisWord_wordProd,
          sum_basisWord_directional V hV]
      have h := congrArg (fun r : ℝ => (r : ℂ)) hreal
      push_cast at h
      exact h
    unfold ambientTest rawTest
    calc
      _ = (∑ w : Fin a → Fin N, ∑ j, (basisWord V w v : ℂ) * (phase (l * z i j)
            * ((coord V (t j) k : ℂ) * (wordProd w (t j) : ℂ)
              - (directional V w (t j) k : ℂ)))) / (N : ℂ) := by
          rw [sum_div]
          refine sum_congr rfl fun w _ => ?_
          rw [← mul_sum, mul_div_assoc]
      _ = _ := by
          rw [sum_comm]
          congr 1
          refine sum_congr rfl fun j _ => ?_
          rw [← hc j, mul_sum]
          exact sum_congr rfl fun w _ => by ring
  refine ⟨first, ?_⟩
  rw [sum_congr rfl fun v _ => by rw [← first v]]
  exact bessel_fintype (fun (w : Fin a → Fin N) (v : Fin a → Fin d) => basisWord V w v)
    (basisWord_orthonormal V hV) _

/-- Squared norm of the `k`-th basis column of the ambient tensor stack over all scales. -/
def ambientColumn {N d : ℕ} (L m T : ℕ) (t0 : ℝ) (R t : Fin N → Fin N → ℝ)
    (V : Fin N → Fin d → ℝ) (k : Fin d) : ℝ :=
  ∑ i, ∑ n ∈ range (T+1), ∑ l ∈ range (L+1), ∑ a ∈ range m,
    ∑ w : Fin a → Fin N, ‖ambientTest (fun i j => R i j / (t0 * 2^n)) t V i l a k w‖^2

/-- Surplus detection stated with the ambient tensor column. -/
def assembledSurplusAmbient : Prop :=
  ∀ (p : ℝ), 0 < p →
  ∃ (L m : ℕ) (κ : ℝ), 0 < L ∧ 0 < m ∧ Even m ∧ 0 < κ ∧
  ∀ (N r d T : ℕ) (K2 D α t0 : ℝ) (X : Fin N → Fin r → ℝ) (V : Fin N → Fin d → ℝ)
    (t R E : Fin N → Fin N → ℝ) (C : Fin N → Finset (Fin N)),
  0 < N → 0 < r → r + 1 ≤ d → (d:ℝ) ≤ D*r →
  0 < K2 → K2 ≤ (r:ℝ)^2 → 0 < D → α^2 * r = (N : ℝ) →
  IsOrthonormalCols X → IsOrthonormalCols V →
  (∀ i, 2 * α^2 * (∑ k, (V i k)^2 + ∑ a, (X i a)^2) ≤ K2) →
  (∀ i, p * N ≤ ((C i).card : ℝ)) → (∀ i, ∀ j ∈ C i, E i j = 0) →
  4 * K2 * (r:ℝ)^5 * (∑ i, ∑ j,
    (R i j + ∑ k, frameWitness X V α i k * coord V (t j) k - E i j)^2) ≤ (N:ℝ)^2 →
  1024 * (L:ℝ)^2 ≤ p^2 * (r:ℝ)^3 →
  0 < t0 → 16 * (r:ℝ) * t0^2 = 1 → (r:ℝ) < t0 * 2^T →
  ∃ k : Fin d, κ^2 * N ≤ 2 * K2 * D * (r:ℝ)^2 * ambientColumn L m T t0 R t V k

theorem assembled_surplus_ambient : assembledSurplusAmbient := by
  intro p hp
  obtain ⟨L, m, κ, hL, hm, heven, hκ, h⟩ := assembled_surplus p hp
  refine ⟨L, m, κ, hL, hm, heven, hκ, ?_⟩
  intro N r d T K2 D α t0 X V t R E C hN hr hrd hd hK hK2r hD hα hX hV hlev hC hE hΔ hLr
    ht0 ht0r hT
  obtain ⟨k, hk⟩ := h N r d T K2 D α t0 X V (fun j => coord V (t j)) R E C hN hr hrd hd hK
    hK2r hD hα hX hV hlev hC hE hΔ hLr ht0 ht0r hT
  refine ⟨k, hk.trans (mul_le_mul_of_nonneg_left ?_
    (mul_nonneg (mul_nonneg (mul_nonneg zero_le_two hK.le) hD.le) (sq_nonneg _)))⟩
  unfold rawColumn ambientColumn
  exact sum_le_sum fun i _ => sum_le_sum fun n _ => sum_le_sum fun l _ =>
    sum_le_sum fun a _ =>
      (ambient_projection V hV (fun i j => R i j / (t0 * 2^n)) t i l a k).2

end MinorityClean
