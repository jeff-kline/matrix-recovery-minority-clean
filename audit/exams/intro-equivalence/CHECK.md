STAGE: CLAIMS-EQUIVALENCE

VERDICT: FINDINGS

I read all of intro-old.tex and intro-new.tex and compared them line by line. I checked the new or changed claims against these parts of main.tex: Theorem `main` (l. 1057–1091), Theorem `modes` and its section opening (l. 902–921), Theorem `stable` and Section `stein` up to "Why extra dimensions are detectable" (l. 588–766), Section `boundaries` (l. 1766–1859), and every mention of `clmw` and of locations, disclosure and erasures.

## Findings

1. **New claim about a cited source, which I could not verify.** Location: §1 ¶1, new l. 6–8.
   - Sentence: "Cand\`es, Li, Ma and Wright pose a version of this question in the experiments of \cite[Section~4.2]{clmw}: how much is gained by knowing the locations of the corrupted entries?"
   - Problem: The old text (Scope, old l. 131–132) said only that CLMW "also ask there how much is gained by knowing the locations of the corrupted entries." The new text adds two things:
     - It says CLMW's question is "a version of this question", meaning the paper's question of how many readings are needed and how accurately. That is an interpretive claim the old text did not make.
     - It places the question "in the experiments" of Section 4.2. The old text tied Section 4.2 only to how the test matrices are generated.
   - main.tex has no other description of CLMW §4.2, and I had no access to the source, so neither addition is supported in the files.
   - Minimal fix: "Cand\`es, Li, Ma and Wright ask in \cite[Section~4.2]{clmw} how much is gained by knowing the locations of the corrupted entries." Alternatively, check CLMW §4.2 before keeping "experiments" and "a version of this question".

2. **The "to first order" hedge may no longer cover the new clause.** Location: Results, Fixed rank, new l. 66–69.
   - Sentence: "To first order, therefore, hidden errors cost no more readings than erasures: in this model, knowing the locations of the corrupted entries saves no readings."
   - Problem: The old text hedged this point twice: "Theorem~\ref{main} answers this *for the number of readings*: *to first order*, nothing." In the new text the clause after the colon reads as unconditional. Theorem `main` (l. 1077–1081) supports only a first-order statement: disclosing H does not move the threshold $D_*$, under the stated accuracy notions. It does not say that disclosure saves no readings at all.
   - Minimal fix: "… knowing the locations of the corrupted entries saves no readings to first order."

3. **New "each row" quantifier is stronger than the proof.** Location: §1.2 (idea behind Theorem `stable`), new l. 116–118.
   - Sentence: "If $W$ contains a spurious direction $v$, the errors in each row are, to high accuracy, a linear combination of that residual and the coordinate of the data along $v$."
   - Problem: The old text had a generic singular, "the row's errors". The new text makes it a statement about every row. main.tex l. 742–752 proves less:
     - The approximation $R_{ij}+b_i^\T t_j-E_{ij}\approx0$ is small only in root mean square over the whole array.
     - Rows whose own root mean square exceeds $r^{-2}$ are discarded, which loses $o(N/r)$ rows.
     - The direction $v=b_i/s_i$ depends on the row and is used only on rows with $s_i\ge1/(2\sqrt r)$.
   - Minimal fix: go back to "a row's errors", or write "the errors in most rows".

4. **The description of the structured-error results dropped "a different one".** Location: Results, Structured errors, new l. 94–95.
   - Sentence: "Two further results use structure in the errors instead of, or in addition to, a clean quota."
   - Problem: The old text said these results "need no clean quota, or a different one." Theorem `modes` does not use the growing-rank row quota (at least $pN$ zero errors per row). It uses an independent Bernoulli clean mask; main.tex l. 904 says "Here we need a random clean mask." "In addition to, a clean quota" suggests the same quota plus structure, and it drops the information that the quota is different. The new phrase "use structure in the errors" is itself fine: it follows from the content of the old paragraph.
   - Minimal fix: "Two further results use structure in the errors and need no clean quota, or a different one."

5. **Minor: the antecedent of "they" changed.** Location: Scope, new l. 135–137.
   - Sentence: "The growing-rank results assume Gaussian factors, and their proofs use Gaussian integration by parts or Gaussian invariance; we do not know whether they extend to other factor laws."
   - Problem: In the old text "they" clearly meant the proofs ("The growing-rank proofs use …, and we do not know whether they extend"). In the new text "they" can be read as "the growing-rank results". Not knowing whether the *results* extend is a different statement from not knowing whether the *proofs* extend.
   - Minimal fix: "… we do not know whether these proofs extend to other factor laws."

## Changes I checked and found equivalent

- **Random-factors sentence** (moved from Scope to ¶3, new l. 30–35): the text and both citations (`cr` §7, `clmw` §4.2) are unchanged.
- **Scope, "besides the fixed-matrix example above"** (new l. 141–143): this replaces "for a fixed matrix and an unknown error law, Section~\ref{boundaries} shows that a clean minority does not suffice in general". The example it points to (¶2, new l. 18–22) keeps "half or more wrong" and "error law is unknown", which matches main.tex l. 1786–1793. The other example above (p<0.2044, l. 1839ff) uses a Gaussian random matrix, so "the fixed-matrix example" can only mean the ¶2 one. The p≤1/2 one-sided claim is kept and matches l. 1806–1817.
- **Theorem `stable`**: "gives linear stability, not only consistency" means the same as "upgrades consistency to linear stability".
- **Theorem `modes`** (split into three sentences): every hypothesis is kept: rank $o(\sqrt r)$, $|A_{ij}|\in[a,L]$ with $a>0$, large $\sigma_{\min}$, a Bernoulli bad mask, all entries read, $r=o(\sqrt{N/\log N})$, $\eps\le c/r$ with $c$ small. The conclusions are unchanged. All of this agrees with l. 908–920.
- **Old Scope sentence** "In our fixed-rank model Theorem~\ref{main} answers this …": now carried by new l. 66–69. Its hedge is covered in Finding 2.
- **Citations**: no citation was dropped, added or retargeted (`ganesh`, `chen`, `chen` Lemma 1, `clmw` Thm 2.3, `clmw` §4.2, `cr` §7, `ngca`).
- **Section references**: no `\ref` target changed.

## COVERAGE

Every sentence of intro-new.tex was checked:

| Part | Lines | Result |
|---|---|---|
| ¶1 | l. 3–8 | 3 sentences; F1 on the last |
| ¶2 | l. 10–22 | 5 sentences, identical to old |
| ¶3 | l. 24–35 | 5 sentences; the added one was moved from Scope, equivalent |
| ¶4 | l. 37–51 | 6 sentences, identical |
| Fixed rank | l. 56–72 | 6 sentences; F2 |
| Growing rank | l. 75–91 | 8 sentences; only the `stable` rewording changed, equivalent |
| Structured errors | l. 94–106 | 5 sentences; F4 on the first, the split is equivalent |
| Idea | l. 110–130 | 9 sentences; F3 |
| Scope | l. 134–150 | 7 sentences; F5, the rest equivalent |
| Organization | l. 155–160 | identical |

Every old sentence, hypothesis, hedge and citation appears in the new text, except the hedges and qualifiers listed in F2 and F4.

## EXPOSURE

- Not verified:
  - What CLMW §4.2 actually contains (F1). I had no source access and main.tex has no description of it.
  - The rest of Section `stein` past l. 766, including the column-wise argument.
  - Sections `growing`, `fixedstart`–`necessary`, and Appendix `sampled`. No claim referring to them changed.
- I assumed that main.tex l. 50–200 is the same text as intro-new.tex. I spot-checked l. 52–56, 78–83, 112–117 and 191; I did not diff the rest.
- No code was run and nothing was fetched from the web.
