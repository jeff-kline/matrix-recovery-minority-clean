# Lean formalization

This folder proves parts of the paper's proofs in Lean 4. Most results are finite, deterministic steps of the proofs. Many take as hypotheses bounds that the paper proves by other means: on the data, on moments, or on random matrices and graphs. No numbered theorem of the paper has a complete Lean proof. A [table](../README.md#formal-verification) says what is formalized for each numbered result.

The statements below are in words. The Lean statements are the source of truth. Several statements are defined as propositions, for example `ambiguityTarget`, with proofs in named theorems such as `ambiguity`.

## Theorem 4, Section 4.1: finding the Gaussian space

- `Scalar.lean`, `Parameters.lean`. **Scalar detection.** Suppose that on at least $pN$ coordinates of a row the corrected phases have small total absolute value. Then a contracted Stein test with index $0\le a<m$ and frequency index $0\le \ell\le L$ has magnitude greater than $\kappa$ (`scalar_detection`). For every $p>0$ there are $L$, $m$ and $\kappa$, chosen before the data, for which the grid and budget conditions hold (`detection_parameters`, `scalar_detection_uniform`).
- `Recursion.lean`, `Fourier.lean`, `Remainder.lean`: the moment recursion for small Stein tests, the Fourier lower bound from the near-zero phases, and the Taylor remainder of the exponential with the exact $m!$.
- `Amplify.lean`, `Theorems.lean`, `Columns.lean`, `Residuals.lean`, `Tensor.lean`: combining the rows. If enough rows fail a test, the stacked tests have a heavy column (`surplus_detection_columns`). The atom condition follows from the actual residuals and clean sets at a dyadic scale (`surplus_detection_residuals`), and the column bound follows from the explicit word-indexed tensor tests (`surplus_detection_raw`).
- `Frames.lean`. Orthonormal frames: the projection identity and Bessel's inequality. If the candidate space has dimension $d\ge r+1$, the surplus witnesses have total mass at least $\alpha^2$ (`surplus_witness_mass`) and obey a leverage bound (`witness_leverage`).
- `Assembly.lean`, `Ambient.lean`. **Surplus detection.** Under explicit frame, leverage, scale and residual bounds, some column in an orthonormal basis of the candidate space has norm at least a constant times $1/r$ after stacking, for the actual tensor test at that basis input (`assembled_surplus`, `assembled_surplus_ambient`).
- `Stopping.lean`, `Stop.lean`. **Stopping.** `det_update` is the determinant update $\det G\,(q+\lVert Bv\rVert^2)\le q\,\det(G+B^\top B)$ for positive definite $G$ and a vector $v$ with $q=v^\top Gv>0$; it includes the inequality $\det(I+H)\ge 1+\operatorname{tr}H$ for positive semidefinite $H$. `stopping_time` is the contradiction for a trajectory with no terminal step, given the growth and an eigenvalue cap. `detector_stops` combines it with surplus detection: if every step before the horizon had a surplus dimension, the determinant would outgrow the cap, so some step reaches dimension $r$. The quadratic form of the rescaled accumulator on the tested directions, the stacking representation, the leverage and residual bounds, the cap and the rank lower bound are hypotheses.
- `Leakage.lean`: leakage below one gives the rank lower bound (`leak_rank`). Two separate lemmas bound the corrected residual through the actual projected data and the true-space error (`corrected_residual`) and the initialization error (`initialization`). The stochastic estimates that would supply their inputs are not formalized.

## Theorem 4, Section 4.2: refinement with a hidden clean minority

- `Huber.lean`. `huber_step` is one step of error reduction for the clipped Huber loss, with a hidden clean set, bounded adversarial noise and an inexact minimizer, under explicit clean-tangent and clipped-score inputs.
- `Tangent.lean`: the clean tangent bound from a deterministic spectral form, row bounds and covariance inequalities (`clean_tangent`), and its transfer to the approximate tangent (`tangent_transfer`).
- `Clip.lean`: a bound on the clipped score at finitely many endpoint thresholds gives the bound at every positive threshold (`clip_breakpoints`, `clip_projection`).
- `Regression.lean`: the hidden-clean absolute regression with design error, noise and optimization tolerance (`absolute_fit`), and the quadratic error bound for the comparison point (`comparison`).

## Theorem 4: recovery along a sequence of iterates

- `Recover.lean`. Given a sequence of iterates satisfying the detector conditions, a bound on the true projection error and subspace leakage at the first terminal step, and the comparison-point, clean-tangent, clipped-score and loss bounds at each active correction, `conditional_recovery` proves that the detector reaches dimension $r$ and that the estimate at the first tolerance crossing has root-mean-square error at most $16\max(\varepsilon,\eta)/\gamma$. Here $\gamma>0$ is the clean-tangent constant, $\varepsilon$ the noise level and $\eta>0$ the tolerance. The generic step is `refine_to_tolerance`. Showing that the algorithm produces such a sequence with high probability remains outside the formalization. In `refine_to_tolerance` the radius halves at each active correction, from $\delta$, until it is at most $16\max(\varepsilon,\eta)/\gamma$; the first such step is taken, and no contraction is assumed beyond the step conditions. The measurement equation is a hypothesis of `conditional_recovery` that the proof does not use.

## Theorems 1 and 2, Section 2

- `Converse.lean`, `Prior.lean` (Section 2.2). `score_risk` turns the score inner-product identity, a second-moment bound for the score and a fourth-moment bound for the clipped estimator error into a lower bound on the normalized mean squared error and on the failure probability. The explicit constant is a corollary of the paper's argument, not a theorem of the paper. `prior` computes the cosine-squared prior and its derivative and integrates the continuous extension of its Fisher integrand; `score_slice` is an integration-by-parts identity on a finite interval with zero boundary density. `MatrixRisk.lean` carries this to the whole matrix. `regression_transfer` turns least-squares optimality and a lower bound $L$ on the design into the column bound $LX\le 4e$. `matrix_output`: let $c\le m/N$ be the fraction of corrupted columns, $C$ the bound on the score's second moment, $H$ the bound on the fourth moment of the clipped error, and $q>0$ (a local parameter, not the sampling probability) with $4C^2Hq\le 1$; if each column's bad event (a failing design estimate or a clipping exception) has probability at most $q/4$, then the mean squared error of the recovered $N\times N$ matrix exceeds $cLq/(32C)$ with probability at least $q/2$. No moment of the output is assumed. The reduction to fixed offsets and the joint score calculation are not formalized.
- `Phases.lean` (Section 2.1): frequency selection. For a frequency law with nonnegative Fourier averages that puts mass at most $p/4$ on small frequencies, a row with a clean fraction $p$ gives a good frequency with probability at least $p/4$ (`frequency`). A difference of two independent draws has nonnegative Fourier averages (`difference_law`). Under a finite error bound, a frequency with real Fourier coefficient at least $p/2$ passes the empirical test, and a frequency that passes has a coefficient of norm at least $p/8$ (`selection`). The identification of the triangular law and the discarded-mass estimate are hypotheses.

## Theorems 6 and 7, Sections 7, 11 and 12 (upper bounds)

- `Scoring.lean`: the counting step of the scoring rule (`scoring_count`, `score_product`). The no-gain estimate of Lemma 12 and the spectral discrepancy are hypotheses.
- `Graph.lean`, `Tail.lean`: the spectral condition (4), applied to indicator vectors, gives the expansion of small sets (`graph_expansion`); the two-sided tail counts follow from the local recurrence and the initial tail invariant, which are inputs (`graph_tail`, `tail_count`), and then the error bounds (`final_risk`, `product_risk`). The construction of the local estimator and the high-probability graph event are not formalized.

## Corollary 8 and Section 14

- `Boundary.lean`. `flagging` is Corollary 8 given the maximum-error bound in (2). `ambiguity` is the two-truth decision problem of Section 14 for $0<p\le 1/2$ and two candidate arrays that differ at every coordinate and have no zero entries. The error laws under the two truths may differ: under either truth each entry is clean with probability exactly $p$, the readings have the same law, and every randomized decision fails with probability at least $1/2$ under one of the truths.

## Checks

- `MinorityCleanAudit.lean` prints the axioms of every audited declaration. `scripts/check_axioms.py`, run by CI from an isolated virtual environment, requires each audited name to appear exactly once in the report with only `propext`, `Classical.choice` and `Quot.sound`.
- `scripts/build.sh`: the build used by CI. It fails on any warning, including module advisories.
- `Defs.lean` holds the shared definitions.

Lean and Mathlib v4.36.0, pinned in `lean-toolchain` and `lake-manifest.json`. The statements were written by Codex and Claude and checked by hand before formalization. Codex reviewed the mathematical scope and compared the merged statements against the proposed targets.
