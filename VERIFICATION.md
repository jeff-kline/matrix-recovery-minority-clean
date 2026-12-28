# Verification

No result depends on a computer calculation, and there is no formal proof. The evidence for the theorems is the proofs in the paper. AI systems reviewed the proofs in contexts separate from the ones that wrote them, and [audit/README.md](audit/README.md) lists what each review covered, what it found and what was changed. No independent human expert has examined them.

## What the proofs rest on

The exact-recovery parts of Theorems 3 and 5 use Theorem 1 of [Chen, Incoherence-optimal matrix completion](https://arxiv.org/abs/1310.0154). The consistency proof of Section 2 uses a bound of [Bandeira and van Handel](https://arxiv.org/abs/1408.6185) on the norm of random matrices with independent entries. The other cited results are standard probability inequalities and published theorems, named where they are used. No result assumes an unpublished theorem.

## Files

`make verify` compares every file with `MANIFEST.sha256`, using `sha256sum` or `shasum -a 256`. The manifest covers every file of the release except itself.

## Rebuilding the paper

`make paper` replaces `paper/main.pdf` with a rebuilt copy. It needs `pdflatex`, `glyphtounicode.tex` and the packages `amsmath`, `amssymb`, `amsthm`, `amsfonts`, `booktabs`, `microtype`, `fancyhdr`, `geometry`, `xcolor` and `hyperref`. It runs three passes and fails if the last log reports an undefined reference, an overfull box or a request to run LaTeX again. The recorded compiler is pdfTeX 3.141592653-2.6-1.40.22 (TeX Live 2021/MacPorts 2021.58693_2). With it, repeated builds give identical files. Other TeX versions can give a PDF with another hash.

SHA-256 of `paper/main.pdf`: `b5d293a2028dc4268a0c2864e318a2814689bdc520f5a105e9e4e05afc8f7aba`
