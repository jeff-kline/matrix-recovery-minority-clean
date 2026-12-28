# Lean formalization

This folder proves parts of the paper's proofs in Lean 4, with every step checked. Most results are the finite, deterministic steps of the proofs. Each takes as hypotheses the bounds that the paper proves by other means: on the data, on moments, or on random matrices and graphs. No numbered theorem of the paper has a complete Lean proof. A [table](../README.md#formal-verification) says what is formalized for each numbered result.

The statements below are in words. The Lean statements are the source of truth; most are stated as a `Prop` definition (`…Target`) and proved by a theorem of the same name.

## Theorem 4, Section 4.1: finding the Gaussian space

- `Scalar.lean`, `Parameters.lean`. **Scalar detection.** Suppose that on at least $pN$ coordinates of a row the corrected phases have small total absolute value. Then some contracted Stein test of degree below $m$ and frequency at most $L$ exceeds $\kappa$ (`scalar_detection`). For every $p>0$ there are $L$, $m$ and $\kappa$, chosen before the data, for which the grid and budget conditions hold (`detection_parameters`, `scalar_detection_uniform`).
- `Recursion.lean`, `Fourier.lean`, `Remainder.lean`: the moment recursion for small Stein tests, the Fourier lower bound from the near-zero phases, and the Taylor remainder of the exponential with the exact $m!$.
- `Amplify.lean`, `Theorems.lean`, `Columns.lean`, `Residuals.lean`, `Tensor.lean`: combining the rows. If enough rows fail a test, the stacked tests have a heavy column (`surplus_detection_columns`). The atom condition follows from the actual residuals and clean sets at a dyadic scale (`surplus_detection_residuals`), and the column bound follows from the explicit word-indexed tensor tests (`surplus_detection_raw`).
- `Frames.lean`. Orthonormal frames: the projection identity and Bessel's inequality. If the candidate space has dimension $d\ge r+1$, the surplus witnesses have total mass at least $\alpha^2$ (`surplus_witness_mass`) and obey a leverage bound (`witness_leverage`).
- `Assembly.lean`, `Ambient.lean`. **Surplus detection.** Under explicit frame, leverage, scale and residual bounds, some column in an orthonormal basis of the candidate space has norm at least a constant times $1/r$ after stacking, for the actual tensor test at that basis input (`assembled_surplus`, `assembled_surplus_ambient`).
- `Stopping.lean`, `Stop.lean`. **Stopping.** `det_update` is the determinant update $\det G\,(q+\lVert Bv\rVert^2)\le q\,\det(G+B^\top B)$ for positive definite $G$; it includes the inequality $\det(I+H)\ge 1+\operatorname{tr}H$ for positive semidefinite $H$. `stopping_time` is the contradiction for a trajectory with no terminal step, given the growth and an eigenvalue cap. `detector_stops` combines it with surplus detection: if every step before the horizon had a surplus dimension, the determinant would outgrow the cap, so some step reaches dimension $r$. The quadratic form of the rescaled accumulator on the tested directions, the stacking representation, the leverage and residual bounds, the cap and the rank lower bound are hypotheses.
- `Leakage.lean`: leakage below one gives the rank lower bound, the corrected residual in terms of the actual projected data, and a finite initialization inequality. The stochastic estimates that would supply their inputs are not formalized.

## Theorem 4, Section 4.2: refinement with a hidden clean minority

- `Huber.lean`. `huber_step` is one step of error reduction for the clipped Huber loss, with a hidden clean set, bounded adversarial noise and an inexact minimizer, under explicit clean-tangent and clipped-score inputs.
- `Tangent.lean`: the clean tangent bound from a deterministic spectral form, row bounds and covariance inequalities (`clean_tangent`), and its transfer to the approximate tangent (`tangent_transfer`).
- `Clip.lean`: a bound on the clipped score at finitely many endpoint thresholds gives the bound at every positive threshold (`clip_breakpoints`, `clip_projection`).
- `Regression.lean`: the hidden-clean absolute regression with design error, noise and optimization tolerance (`absolute_fit`), and the comparison-point identity (`comparison`).

## Theorems 1 and 2, Section 2

- `Converse.lean`, `Prior.lean` (Section 2.2). `score_risk` turns the score inner-product identity, a second-moment bound for the score and a fourth-moment bound for the clipped estimator error into a lower bound on the normalized mean squared error and on the failure probability. The explicit constant is a corollary of the paper's argument, not a theorem of the paper. `prior` is the cosine-squared prior, its derivative and its Fisher information; `score_slice` is the one-dimensional integration by parts. The reduction from matrix recovery to this regression is not formalized.
- `Phases.lean` (Section 2.1): frequency selection. For a frequency law with nonnegative Fourier averages that puts mass at most $p/4$ on small frequencies, a row with a clean fraction $p$ gives a good frequency with probability at least $p/4$ (`frequency`). A difference of two independent draws has nonnegative Fourier averages (`difference_law`). Under a finite error bound, a frequency with real Fourier coefficient at least $p/2$ passes the empirical test, and a frequency that passes has a coefficient of norm at least $p/8$ (`selection`). The identification of the triangular law and the discarded-mass estimate are hypotheses.

## Theorems 6 and 7, Sections 7, 11 and 12 (upper bounds)

- `Scoring.lean`: the counting step of the scoring rule (`scoring_count`, `score_product`). The no-gain estimate of Lemma 12 and the spectral discrepancy are hypotheses.
- `Graph.lean`, `Tail.lean`: the spectral condition (4), applied to indicator vectors, gives the expansion of small sets (`graph_expansion`); the two-sided tail counts follow (`graph_tail`, `tail_count`), and then the error bounds (`final_risk`, `product_risk`). The construction of the local estimator and the high-probability graph event are not formalized.

## Corollary 8 and Section 14

- `Boundary.lean`. `flagging` is Corollary 8 given the maximum-error bound in (2). `ambiguity` is the two-truth decision problem of Section 14 for $0<p\le 1/2$ and two candidate arrays that differ at every coordinate and have no zero entries: under either truth each entry is clean with probability exactly $p$, the readings have the same law, and every randomized decision fails with probability at least $1/2$ under one of the truths.

## Checks

- `MinorityCleanAudit.lean` prints the axioms of every audited declaration. `scripts/check_axioms.py`, run by CI from an isolated virtual environment, requires each audited name to appear exactly once in the report with only `propext`, `Classical.choice` and `Quot.sound`.
- `scripts/build.sh`: the build used by CI. It fails on any warning, including module advisories.
- `Defs.lean` holds the shared definitions.

Lean and Mathlib v4.36.0, pinned in `lean-toolchain` and `lake-manifest.json`. The statements were written by Codex and Claude, checked by hand before formalization, and compared with the paper by Codex after each round.
