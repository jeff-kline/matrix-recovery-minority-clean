STAGE: CLAIMS-CHECK

VERDICT: FINDINGS

## Findings

**1. Missing hypothesis: the condition B ≥ 1 is dropped from the magnitude threshold (Theorem 1).**
- **Location:** main.tex:46 (abstract), main.tex:100–102 (Introduction), README.md:11, README.md:19.
- **Sentence:** "With $D$ readings per row, consistent recovery as $\eps\to0$, uniformly over such errors, is possible exactly when $rB^2/D\to0$." The Introduction and README:19 repeat the same claim.
- **Problem:** Theorem 1 assumes $B=B_N\ge1$ (l.195). Its sufficiency direction goes through Theorem 2, which needs $D/r\to\infty$ (l.213). Only $B\ge1$ turns $rB^2/D\to0$ into $D/r\to\infty$ (l.227). Without it, the "if and only if" breaks. For example, $B\to0$ with $D=r/2$ satisfies $rB^2/D\to0$, yet the theorem gives no recovery there. A smaller point: $D$ is the *expected* number of readings per row, since the mask is Bernoulli with density $D/N$ (l.184). The Introduction correctly says "about $D$".
- **Evidence:** main.tex:184, 194–197, 213, 227–228.
- **Fix:** "…fix errors bounded by $B\ge1$… With about $D$ readings per row (a Bernoulli mask of density $D/N$), consistent recovery … is possible exactly when $rB^2/D\to0$."

**2. Missing hypothesis: exact decoding of a known set of offsets (Theorem 3) needs a noise bound.**
- **Location:** main.tex:46 (abstract), README.md:11, README.md:21, main.tex:116–118 (Introduction).
- **Sentence:** "With all entries read and $r^2\log^2N=o(N)$, errors from a known finite set are decoded exactly, with no clean entries needed." Also main.tex:116: "Theorem~\ref{discrete} decodes every observed error exactly when the errors take values in a known finite set … with no clean entries at all."
- **Problem:**
  - Theorem 3 requires $\eps\le c/r$, with $c$ small depending on the set. The abstract has just said that readings carry perturbations of size $\eps$, so leaving this out reads as covering any $\eps=o(1)$.
  - The Introduction sentence also leaves out $r\ge\log^4N$ and $r^2\log^2N=o(\min(D,D^3/N))$.
- **Evidence:** main.tex:469–479, 530–532.
- **Fix:** "With all entries read, $r^2\log^2N=o(N)$ and noise $\eps\le c/r$, errors from a known finite set are decoded exactly…". For the Introduction: "…when $r^2\log^2N=o(\min(D,D^3/N))$, the noise is at most $c/r$, and the errors take values in…".

**3. Missing hypothesis: README calls Theorem 2 "an exact criterion".**
- **Location:** README.md:19.
- **Sentence:** "Theorem 2 gives a rate and an exact criterion in terms of the fraction of large errors."
- **Problem:** Necessity of $m\to0$ is proved only for classes closed under reduction and rearrangement. Both directions also assume $D/r\to\infty$.
- **Evidence:** main.tex:207–210, 213, 222–224, 407–416.
- **Fix:** "Theorem 2 gives a rate under a condition on the fraction of large errors, and shows that this condition is also necessary for classes closed under reduction and rearrangement."

**4. Missing hypothesis: README says low-rank errors (Theorem 5) "are located exactly".**
- **Location:** README.md:21.
- **Sentence:** "Errors forming a low-rank matrix with a spectral gap, on a Bernoulli bad mask, are located exactly and then removed."
- **Problem:** Exact location needs:
  - every entry of $A$ bounded below in magnitude, $a\le|A_{ij}|\le L$ (the proof thresholds at $a/2$);
  - $k=o(\sqrt r)$;
  - $r=o(\sqrt{N/\log N})$;
  - $\eps\le c/r$;
  - all entries read.

  Without the lower bound $a$, small errors cannot be located.
- **Evidence:** main.tex:858, 863–873, 934.
- **Fix:** "Errors given by a fixed matrix of rank $o(\sqrt r)$ whose entries are bounded away from zero and whose smallest nonzero singular value is large, on a Bernoulli bad mask with all entries read and $\eps\le c/r$, are located exactly and then removed."

**5. Overstatement: the claimed running-time dependence on p (Theorem 4).**
- **Location:** README.md:30 and main.tex:149–150 (Scope).
- **Sentences:** README.md:30: "the degree of its polynomial running time grows like $1/p^2$." main.tex:149–150: "its rank exponent and the degree of its running time depend on $p$".
- **Problem:** The body gives only an *upper bound*: "running time polynomial of degree $O(p^{-2})$" (l.575–576). It never shows that the degree grows, or even that it depends on $p$.
- **Inference (my own, not stated in the paper):** the crude constants give $C=10m+110$ and $c=1/(8C)$ (l.597–598). With $r\le N^c$, the explicit tensor size $r^{m}$ is at most $N^{m/(8C)}<N^{1/80}$. That suggests the degree in $N$ is bounded independently of $p$.
- **Evidence:** main.tex:551, 575–576, 596–598, 628–638.
- **Fix:** "the proof bounds the degree of its polynomial running time by $O(1/p^2)$", and in Scope: "its rank exponent depends on $p$".

**6. Overstatement: the test is described direction by direction and row by row; the proof works per subspace and per retained row.**
- **Location:** README.md:20, main.tex:46 (abstract), README.md:11, main.tex:133–135.
- **Sentences:**
  - README.md:20: "a test … that every spurious direction must fail".
  - Abstract and README.md:11: "a false direction passing every test would make each row of errors look diffuse".
  - main.tex:133–135: "a direction that passed every test would make each row of errors look diffuse".
- **Problem:** The proof shows something narrower. A candidate subspace $W$ with $\dim W>r$ that nearly contains the true space must give $\norm{D(W)W}_{\op}\gtrsim1/r$. The failing direction $v=b_i/s_i$ changes from row to row, and the argument covers only the $\Omega(N/r)$ retained rows with $s_i\ge1/(2\sqrt r)$. It does not show that every spurious direction fails, or that every row becomes diffuse. Section 15 states it correctly: "why *some* test must detect a surplus dimension".
- **Evidence:** main.tex:689–704, 706–707, 735–738, 1862–1864.
- **Fix:** "every candidate subspace with a surplus dimension must fail some test" and "…would make the errors of many rows look diffuse…".

**7. Missing hypothesis: the condition for the N polylog N randomized implementation is dropped (Theorem 6).**
- **Location:** main.tex:88–89 (Introduction), README.md:17.
- **Sentence:** "a randomized version runs in $N\,\mathrm{polylog}(N)$ operations".
- **Problem:** Theorem 6 proves this only when $1/\eps$ is at most polynomial in $N$. It also carries an extra failure probability of $N^{-2}$ over the decoder's random bits.
- **Evidence:** main.tex:1025–1028, 1649–1653.
- **Fix:** "…and, for $1/\eps$ polynomial in $N$, a randomized version runs in $N\,\mathrm{polylog}(N)$ operations".

**8. Overstatement: "to first order" is dropped from the erasure comparison.**
- **Location:** main.tex:44 (abstract), README.md:9, README.md:17 (bullet heading).
- **Sentence:** "Hidden errors thus cost no more readings than erasures."
- **Problem:** The upper bound needs $(1+\delta)D_*$ and the erasure lower bound applies at $(1-\delta)D_*$. Only first-order equality is proved. The Introduction (l.90–92) says this correctly.
- **Evidence:** main.tex:1012, 1031–1035.
- **Fix:** "To first order, hidden errors thus cost no more readings than erasures."

**9. Missing hypothesis: the one-sided counterexample is stated without p ≤ 1/2.**
- **Location:** README.md:22.
- **Sentence:** "randomness on only one side of the factorization is not enough".
- **Problem:** The example is built only for $0<p\le1/2$. It rules out a guarantee only when the factor densities on the random side are unknown.
- **Evidence:** main.tex:1760–1771.
- **Fix:** "for $p\le1/2$, randomness on only one side of the factorization is not enough when its densities are unknown".

**10. Missing hypothesis: the new sentence in Theorem 2 lists the estimator's inputs incompletely.**
- **Location:** main.tex:220 (added in the diff).
- **Sentence:** "The estimator is told $p$, $r$, $D$ and $\eps$, and the probability bound is uniform over the class and simultaneous in $w$."
- **Problem:** The estimator also needs an upper bound on $m$. It uses $H=\min(s^2,1/m,1/\eps)^{1/64}$ (l.234), and the theorem itself says to supply that bound (l.218–219). Read as a complete list, the new sentence drops an input.
- **Evidence:** main.tex:218–220, 234.
- **Fix:** "The estimator is told $p$, $r$, $D$, $\eps$ and an upper bound on $m$ tending to zero, and…".

**11. Documentation: the review status leaves out the edits made after examination.**
- **Location:** README.md:5 and main.tex:2040–2041 (added "Role of AI" section).
- **Sentences:** README.md:5: "Process-separated AI reviews have examined the proofs of Theorems 1–5 and the counterexamples of Section 14, one review each". main.tex:2040–2041: "Process-separated AI reviews checked the proofs".
- **Problem:** The edits diff shows changes made after examination to:
  - the statements of Theorem 2 (l.220–224) and Theorem 5 (l.871, 873);
  - Theorem 4's hypotheses, a new constants remark, the Fejér remark and the update cap (l.556–561, 575–576, 626–627, 743–746);
  - Section 14's absolute-loss comparison: the threshold changed from 0.46731 to 0.2044, and the concentration argument and the "loses for $p\ge0.2665$" claim are new (l.1805–1812).

  "Checked the proofs" also takes in Appendix A, which is explicitly unchecked (l.1894–1898). I verified the new constants by hand: $(1-2/\pi)/(1+\sqrt2-2/\pi)\approx0.2044$ and $(1-2/\pi)/(2-2/\pi)\approx0.2665$, and both inequalities hold. The issue is disclosure, not correctness.
- **Fix:** add to README:5: "Edits made after examination to the statements of Theorems 2, 4 and 5, to the proof of Theorem 4, and to the absolute-loss comparison in Section 14 have not been re-examined." For main.tex:2040: "…checked the proofs of the main theorems; Appendix A and later edits are unchecked".

**12. Documentation: README and the paper disagree on the literature search.**
- **Location:** main.tex:2039 vs README.md:5 and README.md:24.
- **Sentences:** main.tex: "AI assisted the derivations, the literature search and the exposition". README: "the search for earlier work has not been run" and "The search for earlier versions of the results has not yet been run".
- **Problem:** A reader would take these as contradicting each other.
- **Fix (main.tex:2039):** "AI assisted the derivations, the search for cited sources and the exposition; a search for earlier versions of the results has not been run."

**13. Documentation (minor): the Organization paragraph misdescribes Section 14.**
- **Location:** main.tex:161–162.
- **Sentence:** "Sections~\ref{fixedstart}--\ref{boundaries} treat fixed rank, from the model and results through the proofs to the counterexamples."
- **Problem:** Section 14 also contains a fixed-signal example that does not depend on rank (l.1739–1748) and a growing-rank Gaussian example (l.1792–1813).
- **Fix:** "Sections 6–13 treat fixed rank, from the model and results through the proofs; Section 14 collects counterexamples for both regimes."

## Agreement between abstract, README introduction and README "What is new"
- README.md:7–11 matches the abstract (main.tex:42–46) word for word, so findings 1, 2, 6 and 8 apply to both.
- "What is new" agrees with the theorems apart from findings 3, 4, 5, 6, 7 and 9.
- **Numbering checked:** Thm 1 = box, 2 = grow, 3 = discrete, 4 = stable, 5 = modes, 6 = main, 7 = fixed, Cor 8 = flag (one shared counter); Section 14 = Counterexamples; Appendix A = sampled extension. All README references are correct.
- **Attributions checked:** CLMW Theorem 2.3, Chen et al. Lemma 1, the completion theorem of Y. Chen (arXiv 1310.0154) in Theorems 3 and 5, and NGCA. All match the body (l.1830–1832, 534, 972, 1858).

## COVERAGE
- Abstract: all three paragraphs (main.tex:42–46).
- Section 1 in full (l.49–177), including Results, Idea, Scope, Organization and Conventions.
- README.md:1–36 in full.
- Every hunk of edits-since-examined.diff:
  - title and header edits;
  - Theorem 2 additions (l.220–224);
  - Theorem 4 additions (l.556–561, 575–576, 626–627, 743–746);
  - Theorem 5 additions (l.871, 873);
  - Section 14 edits (l.1732, 1805–1812);
  - Role of AI (l.2038–2043).
- Re-derived by hand: the theorem/section numbering, the 0.2044 and 0.2665 thresholds, $C=O(p^{-2})$ and $c=\Omega(p^2)$ (from $L=\Theta(1/p)$ and $m=\Theta(L^2)$), and the conjugate-symmetry remark at l.626.

## EXPOSURE
- I checked claims against theorem statements and proof structure. I did not verify the proofs themselves.
- I could not check the external sources (the content of the cited theorems), the audit/review record referenced in README.md:5, or whether the fixed-rank text is unchanged since the earlier examined draft beyond this diff. The diff shows no edits in Sections 6–13.
- Finding 5 rests partly on my own inference about tensor sizes, labelled as such.
- Out of scope, noted only: the statement of Theorem 4 says its constant depends on $p$ (l.570), but the proof says constants may depend on $p$ and $B$ (l.595).
- No code was run, and no files other than the three given were read.
