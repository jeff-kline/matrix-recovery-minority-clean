# Continuous offsets, 27 December, fourth round

## What changed

The current [single manuscript](minority.pdf), Theorem 4, pp. 6–10, contains the proposed full-observation proof. The [extended derivation](stein-023.md) records the method and a tentative sampling extension in §6. The earlier structured-offset theorem remains useful because its rank and noise ranges are much better. Claude read the mathematical outline in §§1–5 in the course of developing it. The typeset proof, including explicit exponents, has not had a blind read.

For fixed positive clean fraction, an arbitrary fixed bounded error array can have continuous entries, a large operator norm, singular values matching the signal, and arbitrarily small nonzero entries. Its zeros must contain a sufficiently spread mask, for example a hidden Bernoulli clean minority. The signal has independent Gaussian factors. For log⁴ N ≤ r ≤ N^c, c small depending on the fraction, and known adaptive noise bound ε ≤ r^(−C), the proposed algorithm attains RMS O(ε+η) in polynomial time with O(1+log(1/η)) refinement rounds. Here η is a requested accuracy. Setting η=ε for positive ε gives linear stability. These powers can be extremely unfavorable. There is no finite-step exactness claim at ε=0 or uniform guarantee for fixed noise as r diverges.

## Mechanism

Spectral truncation supplies a short list of directions containing the signal space to high accuracy. Authentic directions pass residual-weighted Gaussian integration by parts tests. If extra dimensions remain, many rows supply a test direction along which the residual plus a linear predictor nearly equals the corresponding row of gross offsets. The mass of that row at zero contradicts what passing the tests implies by the Fejér kernel. No search over all directions is needed. Accumulate Gram matrices of violations. A log determinant bounds the number of iterations even when the estimated subspace rotates.

The finish uses individual absolute regressions only to restore row control. Their errors may grow polynomially in r here. One constrained Huber fit then uses clean tangent curvature and the small projection of the fixed clipped offsets to absorb that loss. The clean graph condition is important. A row quota alone can leave whole columns with no clean observations.

## Checks for the next reader

* Check integration by parts with the residual derivative still present. The projection error for SU is small in the stacked norm, not necessarily row by row. Check conditional tensor contraction over all residual coefficients, especially the order of the supremum, tensor summation and second moments.
* Check the identity b_i = αW(I−P)e_i, the scale selection and the Hilbert–Schmidt sum with different directions in different rows. The identity uses PW in the reconstructed signal, not WP.
* For the full result the manuscript uses m even as in the Taylor bound, b=10m+60, C=b+50, c=1/(8C). Double-check every power, including the neighborhood estimates in both coordinate systems of the local fit.
* For §6, the direct trace estimate on weighted measurements gives only O(K⁴) in general. Use comparison in operator norm with the ideal covariance as below. Check the random projected tensors separately.

## Phase route and context

For an independent Gaussian product nuisance on Bernoulli bad positions, the population column coefficient in the nuisance block is proportional to (1−p) exp(−t²∥b'∥²/2) divided by p+(1−p) exp(−t²∥b'∥²/2), by Gaussian integration by parts. At typical norm one the heuristic balance with exp(t²/2)√(k/N) gives (k/N)^(1/4). Converting a normalized Frobenius estimate to relative operator error costs √r, hence r=o(N^(1/3)) for k of order r under that bound. This is not a finite-sample theorem. The new proof dispenses with characteristic-function decay of the nuisance.

Priority remains open. The differentiable test identity is explicit in [Blanchard et al., Proposition 1 and Eq. (2)](https://proceedings.neurips.cc/paper/2005/file/3070e6addcd702cb58de5d7897bfdae1-Paper.pdf). [Tan and Vershynin](https://proceedings.mlr.press/v75/tan18a.html) study spectral non-Gaussian component analysis. [Diakonikolas and Kane](https://proceedings.mlr.press/v178/diakonikolas22d.html) give a lattice method in that field. [Moment-matching query bounds](https://arxiv.org/abs/2403.04744) do not establish necessity of our exponent for this matrix model. Compare [oblivious regression](https://arxiv.org/abs/2009.14774) and [oblivious PCA](https://arxiv.org/abs/2111.02966) for the robust loss steps. Priority should focus on whether the fixed row atoms already imply an efficient subspace test via existing component analysis or list-decodable regression, and on whether existing robust matrix algorithms tolerate this offset model. No negative result from this short search establishes novelty.

## Sampling trace correction

For the ideal covariance Q₀, tr Q₀ ≤ O(r K²)=O(K³). Since ∥Q−Q₀∥_op=o(1), the observed window has at most as many dimensions as Q₀ has eigenvalues ≥1/4, hence O(K³). This avoids relying on a lossless trace estimate under inverse probability weighting.
