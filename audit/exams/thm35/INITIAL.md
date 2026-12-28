STAGE: INITIAL
VERDICT: NOT-BROKEN
EVIDENCE:
I found no counterexample, contradiction or proven missing hypothesis for either theorem. These are the exact probes and what each showed:

1. **Can the hypotheses be met at all? (both theorems)**
   - Theorem 3: take r = log⁴N and D = N. Then r² log²N = log¹⁰N = o(N) = o(min(D, D³/N)), so the conditions hold. If D < √N, the binding condition is D³ ≫ N·r² log²N, which needs D ≫ N^{1/3}. That range is non-empty.
   - Theorem 5: take A = a·(H_k ⊗ J_{N/k}), where H_k is a k×k Hadamard matrix. Every entry has |A_ij| = a, the rank is k, and every singular value equals aN/√k. So σ_k(A) ≥ aN/√k holds. Any r with log⁴N ≤ r = o(√(N/log N)) and k = o(√r) completes an admissible instance. A general consistency check also passes: aN ≤ ‖A‖_F ≤ LN is compatible with a < L.

2. **Theorem 3, lattice case: offsets differing by a whole integer vector (aliasing).** Allowing E to be any element of Z (or of a finite union of translates of Z) means a successful decoder must effectively recover M from (M + w) mod 1. I tried M' = X(Y + 1bᵀ)ᵀ/√r, with b chosen so that Xb/√r lies within 2ε of a nonzero integer vector m in max norm. Such b exists because, for generic X, the set XRʳ + Zᴺ is dense in Rᴺ. Then E' = E − m1ᵀ is still admissible, and splitting the residual d1ᵀ between w and w' keeps both bounded by ε. So the two explanations give identical observations pointwise.
   - Why it fails: b has to be astronomically large (on the order of (1/ε)^{N/r}). So Y' is an atypical draw, and a decoder that knows the Gaussian model separates the two. For example, when E is constant along rows, the row means of z equal eᵢ + O(1/√N) + avg(w), and rounding recovers eᵢ.
   - A small b fails as well. Any rank-r change that moves one entry by a constant δ forces a change of order δ/√r in other entries of that row. The perturbation budget c/r cannot absorb that.

3. **Theorem 3: offsets that mimic the low-rank signal.**
   - S = {−1, 1} with E = H_r ⊗ J_{N/r} has the same rank and spectrum as M. The frequency-½ phase map e^{iπz} = −e^{iπM} removes E entirely.
   - S = {0, 1, √2} with E constant on blocks: no single lattice makes S one coset. Inside each block of size N/r, however, z − sJ has rank r only at s = s_b. A wrong s adds a singular value of order |Δ|·N/r, far above the perturbation's εN/r.
   - E independent across entries from a finite set: principal components plus rounding recover it.

   None of these produced ambiguity.

4. **Theorem 5: swapping the roles of clean and corrupted entries.** The triple (H', A', M') = (J − H, −A, M + A) reproduces Z exactly. It is excluded because M + A has rank r + k and the procedure is told r. (When p = ½ the known clean fraction does not rule it out.)
   - I also checked compensated changes M' = M + Δ, A' = A − Δ. These need Δ ≈ 0 on the clean entries while keeping both ranks. For fixed A and a random M, I found no such Δ.

5. **Theorem 5: is exact identification of H plausible?** The noise ‖M‖ ≈ N/√r is much smaller than σ_k(qA) ≥ qaN/√k because k = o(√r). The singular vectors of A are spread out: |V_jm| ≤ L√k/(a√N). The rank-r estimation error per entry is about L√(r log N / N) → 0. The adversarial w moves estimates by about c/√r. Every one of these is small against the classification margin of a/2. The model also prevents the corrupted entries from being invisible, since |A_ij| ≥ a.

6. **Trivial consequences.** With full observations and every offset recovered exactly, the estimate z − E has error exactly w, so the claimed maximum entry error ε is immediate. The claims of exact recovery at ε = 0 rest on standard completion conditions. In Theorem 3, D ≫ r² log²N comfortably exceeds the usual r·polylog requirement. In Theorem 5, the clean fraction p is fixed and r = o(√N).

COVERAGE:
- **Tried:** whether the hypotheses can hold; aliasing through integer offsets (Kronecker density); offset sets with no common lattice; offsets that are low-rank, spectrally matched or block-constant; the clean/corrupt swap; compensated changes to the low-rank parts; the size of adversarial perturbations against the margins; the regimes D < √N and D ≥ √N.
- **Unchecked:**
  - Whether a polynomial-time procedure exists for unbounded lattice offsets drawn from translates with incommensurate differences, when the offset pattern is adversarial and structured. I only argued that the information is sufficient in particular patterns.
  - Whether the factor D³/N is sharp.
  - What the constant C in Theorem 5 depends on.
- **Statement-level ambiguities, not refutations:**
  - Theorem 3 does not say that its probability bound is uniform over offsets. With unbounded lattice offsets, the convention of uniform consistency from Section 1 would then be doing real work.
  - In Theorem 5 it is unclear whether "simultaneously for all allowed perturbations" also covers the claim that H is identified exactly, or only the error bound.
  - The constants c (Theorem 3) and C (Theorem 5) do not say whether they may depend on L or on how many lattice translates there are.

DEPENDENCIES: I used standard facts from memory without checking them against sources. They are: Davis–Kahan perturbation bounds; operator norms of random and sparse random matrices; Kronecker density of generic subspaces modulo Zᴺ; and sample-complexity conditions for nuclear-norm completion.

EXPOSURE: I read only STATEMENT.tex. I did not open INITIAL.md, prompt1.txt, stage1.err or stage1.started. I used no proofs, no code execution and no web access.

RESOURCES: A single analysis pass done by hand, with no computation (0 CPU seconds of tools beyond file reads).
