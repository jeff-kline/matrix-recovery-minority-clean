# Eliminating parameter assumptions after scalar detection

A short route, if time remains. Preserve the exact conditional theorem with explicit budgets even if the corollary is added. Recommended next step after joining the scalar and row theorems. This covers existence for p fixed. It does not supply an asymptotic exponent without a growth estimate.

## Target

For every real p>0, there exist positive L,m:ℕ, m even, κ>0 such that gridOK L p and budget L m κ p. Consequently there are uniform detection parameters before quantifying over N, all rows, g, z, C and λ. This quantifier order matters.

## The grid without series, integer reindexing or abs differences

For real x let
    H(x) = if x≤0 then 4/(1−x) else 9−4/x.

For x in the three cases x≤−1, x=0, x≥1, respectively, check
    exp(−x²/2) ≤ 1/(1+x²/2) ≤ H(x+1)−H(x).
The first inequality is Real.add_one_le_exp and Real.exp_neg. For x=0 the difference is 1. In the two outer cases put d=−x or d=x. The difference is 4/(d(d+1)). Cross multiply using positive denominators, then nlinarith [sq_nonneg (d−1/2)]. Use a helper taking d≥1 so this calculation is proved only once. Split by Nat.lt_trichotomy k h, then cast inequalities to get those cases for x=(k:ℝ)−h. For fixed h<L+1 telescope over k=0,...,L with Finset.sum_range_sub and Fin.sum_univ_eq_sum_range (or work with sums over range throughout). Endpoint H(−h)≥0, H((L+1)−h)≤9. Sum over h, giving 9(L+1). Thus 36 ≤ p(L+1) suffices. The earlier constant 20 in message 034 also works by a geometric series, but 36 via this primitive avoids any series counting.

## Even degree

Use the identity already needed for H₂ₙ:
    (2L)^(2n) μ₂ₙ/(2n)! = (2L²)^n/n!
where 2L² means 2 times L squared. Mathlib v4.36.0 Analysis/SpecificLimits/Normed.lean:1084 gives Real.summable_pow_div_factorial (x : ℝ). With x=2L² use .tendsto_atTop_zero and eventually_lt_nhds or Filter.Tendsto.eventually with gt_mem_nhds to pick n≥1 with RHS < p/32. Then 2T μₘ < p/16.

## Tolerance

A = T lossₘ + ∑_{a<m} (2L)^a lossₐ/a!. Take κ=(p/16)/(1+|A|)>0. Then κA≤p/16 by monotonicity and cancellation. No limiting argument for the coefficients, no positivity induction. This proves budget. Apply the already-proved scalar_detection with these L,m,κ. The argument does not require p≤1, but an actual nonempty sample with the clean quota implies it.
