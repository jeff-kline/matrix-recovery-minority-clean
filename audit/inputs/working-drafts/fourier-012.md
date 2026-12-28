# Phase ratios for matrix recovery with a clean minority

27 December 2026. New argument for review. Separate from the fixed-rank theorem. No regularity partitions, seed search or exponential nets are used by the estimator.

## Statement

Let M=XYᵀ/√r for independent N by r standard Gaussian matrices. Fix 0<δ<1 and p>0. Suppose log⁴ N ≤ r, r N^δ ≤ D ≤ N. Let E be any fixed real array, |E_ij|≤B for a fixed B, with at least pN zeros per row. Both E and its support are independent of X,Y. Sample entries independently with probability q=D/N, independently of E and the factors. Receive M+E on sampled entries. Even an additional adaptive perturbation of magnitude at most N^(−δ/2)/√r per reading is allowed.

The following polynomial-time randomized spectral estimator attains ||Mhat−M||_F/N = O_{p,B,δ}(1/√log N) with probability tending to one. In particular D=N allows rank up to N^(1−δ). The sampling gap over the parameter count is N^δ for any fixed δ>0. The full error array must be fixed BEFORE subsampling. Arbitrary support patterns are allowed subject to the clean row count. No column condition is needed. This is consistency in average squared error, not exact recovery. We describe the usual real spectral algorithm with elementary functions. All random draws of frequencies are independent of the data.

## Algorithm

Put a=δ/16, T=√(2a log N), τ=N^(−a)/√r. Let Z be the observed real matrix zero filled and divided by q. Let P be its top right singular projector keeping all singular values at least τN.

Draw L=C_p log N frequencies independently from the triangular law (1−|t|/T)/T on [−T,T]. Ignore |t|<pT/8. For each row i, at each retained frequency compute

    u_i(t) = (qN)^−1 Σ_{observed j} exp(it reading_ij).

Here the i multiplying t denotes the imaginary unit. Select the first t_i satisfying exp(t_i²/2)|u_i(t_i)|≥p/4. If some row has no selection declare failure. Form the real matrix R by

    R_ij = Im[exp(it_i reading_ij)/u_i(t_i)] / (q t_i)

on the sample, zero elsewhere. Output RP. Optionally truncate to rank r, at cost at most a factor two by best approximation. This uses two spectral decompositions at most and O(log N) phase evaluations per reading.

## Proof

All bounds are for sufficiently large N. In estimates with N^o(1) losses below only polylogarithms are necessary. We condition on the gross array throughout. Write b_i=x_i/√r with x_i the ith row as a column. With high probability ||X||,||Y||≤2√N, σ_min(X)≥√N/2, and all ||b_i||² differ from 1 by O(√(log N/r)), by Gaussian concentration. Norms without subscripts on matrices denote operator norm. Thus exp((1−||b_i||²)t²/2) is bounded above and below by fixed constants. In fact this exponential is 1+o(1) uniformly because r≥log⁴ N. Also ||M||_F=O(N), max |M_ij|=O(√log N).

**Selection.** Put φ_i(t)=N^−1 Σ_j exp(it E_ij) and μ_i(t)=exp(−t²||b_i||²/2) φ_i(t). The triangular law has nonnegative characteristic function (the square of a sinc), so its expectation of Re φ_i is at least p. The excluded interval has probability at most p/4. Thus each row has probability at least p/4 per draw of a retained frequency with Re φ_i≥p/2. With high probability all rows get one. Conditional on X, each row has independent Gaussian projections across columns. Hoeffding for the full phase mean, scalar Bernstein for the sampling, and |exp(itw)−1|≤|tw| give uniformly over i and the frequency list

    |u_i(t)−μ_i(t)| ≤ N^(−δ/2+o(1))

with high probability, using concentration of the sampled row counts. Consequently each selected frequency has |φ_i(t_i)|≥p/8 and |μ_i(t_i)|≥c_p N^(−a). This is simultaneous, so selection using the data is harmless provided the remaining bounds are simultaneous too.

**Sampling estimates.** Write Z0=M+E, W=Z−Z0. Conditional on X,Y and the frequency list, standard rectangular matrix Bernstein applied to independent sampled entries gives

    ||W||/N ≤ N^o(1)(1/√D + N^(−δ/2)/√r)
              ≤ N^(−δ/2+o(1))/√r.

Indeed the variance proxy is O(N log N/q) and the summand bound O(√log N/q). The adaptive contribution has this bound by maximum absolute row and column sums, since all mask degrees are at most 2D. For every fixed list frequency the same bound holds for the operator norm divided by N of the inverse-probability sampled phase array minus its full unperturbed phase array (use real and imaginary parts, and an extra T on adaptive noise). A matrix made by taking selected rows from L such errors costs at most √L in operator norm by summing squared output norms over those row sets.

We have rank P≤C_B/τ² since ||W||≤τN/2, ||Z0||_F≤C_B N. Define the full unsampled matrix

    R0_ij = Im[exp(it_i (M_ij+E_ij))/μ_i(t_i)] / t_i.

Replacing sampled phases by full ones with the selected empirical denominators costs at most N^(a−δ/2+o(1))/(τ√r)=o(1/√log N) in normalized Frobenius norm AFTER applying P, by the rank bound. Replacing the empirical denominators on full phases by μ costs at most N^(2a−δ/2+o(1)) entrywise before projection. Therefore (R−R0)P is negligible in the target norm.

**Capture.** Put U=X(XᵀX)^−1. Then Uᵀ M=Yᵀ/√r. Since E is fixed independently of X, 𝔼||XᵀE||_F² = r||E||_F². Thus ||Uᵀ E||_F=O_B(√r log N) with high probability. Using ||Z(I−P)||≤τN and ||U||_F≤2√(r/N) gives

    ||M(I−P)||_F/N ≤ C(√r τ + √(r/N) log N + √r ||W||/N).

Indeed write M=X Uᵀ(Z−E−W). The right side vanishes polynomially.

**Removing the nuisance.** For each fixed list frequency and row satisfying |φ_i(t)|≥p/8, define row vectors

    β_ij = Im[exp(it E_ij)/φ_i(t)] / t,
    ξ_ij = R0_ij(t) − β_ij − M_ij.

Here R0(t) uses t everywhere in the row. Conditional on X and the list, the ξ_ij are independent over j, have mean zero and second moments O_{p}(N^(2a)). Crucially

    Σ_j E[y_j ξ_ij | X,t] = 0.

Indeed E[y exp(it bᵀ y)]=it b exp(−t²||b||²/2), so the covariance of y_j with R0_ij(t) is b_i Re[exp(it E_ij)/φ_i(t)], averaging exactly to b_i. No cancellation across rows is needed.

Let Ξ be the matrix of selected ξ rows. Uniformity over selection costs at most summing squared norms over the L candidates, setting invalid candidates to zero. For each fixed t and row the preceding identities give

    E||E ξ_i||² ≤ C N^(2a)||E||_F²,
    E||Yᵀ ξ_i||² ≤ C N r N^(2a).

The second inequality follows by subtracting the individual vector means (their sum is zero) and using the Gaussian fourth moments. Vectors ξ_i in these displays are transposed rows. Thus using M=XYᵀ/√r and Markov with logarithmic slack,

    ||Ξ Z0ᵀ||_F ≤ N^(3/2+a+o(1)),       ||Ξ||_F ≤ N^(1+a+o(1)).

For the adaptive right projector we now have the deterministic inequality

    ||Ξ P||_F/N ≤ (||Ξ Z0ᵀ||_F + ||Ξ||_F ||W||)/(τ N²)
                ≤ N^(2a+o(1))(√(r/N)+N^(−δ/2)).

This is polynomially small. The selected β matrix has entries O_{p}(1/T), hence projection costs at most O_{p}(1/T) in normalized Frobenius norm. Combine R0=M+β+Ξ with the sampling and capture estimates. This completes the argument.

**Scope.** The rank range in this version is log⁴ N through D N^(−δ). The assumption on complete gross errors can be relaxed to ||E||_F=O(N) for full observation, since the Bernstein bound on the sampled gross array then drops out. The clean minority can be placed arbitrarily. No claim of priority, finite precision bit complexity, or uniform linear noise stability.

## Refinement with an explicit sample overhead

The same estimates appear to permit D≥r log¹⁶N and |w|≤1/√D. Here are details so that the logarithmic losses can be checked separately. Write l=log N, H=(D/r)^(1/16), set T²=2 log H and τ=1/(H√r). Keep r≥l⁴. On the good event all sampled row and column counts are ≤2D. The mean errors are O(√(l/D)) by scalar Bernstein and the phase derivative bound. For each candidate frequency the normalized sampling operator error is O(√(l/D)) for phases, and O_B(l/√D) for Z, by matrix Bernstein using max |M|≤C√l. Adaptive errors add at most O(T/√D) and O(1/√D), respectively. Row selection adds a factor O(√l) to the phase bound. Therefore:

* selection succeeds since H√(l/D)=o(1), and rank P≤C_B H²r since l√(r/D)H=o(1).
* sampled-to-full errors are O(H²l√(r/D)+H²√(l/D)).
* capture costs O_B(1/H + l√(r/N) + l√(r/D)).
* Summing squared residual bounds over L candidates and using Markov with failure O(1/l) gives ||Ξ Z0ᵀ||_F≤C_B l H N^(3/2), ||Ξ||_F≤C l H N. Thus the projected centered error costs O_B(H² l√(r/N) + H² l²√(r/D)).
* These terms apart from 1/H are bounded by C_B l²(D/r)^(−3/8), which is o(1/T). The deterministic bias is O_p(1/T), where the subscript denotes dependence on the clean fraction.

The resulting normalized RMS is O_{p,B}(1/√log(D/r)). This is a separate strengthening of the proof sketch and has not been independently examined. One may use a continuous spectral cutoff, zero below τN/2, one above τN, between zero and one elsewhere, to avoid the need for an exact singular value comparison. The projector estimates then use its support projector at τN/2 and ||Z(I−P)||≤τN, both valid. Inverse-polynomial arithmetic error in phases well below the displayed tolerances can be absorbed by the strict selection margins. A bit-complexity analysis is outside this note.

## Closest checks so far

Spectral preprocessing has prior art. See [Feldman on transformed spiked matrices](https://arxiv.org/abs/2311.02040) for a white-noise model and [Jung, Chung and Lee](https://proceedings.mlr.press/v139/jung21a.html) for rank-one detection. A short title and abstract screen is insufficient to establish priority. The distinctive candidate mechanism here is the empirical characteristic-function ratio per row combined with projection onto the raw readings' right singular subspace. Compare also the earlier [fixed-rank priority record](PRIORITY.md). A full search on robust spectral estimators, phase methods and non-Gaussian deconvolution is still needed.
