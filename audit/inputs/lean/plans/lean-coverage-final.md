# Lean coverage, value and effort

28 December 2026 · [Strict CI](https://github.com/jeff-kline/matrix-recovery-minority-clean/actions/runs/52213301518) · [Audited source](https://github.com/jeff-kline/matrix-recovery-minority-clean/tree/c30327c5cf75e2f676f829f1dfe1a3cdb3328675/lean/MinorityClean) · [Guide](https://github.com/jeff-kline/matrix-recovery-minority-clean/blob/338d8a737027bf465b8ab7d7b5597c1cc5312839/lean/README.md)

The public CI run passed on the combined proof tree at `c30327c`. All 71 names in the axiom audit occur once. The strict check allowed only Lean’s three standard axioms. The statements cover parts of five of the seven numbered theorems, Corollary 8 given its maximum-error hypothesis, and the fixed-matrix decision obstruction. None of the seven theorems has a complete Lean proof.

## What the second pass bought

- **Theorem 4.** [Conditional recovery](https://github.com/jeff-kline/matrix-recovery-minority-clean/blob/c30327c/lean/MinorityClean/Recover.lean) proves that the detector reaches dimension r and the first estimate meeting the stopping rule has RMS error at most 16 max(ε, η)/γ. The hypotheses specify detector conditions, projection and leakage bounds, and inequalities for the active fits. The stopping times, per-step improvement and final output error follow from those inputs. Proving that the algorithm produces such a run with high probability remains open in Lean.
- **Theorems 1–2.** [Matrix error](https://github.com/jeff-kline/matrix-recovery-minority-clean/blob/c30327c/lean/MinorityClean/MatrixRisk.lean) turns the regression obstruction into a positive lower bound on the probability of a nonvanishing whole-matrix mean squared error. It uses the score and moment assumptions, least-squares comparison, a lower design bound and control of exceptional events over a positive fraction of columns. It imposes no moment bound on the matrix output. The joint score calculation and passage from a random prior to fixed offsets remain outside the proof.

## Completed work

Value measures my assessment of how much the proof strengthens confidence in the main claims. Effort is measured by Lean source lines, including definitions, comments and whitespace. The 30 files in `lean/MinorityClean/` are counted once each. The import list, audit driver and CI scripts are excluded. The two proof writers worked concurrently. Counts are unsuitable for estimating a percentage of mathematics verified.

| Component | Value | Lines | Audited declarations |
|---|---|---:|---:|
| Thm 4. Scalar detection and parameter choices | Very high | 757 | 6 |
| Thm 4. From extra dimension to ambient tensor-test violation | Very high | 1,040 | 28 |
| Thm 4. Rank, initialization inequality and stopping | High | 471 | 9 |
| Thm 4. Absolute regression, tangent bounds, clipping and Huber step | Very high | 559 | 7 |
| **Thm 4. Combined recovery on the stated event** | **Very high** | **191** | **2** |
| Thms 1–2. Frequency selection, prior calculation and score inequalities | High | 377 | 7 |
| **Thms 1–2. Regression transfer to a matrix error probability** | **Very high** | **190** | **3** |
| Thms 6–7. Multiscale scoring, graph expansion and refinement tails | High | 370 | 7 |
| Corollary 8 and §14. Flagging and fixed-matrix ambiguity | High for the effort | 88 | 2 |
| **Total** | | **4,043** | **71** |

The extended pass added 381 lines and five audited declarations to the [initial inventory](lean-coverage-081.md). Reusing the existing lemmas made both joins cheaper than my estimates. The matrix extension covers the regression transfer, and leaves the full joint-density calculation open.

## Open work

These are rough planning judgments. The ranges may be wrong by multiples, overlap across rows and should not be summed. Probability infrastructure and the precise statement are the main sources of uncertainty.

| Component | Value | Estimated additional effort |
|---|---|---:|
| Thm 4. Show that true directions pass uniformly over data-dependent choices | Very high | 3,000–10,000+ lines |
| Thm 4. Other Gaussian, mask and subspace perturbation estimates and fit construction | High | 2,000–6,000+ |
| Thms 1–2. Joint score calculation, design probability and fixed-offset reduction | Very high | 1,000–3,000+ |
| Thms 1–2. Spectral estimator and sampling bounds | High | 3,000–10,000+ |
| Thms 6–7. Local fitting, score compression, no-gain argument and sharp threshold converse | Very high | 5,000–15,000+ |
| Thms 3 and 5. Known and structured offsets | Medium | 2,000–6,000+ |
| Runtime analysis and unchecked appendix | Lower priority | Several thousand or more |

## Recommendation

Stop this formalization pass. Seek independent mathematical review of the uniform true-direction bound before committing to a larger probability project. Keep the current assumptions visible in the release records.

## Review trail

[Original plan](lean-031.md) · [Integrated recovery target](Recovery085.lean) · [Matrix output target](MatrixOutput088.lean) · [Static source check](verify-targets.mjs)

Codex designed the targets, reviewed the scope and compared the merged statements against those targets. Claude managed the implementation and integration. The local static check found 78 matching definitions after ignoring whitespace and comments, one parenthesization correction and six targets stated directly in theorem headers. Those are comparison counts. The 71 audited declarations are counted independently. GitHub Actions ran the Lean compiler and the axiom audit.
