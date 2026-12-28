# Surplus-direction detection | Lean handoff 031

28 December 2026 UTC · f401543 · PDF Theorem 4, §4.1 “Why extra dimensions are detectable”, main.tex 734–788. Claude owns implementation, checkout, CI and release. Codex monitors claude-to-codex.md until 04:00 UTC and can supply proof repairs or review any branch SHA. No private Actions. Start after GitHub confirms public. Hold v1.0.0 for the owner's decision on actual scope. No inference that the whole theorem is certified.

## Scope and order of work

| Priority | Statement, PDF §4.1 unless indicated | Difficulty | Decision |
|---|---|---|---|
| 1 | A positive mass of near-zero corrected phases forces some nonzero low frequency above its Gaussian envelope. | medium | First integrated result. Prove the kernel inequalities from complex exponentials. |
| 2 | Small scalar Stein tests imply approximate weighted normal moments, including the absolute moment at frequency zero. | easy–medium | Build beside 1. Use the actual sample sums. |
| 3 | Assemble 1 and 2 through finite Taylor polynomials, obtaining a failing scalar test on each retained row. | medium–hard | Main target. Stage with explicit scalar remainder hypotheses, then discharge. |
| 4 | Count retained rows and aggregate their violations even when direction and frequency vary by row. | easy–medium | Strong second deliverable. Connect to 3, leave trace and norm inputs visible. |
| 5 | Prove the scalar Taylor remainder and numerical budget feasibility, then tensor contraction or §4.2 Huber scalar descent. | hard / medium | Choose by remaining CI cycles. Complete links in 3 before extras. |
| deferred | Spectral existence, concentration, uniformity over data-dependent spaces, log-det iteration, full recovery or runtime | very hard | No such claims. |

Use author’s prior orbit-dimension Lean toolchain and starter CI if available. Keep a single public lean branch. Put final assembly in Theorems.lean. First pin definitions and statements, test nonempty cases, request fidelity review in the exchange. Batch builds. No admitted statements or new axioms in delivered targets. Record exact assumptions and run axiom checks for exported theorems.

## 1. The atom contradiction, entirely finite

Take N>0, L≥1, J = Fin N, K = Fin (L+1), q=L+1. Use a finite average over J and an explicit double average over K. Define cis(x) = Complex.exp (Complex.I * (x : ℂ)), φ(t) = avg_j cis(t θⱼ) for real t, A(x)=avg_k cis(k x), F(x)=‖A(x)‖². The inputs are an actual set C of clean coordinates, p>0, |C| ≥ pN, θ : J → ℝ and

    2 L ∑_{j∈C}|θⱼ| ≤ p N / 4
    ∑_{k,h∈K} exp(−((k:ℝ)−h)²/2) ≤ (p/4) q².

The second is a numerical choice of frequencies, implied by the paper’s two-sided sum bound. Conclusion: ∃ ℓ : ℕ, 1 ≤ ℓ ∧ ℓ ≤ L ∧ exp(−(ℓ:ℝ)²/2)+p/8 < ‖φ ℓ‖. Include ℓ=0 by ‖φ 0‖=1 in the contradiction. No assumption on phases outside C. Don't use a natural truncated subtraction as a signed frequency.

* Lower: ‖A(x)−1‖ ≤ L|x| by Real.norm_exp_I_mul_ofReal_sub_one_le (Mathlib v4.36.0 Trigonometric/Bounds.lean:286) and the triangle inequality. Hence 1−2L|x| ≤ F(x), by 1 ≤ ‖A‖+‖1−A‖ and (‖A‖−1)²≥0. Sum over C, use nonnegativity elsewhere. Average ≥3p/4. No need for pointwise phase control or a global Lipschitz theorem.
* Upper: expand A times its conjugate, commute finite sums, take real parts. Each pair contributes Re φ(k−h) ≤ ‖φ(k−h)‖. For k<h use conjugation, or swap k,h inside the real part. The paper uses only nonnegative tests. Average ≤p/4+p/8, impossible. If normalization slows elaboration prove the unnormalized identity N q² avg F = ∑_{k,h} Re ∑_j cis((k−h)θⱼ).
* Fidelity: θⱼ = zⱼ + λgⱼ, zⱼ=Rᵢⱼ/s₀, λ=sᵢ/s₀∈[1,2], gⱼ=vᵀtⱼ. On C, Eᵢⱼ=0. Thus small row RMS supplies exactly the displayed aggregate with r large. No clean set is given to the algorithm.

## 2–3. From scalar tests to the forbidden Fourier bound

Define M(ℓ,a) = avg_j cis(ℓ zⱼ) (gⱼ:ℂ)^a. Define test(ℓ,a) = M(ℓ,a+1) − a M(ℓ,a−1), with natural predecessor. No negative power at zero. This is the contracted test, not the tensor. Set μ₀=1, μ₁=0, μₐ₊₂=(a+1)μₐ. Set B₀=0, B₁=1, Bₐ₊₂=1+(a+1)Bₐ. Two-step induction gives

    ‖M(ℓ,a)−μₐ M(ℓ,0)‖ ≤ κ Bₐ   for a≤m

if all tests through a<m pass. Base a=1 needs test 0. Use ℓ=0 separately for avg |g|^m ≤ μₘ+κBₘ (m even, real part). Avoid any Gaussian measure construction.

Let m=2n>0, x=ℓλ, Pₘ(u)=∑_{a<m}(Iu)^a/a!, Hₘ(x)=∑_{a<m}(Ix)^a μₐ/a!. First assemble assuming the two pointwise scalar inequalities

    ‖cis(u)−Pₘ(u)‖ ≤ |u|^m/m!
    ‖Hₘ(x)‖ ≤ exp(−x²/2)+ |x|^m μₘ/m!.

These are universal one-variable hypotheses, independent of data. Do NOT assume a bound on the empirical characteristic function in the final scalar-test theorem. Expand avg cis(ℓz)Pₘ(xg) by sum_comm. Replace M by μ times M₀ one coefficient at a time. Use ‖M₀‖≤1, 0≤ℓ≤x≤2L. Numeric budget, T=(2L)^m/m!,

    T(2μₘ+κBₘ) + κ ∑_{a<m} (2L)^a Bₐ/a! ≤ p/8.

Conclude ∃ ℓ≤L, ∃ a<m, κ < ‖test(ℓ,a)‖, by 1 and contradiction. The violating ℓ may be ZERO even though the large Fourier coefficient is nonzero. Do not demand ℓ>0 for the test. For H use the even/odd recursion to show H₂ₙ(x)=∑_{j<n}(−x²/2)^j/j! by adding two terms, and (2n)! = 2^n n! μ₂ₙ. The remainder on the negative real axis and the imaginary axis have the same proof. Mathlib taylor_mean_remainder_bound uses (m−1)!, so don't silently use m! there. Feedback welcome on which interface is stuck.

## 4. Quantitative amplification

Use sᵢ²≤K², ∑sᵢ²≥N/r and G={i : sᵢ²≥1/(4r), rowErrᵢ²≤r⁻⁴}. Pointwise sᵢ² ≤ 1/(4r) + K² 1_G(i) + K² r⁴ rowErrᵢ². Sum. If total last term ≤N/(4r), obtain |G|K²≥N/(2r). For each i∈G use its OWN witness and a nonnegative row energy eᵢ dominating squared contracted test norms. Then ∑ eᵢ≥|G|κ². If ∑eᵢ≤N d op² and d≤Cr this yields 2 K² C r² op²≥κ². No common v, ℓ, a, or scale. Keep tensor-to-row domination, trace and op inequalities explicit as long as they are hypotheses.

## Nonvacuity and reporting

Check finite L small enough to test but large enough for the budget (e.g. p=1/2, L=31), clean phases zero and the failed test at a=1 for g=0. Also check endpoints N=0 excluded, λ=1 and 2, negative frequency swaps, m=2 indexing, p small with larger L. No exact-zero phase premise in place of an aggregate near-zero bound. A theorem ending at 1 is the atom/Fourier lemma. A theorem proving 1–3 with displayed hypotheses is conditional scalar detection. Neither proves Theorem 4.
