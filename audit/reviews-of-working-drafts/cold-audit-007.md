STAGE: PROOF-AUDIT (delta)

VERDICT: VERIFIED for the mathematical delta and the randomized variant at the stated per-input probability, with sparse access to the observations and factor-form output.

CLAIM: Revision 007 relative to the verified 006a. The simultaneous guarantee is for the deterministic decoder. On that same factor event, for any one input fixed before the randomized implementation draws its private bits, the added failure probability is at most N⁻².

EVIDENCE: For any fixed unit top right singular vector v, iid Rademacher g gives E(vᵀg)²=1 and E(vᵀg)⁴=3−2Σvᵢ⁴≤3. The contribution to the second moment from |vᵀg|≥1/2 is at least 3/4, yielding probability ≥3/16 by Cauchy–Schwarz. For m as in the original search, the ratio of the low singular part to the retained top component after powering is ≤2√N·2^(−m)≤1/(2N^(3/2)). Normalization therefore gives image norm above t/2 whenever the residual norm exceeds t. Conditioning on the history before each search fixes the residual matrix. Fresh starts fail with probability at most (13/16)^k for k trials. The caps, including final unsuccessful searches on both sides of every fixed score matrix, give at most C₉T searches. Taking k sufficiently large of order log(2NT) gives the stated union bound. A success accepted even when the residual norm is ≤t still satisfies the original direction argument. Randomizing the executable score search leaves the pre-exposure partitions in the proof of the large-offset lemma deterministic.

Each matrix-vector pass costs O(ND) for sparse edges and fixed-rank projections. Rounded-count block masses can be accumulated over actual edges, with fixed-size count enumeration and O(N) assignment. This gives O(TN[D log N log(2NT)+D^(r+2)]) including the unchanged local search. Full dense output is excluded. At logarithmic D and inverse-polynomial precision the randomized cost is N times a fixed polylogarithm per round. The deterministic per-round bound O(N² log² N) follows from 006a since r is fixed.

The fixed-triple quantifier and the law-averaged guarantee agree. A supplied fixed lower bound p_min≤p suffices because the clean transfer bounds p times a nonnegative squared error from above and can therefore bound p_min times that error. The true p remains in the graph hypothesis. For a conservative random design, clean degrees stochastically dominate those at p_min. The square count is O(N^(2s−s²) log^(s²) N)=o(1) for fixed s≥3. For flags the difference of the observed residual and e has absolute value at most (1+B_N)ε, giving both strict-threshold conclusions.

COVERAGE: Statement, diagnostic, constants, speedup, quantifier order and runtime. No prior-art or bibliography review in this delta.

DEPENDENCIES: Inherits the verified 006a audit. No new external mathematical dependencies.

ERRATA: For clarity state explicitly that the fixed-graph constants can depend on c₀, α, L, r, K and p_min. For the faster bound specify sparse observation lists and accumulating block sums over edges. The diagnostic is correct as stated as an inequality. To implement the flag test using only the decoder’s arithmetic operations, one can replace B_N in both thresholds with (4S/c_*)A_*^ℓ. For small tolerance the proven product bound is ≤2S A_*^ℓ h_* < (4S/c_*)A_*^ℓ ε, and for ε>c_* the zero output has error ≤1. This alternative multiplier has the claimed asymptotic envelope and avoids exact transcendental operations.

EXPOSURE: proof-006a.tex SHA-256 0ba3ab100a06f42cdb1db9edcc7b213aed15b9f8963f9a3b43e6b00d3920228d and proof-007.tex SHA-256 af2bc871c144de03fd19c42047fde4260ab6776198227af1e40a31c3b0d73251, full textual delta. Prior revision audit SHA-256 87578d9ebc04b93460a3928d11e642e601143bf8e9734621819fd8e3d1607a88.

RESOURCES: Within original stage 2 allocation of 30 local CPU seconds and 600 wall seconds ending 21:54:32 UTC. Text diff, digest and report operations only, about 0.1 s reported wall per shell call, unmetered CPU. No further web requests or numerical jobs.
