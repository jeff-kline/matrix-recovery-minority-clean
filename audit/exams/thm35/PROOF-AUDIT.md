I've finished checking both proofs by hand. The report is below.

STAGE: PROOF-AUDIT
VERDICT: VERIFIED

CLAIM:
- **Theorem 3** (`discrete`, main.tex:389–400), exactly as stated:
  - **Hypotheses:** r ≥ log⁴N and r²log²N = o(min(D, D³/N)). The mask is Bernoulli with density D/N. The offsets lie in a known fixed finite set, or in a fixed finite union of cosets of PZ. They may depend on the mask but not on the factors. The perturbation w is adaptive with ε ≤ c/r, where c depends on the set.
  - **Claims:** (i) every observed offset is decoded exactly with high probability, uniformly over w; (ii) with full observations the maximum entry error is at most ε; (iii) at ε = 0, M is recovered exactly.
- **Theorem 5** (`modes`, main.tex:773–786), exactly as stated:
  - **Hypotheses:** log⁴N ≤ r = o(√(N/log N)). A is deterministic with rank k = o(√r), a ≤ |A_ij| ≤ L and σ_k(A) ≥ aN/√k. H is Bernoulli(p) and independent of everything else. ε ≤ c/r.
  - **Claims:** (i) H is identified exactly with high probability, uniformly over w; (ii) the RMSE after s refinement steps is at most C(2^{-s}+ε); (iii) at ε = 0, nuclear norm completion recovers M exactly.
- **Scope of the verdict.** Claims (i) and (ii) of each theorem are fully checked. Claim (iii) of each theorem is checked conditionally on one external theorem, \cite[Thm 1]{completion}; see DEPENDENCIES.

EVIDENCE:

**Theorem 3, checked step by step:**
1. **Construction of g** (main.tex:403–412).
   - Hermite interpolation at distinct points on the circle is valid. The map from ζ-derivatives to x-derivatives is triangular with diagonal entries (iωζ)^m ≠ 0. Taking real parts keeps the real data (0, 1, 0, 0).
   - Multiplying the coefficients by e^{ω²/2} gives E g(a+G) = h(a). Every coefficient involved is finite.
   - g has period P, so unbounded lattice offsets cause no problem.
2. **Bias** (main.tex:420–440).
   - At variance 1+δ, the derivative with respect to variance is ½g''. Since h'' = h''' = 0, this gives E g = O(t²), E g' = 1+O(t²) and E g'' = O(t). These match the text.
   - The covariance expansion E[f₁(G₁)f₂(G₂)] = Σ ρⁿ/n! E f₁⁽ⁿ⁾ E f₂⁽ⁿ⁾ gives product mean ρ + O(t³). The variance-dependent factor (c(v)−1)·u^T v is itself O(t³), so the Stein step remains valid.
   - Gaussian integration by parts in x_k gives (u^T y_j / r)·E g' = (M_ij/r)(1+O(t²)).
   - The scaled bias is O(rt³ + √(log N)·t² + rN^{-6}). With r ≥ log⁴N, rt³ = O(log^{-1/2}N) → 0.
3. **Concentration** (main.tex:442–449).
   - The middle edges have k ≠ i and ℓ ≠ j, so they are independent of the two stars.
   - In the bounded-differences step, x_k changes the average by at most 2r‖g‖³_∞·d_k/m.
   - Σ c_v² = O(r²b/m), because Σ d_v = 2m.
   - With b/m = O(1/D + N·log N/D³), the fluctuation is o(1) exactly under the stated r²log²N = o(min(D, D³/N)).
   - Each pair's tail bound holds conditionally on the mask and offsets, so the result is uniform over mask-dependent offsets. This agrees with the convention at main.tex:116.
4. **Perturbation and rounding** (main.tex:451–454).
   - Each path changes by at most 3r‖g‖²_∞·Lip(g)·ε = O(c), deterministically. So the bound is uniform over adaptive w.
   - The total error is o(1) + O(c) + c/r, which is below Δ/2 for small c. Δ > 0 because the cosets are distinct and finite in number.
   - Claim (ii) is then immediate: the estimate Z − Ê equals M + w.
5. **Exact completion** (main.tex:454–458).
   - The coherence bound is ‖x_i‖²/σ_min(X)² ≤ (1+o(1))r/N, so μ₀ = O(1).
   - D ≫ r²log²N ≫ r·log²N.
   - The mask is independent of M.

**Theorem 5, checked step by step:**
1. **Decomposition.** J − H = qJ + (pJ − H), so Z = M + qA + W + w. W has independent, centred entries bounded by L, which gives ‖W‖ = O(√N).
2. **Perturbation lemma** (main.tex:800–821).
   - Wedin's theorem gives sinΘ = O(√d·δ), because σ_{d+1}(T) = 0 and δ = o(1/√d).
   - The representation S·V̂ (Û^T S V̂)^{-1} Û^T S reproduces P_d(Z) for S = Z and T for S = T.
   - I telescoped the three terms myself. Each is O(√d·β + d·δ), with ‖A_Z‖, ‖A_T‖ = O(√d/N) and ‖A_Z − A_T‖ ≤ ‖A_Z‖‖A_T‖‖Û^T F V̂‖ = O(dδ/N).
3. **First application** (d = k).
   - The scale is δ = O(1/√r), and δ√k → 0.
   - The noise level is β = O(√((k + log N)/N) + ε). Given x_i, the projected rows of M are N(0, ‖x_i‖²/r · I_k), and a net of size 5^k suffices for W.
   - The resulting error is O(k/√r) + o(1). This is the only place k = o(√r) is used, and it is enough.
4. **Second application** (d = r+k).
   - Factoring through [X/√N, U_A] and [Y/√N, V_A], whose cross blocks are o(1), gives σ_{r+k}(T) ≳ min(N/√r, qaN/√k) ≍ N/√r.
   - The row space of T depends on Y, but W is independent of Y. So a net of size 5^{r+k} gives β = O(√(r/N) + ε).
   - The resulting error is O(r/√N + rε) = o(1) + O(c).
   - Thresholding at a/2 then separates clean entries (|residual| < a/3 + ε) from corrupted ones (|residual| > 2a/3 − ε).
5. **Refinement** (main.tex:847–883).
   - ‖M₀ − M‖_F ≤ 2√(2r)·(O(√(N log N)) + Nε/p), which is at most (o(1) + O(c))·σ_r(M), since r√(log N/N) → 0 and rε ≤ c.
   - Matrix Bernstein with leverage scores O(r/N) gives ‖P(𝒜−I)P‖ ≤ 1/16, using r·log N = o(N).
   - Best approximation gives ‖E'‖² ≤ 2⟨E', (I−𝒜)E + 𝒜w⟩. The sign is correct with E = M_s − M.
   - The Schur-complement bound ‖E₂₂‖_F ≤ ‖E₂₁‖‖E₁₂‖_F · 2/σ ≤ e²/σ holds.
   - Splitting into tangent and normal parts gives main.tex:878. Together with Nε/σ ≈ √r·ε → 0, induction gives RMSE ≤ 2^{-s}·O(r^{-1/2}) + O_p(ε).

**Vacuity.** Both theorems have instances meeting every hypothesis.
- Theorem 3: r = log⁴N with D = N.
- Theorem 5: A = a·(H_k ⊗ J_{N/k}), the Hadamard-block example from INITIAL.md. I rechecked that it satisfies σ_k = aN/√k.

COVERAGE:
- **Checked:** every inference in main.tex:402–458 and 788–883. This includes all exponent bookkeeping, both regimes D ≷ √N, and which events are uniform in w, in the offsets, and in A. For A, the bounds use only boundedness and rotational invariance.
- **Spot checks:** the parameters used by the procedures match what the statements say each procedure is told. Theorem 3 uses the set and r. Theorem 5 uses k, r, a and p.
- **Not checked:**
  - The bit-level or numerical exactness of solving the nuclear-norm program "in polynomial time". The conventions at main.tex:96–100 disclaim this.
  - The statement of \cite{completion} against the source itself.

DEPENDENCIES:
- **Inside the manuscript:** only the model and conventions (main.tex:90–116). Neither proof uses Theorems 1, 2 or 4. "As before" at main.tex:883 refers to Theorem 3's use of the completion theorem.
- **Standard tools, recalled rather than looked up:** Chernoff, McDiarmid, Hoeffding with nets, Wedin, matrix Bernstein, Stein's lemma, the Gaussian covariance expansion, and Gaussian singular-value bounds. All are used within their usual hypotheses.
- **Open obligation:** \cite[Thm 1]{completion} (Chen, arXiv:1310.0154). I recall it as: Bernoulli sampling with p ≥ c₀μ₀r·log²n/n and standard incoherence μ₀ only implies exact recovery with high probability. I checked the substituted hypotheses against that recalled form, not against the source, because web access was not allowed. Only claim (iii) of each theorem depends on it.

ERRATA (none threatens either stated result):
1. **Documentation**, main.tex:776, 784, 394.
   - The statements do not say what the constants depend on. From the proofs: c in Theorem 5 depends on a, L and p; C in Theorem 5 depends on p only; c in Theorem 3 depends only on the set (Δ and the norms of g).
   - The statements also leave implicit that the high-probability events do not depend on w, E or A. The proofs show this, which settles the two ambiguities raised in INITIAL.md.
2. **Documentation**, main.tex:399. "Unobserved entries" means the entries of M, not offsets.
3. **Documentation**, main.tex:420, 444–445, 790, 857, 866. Symbols are reused with new meanings:
   - t, m, b (which clash with Section 1's m and b_i);
   - q (redefined as the bad-entry probability, against Section 1's q = D/N);
   - P (both best approximation and the tangent projector);
   - E (both the iterate error and the offsets).
4. **Documentation**, main.tex:880–881. The constant there is really (2/p + o(1))·Nε, not 2Nε/p. This is harmless.
5. **Sharpening**, main.tex:427–433. The cubic remainder can be improved to O(t⁴), because the cubic term is ρ³·O(t²). The stated O(t³) is enough.

EXPOSURE:
- **Read:** main.tex lines 1–480 and 700–899, plus a grep of all labels and bibitems; INITIAL.md, which is sealed and was not edited.
- **Not opened:** PROOF-AUDIT.md, STATEMENT.tex, prompt*.txt, the *.err and *.started files, and INITIAL.sha256.
- **Tools:** no code execution and no web access.

RESOURCES: One analysis pass by hand. Tool use was file reads and one grep only, about 0 CPU seconds. No enumeration was done.
