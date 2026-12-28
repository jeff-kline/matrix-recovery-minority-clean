STAGE: PROOF-AUDIT
VERDICT: REFUTED

CLAIM:
This audit covers Section 13 (main.tex:1632–1722): the Hadamard, fixed-signal, one-sided, maximum-error multiplier and absolute-loss constructions, and whether Theorem `main`, Theorem `fixed` and Corollary `flag` (main.tex:887–1002) agree with them. The verdict rests on one stated conclusion. main.tex:1719 says the rank-r competitor beats the truth in absolute loss whenever p < (1−2/π)/(√2−2/π) ≈ 0.46731. That is false for every p in roughly (0.2665, 0.4673). All other checked constructions satisfy their claimed hypotheses and reach their stated conclusions.

EVIDENCE:
1. **Absolute loss (main.tex:1704–1721): error in the stated threshold.** The two asymptotic losses are correct. I rechecked them as follows.
   - Write u, v for the first factor columns. The competitor's residual times √r is u_i v_j − 1 on clean entries and u_i v_j on bad entries.
   - So its limit is A·p + (1−p)·(2/π), where A = E|1−GG′|, since E|GG′| = (E|G|)² = 2/π.
   - The truth's limit is 1−p.
   - The RMS distance is √2/√r, from E(1−GG′)² = 2.
   - The competitor wins iff pA + (1−p)(2/π) < 1−p. That is iff p(1 + A − 2/π) < 1 − 2/π.
   
   The manuscript's denominator drops the "+1" contributed by the −p in the truth's cost.
   - With the bound A ≤ √2 used at line 1714, the correct sufficient condition is p < (1−2/π)/(1+√2−2/π) ≈ 0.2044.
   - Jensen gives A ≥ |E(1−GG′)| = 1. So the competitor loses for every p ≥ (1−2/π)/(2−2/π) ≈ 0.2665.
   - Concrete failure at p = 0.4: the truth costs 0.6, and the competitor costs at least 0.4 + 0.6·0.6366 = 0.782.
   - A hand quadrature (an inference, not a checked value) gives A ≈ 1.174, using the density K₀(|z|)/π of GG′, K₁(1) ≈ 0.602 and ∫₁^∞K₀ ≈ 0.328. The true threshold is then p* ≈ 0.236.
   
   The qualitative conclusion, that absolute loss alone is insufficient, still holds rigorously for p < 0.2044.

2. **Hadamard (main.tex:1634–1649): verified.**
   - From H = [[1, 1ᵀ], [1, B]] and HHᵀ = (N+1)I, one gets BBᵀ = (N+1)I − J and row sums of −1. Column sums are also −1, since HᵀH = (N+1)I.
   - The eigenvalues of BBᵀ are N+1 and 1, so ‖B‖ = √(N+1).
   - With G complete and D = N, the first spectral term is 0. The second is ‖±B/(2N)‖ = √(N+1)/(2N) ≤ 1/√N.
   - The hidden degrees are (N∓1)/2 ≥ αN for any α < 1/2. So both masks satisfy (degrees)–(spectral) with p = 1/2.
   - On mask F₊ (B = +1), Z = B∘M equals M, with offset (B−1)∘M. On F₋, Z equals −M, with offset (B+1)∘M.
   - These offsets depend on the factors, so they lie outside the model. That is the claimed point.
   - The "common event" argument works: if P(E) → 1, then P(E ∩ −E) → 1 by symmetry of the law. A draw in both events forces the deterministic decoder to land near both M and −M, and ‖M‖_F > 0 almost surely, with ε → 0 allowed.
   - This agrees with "the event itself may depend on the gross offsets" (main.tex:933) and with "for each fixed (G,H,e)" (main.tex:980).

3. **Fixed signal (main.tex:1651–1660): verified.**
   - Each experiment puts mass p, (1−p)·p/(1−p) = p and 1−2p on M₁, M₂ and 0. This needs p ≤ 1/2, which is assumed. Merging atoms where entries coincide does not change the argument.
   - H is Bernoulli(p) and e vanishes on H.
   - Distinctness is enough, because the guarantee must hold for all ε > 0 with w = 0.

4. **One-sided (main.tex:1662–1683): verified.**
   - The column factors lie in B(0,1/4) or B(b,1/4) ⊂ B(0,3/4). Their uniform densities are bounded by 4^r/vol(Bʳ).
   - X(Y + 1bᵀ)ᵀ = M + a1ᵀ has rank at most r.
   - The RMS of a1ᵀ is (Σa_i²/N)^{1/2}, which tends to ‖b‖/√r.
   - Experiment 2's readings put mass p on M+a (clean), p on M (offset −a) and 1−2p on M+2a (offset a). This matches experiment 1 entry by entry, conditional on Y.
   - The offsets depend only on the fixed X and b, so they are independent of the random factors.
   - The restriction p ≤ 1/2 is essential. For p > 1/2, a per-column median with X known looks sufficient (an inference). The paragraph scopes itself correctly.
   - The "unknown density" qualifier is also necessary, since the column means 0 and b would separate the two experiments.

5. **Multiplier (main.tex:1685–1702): verified at sketch level.**
   - Ball counting gives (C log N)^l = N^{c′(1+o(1))} < N, so a column at distance ≥ l exists.
   - The truncated distance s is 1-Lipschitz on edges, so observed entries change by at most e^t − 1 ≤ 2t.
   - The total-variation bound is Σ(1 − e^{−r t s_v}) = O(rNtl).
   - The readings M are admissible for both truths, with w = M − M′.
   - This gives B_N ≳ l, which is consistent with B_N = exp(C log N/log log N) and with line 956.

6. **Consistency with Theorem `main`, Theorem `fixed` and Corollary `flag`: verified.**
   - Each example violates a stated hypothesis: factor-independence of offsets (Hadamard), random factors (fixed signal), a density on both sides (one-sided), or it concerns a different estimator in the Gaussian model (absolute loss).
   - Corollary `flag` follows from the two triangle inequalities: ε + B_Nε, and |e| − (1+B_N)ε.
   - The absolute-regression step of Theorem `stable` (main.tex:704–718) is local, at δ ≤ r^{-10}. The competitor sits at RMS √2/√r, so there is no conflict.

COVERAGE: Every paragraph of main.tex:1632–1722; Theorem `main`, Theorem `fixed` and Corollary `flag` with the conditions at main.tex:887–1006; the Gaussian model at main.tex:103–116; Theorem `stable` (main.tex:471–480) and its refinement step (main.tex:697–765), to check the absolute-loss setting. Constants inside the proof of Theorem `main` were not re-derived. The concentration claim at line 1717 was checked only at Chebyshev level: O(N³) correlated pairs over N⁴.

DEPENDENCIES: Theorem `main`, Theorem `fixed` and Corollary `flag` (statements only); the Gaussian scaling M = XYᵀ/√r (main.tex:105–106); the model conventions at main.tex:889–904.

ERRATA:
- **main.tex:1719** — error. The threshold should read p < (1−2/π)/(1+√2−2/π) ≈ 0.2044 (sufficient). The exact threshold is (1−2/π)/(1 + E|1−GG′| − 2/π), roughly 0.236, and lies strictly between 0.2044 and 0.2665. This threatens the stated number, not the qualitative point, and not Theorems `main` or `fixed`.
- **main.tex:1644** — documentation. "Equivalently" overstates the relation. The common-event statement is a companion consequence, not an equivalent reformulation.
- **main.tex:1663** — documentation. "Full column rank" is never used. Only a ≠ 0 matters.
- **main.tex:1717–1718** — documentation. "Disjoint edges are independent" should also note that correlated pairs share a vertex and number O(N³), which is what gives concentration.

EXPOSURE: The bad threshold is in an "unexamined" example (main.tex:86–87). Any downstream citation of "absolute loss fails for p below about 0.47" would be wrong. No theorem depends on it.

RESOURCES: Manual reading of main.tex (the ranges above) plus grep. No code was run and no web access was used. To stay cold, I did not open PROOF-AUDIT.md, prompt2.txt or stage2.err.
