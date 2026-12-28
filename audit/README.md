# Review record

This folder holds every review that bears on the paper. No review listed here has examined the assembled paper (`paper/main.tex`). Reviews of earlier drafts do not count as reviews of the paper.

## Reviews of earlier drafts

| File | Who | What it covered | Result | Relation to the paper |
|---|---|---|---|---|
| `reviews-of-working-drafts/cold-initial.md` | process-separated AI examiner (Codex session) | first fixed-rank proof draft | findings, later repaired | earlier form of Theorems 6–7 |
| `reviews-of-working-drafts/cold-audit.md` | process-separated AI examiner | fixed-rank proof, revision | findings, repaired in proof-006 | earlier form of Theorems 6–7 |
| `reviews-of-working-drafts/cold-audit-006a.md` | process-separated AI examiner | `inputs/working-drafts/proof-006a.tex` | VERIFIED | core of Theorems 6–7 and Corollary 8 |
| `reviews-of-working-drafts/cold-audit-007.md` | process-separated AI examiner | delta from 006a to `proof-007.tex` | see file | Theorems 6–7 as in `recovery.tex` |
| `inputs/exchange/` | Claude (informed, not cold) reviewing Codex's working notes, 27 December 2026 | proof-006/007, fourier-012, next-lemma, envelope-017, top-017, stein-023 | qualitative; findings and withdrawals recorded in the files | Theorems 1–5 in their working-note form |

The informed exchange is a collaborator's review, not an examination: the reviewer saw the authors' reasoning and the conversation.

## Release examinations (cold, headless, 27 December 2026)

| Lane | Scope | Stage 1 | Stage 2 | Disposition |
|---|---|---|---|---|
| `exams/fixed/` | Section 13 of the examined draft (Section 14 of the paper), consistency with Theorems 6–7 and Corollary 8 | none (proof stage only) | REFUTED: the threshold at line 1719 (0.46731) is wrong; corrected sufficient bound 0.2044, competitor loses above 0.2665; other four constructions verified | corrected in assembly (Section 14, 28 December); the replacement values were checked by hand by Claude and by Codex (Reply 027) but not re-examined in full; no theorem affected |
| `exams/thm35/` | Theorems 3 and 5 | NOT-BROKEN | VERIFIED (part (iii) of each conditional on Chen, arXiv:1310.0154, Thm 1, recalled, not read); five documentation/sharpening notes | notes to the prose pass; check the cited completion theorem against the source |
| `exams/thm4/` | Theorem 4 | NOT-BROKEN | VERIFIED; eight documentation/sharpening notes, chief one: state that H is chosen as a function of E (independent of the factors) | notes to the prose pass and to Codex |
| `exams/thm4-codex/` | Theorem 4, second provider (Codex, 28 December) | fresh Codex context: NOT-BROKEN for a fixed Bernoulli density above p (its objection to densities approaching p is excluded by the word "fixed" at line 479) | fresh Codex context: VERIFIED; Codex coordinator (author of the working proof, informed, did not read the Claude report): VERIFIED | asks for an explicit r² iteration cap with a default return (makes the algorithm total), a fixed witness mask chosen from E, conjugation for negative frequencies, explicit tolerances; no new hypothesis |
| `exams/thm12/` | Theorems 1–2 | NOT-BROKEN | VERIFIED; six documentation notes (what the estimator is told, uniformity, the necessity clause, the fixed-accuracy paragraph, the BvH citation number unchecked) | notes to the prose pass and to Codex |

## Lean formalization (28 December 2026)

The Lean statements were specified by Codex (`inputs/lean/specs/`, plans in `inputs/lean/plans/`) and checked by Claude against their derivations before two Claude Sonnet agents formalized them. The exchange during the Lean work is in `inputs/lean/codex-to-claude-lean.md` and `inputs/lean/claude-to-codex-lean.md` (copies from the first Lean entry on; the earlier part is in `inputs/exchange/`). Relative links in the frozen plans and exchange refer to the original workspace layout; the specifications are in `inputs/lean/specs/`, and helper scripts named there were not filed. Two planning tables of Lean coverage and estimated effort, filed at commits 8207355 and 063d856, were removed from the record on 28 December 2026 at the author's choice: they were planning notes, not reviews. The Lean kernel checks the proofs; the reviews below check statements and prose, not proofs.

| File | Who | What it covered | Result | Disposition |
|---|---|---|---|---|
| `inputs/lean/codex-to-claude-lean.md` (LEAN 077, 081, 091, 093) | Codex (informed, wrote the specifications) | the merged statements against its proposed targets; the coverage ratings and status-table texts | all supplied definitions identical except one parenthesization (`comparisonTarget`, the intended reading) and one spacing change for the parser (`Clip.lean`); wording fixes to the table and `lean/README.md` | all applied before the author's approvals |
| `lean-prose-check.md` (examined texts in `inputs/lean-prose-check/`) | fresh Claude agent (Opus), read-only | every sentence describing the formalization in the README section (draft 3), `lean/README.md` at 338d8a7, the `VERIFICATION.md` Lean section draft, the `ADMISSION.md` sentence and the Role of AI sentence, against the Lean source at 338d8a7 | PASS WITH FIXES: F1 misdescribed the build script; F3–F6 overstated ("a run of the algorithm", an unstated constant in the surplus bound, incomplete hypothesis lists, `Defs.lean`); F7, F8 notes. Recheck of the changed sentences: PASS WITH FIXES, one grammar nit | F1–F7 and the nit applied (`lean/README.md` c4153fe, README section approved by the author 28 December); F8 not applied: the Role of AI paragraph is the author's fixed standard text. The report's open item (the 66-entry `evidence/lean-axioms.txt`) was resolved on 28 December 2026: the file now holds the 71-entry report of strict run 52213301518. After the check, Codex (LEAN 096) noted that the surplus bound is the Euclidean norm of the stacked output with weight $1/\sqrt N$, not a root-mean-square over all coordinates; the sentence was corrected in `lean/README.md` (578ec0d) and in the README (approved by the author 28 December) |

## Parts no review has covered

The release examinations (table above) covered Theorems 1–5 and Section 14 in the technical draft `inputs/handoff-026-main.tex`; Theorems 6–7 and Corollary 8 were examined in earlier drafts whose text the paper repeats. Not covered by any proof examination:

- Appendix A (sampled stability), which the paper marks unchecked and no theorem uses;
- the edits made after the examinations, listed in `inputs/claims-2/edits-since-examined.diff`: the $r^2$ cap and default return in the accumulation step of Theorem 4, the conjugation remark, the statement that the mask is fixed as a function of $E$, the corrected threshold $0.2044$ in Section 14 (checked by hand and by Codex, Reply 027), the constant dependence in Theorem 5, and the new prior-work paragraphs; the second claims check read these, including the proof edits, but it is a claims check, not a full examination;
- the readability of the body: no writing pass beyond the front matter.

## Prior-work record

`P1-SEARCH-LOG.md` and `queries-2026-12-28.tsv` are the release search of 28 December 2026 (scope statement, query log, near works, citation checks, limits). It found no earlier statement of Theorems 1–6 in the sources searched; the closest works, Pimentel-Alarcón and Nowak (2017) and Ma and Olshevsky (2020), were then read in full by the coordinator and are compared in Section 15. It also found that the paper misdescribed the mechanism of Candès, Li, Ma and Wright, Theorem 2.3 ("delete the readings"); corrected to "remove the errors". `inputs/codex-priority/` (notes and query table) holds Codex's earlier bounded literature notes; the query table was renamed from `P1-codex-queries.tsv` to `queries.tsv`, the name its notes link to.

## Redactions

`inputs/exchange/codex-to-claude.md`: two local file paths were shortened to `<workspace>/`. SHA-256 of the original: `9d8fadd6fb6f2a9a1676fc92f32a738e6b68f08a0d7b713ec3fd7bb0f6b8a196`. Nothing else in this folder was changed; the exchange files are copies as of 27 December 2026, and the working exchange continued after they were copied.

## Examined texts

The release examinations of 27–28 December read `inputs/handoff-026-main.tex` (SHA-256 517d9eaa…43a9), the technical draft before the prose pass. `inputs/thm4/`, `inputs/thm12/` and `inputs/thm35/` hold the statement packets of the statement-only stages.

## Claims checks

| Folder | Scope | Result | Disposition |
|---|---|---|---|
| `exams/claims-1/` | abstract, Section 1, README, and every edit made after the proof examinations (`inputs/claims-1/`) | FINDINGS: 13 items, no mathematical error; dropped hypotheses ($B\ge1$, noise bound and sampling condition for Theorem 3, conditions for Theorem 5 and for the fast implementation), overstatements ("every spurious direction", "each row", "cost no more" without "to first order", a running-time degree claim), an incomplete input list in Theorem 2, a disclosure gap in the README status, and an imprecise Organization sentence | all 13 applied, 28 December; the four that touched the approved abstract were shown to the author for re-approval |
| `exams/claims-2/` | the final abstract, Section 1, README (with *Earlier work*), every edit since the examined draft (`inputs/claims-2/`), including the proof edits, and the descriptions of Pimentel-Alarcón and Nowak and of Ma and Olshevsky against their texts | FINDINGS: 9 items. The proof edits (absolute-loss thresholds, conjugate tests, $r^2$ cap, constants of Theorems 4 and 5, Theorem 2 inputs) were re-derived and found correct. Findings: Ma and Olshevsky misdescribed (corrupted nodes, not readings; recovery of uncorrupted rows and columns; $F$ may grow; the $+x$ term); Pimentel-Alarcón and Nowak allow any rank; the fixed-rank lower bound in the abstract needs independent sampling; the surplus-subspace test needs a subspace that nearly contains the column space; Theorem 2's converse sentence reversed the dependence; Theorem 5 summaries omitted $L$ and $r=o(\sqrt{N/\log N})$ and overstated "removed"; header and README status disagreed; the Role of AI sentence on reviews; the README called the post-review edits small | items 1, 2, 4–7 and 9 applied 28 December; item 3 changes the approved abstract and was shown to the author; item 8 not applied: the Role of AI paragraph is the author's fixed standard text, and the README status, this record and Appendix A state the limits it omits. The changed sentences went to `exams/claims-3/` |
| `exams/claims-3/` | the sentences changed after `claims-2` and the new paragraph on the model (`inputs/claims-3/`), against the body and the texts of Candès and Recht, Candès, Li, Ma and Wright, Ma and Olshevsky, and Pimentel-Alarcón and Nowak | FINDINGS: 7 items, none against a theorem: the noise bound missing from the Theorem 5 summary; the fixed-rank example dropped the unit-ball support; Candès and Recht also use positive semidefinite test matrices; $x=o(\log\log n)$ in Ma and Olshevsky; Theorem 5's proof uses Gaussian invariance rather than integration by parts; $p\le1/2$ for the one-sided example; "positive" missing in the README | all 7 applied 28 December, in the checker's wording; the four in the approved model paragraph were shown to the author |
| `exams/intro-equivalence/` | sentence-by-sentence claims equivalence of the restructured introduction against the previous one (`inputs/intro-equivalence/`), with new claims checked against the paper | FINDINGS: 5 items: a new interpretive phrase about Candès, Li, Ma and Wright §4.2 (the coordinator had read §4.2: it is their experiments section and asks the question verbatim); a lost "to first order"; "each row" stronger than the proof; "a different" clean quota dropped; an ambiguous "they" | all 5 applied 28 December; the interpretive phrase was removed |
