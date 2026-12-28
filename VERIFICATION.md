# Verification

No result depends on a computer calculation. The evidence for the theorems is the proofs in the paper; parts of those proofs are also checked in Lean 4 (below). AI systems reviewed the proofs in contexts separate from the ones that wrote them, and [audit/README.md](audit/README.md) lists what each review covered, what it found and what was changed. No independent human expert has examined them.

## What the proofs rest on

The exact-recovery parts of Theorems 3 and 5 use Theorem 1 of [Chen, Incoherence-optimal matrix completion](https://arxiv.org/abs/1310.0154). The consistency proof of Section 2 uses a bound of [Bandeira and van Handel](https://arxiv.org/abs/1408.6185) on the norm of random matrices with independent entries. The other cited results are standard probability inequalities and published theorems, named where they are used. No result assumes an unpublished theorem.

## Files

`make verify` compares every file with `MANIFEST.sha256`, using `sha256sum` or `shasum -a 256`. The manifest covers every file of the release except itself.

## Lean 4

The Lean files are in [`lean/`](lean/), with Lean and Mathlib v4.36.0 pinned in `lean/lean-toolchain` and `lean/lake-manifest.json`. GitHub Actions ([`.github/workflows/lean.yml`](.github/workflows/lean.yml)) builds them with `lean/scripts/build.sh`, which fails on any warning. Later steps of the workflow reject `sorry`, `admit`, `native_decide` and new axioms, print the axioms of every declaration listed in `lean/MinorityCleanAudit.lean`, and run `lean/scripts/check_axioms.py`: each listed name must appear exactly once in the report, with only `propext`, `Classical.choice` and `Quot.sound`. [`evidence/lean-axioms.txt`](evidence/lean-axioms.txt) is the report of strict run [52213301518](https://github.com/jeff-kline/matrix-recovery-minority-clean/actions/runs/52213301518) on commit c30327c, 71 declarations. To check the report locally: `python3 -m venv .venv && .venv/bin/python -I lean/scripts/check_axioms.py lean/MinorityCleanAudit.lean evidence/lean-axioms.txt`.

## Rebuilding the paper

`make paper` replaces `paper/main.pdf` with a rebuilt copy. It needs `pdflatex`, `glyphtounicode.tex` and the packages `amsmath`, `amssymb`, `amsthm`, `amsfonts`, `booktabs`, `microtype`, `fancyhdr`, `geometry`, `xcolor` and `hyperref`. It runs three passes and fails if the last log reports an undefined reference, an overfull box or a request to run LaTeX again. The recorded compiler is pdfTeX 3.141592653-2.6-1.40.22 (TeX Live 2021/MacPorts 2021.58693_2). With it, repeated builds give identical files. Other TeX versions can give a PDF with another hash.

SHA-256 of `paper/main.pdf`: `c1871fef4af8c16bad245823b376109ec216c75d696afc2b7ee6e42b56d0674c`

This living PDF differs from the tagged one only in its title block, which now shows the version, the DOI and the date of first release, and in its section "Release history". The tagged PDF has SHA-256 `dc510b21928ca1ab22a3d1e0d2e5bdbe43a85ac02e578fd885518c7f5b5ef449`, and `make paper` on the Zenodo archive reproduces it.
