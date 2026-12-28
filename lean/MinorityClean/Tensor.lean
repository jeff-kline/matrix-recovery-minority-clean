-- SPDX-License-Identifier: GPL-3.0-only
module

public import MinorityClean.Columns

/-! The full output tensor in coordinates, contracted along row directions. -/

@[expose] public noncomputable section

namespace MinorityClean

open Finset

/-- Coordinate `w` of the tensor power of `t`. -/
def wordProd {a d : ℕ} (w : Fin a → Fin d) (t : Fin d → ℝ) : ℝ := ∏ b, t (w b)

/-- Derivative of `wordProd w` at `t` in the `k`-th coordinate direction. -/
def wordDeriv {a d : ℕ} (w : Fin a → Fin d) (t : Fin d → ℝ) (k : Fin d) : ℝ :=
  ∑ b, (if w b = k then 1 else 0) * ∏ c ∈ Finset.univ.erase b, t (w c)

theorem word_prod_sum {a d : ℕ} (u t : Fin d → ℝ) :
    ∑ w : Fin a → Fin d, wordProd w u * wordProd w t = (∑ k, u k * t k)^a := by
  unfold wordProd
  simp only [← prod_mul_distrib]
  rw [← Fintype.prod_sum (fun (_ : Fin a) (h : Fin d) => u h * t h), prod_const, card_univ,
    Fintype.card_fin]

theorem word_deriv_sum {a d : ℕ} (u t : Fin d → ℝ) (k : Fin d) :
    ∑ w : Fin a → Fin d, wordProd w u * wordDeriv w t k
      = (a : ℝ) * u k * (∑ h, u h * t h)^(a-1) := by
  have hb : ∀ b : Fin a, ∑ w : Fin a → Fin d, wordProd w u
        * ((if w b = k then 1 else 0) * ∏ c ∈ univ.erase b, t (w c))
      = u k * (∑ h, u h * t h)^(a-1) := by
    intro b
    obtain ⟨f, hf⟩ : ∃ f : Fin a → Fin d → ℝ, f = fun c h =>
        u h * (if c = b then (if h = k then 1 else 0) else t h) := ⟨_, rfl⟩
    have h1 : ∀ w : Fin a → Fin d, wordProd w u
          * ((if w b = k then 1 else 0) * ∏ c ∈ univ.erase b, t (w c))
        = ∏ c, f c (w c) := by
      intro w
      unfold wordProd
      rw [← mul_prod_erase univ (fun c => u (w c)) (mem_univ b),
        ← mul_prod_erase univ (fun c => f c (w c)) (mem_univ b)]
      have e : ∏ c ∈ univ.erase b, f c (w c)
          = (∏ c ∈ univ.erase b, u (w c)) * ∏ c ∈ univ.erase b, t (w c) := by
        rw [← prod_mul_distrib]
        refine prod_congr rfl fun c hc => ?_
        rw [hf]
        simp [ne_of_mem_erase hc]
      have e' : f b (w b) = u (w b) * (if w b = k then 1 else 0) := by
        rw [hf]
        simp
      rw [e, e']
      ring
    have h2 : ∑ h, f b h = u k := by
      rw [hf]
      simp
    have h3 : ∀ c ∈ univ.erase b, ∑ h, f c h = ∑ h, u h * t h := by
      intro c hc
      refine sum_congr rfl fun h _ => ?_
      rw [hf]
      simp [ne_of_mem_erase hc]
    rw [sum_congr rfl fun w _ => h1 w, ← Fintype.prod_sum f,
      ← mul_prod_erase univ (fun c => ∑ h, f c h) (mem_univ b), h2, prod_congr rfl h3,
      prod_const, card_erase_of_mem (mem_univ b), card_univ, Fintype.card_fin]
  unfold wordDeriv
  simp only [mul_sum]
  rw [sum_comm]
  simp only [← mul_sum univ _ (wordProd _ u)]
  rw [sum_congr rfl fun b _ => hb b, sum_const, card_univ, Fintype.card_fin, nsmul_eq_mul,
    mul_assoc]

/-- Row `i` of the test applied to the `k`-th basis vector, output coordinate `w`. -/
def rawTest {N d : ℕ} (z : Fin N → Fin N → ℝ) (x : Fin N → Fin d → ℝ) (i : Fin N) (l a : ℕ)
    (k : Fin d) (w : Fin a → Fin d) : ℂ :=
  (∑ j, phase (l * z i j) * ((x j k : ℂ) * (wordProd w (x j) : ℂ)
    - (wordDeriv w (x j) k : ℂ))) / (N : ℂ)

theorem raw_contraction {N d : ℕ} (z : Fin N → Fin N → ℝ) (u x : Fin N → Fin d → ℝ) (i : Fin N)
    (l a : ℕ) (k : Fin d) :
    ∑ w : Fin a → Fin d, (wordProd w (u i) : ℂ) * rawTest z x i l a k w
      = colTest z u x i l a k := by
  have hc : ∀ j, ∑ w : Fin a → Fin d, (wordProd w (u i) : ℂ)
        * ((x j k : ℂ) * (wordProd w (x j) : ℂ) - (wordDeriv w (x j) k : ℂ))
      = (x j k : ℂ) * (rowDir u x i j : ℂ)^a
        - (a : ℂ) * (u i k : ℂ) * (rowDir u x i j : ℂ)^(a-1) := by
    intro j
    have hreal : ∑ w : Fin a → Fin d, wordProd w (u i)
          * (x j k * wordProd w (x j) - wordDeriv w (x j) k)
        = x j k * (rowDir u x i j)^a - (a : ℝ) * u i k * (rowDir u x i j)^(a-1) := by
      have e : ∀ w : Fin a → Fin d,
          wordProd w (u i) * (x j k * wordProd w (x j) - wordDeriv w (x j) k)
            = x j k * (wordProd w (u i) * wordProd w (x j))
              - wordProd w (u i) * wordDeriv w (x j) k := fun w => by ring
      rw [sum_congr rfl fun w _ => e w, sum_sub_distrib, ← mul_sum, word_prod_sum,
        word_deriv_sum]
      rfl
    have h := congrArg (fun r : ℝ => (r : ℂ)) hreal
    push_cast at h
    exact h
  unfold rawTest colTest
  calc
    _ = (∑ w : Fin a → Fin d, ∑ j, (wordProd w (u i) : ℂ) * (phase (l * z i j)
          * ((x j k : ℂ) * (wordProd w (x j) : ℂ) - (wordDeriv w (x j) k : ℂ)))) / (N : ℂ) := by
        rw [sum_div]
        refine sum_congr rfl fun w _ => ?_
        rw [← mul_sum, mul_div_assoc]
    _ = _ := by
        rw [sum_comm]
        congr 1
        refine sum_congr rfl fun j _ => ?_
        rw [← hc j, mul_sum]
        exact sum_congr rfl fun w _ => by ring

lemma norm_sq_sum_le_of_unit_fintype {ι : Type*} [Fintype ι] (u : ι → ℝ) (b : ι → ℂ)
    (hu : ∑ k, (u k)^2 = 1) :
    ‖∑ k, (u k : ℂ) * b k‖^2 ≤ ∑ k, ‖b k‖^2 := by
  have h1 : ‖∑ k, (u k : ℂ) * b k‖ ≤ ∑ k, |u k| * ‖b k‖ := by
    refine (norm_sum_le _ _).trans (le_of_eq (sum_congr rfl fun k _ => ?_))
    rw [norm_mul, Complex.norm_real, Real.norm_eq_abs]
  have h2 := sum_mul_sq_le_sq_mul_sq univ (fun k => |u k|) (fun k => ‖b k‖)
  simp only [sq_abs] at h2
  rw [hu, one_mul] at h2
  exact (pow_le_pow_left₀ (norm_nonneg _) h1 2).trans h2

theorem colTest_le_raw {N d : ℕ} (z : Fin N → Fin N → ℝ) (u x : Fin N → Fin d → ℝ) (i : Fin N)
    (l a : ℕ) (k : Fin d) (hu : ∑ k, (u i k)^2 = 1) :
    ‖colTest z u x i l a k‖^2 ≤ ∑ w : Fin a → Fin d, ‖rawTest z x i l a k w‖^2 := by
  rw [← raw_contraction]
  refine norm_sq_sum_le_of_unit_fintype (fun w => wordProd w (u i)) _ ?_
  have h := word_prod_sum (a := a) (u i) (u i)
  simp only [← pow_two] at h
  rw [h, hu, one_pow]

theorem surplus_detection_raw (N L m d : ℕ) (r K2 D κ op p : ℝ) (s2 v lam : Fin N → ℝ)
    (C : Fin N → Finset (Fin N)) (z : Fin N → Fin N → ℝ) (u x : Fin N → Fin d → ℝ)
    (hN : 0 < N) (hL : 0 < L) (hm : 0 < m) (heven : Even m) (hp : 0 < p) (hκ : 0 < κ)
    (hgrid : gridOK L p) (hbud : budget L m κ p)
    (hr : 0 < r) (hK : 0 < K2) (hD : 0 < D)
    (hs : ∀ i, s2 i ≤ K2) (hsum : (N : ℝ) ≤ r * ∑ i, s2 i)
    (hv : ∀ i, 0 ≤ v i) (hvsum : 4 * r * K2 * (∑ i, v i) ≤ N)
    (hlam : ∀ i, retained r s2 v i → 1 ≤ lam i ∧ lam i ≤ 2)
    (hatom : ∀ i, retained r s2 v i →
      atom (fun j => z i j + lam i * rowDir u x i j) (C i) L p)
    (hu : ∀ i, ∑ k, (u i k)^2 = 1)
    (hd : (d : ℝ) ≤ D * r)
    (hraw : ∀ k, ∑ i, ∑ l ∈ Finset.range (L+1), ∑ a ∈ Finset.range m,
        ∑ w : Fin a → Fin d, ‖rawTest z x i l a k w‖^2 ≤ (N : ℝ) * op^2) :
    κ^2 ≤ 2 * K2 * D * r^2 * op^2 := by
  refine surplus_detection_columns N L m d r K2 D κ op p s2 v lam C z u x
    hN hL hm heven hp hκ hgrid hbud hr hK hD hs hsum hv hvsum hlam hatom (fun i _ => hu i) hd ?_
  intro k
  refine (sum_le_sum fun i _ => ?_).trans (hraw k)
  unfold colEnergy
  exact sum_le_sum fun l _ => sum_le_sum fun a _ => colTest_le_raw z u x i l a k (hu i)

end MinorityClean
