STAGE: PROOF-AUDIT
VERDICT: VERIFIED
CLAIM: This audit covers Theorem 1 (`box`, main.tex:118–121) and Theorem 2 (`grow`, main.tex:136–146), both directions, under the standing model of main.tex:105–116. The model is: M = XYᵀ/√r with Gaussian factors and log⁴N ≤ r ≤ N; a Bernoulli(D/N) mask; a fixed offset array E with at least pN zeros in each row; and an adaptive perturbation |w| ≤ ε, where the known bound ε is o(1). Theorem 2 has three parts:
- Sufficiency: if D/r → ∞ and m → 0, the phase/spectral estimator of main.tex:155–172 achieves 𝓡 ≤ C_p/√log min{s², 1/m, 1/ε} with probability tending to 1, uniformly over E and simultaneously over w. An upper bound on m that tends to 0 may be supplied in place of m.
- Necessity: for classes closed under reduction and rearrangement, m → 0 is necessary.
- Theorem 1: uniform consistency over |E| ≤ B holds iff rB²/D → 0. The "if" direction comes from Theorem 2 (main.tex:148). The "only if" direction uses the score argument.

I also checked the "Fixed accuracy" corollary (main.tex:372–379).

EVIDENCE: I checked every load-bearing step by hand and found no error and no unsupported step. The remaining items, listed under ERRATA, are documentation defects. The key checks follow.

*Frequency selection (main.tex:183–204).*
- The triangular density has characteristic function sinc²(Tx/2) ≥ 0. With at least pN zeros per row this gives 𝔼_t Re φᵢ ≥ p, so P(Re φᵢ ≥ p/2) ≥ p/2.
- The discarded interval has mass at most 2(pT/8)/T = p/4. So each draw is "good" with probability at least p/4.
- (1−p/4)^L ≤ H⁻³ once C_p ≥ 3/(−log(1−p/4)). Markov then bounds the failed rows by H⁻²N with probability at least 1 − 1/H. This uses only E and the frequency list, so the adaptive w cannot affect it.
- Bernstein: 𝔼u_i = μ_i, with variance 1/D and summands bounded by 1/D. The union bound is over N·L events. The w term is at most 2Tε, because sampled degrees are at most 2D.
- Exponent checks:
  - T²√(log N/r) ≤ (log N/32)·log^{−3/2}N → 0, using r ≥ log⁴N and s² ≤ N.
  - D ≥ H⁶⁴ r gives H²bT ≤ H⁻³⁰ log⁻¹N + H⁻⁶² log H → 0.
  - Hence every selected draw has |φᵢ| ≥ p/8 and |μᵢ| ≥ p/(8H), and |uᵢ| ≥ p/(4H).

*Clipping and sampling (main.tex:206–253).*
- Monotonicity plus the 1-Lipschitz property put clip(M+E) − clip(E) between 0 and M, so |F| ≤ |M|. F vanishes unless |E| > J/2 or |M| > J/2.
- On {|E| > J/2}, min{1, E²/s²} ≥ H⁻³²/4, so that set is a fraction at most 4mH³² ≤ 4H⁻³².
- Cauchy–Schwarz on the first set and the fourth-moment bound on the second give ‖F‖_F/N = O(H^{−7.5}).
- Bandeira–van Handel variance proxy, after dividing by J and before dividing by q: σ² ≤ qN = D and σ_*√(log N) ≤ √D. This gives O(JN/√D).
- Top-k lemma:
  - The supremum over rank-k V with ‖V‖_F = 1 gives the Ky Fan norm.
  - The mean part is at most N by Cauchy–Schwarz.
  - Symmetrization and the Ledoux–Talagrand contraction for |·| then give a centered part of order C·N√(k/D).
  - k/D = C₀·J²H²r/D = C₀H⁻³⁰.
- The adaptive change has entries at most εG/q, so the top-k lemma applies uniformly in w. This yields the head/tail split and ‖W₂‖/N = O(H⁻¹⁶/√r + ε/(JH√r)) = o(τ).
- Since ‖Z₀+W₁‖_F = O(JN), fewer than k singular values exceed τN/2. Weyl's inequality then gives rank P < k.

*Phases and capture (main.tex:255–273).*
- R − R₀ splits into three terms:
  - the adaptive phase error, O(Hε)·G/q entrywise, controlled by the top-k lemma since ‖AP‖_F ≤ ‖A‖₍rank P₎;
  - the sampling error, of norm O(H√L·N/√D) times √k. The rows use disjoint selections, so the √L combination is valid;
  - the denominator swap, O(H²b/T) entrywise.
- Capture: XUᵀ is the projector onto col(X), so M = XUᵀ(Z − E_c − W₁ − W₂).
  - The Z(I−P) term is at most √r·τN.
  - The E_c term is at most 2√N·(4/N)·HJN√r, i.e. normalized JH√(r/N) ≤ H⁻¹⁵.
  - Total: O(1/H).

*Centred residual (main.tex:275–324).*
- 𝔼[R₀ | X] = β exactly.
- E[y_j R₀,ij] = b_i Re(e^{itE_ij}/φ_i). These coefficients average exactly to 1 over j, so Σ_j 𝔼[y_j ξ_ij] = 0.
- In 𝔼‖Yᵀξ_i‖², the cross terms equal −‖b_i‖²Σc_ij² ≤ 0, so the bound is O(NrH²).
- ‖ΞP‖_F ≤ ‖ΞZᵀ‖_F/(τN) holds because Σσ_k²‖Ξv_k‖² ≥ τ²N²‖ΞP‖_F².
- Lipschitz constant: ∂ξ/∂M = Re(e^{iθ}/μ) − 1, so it is CH‖X‖/√r. Gaussian concentration on a 9^N × 9^N net then gives ‖Ξ‖ ≲ HN/√r.
- The three projected terms are √L·H⁻¹³, √L·H⁻⁴ and √L·(H⁻¹³ + H⁻⁶⁰). All are o(1/T).
- Ξ is built from full, unperturbed phases. So its bounds do not involve G or w, and data-dependent selections are dominated by the sum over the L draws.
- The bias satisfies |β| ≤ 1/(|φ||t|) ≤ 64/(p²T). Combining: 𝓡 ≤ 64/(p²T) + o(1/T) + O(1/H), with T² = (1/32)·log min{…}. This matches the stated rate.

*Converse (main.tex:326–370).*
- From m ≥ m₀ there is an array with a fraction at least m₀/2 − c² ≥ c of entries of size at least cs. Rearrangement fills ⌊c′N⌋ < cN columns, and N − ⌊c′N⌋ > pN keeps the row quota.
- The cos² density has the correct normalization, with Fisher information (π/b)²∫sin²/b = π²/b². It is C¹ and vanishes at ±b, so the integration-by-parts boundary terms vanish.
- 𝔼‖S‖² = k + (π²/b²)·Nq·k/r: the cross terms vanish because 𝔼ψ = 0. With D/b² = O(r), Cauchy–Schwarz gives 𝔼‖v̂ − v‖² ≥ c₁k for every bounded estimator, including one using all other data, which is independent of (v, column-j observations).
- From a consistent matrix estimator:
  - concavity of min(1,·) handles the random column;
  - σ_min(X₁:ₖ) ≥ c₂√N, with r/k ≤ 4 + o(1), gives the least-squares step;
  - k ≥ min(log⁴N, N/4 − 1) → ∞, so v lies in the 2√k ball with high probability and the projection preserves convergence;
  - the fourth moment gives uniform integrability.
- This yields 𝔼‖v̂ − v‖²/k → 0, a contradiction. The INITIAL.md pitfall (a uniform prior has infinite Fisher information) is avoided.

COVERAGE:
- Checked: the standing assumptions (main.tex:105–116), both theorem statements, and the definition and equivalence of m (main.tex:123–134; m ≤ frac{|E| > as} + a²). Also every paragraph of the sufficiency proof (main.tex:174–325), the converse (main.tex:326–370) and the fixed-accuracy paragraph (main.tex:372–381).
- Exponent bookkeeping checked: J ≥ H¹⁶, k/D, J/√D·H√r = H⁻¹⁵, JH√(r/N), the three terms of main.tex:319–321, and H²b = o(1/T).
- Degenerate cases checked: ε = 0 and m = 0 (H = s^{1/32}, J = H¹⁶ exactly); q = 1; k ≤ N; r near N in the converse (k = ⌊N/4⌋); D/r bounded in the Theorem 1 converse.
- Uniformity checked: no high-probability event depends on w. All probability bounds (1/H, 1/H², L/H², BvH tails) are uniform over the class.
- Vacuity checked: r = log⁴N, D = N, the box class with B = 1 satisfies every hypothesis. Closed classes with m → 0 exist, for example the box with B = s/log N.
- Not checked: the exact numbered statements of the cited source (see DEPENDENCIES). The rest of main.tex, beyond a search for cross-references and the bibliography.

DEPENDENCIES:
- Discharged by hand: Gaussian singular-value and norm bounds; chi-square concentration of ‖bᵢ‖²; Bernstein; Stein's identity; Ky Fan variational form; Weyl's inequality; and the van Trees / integration-by-parts identity, with its regularity conditions checked for the cos² prior.
- Used from standard knowledge, not source-checked: symmetrization, Ledoux–Talagrand contraction for absolute values, and Gaussian Lipschitz concentration.
- Remaining obligation: [bvh] Corollary 3.12 and Remark 3.13 (main.tex:219, 241). I used the standard content, 𝔼‖X‖ ≲ σ + σ_*√log n for independent bounded entries, with a sub-Gaussian tail and applied to dilations. I could not confirm the numbering or the exact statement without web access.

ERRATA (none of these threaten either theorem):
1. **Documentation: symbol overloading.**
   - b means three things: the deviation bound (main.tex:197), the row vectors b_i (main.tex:178, 285) and the prior half-width (main.tex:336–357).
   - k means the top-k rank (main.tex:227) and also the disclosed dimension (main.tex:342).
   - C_p appears both in the rate (main.tex:140) and in L (main.tex:161).
   - J, the clip level (main.tex:156), sits beside the all-ones matrix 𝐉 (main.tex:91).
   - "Failed rows" (main.tex:202, 257) is never defined. It should read "rows with no selection".
2. **Documentation: statement of Theorem 2 (main.tex:137–143).** It does not say that the estimator is given p, r, D, ε and m (or an upper bound on m). The conventions at main.tex:96–97 and the sentence at main.tex:142–143 imply this. It also does not say that "with probability tending to one" is uniform over E ∈ 𝓔_N and simultaneous in w. The proof delivers both.
3. **Documentation: necessity clause (main.tex:144–145).** It does not say what is necessary. The proof shows that no estimator, of any complexity, is uniformly consistent, even at w = 0. It uses neither D/r → ∞ nor ε.
4. **Documentation: fixed-accuracy paragraph (main.tex:372–377).** "With these input bounds" should name the inputs, presumably ε₀ and m̄ = B²/K, and state uniformity over r, E and w. The contradiction argument also needs a subsequence with strictly increasing N. Both points are routine.
5. **Documentation: citation (main.tex:219).** The numbered BvH result could not be checked offline. Citing the general independent-entry bound explicitly would make the dependency self-evident.
6. **Optional generalization, not a defect.** The exponent choices (H with the 1/64 power, J = s/H¹⁶) leave large slack. No step is tight.

EXPOSURE: I read main.tex lines 1–400 and INITIAL.md, which I left unedited. I ran one search of main.tex for cross-references to `box`/`grow` and for the bibliography entries (main.tex:1948–1990). I did not open PROOF-AUDIT.md, prompt files, stage logs or STATEMENT.tex. No code, web or external sources were used.

RESOURCES: Hand verification only, in a single session. CPU time was negligible: two file reads and one search.
