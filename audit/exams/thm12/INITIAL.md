STAGE: INITIAL
VERDICT: NOT-BROKEN
EVIDENCE:
- **Scope of the attempt.** I tried to break both theorems with heuristic estimates done by hand. None of the probes below produced a counterexample or a contradiction. They are plausibility checks, not proofs.
- **Notation and algebra (verified).**
  - Each entry of M = XYᵀ/√r has variance r/r = 1.
  - m → 0 is equivalent to the stated "fraction of entries above a·s tends to 0 for every a > 0". One direction is Markov's inequality. The other follows from m ≤ frac{|E| > as} + a².
  - For the box, min{1, E²/s²} ≤ B²/s² = rB²/D, as stated. Because B ≥ 1, rB²/D → 0 forces D/r → ∞, so Theorem 2 applies and gives the "if" direction of Theorem 1.
  - The box class is closed under reduction and rearrangement. Its m equals (1−p)·min{1, rB²/D}, so the "only if" direction of Theorem 1 is consistent with the necessity part of Theorem 2.
- **Necessity, both theorems (a mechanism consistent with the thresholds).**
  - Construction: fully corrupt (1−p)N whole columns. This is allowed because the quota restricts rows only.
  - In a fully corrupted column j, the clean columns carry no information about y_j. Even an oracle that knows X and G faces the regression v = X_G y/√r + e, with D observations, r unknowns and prior y ~ N(0, I).
  - Take the offsets i.i.d. from a smooth density on [−b, b] with finite Fisher information, for example a cos² density, which has information π²/b². The van Trees inequality then gives a per-entry mean squared error of at least 1/(1 + π²D/(r b²)).
  - With b = B and rB²/D ≥ c, this error is bounded below by a constant. For a class closed under reduction and rearrangement with m ≥ m₀, take b = s√(m₀/2): at least a fraction m₀/2 of entries are that large, and they can be packed into columns, giving the same constant-order lower bound.
- **Pitfall for the proof audit (not a defect in the statement).** If the necessity proof uses offsets uniform on [−B, B], it fails. A uniform density has infinite Fisher information, the regression becomes super-efficient (error about B·r/D), and recovery is in fact consistent at rB²/D = c. If it uses truncated Gaussian offsets, it loses a √(log N) factor and does not reach the stated threshold.
- **Identifiability probes for sufficiency, all of which failed to break it.**
  - Swapping the clean and corrupted roles (with clean fraction p < 1/2) needs M + L to have the law of M, which is impossible for independent L.
  - Having E mimic another rank-r explanation needs E to depend on M, which the model forbids.
  - Exact-fit dimension counts show spurious rank-r fits have measure zero for fixed E.
  - An adversarial w with |w| ≤ ε changes the information-theoretic error by only O(ε).
- **A case the estimator must handle (not a refutation).** Take B = 1, the box regime where Theorem 1 claims consistency, and E = J∘1_S. Then (1−p)J dominates M's spectrum (singular value (1−p)N against N/√r), so plain rank-r truncation has RMSE about 1−p. The "randomized spectral estimator" must use the zero pattern or structure in some other way. I could not test this without the algorithm.

COVERAGE:
- **Covered:**
  - Both directions of Theorem 1.
  - The rate, sufficiency and necessity parts of Theorem 2.
  - Degenerate parameters: D < 1, D/r bounded, ε = 0, m = 0, r close to N, offsets concentrated in a few rows or columns, huge sparse offsets.
  - Quantifiers: uniformity in E, w adapting to everything including algorithmic randomness, and the success event depending on E.
  - Vacuity: r = log⁴N with D = N satisfies all hypotheses.
- **Unchecked:**
  - Whether a spectral, efficiently computable estimator actually reaches the rate for structured, spectrally dominant offsets that satisfy m → 0. Examples are rank-K offsets whose singular values all exceed M's, and E = J∘1_S. This is the main remaining risk. A statistical-computational gap there would refute the algorithmic claim, but I found no such gap.
  - Whether a w that sees the algorithm's random bits can defeat randomized thresholds. My estimate is that it affects at most about an ε/W fraction of entries, which is consistent with the log(1/ε) term.
- **Minor scope note.** log min{s², 1/m, 1/ε} is undefined or non-positive when the minimum is at most 1. This only matters for finite N.

DEPENDENCIES: I invoked no outside sources. The van Trees inequality, Fisher information of a location family, and Eckart–Young were used from standard knowledge and not re-derived.

EXPOSURE: I read STATEMENT.tex only. I did not open INITIAL.md, prompt1.txt or the stage files. No proofs, code, web or tools were used beyond reading the file.

RESOURCES: One file read and hand reasoning only; no computation, about one session's worth of analysis. CPU time was negligible.
