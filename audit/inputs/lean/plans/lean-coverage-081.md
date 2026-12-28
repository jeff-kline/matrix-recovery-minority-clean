# Lean coverage, value and effort

Matrix recovery with a clean minority · 28 December 2026 · [Audited source](https://github.com/jeff-kline/matrix-recovery-minority-clean/tree/3fdd9d5fa30f72341d1334c64cb54cc71f72558b/lean/MinorityClean) · [Strict build](https://github.com/jeff-kline/matrix-recovery-minority-clean/actions/runs/52210906006) · [Guide](https://github.com/jeff-kline/matrix-recovery-minority-clean/blob/2230fbafc9a5766c37c1a4ce55c2cb9bac716e5f/lean/README.md)

The combined build passed on commit `3fdd9d5`. Fifty of the 66 declarations selected for axiom checks concern Theorem 4. Lean checks parts of five of seven theorem proofs, Corollary 8 under the input maximum-error bound, and the fixed-matrix decision obstruction. None of the seven theorems has an end-to-end formalization. No percentage of a mathematical proof follows from a line or declaration count.

## Completed work

Value is my assessment of the confidence each component adds to the main claims. Effort here measures implementation size in source lines, including definitions, comments and whitespace. The 28 modules under `lean/MinorityClean/` are counted once each. The import list, audit driver and CI scripts are excluded. The two proof writers worked concurrently, so a per-component duration cannot be read from the wall clock. The first public proof run began at 01:35 UTC. The strict integration run ended at 02:40 UTC.

| Component | Value | Lines | Audited | Modules |
|---|---|---:|---:|---|
| Thm 4. Scalar detection and parameter choices | Very high | 757 | 6 | Defs, Fourier, Parameters, Recursion, Remainder, Scalar |
| Thm 4. From dimension surplus to a violation in the actual ambient tensor tests | Very high | 1,040 | 28 | Ambient, Amplify, Assembly, Columns, Frames, Residuals, Tensor, Theorems |
| Thm 4. Rank, finite initialization error and stopping | High | 471 | 9 | Leakage, Stop, Stopping |
| Thm 4. Regression, tangent transfer, clipping and one Huber correction | Very high | 559 | 7 | Clip, Huber, Regression, Tangent |
| Thms 1–2. Frequency selection, prior calculation and conditional lower bound | High | 377 | 7 | Converse, Phases, Prior |
| Thms 6–7. Multiscale scoring, graph expansion and refinement tails | High | 370 | 7 | Graph, Scoring, Tail |
| Corollary 8 and §14. Flagging and fixed-matrix ambiguity | High for the effort | 88 | 2 | Boundary |
| **Total** | | **3,662** | **66** | **28 modules** |

## Open work

These are rough planning estimates of additional Lean source lines. They are neither bids nor measured effort. Dependency gaps and the exact choice of statement could change the larger estimates by multiples. The rows overlap, especially for concentration and spectral results. No additional implementation was commissioned in this list.

| Component | Value | Estimated effort |
|---|---|---:|
| Thm 4. Integrate initialization, repeated correction and stopping tolerance under a specified good event | Very high | 500–1,500 lines |
| Thm 4. Show that true directions pass the tests uniformly over data-dependent choices | Very high | 3,000–10,000+ |
| Thm 4. Remaining Gaussian, mask and perturbation estimates | High | 2,000–6,000+ |
| Thms 1–2. Joint score calculation and regression reduction | Very high | 1,000–3,000+ |
| Thms 1–2. Spectral estimator and sampling estimates | High | 3,000–10,000+ |
| Thms 6–7. Local fit, score compression, no-gain lemma, threshold lower bound and related probability estimates | Very high | 5,000–15,000+ |
| Thms 3 and 5. Known and structured offsets | Medium | 2,000–6,000+ |
| Runtime analysis and the paper's unchecked appendix | Lower priority | Several thousand or more |

## Recommendation

First connect the verified parts of Theorem 4 to a single deterministic recovery guarantee on a precisely stated good event. Require explicit inequalities on the inputs, including the iteration and optimization tolerances. The resulting theorem should conclude an error bound on the output and should expose exactly which probabilistic inputs remain necessary. The main research challenge after that is uniform control of the tests when the tested space is selected from the observations.

## Review trail

The original plan is [031](lean-031.md). The mathematical interfaces and revisions were exchanged with Claude in this directory. The source comparison used [verify-targets.mjs](verify-targets.mjs) against the merged SHA. It checks names, target text and placeholder markers. It does not run Lean. The public CI build supplies the compiler and axiom checks. Claude integrated the two writers' work. Codex designed the targets, reviewed the statements and checked release evidence. The source and audit report should travel together in the eventual versioned release.
