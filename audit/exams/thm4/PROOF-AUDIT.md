STAGE: PROOF-AUDIT
VERDICT: VERIFIED
CLAIM: Theorem 4 (`\label{stable}`, main.tex 471–492), exactly as stated. Here p∈(0,1) and B<∞ are fixed, log⁴N ≤ r ≤ N^c, and every entry of Z = M+E+w is observed (line 465). E satisfies |E|≤B and is fixed independently of X and Y. The zeros of E contain a mask H with every row and column degree ≥ pN and ‖H−ρJ‖_op = o(N/r). The procedure is told r, p, the noise bound ε ≤ r^{−C} and the tolerance η. It does not use B, ρ or H. The claim is that it achieves ‖M̂−M‖_F/N ≤ C_p(ε+η) with high probability, simultaneously for all |w_ij| ≤ ε, in O(1+log(1/η)) refinement rounds. The Bernoulli-mask corollary (lines 479–480) is included. Appendix A is excluded.

EVIDENCE:
I rebuilt every load-bearing step by hand. The proof is compressed but closes. No step failed when reconstructed; the errata below are about documentation and possible sharpenings.

**Initialization (lines 507–668)**
- **Exponents.** With b=10m+60, C=b+50 and c=1/(8C), r^{b+30}N^{−1/4} ≤ N^{−1/8}, and r^{b+30}ε ≤ r^{−20}. So r^b h = o(r^{−30}) holds (line 514).
- **Covariance bounds (lines 518–520).** ‖U^TU−I‖ = O(√(r/N)). Each U^T d_j is Gaussian with covariance ≤ B²r²/N, giving O(r/√N) after a union bound. The expected squared norm E‖⟨d_j y_j^T⟩‖²_F is O(B²r²/N). All are O(r²h).
- **Window projector S (line 531).**
  - ‖(I−S)U‖ ≤ 2‖(Q−I)U‖, because |λ−1| ≥ 1/2 outside [1/2, 2].
  - rank S ≤ 2 tr Q = O(r).
  - S ⪯ 2Q gives α²‖Se_i‖² ≤ 2N^{−1}Σ_j Z_ij² = O(1+B²).
- **Pass bound (eq. stein-pass, lines 556–599).**
  - Gaussian integration by parts in y_jk: ∂R_ij = (αe_i − l)^T U e_k. This cancels the third bracket term exactly when l = αWe_i.
  - The discrepancy between u^T t_j and y_jk has root mean square O(r²h).
  - Uniformity over data-dependent W works because every average has the form ⟨H_j e^{−iωl^T t_j}⟩ with ‖l‖ ≤ max_i α‖Se_i‖ = O(1), and l^T u factored out.
  - Contraction applies with ψ_j(y) = h_j(cos(y/|h_j|) − 1), which is 1-Lipschitz. The sign second moments follow from Efron–Stein. Bounded differences over columns follow because the columns are independent given X and E. Truncation at ‖y_j‖ ≤ 3√r costs e^{−cr}, which is superpolynomially small since r ≥ log⁴N.
  - The w-perturbation bound is deterministic. Replacing U by SU uses (I−W)(I−S) = I−S, valid because W ⊆ S, together with Σ_i α²‖e_i^T(I−S)U‖²/N = ‖(I−S)U‖²_F/r.
- **Detection (lines 603–652).**
  - tr(W(I−P)) ≥ dim W − r ≥ 1. With max s_i = O(1), this gives Ω(N/r) rows with s_i ≥ 1/(2√r).
  - The identity at line 612 is exact.
  - Discarding rows whose root mean square exceeds r^{−2} removes at most N·r⁴·o(r^{−40}) rows.
  - Contracting with v^{⊗a} gives g^{a+1} − a g^{a−1}, and the residual term vanishes because v ∈ W.
  - The moment recursion μ_{a+1} = aμ_{a−1} + O(κ) matches Gaussian moments. Taylor expansion with λ ∈ [1, 2) gives the bound e^{−ℓ²/2} + p/8. The Fejér kernel then averages below 3p/8 < p/2.
  - On the other side, zeros of E give a lower bound of at least p − L·r^{−2}·4√r. Negative frequencies follow by conjugation.
  - The Frobenius norm summed over rows, divided by rank ≤ O(r), gives ‖D(W)W‖_op ≳ 1/r.
- **Accumulation (lines 655–668).** Over r² steps, ‖(S−W)U‖² ≤ r⁴·r²·r^{2b}h² = o(r^{−54}). Each nonterminal step raises the log-determinant by at least log(1+c₀r²), using (I+r⁴A)^{−1} ⪰ W/2. The log-determinant stays O(r log r), so the loop ends after O(r) < r² steps with dim W = r, ‖W−P‖_F = O(r^{−20}), and WZ accurate to root mean square ≤ r^{−10}.

**Refinement (lines 675–765)**
- **Clean tangent bound.** The cross term vanishes because X^T A = 0. The Cauchy–Schwarz bound at line 688 is correct and gives o(N/r)·O(r)·‖A‖‖D‖.
- **Projection bound.** ‖(I−VV^T)M‖_F ≤ 2Nδ, and X = √r·M·Y(Y^TY)^{−1}, so ‖(I−VV^T)X‖ ≤ 2√(Nr)δ.
- **Regressions.**
  - The column fit has error O(rδ + √r ε) = O(rδ). The clean half-normal lower bound uses column degree ≥ pN. The sign(E) subgradient sum is O(√(r/N)).
  - The row fit has error O(r^{3/2}δ), using row degree ≥ pN.
  - Q₀ − M = −(X−X′)(Y−Y′)^T/√r, which is O(r^{3.5}δ²) entrywise.
- **Huber comparison.** Clean entries stay quadratic, since |Z−Q| ≤ ε + O(r²δ) + r³δ < 4r³δ. This gives (γ/4)‖Δ‖² ≤ ⟨clip_τ(Z−Q₀), Δ⟩.
- **Final rate.** P_T F = O(τ√(Nr)) via the bounds on FY and F^T X. Recombining gives exactly line 756, and that is ≤ C_pε + δ/4.
- **Uniformity over all rounds.** All refinement events are independent of δ, except the bound on FY. Uniformity in τ holds because F/τ = clip₁(E·s) is piecewise affine in s = 1/τ with N² breakpoints. Hanson–Wright plus a union bound over the endpoints covers them.

COVERAGE:
- **Checked:** every inference in lines 463–765, all cases, the exponent and parameter bookkeeping, quantifiers, simultaneity over data-dependent W, S, l, T′, τ and w, the degenerate cases E=0, ε=0 and η ≥ r^{−10} (zero rounds), and that the hypotheses can be met (Bernoulli masks need r = o(√N), which holds since c < 1/2).
- **Section 1 (lines 103–383):** the proof uses only the model definition (lines 105–116) and the Conventions (lines 95–99). It uses no lemma or proof from Theorem 1, 2 or 3, so those were not audited.
- **Standard tools reconstructed, not checked against sources:** Ledoux–Talagrand contraction, McDiarmid and Efron–Stein, Hanson–Wright, Gaussian sample covariance on fixed index sets with a union over N sets, sphere-net lower bounds for Σ|x_i^T u| on sets of size ≥ pN, and perturbation of the tangent projector.

DEPENDENCIES:
- **Discharged:** the model and conventions of Section 1. Citation [ngca] is motivation only, since the integration-by-parts identity is re-derived. [dorsi] and [regob] are precedent only. [bvh] and [completion] are not used.
- **Remaining:** none that bears on correctness. The standard probabilistic facts listed above are the only external inputs.

ERRATA (none threatens the stated result):
1. **Documentation, lines 476–477, 682, 712.** The proof uses "fixed neighborhoods", which requires H to be independent of (X, Y). The statement only says E is. Add: "H is chosen as a function of E." The existence hypothesis allows this choice.
2. **Documentation, lines 472, 489 vs 511.** Initialization constants (max_i α‖Se_i‖, the count of retained rows, c₀) depend on B. Only N₀ and the convergence rate depend on B; c, C and the final C_p do not. State this.
3. **Documentation, lines 482–490.** "Polynomial time" means poly(N, log(1/η)) for fixed p. The tensor degree is m ≈ O(p^{−2}), so the exponent of N grows like p^{−2}, C = O(p^{−2}) and c = Θ(p²). Stage 1 flagged the same point.
4. **Documentation, lines 658–666.** The induction should be stated explicitly: the pass bound is used only through r² steps, and the log-determinant bound limits nonterminal steps to O(r) < r².
5. **Documentation, lines 752–753.** The uniform-in-τ argument is needed because the number of rounds is unbounded as η→0. Say so. Without it, the schedule is deterministic and a per-round union bound would grow with log(1/η).
6. **Documentation, symbol reuse.** L is both the Fejér degree (line 541) and a tangent matrix (line 676). D is the tests D(W), a tangent factor (line 676) and the degree in §1. Other reused symbols: A (accumulator / tangent), T (T_a / V^T X/√N), F (Fejér kernel / clip_τ E), H (mask / H_j), h (N^{−1/4}+ε / h_j), b (exponent / b_i), m (§1 versus here), and P and τ (differ from §1).
7. **Documentation, line 541 vs 642–646.** The tests use ℓ ≥ 0, but the Fejér kernel needs −L..L. Conjugate symmetry covers this; say so.
8. **Sharpening, not a defect.** Every probability bound is uniform over |E| ≤ B, provided the rate in ‖H−ρJ‖ = o(N/r) is uniform. The theorem could then claim uniformity over offsets, as the consistency definition in §1 does. As stated it claims less, which is legitimate (Stage 1, item 3).

EXPOSURE:
- **Read:** main.tex lines 1–779 (scope 463–766 plus 103–383 and the front matter; 384–459 and 767–779 were seen but are out of scope), INITIAL.md (sealed Stage 1 report, NOT-BROKEN, not edited), and the cold-examiner skill text.
- **Not opened:** STATEMENT.tex, PROOF-AUDIT.md, prompt1.txt, prompt2.txt, the stage1/stage2 *.err and *.started files, and INITIAL.sha256.
- **Stage 1 items:** this audit resolves items 1–5 as documentation. On item 4, the procedure is deterministic. On item 5, line 465 confirms full observation.
- **Tools:** no code execution, no web access.

RESOURCES: One pass of hand analysis by a single model, ~0 CPU seconds, with no subagents and no computation. This was a process-separated session, but the same model family as Stage 1.
