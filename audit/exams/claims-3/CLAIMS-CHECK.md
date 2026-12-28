STAGE: CLAIMS-CHECK

VERDICT: FINDINGS

I found two substantive findings (1 and 2) and five minor ones (3–7). Most new sentences check out against the body and the sources.

1. **main.tex:140–145, Results ¶ "Structured errors": the noise hypothesis is missing.**
   - Sentence: "Theorem~\ref{modes} treats errors given by a fixed matrix … for $r=o(\sqrt{N/\log N})$; two singular value truncations locate the bad entries exactly, and the matrix is then recovered with root-mean-square error $O(\eps)$, exactly at zero noise."
   - Problem: Theorem 5 assumes $|w_{ij}|\le\eps\le c/r$, with $c$ small depending on $a,L,p$ (main.tex:914, 917). The proof needs this both to locate the bad entries (entrywise error $<a/3$, :979–980) and to run the recovery iteration ("Choose $c$ sufficiently small", :1017). The new sentence now promises an $O(\eps)$ guarantee but never states the bound on $\eps$. README:21 does state it.
   - Fix: "…on a Bernoulli bad mask with all entries read, for $r=o(\sqrt{N/\log N})$ and noise $\eps\le c/r$ with $c$ small; two singular value truncations then locate the bad entries exactly, and the matrix is recovered with root-mean-square error $O(\eps)$, exactly at zero noise."

2. **main.tex:182–184, Scope: a hypothesis is dropped and the example is misdescribed.**
   - Sentence: "At fixed rank, Theorem~\ref{main} needs only independent factors with bounded densities, for instance fixed factors perturbed by independent noise of fixed size with a bounded density."
   - Problem: the model requires factors supported in the unit ball $\B^r$, with densities bounded by a common $K$ (:1023–1025). The abstract (:44) also says "on the unit ball". The body's example is "arbitrary *bounded* deterministic factors perturbed independently in *balls of fixed positive radius*, after rescaling" (:1026–1027). The new wording drops bounded support. For example, Gaussian perturbations have bounded density but unbounded support, so they are not covered. The wording also omits that the deterministic factors must be bounded, which keeps the rescaling, and hence $K$, fixed.
   - Fix: "…needs only independent factors in the unit ball with densities bounded by a common constant, for instance bounded fixed factors perturbed independently in balls of fixed radius, after rescaling."

3. **main.tex:173–177 (and README:28): Candès and Recht are partly misdescribed.**
   - Sentence: "Candès and Recht [Section 7] and Candès, Li, Ma and Wright [Section 4.2] generate their test matrices as products of independent Gaussian factors…"
   - What checks out: Candès and Recht's first experiment uses $M=M_LM_R^*$ with two i.i.d. Gaussian factors (source-candes-recht-2009.txt:2430–2431). For Candès, Li, Ma and Wright, the claim is correct (source-candes-li-ma-wright-2011.txt:1211–1212).
   - Problem: Candès and Recht's second set of test matrices is positive semidefinite, $M=M_FM_F^*$, with one factor on both sides (:2452–2453). The Gaussian-projection experiments reuse both constructions (:2514–2515). So "their test matrices" are not all products of independent factors.
   - Fix: "…generate their test matrices (in Candès and Recht, apart from the positive semidefinite examples) as products of independent Gaussian factors…"

4. **main.tex:1908–1910: the condition on $x$ is incomplete.**
   - Sentence: "Their sufficient sampling density $(\log n+2F\log\log n+x)/n$ with $x\to\infty$ is sharp among skew-nonamplifying algorithms."
   - Problem: both parts of Ma and Olshevsky's Theorem 1 take $x=o(\log\log n)\to\infty$ (source-ma-olshevsky-2020.txt:280, 314). Sharpness compares $+x$ with $-x$ under that restriction.
   - Fix: "…with $x=o(\log\log n)\to\infty$ is sharp among skew-nonamplifying algorithms."

5. **main.tex:180–181, Scope: the description overgeneralises over the growing-rank proofs.**
   - Sentence: "The growing-rank proofs use Gaussian integration by parts, and we do not know whether they extend to other factor laws."
   - What checks out: Theorems 2 and 3 use Gaussian integration-by-parts identities (:409–410, :560), and Theorem 4 is built on them (:692–694).
   - Problem: the proof of Theorem 5 (:923–1019) uses no integration by parts. It uses Gaussian singular-value bounds, rotation invariance and nets (:958–975).
   - Fix: "The growing-rank proofs use Gaussian integration by parts or Gaussian invariance, and we do not know whether they extend to other factor laws."

6. **main.tex:184–188, Scope: a quantifier is missing for the one-sided example (borderline).**
   - Sentence: "…Section~\ref{boundaries} shows that a clean minority does not suffice in general, and randomness in the factors on one side only does not suffice either."
   - Problem: the one-sided counterexample is proved only for $0<p\le1/2$, with an unknown error law and unknown factor densities on the random side (:1806, :1815–1817). "Either" may carry over the clean-minority condition, but the sentence does not state it.
   - Fix: "…and, for $p\le1/2$, randomness in the factors on one side only does not suffice either."

7. **README:31: one of the source's hypotheses is dropped.**
   - Sentence: "[Ma and Olshevsky] treat rank one with adversarially corrupted rows and columns, at most $F$ of them among the neighbors of any row or column ($F$ may grow), …"
   - Problem: the source treats a *positive* rank-one matrix (source-ma-olshevsky-2020.txt:130, 246, 382). main.tex:1904 states this; the README drops it. The rest checks out: F-local corruption (:147–151), whole rows and columns corrupted (:137), normal rows and columns recovered (:276), and $F$ may grow (:375–377).
   - Fix: "…treat positive rank-one matrices with adversarially corrupted rows and columns…"

COVERAGE

Every changed hunk in both diffs was checked.

- **main.tex, checked and correct:**
  - :11, header.
  - :123–124 (Theorem 2's converse). It uses whole corrupted columns (:456–458), and the body says it is specific to a quota on rows alone (:505–506, :1943–1944).
  - :153–160. "Nearly contains" matches the hypothesis $\norm{(I-W)U}_F\le r^{-20}$ (:735).
  - :177–180. Candès, Li, Ma and Wright do ask how much is gained by knowing the locations (source-candes-li-ma-wright-2011.txt:1237). Theorem 6 gives the same first-order threshold with $H$ disclosed (:1058, :1077).
  - :185–186. The fixed-signal example covers $p\le1/2$ (:1786–1793).
  - :1898–1907 and :1910–1913. Pimentel-Alarcón and Nowak: A4 allows at most $(n-r)/(2(r+1)^\alpha)$ corruptions per row with $\alpha\ge1$, at any rank, with Theorem 1 (source-pimentel-nowak-2017.txt:98–102, 145–153). Ma and Olshevsky: Definitions 2–3 and Theorem 1(a,b).
  - The bibitem for Candès and Recht (cr).
- **Theorem and section numbering, checked and correct:**
  - The shared counter gives Theorems 1–5 = box, grow, discrete, stable, modes, then Theorem 6 = main, Theorem 7 = fixed, Corollary 8 = flag.
  - Section 14 is the counterexamples section and Appendix A is the sampled-entries sketch.
  - In the README status line, the Section 14 absolute-loss threshold (:1838–1858), the iteration cap in Theorem 4 (:789–792) and its $p$-dependence (:621) all exist.
- **README:** lines 5, 20, 21, 28 and 31 were checked. Line 20 is correct. Line 21 is correct, since it includes $r=o(\sqrt{N/\log N})$ and the $c/r$ noise bound.
- **Theorem 2.3 of Candès, Li, Ma and Wright** (:553–557) was read, but no new sentence makes a claim about it.

EXPOSURE

- I did not check that the README's "were read by a claims check but not by a full examination" describes the process accurately, because the audit record is not among the files I was given.
- "Random factors are the standard test case in this field" rests on the two cited papers only. I treated it as characterisation, not as a checkable claim.
- I read source texts extracted from PDFs and did not check them against the originals. Two-column extraction garbled some passages (for example Pimentel-Alarcón and Nowak's A4), and I reconstructed them by hand.
- I read the proofs only as far as needed to check the hypotheses and dependences the new sentences cite. I did not verify the proofs themselves.
- I did not read CLAIMS-CHECK.md, which was already in the directory, so that this check stayed cold.
