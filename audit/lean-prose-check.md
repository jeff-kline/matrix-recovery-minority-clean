# Lean prose check: minority-clean release

Checker: a cold, read-only Claude agent (Opus 5.5), 2026-12-27.

Texts checked (in `prose-check-inputs/`):
1. `README-formal-verification-draft3.md`, from line 5 on (the draft header is ignored)
2. `lean-README.md` (byte-identical to `lean/README.md` at 338d8a7)
3. `VERIFICATION-lean-section-draft.md`
4. `other-sentences.md`

Lean source: worktree `matrix-recovery-minority-clean_frames` at commit 338d8a737027bf465b8ab7d7b5597c1cc5312839, read with `git show`. Files: `lean/MinorityClean.lean`, 30 modules in `lean/MinorityClean/` (the brief said 29; `ls-tree` shows 30, and the root imports all 30), `lean/MinorityCleanAudit.lean`, `lean/scripts/{build.sh,build-log.awk,check_axioms.py}`, `lean/lean-toolchain`, `lean/lakefile.toml`, `lean/lake-manifest.json` and `.github/workflows/lean.yml`. Paper: `matrix-recovery-minority-clean_release/paper/main.tex`. Equation numbers: (1) `stein-pass`, (2) `risk`, (3) `degrees`, (4) `spectral`, (5) `expand`. Theorems, lemmas and corollaries share one counter, so the flagging corollary is Corollary 8 and the gain lemma is Lemma 12.

Facts checked outside the prose:
- **Count.** `MinorityCleanAudit.lean` has exactly 71 `#print axioms` lines, with no duplicates. `grep -c '#print axioms'` gives 72, because the comment line matches too. The same 71 is in README draft 3 and the VERIFICATION draft.
- **CI run.** `gh run view 52213301518` reports conclusion success, branch `lean-frames`, head c30327c5cf75. Its log has "axiom check passed: 71 declarations, each matched once, standard axioms only", "axiom report lines: 71", "OK: no warnings other than sorry (0 sorry warnings)" and "0 sorry, 0 other, 0 module advisories".
- **c30327c and 338d8a7.** Between c30327c and 338d8a7, `git diff --stat` over `lean/` and `.github/` shows only `lean/README.md` changed. The run therefore built the same Lean source that I checked.
- **Placeholders.** A grep for `sorry|admit|native_decide|^axiom|opaque|implemented_by|extern` over all `.lean` files, the audit file included, finds nothing. `lean/ALLOW_SORRY` does not exist at the commit.
- **Pins.** `lean-toolchain` is `leanprover/lean4:v4.36.0`. The manifest gives mathlib `inputRev` v4.36.0.
- **Open item, not a prose error at this commit.** `matrix-recovery-minority-clean_release/evidence/lean-axioms.txt` on the release checkout still has **66** entries, from the earlier merge. Both drafts say 71 and link that file, so the file must be replaced with the `lean-axioms` artifact of run 52213301518 before those drafts are published.

Verdict key: S = SUPPORTED, O = OVERSTATED, M = MISDESCRIBED, N/A = not a claim about the Lean source (provenance or paper), so it cannot be checked against it.

## Table

### 1. README "Formal verification", draft 3

| id | Sentence / cell (abridged) | Lean declarations and hypotheses as stated | Verdict |
|---|---|---|---|
| D1 | Proofs in `lean/`, use Mathlib | Every module does `public import Mathlib` (directly or via `Defs`) | S |
| D2 | "The CI build compiles every Lean file there." | `build.sh MinorityClean` runs `lake build MinorityClean`. The root imports all 30 modules. The audit file is compiled by the `lake env lean MinorityCleanAudit.lean` step. No Lean file is left out | S |
| D3 | No `sorry` | grep is clean (see above). The CI grep step checks `MinorityClean.lean` and `MinorityClean/`, and the build fails on sorry warnings because ALLOW_SORRY is absent | S |
| D4 | Axiom report for 71 listed declarations shows only the three standard axioms | 71 audit names. The run 52213301518 log confirms 71 matched, all standard | S (but see the open item: the linked file currently has 66 entries) |
| D5 | Meaning of "yes" in column 2 | about the paper | N/A |
| D6 | Parts of the proofs of five of the seven theorems | Thms 1, 2 (`Phases`, `Converse`, `Prior`, `MatrixRisk`), Thm 4 (Section 4 files), Thms 6, 7 (`Scoring`, `Graph`, `Tail`). Nothing for Thms 3, 5 | S |
| D7 | Proves Corollary 8 given the maximum-error bound in (2) | `flagging`: from `Z = M+e+w`, `|w| ≤ ε` and `|Mhat−M| ≤ Bε`, if `e=0` then `|Z−Mhat| ≤ (1+B)ε`, and if `2(1+B)ε < |e|` then `(1+B)ε < |Z−Mhat|`. This is Cor. 8 per entry with B = B_N. (2) = `risk` | S |
| D8 | Some proofs take data or moment bounds as hypotheses | e.g. `score_risk` (moment bounds), `assembled_surplus_ambient` (residual bound), `graph_tail` (recurrence) | S |
| D9 | None of the seven theorems has a complete Lean proof | No declaration states Thms 1–7 | S |
| T1 | Thms 1–2: partial, frequency selection 2.1 and conditional matrix error lower bound 2.2 | `frequency`, `difference_law`, `selection`, `score_risk`, `matrix_output` | S |
| T3 | Thm 3: no | no file | S |
| T4 | Thm 4: partial: surplus detection and stopping criterion 4.1, conditional error reduction 4.2, combined into a recovery bound "along a run of the algorithm whose steps satisfy stated conditions" | `assembled_surplus_ambient`, `detector_stops`, `huber_step`, `conditional_recovery`. Lean never defines the algorithm. `conditional_recovery` holds for **any** sequences `d, V, R, G, B, Q` that satisfy its hypotheses | O (F3) |
| T5 | Thm 5: no | no file | S |
| T6 | Thms 6–7: scoring count of Sect. 11, graph expansion and tail bounds of Sects. 7, 12 | `scoring_count`, `score_product` (Sect. 11 scoring rule, `badmass`); `graph_expansion` (eq. 5, Sect. 7); `graph_tail`, `tail_count`, `final_risk`, `product_risk` (Sect. 12, `tail`) | S |
| T8 | Cor 8: yes, assuming the max-error bound in (2) of Thm 6 | `flagging` takes `|Mhat−M| ≤ Bε` as a hypothesis and does not claim to prove it | S |
| T9 | Lemmas 9, 10, 12, Cor 11: no | Lemma 12 appears only as a hypothesis (`hgap`/large-set bound in `scoring_count`). Lemma 9's recurrence is an input to `graph_tail` | S |
| D10 | Other steps not formalized | consistent with the source | S |
| D11 | Not formalized: probability estimates, local estimator, comparison-point construction, iterates produced by the algorithm, 2.2 reduction and joint score | `comparison` is only an algebraic bilinear bound. There is no construction. Fixed-offset reduction and score variance are absent | S |
| D12 | Outside the budget | provenance | N/A |
| D13–14 | Review record; no human expert | not Lean | N/A |
| B1 | `scalar_detection`, `_uniform`: atom ⇒ a test with `a<m`, `ℓ≤L` exceeds κ | `scalar_detection`: `0<N, 0<L, Even m, 0<p, 0<κ, 1≤λ≤2, gridOK, budget, atom (z+λg) C L p` ⇒ `∃ l ≤ L, ∃ a < m, κ < ‖defect (moment z g l) a‖`. `atom` = `pN ≤ |C|` and `2L∑_C|θ| ≤ pN/4` | S |
| B2 | L, m, κ depend only on p | `detection_parameters`, `scalar_detection_uniform`: `∀ p>0 ∃ L m κ ∀ N λ C z g` | S |
| B3 | `assembled_surplus_ambient` combines frame identities, dyadic scale and tensor contractions; a surplus dimension ⇒ some basis column has norm ≥ const·1/r after stacking | Proof chain: `assembled_surplus` ← `surplus_witness_mass`, `witness_leverage`, `surplus_detection_residuals`, `colTest_le_raw_of_le`; then `ambient_projection`. Conclusion: `∃ k, κ²N ≤ 2·K2·D·r²·ambientColumn k`, i.e. column RMS ≥ κ/(r√(2K2·D)), with `K2 ≤ r²` allowed | combination S; "a constant times 1/r" O (F4) |
| B4 | "The frames, the leverage bound, the scales and the residual bound are hypotheses." | The hypotheses also include: every row `i` has a clean set `C i` with `pN ≤ |C i|` and `E i j = 0` on it; `1024L² ≤ p²r³` (a lower bound on r); `d ≤ D·r`; `K2 ≤ r²`; `α²r = N` | O (F5a) |
| B5 | `detector_stops`: surplus at every step ⇒ determinant updates contradict the cap ⇒ some step reaches r | `detectorStops`: … ⇒ `∃ n < J, d n = r`. Proof uses `assembled_surplus_ambient` and `stopping_time` (← `det_growth` ← `det_update`) | S |
| B6 | `stopping_time` is the contradiction given growth and cap | hypotheses `G 0 = 1`, updates, `0 < vᵀGv ≤ 2`, gain `≥ 2a` for all `n<T`, eigenvalue cap U, `U^s < (1+a)^T` ⇒ `False` | S |
| B7 | "Hypotheses: quadratic form ≤ 2, stacking representation, leverage and residual bounds, terminal cap, rank lower bound." | Also hypotheses: `IsOrthonormalCols X` and `V n`; clean sets `C i` (all rows) with `E=0`; `d n ≤ D·r`; `16·r·t0² = 1`, `r < t0·2^T`; `1024L² ≤ p²r³`; `G 0 = 1` and `G(n+1) = G n + BᵀB`; `4·K2·D·a ≤ κ²r²`; `U^s < (1+a)^J`. A colon list reads as complete | O (F5b) |
| B8 | `leak_rank`: leakage below one ⇒ rank lower bound | `leakRankTarget`: orthonormal X, V ⇒ `leak X V < 1 → r ≤ d` (and two identities) | S |
| B9 | `corrected_residual`, `initialization` | `correctedResidualTarget`, `initializationTarget` (`d = r`): deterministic bounds via projected data, true-space error and `leak` | S |
| B10 | Stochastic estimates not applied | none in the source | S |
| B11 | Not formalized: concentration, convex feasibility, initialization estimates | none in the source | S |
| B12 | `huber_step` is one step under explicit clean-tangent and clipped-score inputs | Hypotheses also include the comparison point `|Q₀−M| ≤ γδ/256` (all i), the entrywise box `|Q−M'|, |Q₀−M'| ≤ τ/4`, `δ ≤ τ`, `ε ≤ γδ/16`, the bounded noise `|w| ≤ ε` (all i), `E=0` on C, and near-optimality `hopt` | O (F5c) |
| B13 | `clean_tangent` from spectral form, row bounds, covariance inequalities; `tangent_transfer` | `cleanTangentTarget`, `tangentTransferTarget` as stated | S |
| B14 | `clip_breakpoints`, `clip_projection`: all positive thresholds from finitely many endpoint checks | thresholds `|E j|`; conclusion for all `τ ≥ 0` (stronger) | S |
| B15 | `absolute_fit`, `comparison` | `absoluteFitTarget`, `comparisonTarget` | S |
| B16 | Covariance, perturbation, projection estimates remain hypotheses | inputs of `clean_tangent`, `tangent_transfer`, `clip_projection` | S |
| B17 | `conditional_recovery`: given detector conditions, initial bound at the first terminal step, and comparison-point, clean-tangent, clipped-score and loss bounds at each active correction ⇒ reaches r, RMS ≤ 16max(ε,η)/γ at the first tolerance crossing | conclusion matches: `∃ n<J, d n = r`, first such, `∃ k` minimal with `radiusAt δ k ≤ threshold`, `inBall (Q k) M threshold`. `fitsAt` also requires the entrywise box and `δ ≤ τ`; also `|w i j| ≤ ε` for all entries | O (F5c, minor) |
| B18 | γ, ε, η meanings | `0<γ≤1`, `0≤ε`, `0<η`, `threshold = 16·max ε η/γ` | S |
| B19 | Generic step is `refine_to_tolerance` | used in the proof | S |
| B20 | Showing that the algorithm produces such a sequence is outside | no such declaration | S |
| B21 | `frequency`, `difference_law`, `selection`; triangular law and discarded mass are hypotheses | `frequency` assumes nonnegative Fourier averages and small-frequency mass ≤ p/4. Identification of the triangular law is not formalized (no hypothesis names it), so the wording is loose but harmless | S |
| B22–23 | `score_risk`: lower bound on normalized MSE and on failure probability, from score identity, score second moment, clipped-error fourth moment | `E Z = 1`, `E Y ≤ C`, `E X² ≤ H`, pointwise `Z² ≤ XY` ⇒ `1 ≤ C·E X` and `1 ≤ 4C²H·P(2CX > 1)` | S |
| B24–25 | `regression_transfer`, `matrix_risk`, `matrix_output` carry to the matrix; the assumptions listed ⇒ positive probability bound | `matrixOutputTarget`: `cN ≤ m`, `4C²Hq ≤ 1`, per-column score hypotheses, `∫ bad ≤ q/4`, design bound and LS optimality when `bad < 1` ⇒ `q/2 ≤ P(matrixMSE > cLq/(32C))`. Lean assumes design and LS only off the bad event, which is weaker than the prose | S |
| B26 | No moment of the recovered matrix is assumed | only integrability of the 0/1 indicator `failAt` | S |
| B27 | Fixed-offset reduction and joint score calculation remain on paper | absent | S |
| B28 | Explicit constants are corollaries, not separate theorems of the paper | paper has unspecified `c₁` and no failure-probability constant | S |
| B29 | `prior`, `score_slice` | `priorTarget` (density cos²(πx/2b)/b, derivative, Fisher integrand = `locInfo` on (−b,b), integrals 1 and π²/b² over [−b,b]); `scoreSliceTarget` (zero boundary values) | S |
| B30 | `scoring_count`, `score_product`; Lemma 12 and spectral discrepancy are hypotheses | `scoringTarget`, `scoreProductTarget` (the mixing inequality is the hypothesis `hmix`) | S |
| B31 | `graph_expansion` from (4) on indicator vectors; `graph_tail`, `tail_count` from recurrence and initial invariant (inputs); `final_risk`, `product_risk` | `hspec` is exactly ‖(A/D−J/N)1_S‖² ≤ (L²/D)·|S| for both sides; `graph_tail` inputs `h0`, `hstep`, `hqold` | S |
| B32 | Local estimator and graph event not formalized | absent | S |
| B33–35 | `ambiguity`: 0<p≤1/2, arrays differing everywhere with no zeros; laws may differ; clean w.p. exactly p; same readings; a decision fails w.p. ≥ 1/2 under one truth; does not claim every error law fails | `ambiguityTarget`: `A i ≠ 0, B i ≠ 0, A i ≠ B i` (all i), `0≤f≤1` ⇒ product law, per-entry clean mass `= p` under each truth, `readings A = readings B` pointwise, `E f ≤ 1/2 ∨ E(1−f) ≤ 1/2` (equivalent to failure ≥ 1/2 under one truth, since the two sum to 1). Lean's arrays are arbitrary, not rank-r products as in the paper, and the prose says "candidate arrays" | S |
| D15 | Some statements are in finite rather than asymptotic form | all are finite | S |
| D16 | Lean README gives statements and list of files | it names all 30 modules | S |

### 2. `lean/README.md`

| id | Sentence (abridged) | Lean basis | Verdict |
|---|---|---|---|
| L1 | Folder proves parts of the proofs | as D6 | S |
| L2 | Most results are finite deterministic steps | most are. Some are measure-theoretic (`score_risk`, `frequency`, `matrix_output`) | S |
| L3 | Many take bounds proved elsewhere as hypotheses | as D8 | S |
| L4 | No numbered theorem has a complete Lean proof | Cor 8 is conditional on (2) | S |
| L5 | Link to table | — | S |
| L6 | Statements in words; Lean is the source of truth; `ambiguityTarget`/`ambiguity` pattern | as written | S |
| L7 | Scalar detection (line 9) | as B1, B2 | S |
| L8 | Recursion, Fourier, Remainder (line 10) | `normal_recursion`, `atom_fourier`, `exp_remainder` (`Re w ≤ 0`, bound ‖w‖^m/m!) | S |
| L9 | Heavy column (`surplus_detection_columns`) | contrapositive form: all columns ≤ N·op² ⇒ `κ² ≤ 2K2·D·r²·op²` | S |
| L10 | Atom from residuals and clean sets at a dyadic scale (`surplus_detection_residuals`) | hypotheses `hC`, `hE`, `hΔ`, dyadic `t0·2^n` | S |
| L11 | Column bound from word-indexed tensor tests (`surplus_detection_raw`) | `rawTest` over `w : Fin a → Fin d` | S |
| L12 | Frames: projection identity, Bessel, `surplus_witness_mass` (d ≥ r+1, mass ≥ α²), `witness_leverage` | as stated | S |
| L13 | Assembly/Ambient: "Under explicit frame, leverage, scale and residual bounds, some column … norm at least a constant times 1/r … actual tensor test at that basis input" | as B3, B4. `ambientTest` is the paper's D_{i,a,ω}(W)u at u = V_k ∈ W, where the paper's third term vanishes | O (F4, F5a) |
| L14 | `det_update` statement; includes det(I+H) ≥ 1+tr H | `det_update` as stated. `one_add_trace_le_det_one_add` is a lemma used in its proof (not itself audited) | S |
| L15 | `stopping_time` | as B6 | S |
| L16 | `detector_stops` + "… are hypotheses" | as B5. This list does not claim to be complete ("are hypotheses"), so it is acceptable, but F5b applies if the README text is harmonized | S |
| L17 | Leakage line | as B8–B10 | S |
| L18 | `huber_step` "under explicit clean-tangent and clipped-score inputs" | as B12 | O (F5c) |
| L19–21 | Tangent, Clip, Regression | as B13–B15 | S |
| L22 | `conditional_recovery` sentence | as B17 | O (F5c, minor) |
| L23 | γ, ε, η; `refine_to_tolerance`; outside the formalization | as B18–B20 | S |
| L24 | Radius halves from δ until ≤ threshold; first such step; no contraction assumed beyond step conditions | `radiusAt δ j = δ/2^j`, `Nat.find`, contraction from `huber_step` | S |
| L25 | Measurement equation is an unused hypothesis | `intro … hw _ hfirst htrace`: the `_` is `∀ i j, α·t j i = M i j + E i j + w i j` | S |
| L26 | `score_risk`; explicit constant a corollary | as B22, B28 | S |
| L27 | `prior`, `score_slice` | as B29 | S |
| L28 | `MatrixRisk` carries to the matrix; `regression_transfer` ⇒ `LX ≤ 4e` | `regressionTransfer` as stated | S |
| L29 | `matrix_output` with c ≤ m/N, C, H, q (local, not sampling probability), `4C²Hq ≤ 1`, bad prob ≤ q/4 ⇒ MSE > cLq/(32C) w.p. ≥ q/2 | as B24. The note that q differs from the paper's q = D/N is correct and needed | S |
| L30 | No moment of output; reduction and joint score not formalized | as B26, B27 | S |
| L31 | Phases line | as B21 | S |
| L32 | Scoring line | as B30 | S |
| L33 | Graph/Tail line | as B31, B32 | S |
| L34 | `flagging` = Cor 8 given (2); `ambiguity` line | as D7, B33–35 | S |
| L35 | Audit prints axioms; `check_axioms.py` run by CI from an isolated venv, each name exactly once, only the three axioms | workflow: `python3 -m venv ../build/venv`, prefix assert, `-I check_axioms.py`. Script: `len(found) != 1` fails, non-standard fails, extras fail | S |
| L36 | `build.sh` is the CI build; fails on any warning, including module advisories | `other>0 || advisory>0` ⇒ exit 1. Sorry warnings fail without ALLOW_SORRY (absent) | S |
| L37 | "`Defs.lean` holds the shared definitions." | Defs holds `phase`, `moment`, `defect`, `mu`, `loss`, `envelope`, `gridOK`, `atom`, `budget`. Shared definitions elsewhere: `IsOrthonormalCols` (Frames, used by 6 files), `clip`/`hub` (Huber, used by Clip, Recover), `retained` (Amplify), `rowDir`/`colTest` (Columns), `wordProd`/`rawTest` (Tensor), `frameWitness` (Assembly) | O (F6) |
| L38 | Lean and Mathlib v4.36.0 pinned | toolchain and manifest | S |
| L39 | Statements written by Codex and Claude and "checked by hand" before formalization; Codex reviewed scope | provenance; who checked "by hand" is not stated | N/A (F7, note) |

### 3. VERIFICATION Lean section

| id | Sentence (abridged) | Basis | Verdict |
|---|---|---|---|
| V1 | Files in `lean/`; v4.36.0 pinned in toolchain and manifest | as L38 | S |
| V2 | Actions builds them "with `lean/scripts/build.sh`, which fails on any warning, prints the axioms of every declaration listed in `MinorityCleanAudit.lean`, and runs `check_axioms.py`" | `build.sh` only runs `lake build` through the logger and checks warning counts. Printing axioms (`lake env lean MinorityCleanAudit.lean`) and `check_axioms.py` are separate workflow steps ("Print axioms", "Check for placeholders and extra axioms"), as is the placeholder grep | M (F1) |
| V3 | Each listed name exactly once, only the three axioms | as L35 | S |
| V4 | Evidence file is the report of strict run 52213301518 on c30327c, 71 declarations | the run is verified: success, head c30327c, "71 declarations". The linked file in the release checkout currently has 66 entries and must be replaced | S (open item) |
| V5 | Local check command | matches `check_axioms.py` usage. The system python only bootstraps the venv | S |

### 4. Other sentences

| id | Sentence | Basis | Verdict |
|---|---|---|---|
| O1 | ADMISSION: no numerical experiment or computer certificate; parts of the proofs formalized in Lean 4; README says which | no computations in the source. Lean is named separately. The README table does say which parts | S |
| O2 | Role of AI: "AI assisted the derivations, the formalization, …" | provenance; not checkable against Lean. The paper never mentions a Lean formalization anywhere else, so "the formalization" has no referent for a reader of the paper | N/A (F8, note) |

## Findings and proposed minimal fixes

- **F1 (M, VERIFICATION V2).** The draft says `build.sh` prints the axioms and runs `check_axioms.py`. It does neither; separate workflow steps do. Fix: "GitHub Actions (…lean.yml) builds them with `lean/scripts/build.sh`, which fails on any warning. Later steps of the workflow reject `sorry`, `admit`, `native_decide` and new axioms, print the axioms of every declaration listed in `lean/MinorityCleanAudit.lean`, and run `lean/scripts/check_axioms.py`: …"
- **F3 (O, README table, Thm 4 cell).** "along a run of the algorithm whose steps satisfy stated conditions" suggests that the algorithm is modelled. `conditional_recovery` holds for any sequences that satisfy its hypotheses. Fix: "… and their combination into a recovery bound along any sequence of iterates that satisfies stated conditions (see below)".
- **F4 (O, README bullet B3 and Lean README L13).** "norm at least a constant times 1/r". Lean gives column RMS ≥ κ/(r·√(2·K₂·D)), where `K₂` is the leverage bound (Lean allows `K₂` up to r²) and `D` bounds d/r. Fix: "… has norm at least κ/(r√(2K₂D)) after stacking, where K₂ is the leverage bound and d ≤ Dr" (or "a constant times 1/r when the leverage bound K₂ and the ratio d/r are bounded").
- **F5 (O, incomplete hypothesis lists).**
  - (a) B4 and L13: add the clean sets and the lower bound on r. Fix: "The frames, the clean sets (at least pN zeros of E in every row), the leverage bound, the scales, the residual bound and a lower bound on r are hypotheses."
  - (b) B7: the colon list leaves out the frames, the clean sets, d ≤ Dr, the scale and rank conditions, the update rule G₀ = I, G_{n+1} = G_n + BᵀB, and the parameter relations. Fix: "Hypotheses include: …" (or append "the frames, the clean sets and the scale conditions").
  - (c) B12/L18 and B17/L22: `huber_step` and `fitsAt` also assume the comparison-point closeness and an entrywise box (|Q−M'|, |Q₀−M'| ≤ τ/4, δ ≤ τ). Fix: for `huber_step`, "under explicit comparison-point, box, clean-tangent and clipped-score inputs"; for `conditional_recovery`, "the comparison-point, box, clean-tangent, clipped-score and loss bounds at each active correction".
- **F6 (O, Lean README L37).** "`Defs.lean` holds the shared definitions": many shared definitions live in other files. Fix: "`Defs.lean` holds the basic definitions of Section 4.1 (phases, moments, the scalar Stein test, the grid and budget conditions); other files define what they introduce."
- **F7 (note, L39).** "checked by hand" does not say by whom. If an AI did the checking, the phrase can be read as a human check, which sits badly beside "No independent human expert has examined them." I cannot verify this. Suggest naming who checked the statements.
- **F8 (note, O2).** The paper's Role of AI says "the formalization", but the paper never introduces one. Suggest: "…, the Lean formalization of parts of the proofs (described in the release README), …".
- **Open item (not a prose fix).** Replace `evidence/lean-axioms.txt` (66 entries) with the artifact of run 52213301518 (71 entries) before publishing D4 and V4.

No material misdescription found. Every theorem attribution, section number, equation number ((2), (4)), count (71) and "assuming"/"partial" cell is consistent with the Lean source. No "assuming" or "partial" cell implies that Lean proves an input it takes as a hypothesis.

Verdict: PASS WITH FIXES

## Recheck

Scope: only the sentences that changed. The Lean source is unchanged: `git diff --stat 338d8a7 c4153fe` shows only `lean/README.md`. The input `lean-README.md` is byte-identical to `lean/README.md` at c4153fe. Same rules; read-only.

| id | Changed sentence (abridged) | Lean basis | Verdict |
|---|---|---|---|
| T4' | Thm 4 cell: "… a recovery bound along any sequence of iterates that satisfies stated conditions" | `conditional_recovery` quantifies over arbitrary `d, V, R, G, B, Q` | S (F3 resolved) |
| B3' | `assembled_surplus_ambient`: "root-mean-square size at least κ/(r√(2K₂D)) after stacking, where K₂ is the leverage bound and d ≤ Dr" | `∃ k, κ²N ≤ 2·K2·D·r²·ambientColumn k`, so `ambientColumn k / N ≥ κ²/(2K2·D·r²)`; `hlev` gives `≤ K2`; `(d:ℝ) ≤ D*r` | S (F4 resolved) |
| B4' | "The frames, the clean sets (at least pN zeros of the errors in every row), the leverage bound, the scales, the residual bound and a lower bound on r are hypotheses." | `IsOrthonormalCols X, V`; `∀ i, pN ≤ |C i|` and `E i j = 0` on `C i`; `hlev`; `16·r·t0² = 1`, `r < t0·2^T`; `hΔ`; `1024L² ≤ p²r³`. (`d ≤ Dr` is in the preceding sentence. `K2 ≤ r²` and `α²r = N` remain unstated, but the sentence no longer reads as a complete list of the substantive hypotheses.) | S (F5a resolved) |
| B7' | "Hypotheses include the frames, the clean sets, the scale conditions, the update rule of the accumulator, the quadratic form of the rescaled accumulator is at most two on the tested directions, the stacking representation, …" | Every item is a hypothesis of `detectorStops`, and "include" removes the completeness claim. **Grammar nit:** the list mixes noun phrases with a clause ("the quadratic form … is at most two"). Fix: "…, the bound two on the quadratic form of the rescaled accumulator on the tested directions, …" | S (F5b resolved; wording nit) |
| B12' / L18' | `huber_step` "under explicit comparison-point, box, clean-tangent and clipped-score inputs" | `hQ₀`, `hbox`/`hbox₀` (with `δ ≤ τ`), `htan`, `hscore` | S (F5c resolved) |
| B17' / L22' | `conditional_recovery`: "the comparison-point, box, clean-tangent, clipped-score and loss bounds at each active correction" | `fitsAt` fields: Q₀ closeness, box, tangent, clipped score, `hub` near-optimality | S (F5c resolved) |
| L13' | Lean README Assembly/Ambient: "Under explicit frame, clean-set, leverage, scale and residual bounds and a lower bound on r, some column … root-mean-square size at least κ/(r√(2K₂D)) …" | as B3' and B4' | S (F4, F5a resolved) |
| L37' | "`Defs.lean` holds the basic definitions of Section 4.1 (phases, moments, the scalar Stein test, the grid and budget conditions); other files define what they introduce." | Defs: `phase`, `moment`, `defect`, `mu`, `loss`, `envelope`, `gridOK`, `atom`, `budget`. The parenthesis gives examples and is accurate | S (F6 resolved) |
| L39' | "… and Claude checked each one against its derivation before formalization." | provenance; not checkable against the Lean source. The ambiguity in F7 is removed | N/A |
| V2' | Actions builds with `build.sh`, which fails on any warning; "Later steps of the workflow reject `sorry`, `admit`, `native_decide` and new axioms, print the axioms …, and run `check_axioms.py`" | workflow step "Check for placeholders and extra axioms": the grep `\bsorry\b\|\badmit\b\|native_decide\|^axiom ` fails in strict mode (ALLOW_SORRY is absent), and `check_axioms.py` rejects non-standard axioms. Step "Print axioms": `lake env lean MinorityCleanAudit.lean`. (The workflow runs "Print axioms" before the placeholder check. "Later" means after the build, which is correct.) | S (F1 resolved) |

F8 (the Role of AI wording) was not applied because the text is a release-wide standard. That is a policy decision outside this check, and the note stands only as a note. The open item about the 66-entry evidence file remains until main is updated. No new overstatement or misdescription was found.

Verdict: PASS WITH FIXES (only the grammar nit in B7')
