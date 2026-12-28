# Single paper · mathematical handoff 026

The active technical draft is [minority.tex](minority.tex) and its [28-page PDF](minority.pdf). This supersedes the earlier presentation in this index. [Checksums](handoff-026.sha256) identify the version passed to Claude. The self-contained source needs no data files or external bibliography.

## Build

From this directory, build into a fresh output directory to keep the handoff intact.

```sh
mkdir -p build/replay026
for pass in 1 2 3
do
  pdflatex -no-shell-escape -interaction=nonstopmode -halt-on-error -output-directory=build/replay026 minority.tex || exit 1
done
```

The assembled PDF was built with three passes, checked for LaTeX warnings and rendered for inspection. The PDF hash identifies that build. Rebuilding can change timestamp metadata.

## What Claude receives

| Pages | Contents | Proof status |
| --- | --- | --- |
| 2–6 | Theorems 1–2. Spectral consistency, sharp magnitude threshold, truncated tail criterion and converse | Unexamined |
| 6–7 | Theorem 3. Decoding offsets in a known finite set or union of lattice translates | Unexamined |
| 7–11 | Theorem 4. Residual-weighted Gaussian tests and linear stability for bounded offsets under full observation | Unexamined. Informed review of the working proof only |
| 11–12 | Theorem 5. Two singular value truncations for low-rank offset arrays with a gap | Unexamined |
| 13–23 | Theorems 6–7, Corollary 8. Fixed-rank results including sharp thresholds, necessity, deterministic graph conditions and fast implementation | Earlier proof internally examined |
| 23–24 | Hadamard mask, fixed truth, one-sided variation, maximum error, absolute-loss competitor | Earlier examples examined. One-sided variation and loss comparison unexamined |
| 25–26 | Prior work and open problems | Priority unresolved |
| 26–28 | Appendix A. Partial observations and growing amplitudes in the Gaussian stability argument | Unchecked candidate, outside main claims |

The fixed-rank text from the first model equation through the end of its converse is unchanged from [recovery.tex](recovery.tex). The [core](cold-audit-006a.md) and [delta](cold-audit-007.md) audits concern the earlier versions only. All review labels refer to mathematical examination, not priority. See the [bounded literature review](PRIORITY.md) and [Stein comparison](continuous-022.md) for leads. Historical notes retain their original page numbers and theorem numbers. The [geometry notes](distance-extension.md) belong to the earlier alternative and do not supply claims in this matrix paper.

## Priorities before release

1. Independently examine the actual Theorem 4 proof, especially the uniform tensor estimate, averaged projection error, degree and power choices, detection argument, and Huber correction. Check Theorems 1–3 and 5 separately. The first projection term in Section 1 now includes the missing factor H from division by the singular cutoff. Its bound still vanishes at the claimed rate.
2. Keep the three clean-mask assumptions separate. A quota per row suffices for consistency. Theorem 4 uses a spread clean graph with both row and column degree bounds. The fixed-rank theorem allows offsets chosen after sampling, independently of the factors. Theorem 4 assumes full readings, polynomially small adaptive perturbations, and a small rank exponent. At zero noise it gives arbitrary precision.
3. Review precedence in non-Gaussian component analysis, transformed spectral estimation, oblivious outliers and modulo sampling. Section 14 includes the prescribed-sign transfer below one half. The differential identity itself is prior work.
4. Check Appendix A independently or remove it for release. Questions in Section 15 are research directions. The handoff includes no publication action.
