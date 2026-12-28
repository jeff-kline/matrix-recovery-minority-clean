-- SPDX-License-Identifier: GPL-3.0-only
module

public import MinorityClean.Recursion
public import MinorityClean.Fourier
public import MinorityClean.Remainder

/-! Scalar detection: some scalar Stein test fails at some frequency. -/

@[expose] public noncomputable section

namespace MinorityClean

open Finset

lemma mu_nonneg : ∀ a, 0 ≤ mu a
  | 0 => by simp [mu]
  | 1 => by simp [mu]
  | a+2 => by
    rw [mu]
    exact mul_nonneg (Nat.cast_nonneg _) (mu_nonneg a)

lemma loss_nonneg : ∀ a, 0 ≤ loss a
  | 0 => by simp [loss]
  | 1 => by simp [loss]
  | a+2 => by
    rw [loss]
    exact add_nonneg zero_le_one (mul_nonneg (Nat.cast_nonneg _) (loss_nonneg a))

lemma mu_odd (j : ℕ) : mu (2*j+1) = 0 := by
  induction j with
  | zero => simp [mu]
  | succ n ih => rw [show 2*(n+1)+1 = (2*n+1)+2 by ring, mu, ih, mul_zero]

lemma mu_even_factorial (j : ℕ) :
    ((2*j).factorial : ℝ) = 2^j * (j.factorial : ℝ) * mu (2*j) := by
  induction j with
  | zero => simp [mu]
  | succ n ih =>
    have e1 : (2*n+2).factorial = (2*n+2) * ((2*n+1) * (2*n).factorial) := by
      rw [Nat.factorial_succ, Nat.factorial_succ]
    have e2 : mu (2*n+2) = ((2*n+1 : ℕ) : ℝ) * mu (2*n) := by rw [mu]
    rw [show 2*(n+1) = 2*n+2 by ring, e1, e2, Nat.factorial_succ n]
    push_cast
    rw [ih, pow_succ]
    ring

/-- Truncated Gaussian series built from the normal moments. -/
def hermiteSum (x : ℝ) (m : ℕ) : ℂ :=
  ∑ a ∈ range m, (Complex.I * (x:ℂ))^a * (mu a : ℂ) / (a.factorial : ℂ)

lemma hermiteSum_even (x : ℝ) (n : ℕ) :
    hermiteSum x (2*n) = ∑ j ∈ range n, ((-(x^2)/2 : ℝ) : ℂ)^j / (j.factorial : ℂ) := by
  induction n with
  | zero => simp [hermiteSum]
  | succ n ih =>
    unfold hermiteSum at ih ⊢
    rw [show 2*(n+1) = 2*n+1+1 by ring, sum_range_succ, sum_range_succ, ih, sum_range_succ,
      mu_odd, Complex.ofReal_zero, mul_zero, zero_div, add_zero]
    congr 1
    have h1 : (Complex.I * (x:ℂ))^(2*n) = (-(x:ℂ)^2)^n := by
      rw [pow_mul, mul_pow, Complex.I_sq, neg_one_mul]
    have h2 : ((2*n).factorial : ℂ) = 2^n * (n.factorial : ℂ) * (mu (2*n) : ℂ) := by
      exact_mod_cast mu_even_factorial n
    have hmu : (mu (2*n) : ℂ) ≠ 0 := by
      intro h
      rw [h, mul_zero] at h2
      exact Nat.cast_ne_zero.mpr (Nat.factorial_ne_zero _) h2
    rw [h1, h2]
    push_cast
    rw [mul_div_mul_right _ _ hmu, div_pow, div_div]

lemma norm_hermiteSum_le (x : ℝ) (n : ℕ) :
    ‖hermiteSum x (2*n)‖ ≤
      envelope x + |x|^(2*n) * mu (2*n) / ((2*n).factorial : ℝ) := by
  rw [hermiteSum_even]
  have hneg : -(x^2)/2 ≤ (0:ℝ) := by nlinarith [sq_nonneg x]
  have hr := exp_remainder ((-(x^2)/2 : ℝ) : ℂ) n (by rw [Complex.ofReal_re]; exact hneg)
  have hexp : ‖Complex.exp ((-(x^2)/2 : ℝ) : ℂ)‖ = envelope x := by
    rw [Complex.norm_exp_ofReal]
    rfl
  have hw : ‖((-(x^2)/2 : ℝ) : ℂ)‖ = x^2/2 := by
    rw [Complex.norm_real, Real.norm_eq_abs, abs_of_nonpos hneg]
    ring
  have heq : (x^2/2)^n / (n.factorial : ℝ)
      = |x|^(2*n) * mu (2*n) / ((2*n).factorial : ℝ) := by
    have hmu : mu (2*n) ≠ 0 := by
      intro h
      have h2 := mu_even_factorial n
      rw [h, mul_zero] at h2
      exact Nat.cast_ne_zero.mpr (Nat.factorial_ne_zero _) h2
    rw [pow_mul, sq_abs, mu_even_factorial n, mul_div_mul_right _ _ hmu, div_pow, div_div]
  refine (norm_le_norm_add_norm_sub (Complex.exp ((-(x^2)/2 : ℝ) : ℂ)) _).trans ?_
  rw [hexp, ← heq, ← hw]
  exact add_le_add le_rfl hr

lemma norm_phase_sub_le (u : ℝ) (m : ℕ) :
    ‖phase u - ∑ a ∈ range m, (Complex.I * (u:ℂ))^a / (a.factorial : ℂ)‖ ≤
      |u|^m / (m.factorial : ℝ) := by
  have h := exp_remainder (Complex.I * (u:ℂ)) m (by simp)
  have hn : ‖Complex.I * (u:ℂ)‖ = |u| := by
    rw [norm_mul, Complex.norm_I, one_mul, Complex.norm_real, Real.norm_eq_abs]
  rw [hn] at h
  exact h

lemma norm_moment_zero_le {N : ℕ} (hN : 0 < N) (z g : Fin N → ℝ) (l : ℕ) :
    ‖moment z g l 0‖ ≤ 1 := by
  have hN' : (0:ℝ) < N := by exact_mod_cast hN
  unfold moment
  rw [norm_div, Complex.norm_natCast, div_le_one hN']
  refine (norm_sum_le _ _).trans ?_
  simp [norm_phase]

theorem scalar_detection (N L m : ℕ) (p κ lam : ℝ) (C : Finset (Fin N)) (z g : Fin N → ℝ)
    (hN : 0 < N) (hL : 0 < L) (_hm : 0 < m) (heven : Even m) (hp : 0 < p) (hκ : 0 < κ)
    (hlam1 : 1 ≤ lam) (hlam2 : lam ≤ 2) (hgrid : gridOK L p) (hbud : budget L m κ p)
    (hatom : atom (fun j => z j + lam * g j) C L p) :
    ∃ l ≤ L, ∃ a < m, κ < ‖defect (moment z g l) a‖ := by
  by_contra hcon
  have pass : ∀ l ≤ L, ∀ a < m, ‖defect (moment z g l) a‖ ≤ κ := fun l hl a ha =>
    le_of_not_gt fun hc => hcon ⟨l, hl, a, ha, hc⟩
  obtain ⟨l, _, hlL, hbig⟩ :=
    atom_fourier N L p C (fun j => z j + lam * g j) hN hL hp hgrid hatom
  obtain ⟨x, hx⟩ : ∃ x : ℝ, x = (l:ℝ) * lam := ⟨_, rfl⟩
  have hlx : (l:ℝ) ≤ x := by
    rw [hx]
    exact le_mul_of_one_le_right (Nat.cast_nonneg _) hlam1
  have hx0 : 0 ≤ x := (Nat.cast_nonneg l).trans hlx
  have hx2 : x ≤ 2 * (L:ℝ) := by
    have h1 : (l:ℝ) ≤ (L:ℝ) := by exact_mod_cast hlL
    have h2 : x ≤ (L:ℝ) * 2 := by
      rw [hx]
      exact mul_le_mul h1 hlam2 (zero_le_one.trans hlam1) (Nat.cast_nonneg _)
    linarith
  have habs : |x| = x := abs_of_nonneg hx0
  -- the even moment of `g`
  have h00 : moment z g 0 0 = 1 := by
    have : (N:ℂ) ≠ 0 := by exact_mod_cast hN.ne'
    simp [moment, phase_zero, this]
  have havg : (∑ j, |g j|^m) / (N:ℝ) ≤ mu m + κ * loss m := by
    have ht : ∀ j, phase (((0:ℕ):ℝ) * z j) * (g j : ℂ)^m = ((|g j|^m : ℝ) : ℂ) := by
      intro j
      rw [Nat.cast_zero, zero_mul, phase_zero, one_mul, heven.pow_abs, Complex.ofReal_pow]
    have heq : moment z g 0 m = (((∑ j, |g j|^m) / (N:ℝ) : ℝ) : ℂ) := by
      rw [moment, sum_congr rfl fun j _ => ht j, Complex.ofReal_div, Complex.ofReal_sum,
        Complex.ofReal_natCast]
    have hrec := normal_recursion (moment z g 0) (pass 0 (Nat.zero_le _)) m le_rfl
    rw [h00, mul_one, heq, ← Complex.ofReal_sub, Complex.norm_real, Real.norm_eq_abs] at hrec
    have := (le_abs_self _).trans hrec
    linarith
  -- split the characteristic function
  have hsplit : (∑ j, phase ((l:ℝ) * (z j + lam * g j))) / (N:ℂ)
      = (∑ j, phase ((l:ℝ) * z j) * (phase (x * g j)
            - ∑ a ∈ range m, (Complex.I * ((x * g j : ℝ) : ℂ))^a / (a.factorial : ℂ))) / (N:ℂ)
        + (∑ j, phase ((l:ℝ) * z j)
            * ∑ a ∈ range m, (Complex.I * ((x * g j : ℝ) : ℂ))^a / (a.factorial : ℂ)) / (N:ℂ) := by
    rw [← add_div, ← sum_add_distrib]
    congr 1
    refine sum_congr rfl fun j _ => ?_
    have e : (l:ℝ) * (z j + lam * g j) = (l:ℝ) * z j + x * g j := by
      rw [hx]
      ring
    rw [e, phase_add]
    ring
  have hpoly : (∑ j, phase ((l:ℝ) * z j)
        * ∑ a ∈ range m, (Complex.I * ((x * g j : ℝ) : ℂ))^a / (a.factorial : ℂ)) / (N:ℂ)
      = ∑ a ∈ range m, (Complex.I * (x:ℂ))^a / (a.factorial : ℂ) * moment z g l a := by
    unfold moment
    simp only [mul_sum, sum_div]
    rw [sum_comm]
    refine sum_congr rfl fun a _ => sum_congr rfl fun j _ => ?_
    rw [Complex.ofReal_mul, ← mul_assoc Complex.I, mul_pow]
    ring
  have hmain : ∑ a ∈ range m, (Complex.I * (x:ℂ))^a / (a.factorial : ℂ) * moment z g l a
      = moment z g l 0 * hermiteSum x m
        + ∑ a ∈ range m, (Complex.I * (x:ℂ))^a / (a.factorial : ℂ)
            * (moment z g l a - (mu a : ℂ) * moment z g l 0) := by
    unfold hermiteSum
    rw [mul_sum, ← sum_add_distrib]
    refine sum_congr rfl fun a _ => ?_
    ring
  have hA : ‖(∑ j, phase ((l:ℝ) * z j) * (phase (x * g j)
        - ∑ a ∈ range m, (Complex.I * ((x * g j : ℝ) : ℂ))^a / (a.factorial : ℂ))) / (N:ℂ)‖
      ≤ x^m / (m.factorial : ℝ) * (mu m + κ * loss m) := by
    have h1 : ‖(∑ j, phase ((l:ℝ) * z j) * (phase (x * g j)
          - ∑ a ∈ range m, (Complex.I * ((x * g j : ℝ) : ℂ))^a / (a.factorial : ℂ))) / (N:ℂ)‖
        ≤ x^m / (m.factorial : ℝ) * ((∑ j, |g j|^m) / (N:ℝ)) := by
      rw [norm_div, Complex.norm_natCast, ← mul_div_assoc]
      refine div_le_div_of_nonneg_right ?_ (Nat.cast_nonneg _)
      refine (norm_sum_le _ _).trans ?_
      rw [mul_sum]
      refine sum_le_sum fun j _ => ?_
      rw [norm_mul, norm_phase, one_mul]
      refine (norm_phase_sub_le _ _).trans (le_of_eq ?_)
      rw [abs_mul, habs, mul_pow]
      ring
    exact h1.trans (mul_le_mul_of_nonneg_left havg (by positivity))
  have hB : ‖moment z g l 0 * hermiteSum x m‖
      ≤ envelope x + x^m * mu m / (m.factorial : ℝ) := by
    obtain ⟨n, hn⟩ := heven
    have hn2 : m = 2*n := by omega
    have h := norm_hermiteSum_le x n
    rw [← hn2, habs] at h
    rw [norm_mul]
    exact (mul_le_of_le_one_left (norm_nonneg _) (norm_moment_zero_le hN z g l)).trans h
  have hD : ‖∑ a ∈ range m, (Complex.I * (x:ℂ))^a / (a.factorial : ℂ)
        * (moment z g l a - (mu a : ℂ) * moment z g l 0)‖
      ≤ κ * ∑ a ∈ range m, (2 * (L:ℝ))^a / (a.factorial : ℝ) * loss a := by
    refine (norm_sum_le _ _).trans ?_
    rw [mul_sum]
    refine sum_le_sum fun a ha => ?_
    have hrec := normal_recursion (moment z g l) (pass l hlL) a (mem_range.mp ha).le
    have hc : ‖(Complex.I * (x:ℂ))^a / (a.factorial : ℂ)‖ = x^a / (a.factorial : ℝ) := by
      rw [norm_div, norm_pow, norm_mul, Complex.norm_I, one_mul, Complex.norm_real,
        Real.norm_eq_abs, habs, Complex.norm_natCast]
    rw [norm_mul, hc]
    have hl := loss_nonneg a
    calc
      _ ≤ (2 * (L:ℝ))^a / (a.factorial : ℝ) * (κ * loss a) :=
        mul_le_mul (div_le_div_of_nonneg_right (pow_le_pow_left₀ hx0 hx2 a) (Nat.cast_nonneg _))
          hrec (norm_nonneg _) (by positivity)
      _ = _ := by ring
  have htot : ‖(∑ j, phase ((l:ℝ) * (z j + lam * g j))) / (N:ℂ)‖
      ≤ x^m / (m.factorial : ℝ) * (mu m + κ * loss m)
        + ((envelope x + x^m * mu m / (m.factorial : ℝ))
          + κ * ∑ a ∈ range m, (2 * (L:ℝ))^a / (a.factorial : ℝ) * loss a) := by
    rw [hsplit, hpoly, hmain]
    exact (norm_add_le _ _).trans (add_le_add hA ((norm_add_le _ _).trans (add_le_add hB hD)))
  have henv : envelope x ≤ envelope l := by
    unfold envelope
    apply Real.exp_le_exp.mpr
    have h := pow_le_pow_left₀ (Nat.cast_nonneg l) hlx 2
    linarith
  have hT : x^m / (m.factorial : ℝ) * (2 * mu m + κ * loss m)
      ≤ (2 * (L:ℝ))^m / (m.factorial : ℝ) * (2 * mu m + κ * loss m) := by
    have h1 := mu_nonneg m
    have h2 := loss_nonneg m
    exact mul_le_mul_of_nonneg_right
      (div_le_div_of_nonneg_right (pow_le_pow_left₀ hx0 hx2 m) (Nat.cast_nonneg _))
      (by positivity)
  have e : x^m / (m.factorial : ℝ) * (2 * mu m + κ * loss m)
      = x^m / (m.factorial : ℝ) * (mu m + κ * loss m) + x^m * mu m / (m.factorial : ℝ) := by
    ring
  unfold budget at hbud
  linarith

end MinorityClean
