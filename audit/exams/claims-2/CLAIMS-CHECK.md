STAGE: CLAIMS-CHECK

**VERDICT: FINDINGS**

## Findings

1. **Misdescribed source (Ma and Olshevsky).**
   - **Location:** main.tex:1883–1887. *"Ma and Olshevsky \cite[Theorem~1]{mmsr} treat rank one, positive entries and a random sampling graph, with at most $F$ corrupted readings in any row or column, placed adversarially; their sufficient sampling density $(\log n+2F\log\log n)/n$ is sharp…"* The same issue is in README.md:30: *"…with at most a fixed number of adversarial corruptions in each row or column…"*. The opening sentence at main.tex:1878 also says both works "recover a low-rank matrix".
   - **Problem:** The source's model limits corrupted *nodes*, not corrupted readings. Its Definitions 2–3 (source-ma-olshevsky-2020.txt:147–151) call a row or column corrupted if any of its entries is corrupted, and require at most $F$ corrupted nodes in every neighbourhood. That is strictly stronger than "at most $F$ corrupted readings per row". Theorem 1 then recovers only the *normal* rows and columns (lines 275, 315), not the whole matrix (see also lines 137–138).
   - **Two further problems:**
     - $F$ is not "fixed". The source's own application takes $F=\beta pn\to\infty$ (lines 372–377).
     - The sufficient density in Theorem 1(a) is $(\log n+2F\log\log n+x)/n$ with $x\to\infty$ (lines 277–280). At $-x$ the condition fails for skew-nonamplifying algorithms (lines 311–316).
   - **Corrected wording (main.tex):** "Ma and Olshevsky [Theorem 1] treat rank one, positive entries and a random sampling graph, with at most $F$ corrupted rows and columns among the neighbours of any row or column, placed adversarially, and recover the uncorrupted rows and columns; their sufficient density $(\log n+2F\log\log n+x)/n$, $x\to\infty$, is sharp among skew-nonamplifying algorithms."
   - **Corrected wording (README):** "…with at most $F$ adversarially corrupted rows and columns in any neighbourhood ($F$ may grow), recovering the uncorrupted rows and columns…"

2. **Misdescribed source (Pimentel-Alarcón and Nowak, rank).**
   - **Location:** main.tex:1888–1889, *"Neither allows a clean minority, an error proportional to $\eps$ under adversarial perturbations, or growing rank."* The same sentence is in README.md:30.
   - **Problem:** Their Theorem 1 holds for any rank $r$ under A1–A4. The per-row limit $(n-r)/(2(r+1)^\alpha)$ just shrinks with $r$ (source lines 98–102, 116–117, 145–153). So rank growing with dimension is allowed, at a corrupted fraction $O(1/r)$.
   - **Minor related point:** README.md:30 says "a corrupted fraction of order $1/r$ in each row". It drops "at most" (main.tex:1882 has it).
   - **Corrected wording:** "Neither allows a clean minority or an error proportional to $\eps$ under adversarial perturbations; Pimentel-Alarcón and Nowak allow any rank, but only with a corrupted fraction at most of order $1/r$ per row."

3. **Missing hypothesis (sampling model in the fixed-rank lower bound).**
   - **Location:** main.tex:44, *"From $(1-\delta)N\log N/p$, no method can guarantee this, even if the clean positions are disclosed."* The README introduction (README.md:9) is identical.
   - **Problem:** This lower bound holds only for independent sampling. Under regular sampling the threshold is $N\log N/\lambda$ with $\lambda=-\log(1-p)>p$ (main.tex:1031–1032). So for small $\delta$, $(1-\delta)N\log N/p$ regular readings exceed $(1+\delta')N\log N/\lambda$, and the decoder of Theorem 6 succeeds there. Example: $p=1/2$ gives $\lambda/p\approx1.386$. The abstract never says which sampling model "random readings" means.
   - **Corrected wording:** "From $(1+\delta)N\log N/p$ readings sampled independently at random, … From $(1-\delta)N\log N/p$ such readings, no method can guarantee this…" Make the same change in the README.

4. **Missing hypothesis (the surplus-dimension test).**
   - **Location:** README.md:20, *"…a test … that every candidate subspace with a surplus dimension must fail…"*. The same gap is in main.tex:152–160 ("If $W$ contains a spurious direction $v$, the row's errors are … a linear combination…"; "if a subspace with a surplus dimension passed every test…").
   - **Problem:** The detection argument assumes three things: $W\subseteq S$, $\dim W>r$, and leakage $\norm{(I-W)U}_F\le r^{-20}$ (main.tex:715). The reconstruction identity at line 724–727 uses the bound on $P(I-W)$. Nothing is proved for a surplus subspace that misses part of the column space. The algorithm keeps the leakage small separately, through the trace bound (lines 773–776).
   - **Corrected wording:** "…that every candidate subspace which nearly contains the true column space and has a surplus dimension must fail…"

5. **Overstatement / misstated dependence (Theorem 2 converse).**
   - **Location:** main.tex:122–124, *"Its converse uses whole columns of corrupted readings, so the row quota is the only assumption on the clean positions."*
   - **Problem:** The causation runs backwards. The converse can use corrupted columns *because* only a row quota is assumed. The body says the obstruction "is specific to a quota on rows alone" (lines 485–486), and Open Question 1 (lines 1918–1920) notes that a Bernoulli mask excludes such columns. As written, the sentence suggests the converse holds under any assumption on clean positions.
   - **Corrected wording:** "Its converse uses whole columns of corrupted readings, which the row quota permits; it does not apply when clean entries are also required in every column."

6. **Missing hypothesis / overstatement (Theorem 5 summaries).**
   - **Location:** README.md:21, *"Errors given by a fixed matrix of rank $o(\sqrt r)$ whose entries are bounded away from zero … are located exactly and then removed."* main.tex:139–143 has the same gap.
   - **Problem:** Both summaries omit two hypotheses of Theorem 5 (main.tex:889–891): $r=o(\sqrt{N/\log N})$, and the entry upper bound $|A_{ij}|\le L$. "Removed" also suggests exact recovery. The theorem gives root-mean-square error $C(2^{-s}+\eps)$, and exact recovery only at zero perturbation (lines 897–900).
   - **Corrected wording:** "…of rank $o(\sqrt r)$ with entries in $[a,L]$, $0<a$, and large smallest nonzero singular value, for $r=o(\sqrt{N/\log N})$, … are located exactly; the matrix is then recovered to root-mean-square error $O(\eps)$, exactly at zero noise."

7. **Documentation (release status contradicts itself).**
   - **Location:** main.tex:11, `\fancyhead[R]{\small Release candidate}` (added in the diff), against README.md:5, *"It is not yet a release candidate and has no DOI."*
   - **Correction:** Make them agree. For example, use "Draft for version 1.0.0" in the header.

8. **Documentation (review claim in "Role of AI").**
   - **Location:** main.tex:2085–2086, *"Process-separated AI reviews checked the proofs"* (added in the diff).
   - **Problem:** README.md:5 says post-review edits to proofs and Appendix A have not been examined, and Appendix A calls itself unchecked (main.tex:1939–1943).
   - **Corrected wording:** "Process-separated AI reviews checked the proofs of the main-text theorems, except for edits made after those reviews; the sketch in Appendix A is unchecked."

9. **Documentation (low confidence: README calls substantive edits "small").**
   - **Location:** README.md:5, *"Small edits made to proofs after those reviews … have not been examined."*
   - **Problem:** Some post-review edits are substantive:
     - the absolute-loss threshold changed from 0.46731 to 0.2044, and that number is now quoted in the Introduction (main.tex:84) and README.md:22;
     - a new cap and zero-return branch was added to Theorem 4's algorithm (lines 769–772);
     - a new constant claim $C=O(p^{-2})$, $c=\Omega(p^2)$ was added (lines 601–602).

     I could not see the review record that is said to list them.
   - **Corrected wording:** "Edits made to proofs after those reviews (including the corrected absolute-loss threshold in Section 14 and the iteration cap in Section 4)…"

## Diff edits inside proofs that I checked and found correct

- **Section 14 absolute-loss example.** The competitor's limit cost is $p\,\avg|1-GG'|+(1-p)2/\pi$ against $1-p$ for the truth, which gives the stated win condition. Using $\avg|1-GG'|\le\sqrt2$: $(1-2/\pi)/(1+\sqrt2-2/\pi)=0.36338/1.77759\approx0.2044$. The identity $\avg|1-GG'|=1+2\avg(GG'-1)_+>1$ gives the loss threshold $0.36338/1.36338\approx0.2665$. The $O(N^3)$ variance count holds, and the root-mean-square distance $\sqrt2/\sqrt r$ holds. The old value 0.46731 was wrong (it dropped the $+1$).
- **Conjugate tests (lines 652–653).** $D_{i,a,-\omega}=\overline{D_{i,a,\omega}}$ holds because $T_a$, $u^\T t_j$ and $\alpha e_i^\T(I-W)u$ are real. The Fejér kernel then uses $|\ell|\le L$, with weights $(L+1-|\ell|)/(L+1)^2$ that sum to 1 and are each at most $1/(L+1)$. The average stays below $3p/8<p/2$.
- **Iteration cap of $r^2$ (lines 769–772).** Each step adds at least $\log(1+c_0r^2)$ to the log-determinant, and the total is $O(r\log r)$. So the procedure stops within $O(r)$ steps, and the cap never binds on the analysed event. The trace bound is stated through $r^2$ steps, which matches the cap.
- **$C=O(p^{-2})$, $c=\Omega(p^2)$ (lines 601–602).** $L=\Theta(1/p)$, and $(2L)^m\avg|G|^m/m!\approx(2L\sqrt{e/m})^m$ forces $m=\Theta(L^2)$. With $C=10m+110$ and $c=1/(8C)$, the requirements hold: $c(b+30)<1/4$ gives $r^bh=o(r^{-30})$, and $r^b\eps\le r^{-50}$.
- **Theorem 5 constants.** $c$ depends on $(a,L,p)$ through identifying the clean mask; $C$ depends on $p$ only, since the iteration $e'\le e/2+2N\eps/p$ does not involve $A$ after masking.
- **Theorem 2 additions.** The estimator does use exactly $p,r,D,\eps$ and the bound on $m$. The converse proof (Section 2.2) uses $w=0$ and any estimator.
- **Theorem 4 mask clauses.** These are consistent with the proof: the algorithm never uses $H$.

## Numbering

All references are correct.
- **Sections:** 1 Introduction, 2 growing, 3 discrete, 4 stein, 5 modes, 6 fixedstart, …, 13 necessary, 14 boundaries, 15 prior, 16 questions, Appendix A.
- **Shared counter:** box=1, grow=2, discrete=3, stable=4, modes=5, main=6, fixed=7, flag=Corollary 8, then Lemmas 9, 10, Corollary 11, Lemma 12.
- **README:** its references (Theorems 1–7, Corollary 8, Sections 14 and 15, Appendix A) and the `\texorpdfstring` "Theorem 4" all match.

## Agreement between abstract, README introduction and "What is new"

- The README introduction equals the abstract up to TeX spelling and links.
- "What is new" agrees with the abstract and the theorems, apart from findings 4 and 6.
- The abstract's lower-bound sentence (finding 3) has the same defect in both copies.

## COVERAGE

- **Read in full:** main.tex, README.md, edits-since-examined.diff.
- **Read in the sources:** the relevant parts of source-pimentel-nowak-2017.txt (abstract, model, A1–A4, Theorem 1, noise section) and source-ma-olshevsky-2020.txt (abstract, setup, Definitions 1–4, M-MSR, Theorems 1(a), 1(b) and 2, implications).
- **Checked:** every sentence of the abstract, Section 1, README (Status, introduction, What is new, Earlier work, What the theorems do not say) and every changed or added sentence in the diff, against the theorem statements and proofs.
- **Mathematics re-derived by hand:** the absolute-loss thresholds, the conjugate-test symmetry, the iteration-cap and log-determinant budget, the $p$-dependence of $c$ and $C$, and the constant dependence in Theorem 5.

## EXPOSURE

- **No source text supplied:** Claims about Candès–Li–Ma–Wright (Theorem 2.3), Chen–Jalali–Sanghavi–Caramanis (Theorems 1 and 2, Lemma 1), Ganesh et al., d'Orsi et al., Blanchard et al., and Chen's completion theorem were checked only for consistency with Section 15, not against the papers.
- **Not re-verified:** I did not re-verify the deep proofs of Theorems 1–12 beyond the edited passages. I did not check the uniformity claims for Theorem 2 in detail.
- **Not available to me:** The review record (audit/README.md) and search log, so I could not test finding 9 against what the record lists.
- **Not read:** Other files in the directory (CLAIMS-CHECK.md, prompt.txt, run.sh, claims.err), to keep this check cold.
- **No tools run:** No code was run and no web access was used.
