# A possible complete deterministic surplus result for §4.1

The current scalar proof, feasibility and Stage A already have independent value. If the new code is stable, use the following to eliminate assumptions that are within the deterministic argument. The target is the lower bound on a column of the finite test stack, conditional only on leverage and row error estimates and a bound on dimension. It is still not a probabilistic recovery result. Prioritize 1 over 2 if raw tensor contraction is pending.

## 1. From actual residuals, clean entries and row vectors

Use arbitrary b : Fin N → Fin d → ℝ, x : Fin N → Fin d → ℝ, R E : Fin N → Fin N → ℝ, where b are the coordinates of the row witnesses in W, x are the projected tⱼ in that basis. Set

    s2ᵢ = ∑ k, (b i k)^2
    Δᵢⱼ = R i j + ∑ k, b i k * x j k − E i j
    vᵢ = r^4 * (∑ j, Δᵢⱼ^2) / N.

Inputs:

- 0<N, r>0, K2>0, d ≤ D*r, D>0, p>0. Parameters from 037. Use r real for the analytic theorem, r natural in geometry if needed.
- s2ᵢ ≤ K2 ≤ r², ∑ s2ᵢ ≥ N/r. These are discharged in 2 below.
- Clean sets Cᵢ have card ≥ pN, Eᵢⱼ=0 for j∈Cᵢ. Variable clean sets, no column hypothesis.
- 4 K2 r^5 ∑ᵢⱼ Δᵢⱼ² ≤ N² and 1024 L² ≤ p² r³. These imply hvsum and the clean RMS condition respectively.
- A finite grid of positive scales t n = t₀ * 2^n, 16 r t₀²=1, t₀>0, with n from 0 through T and r < t T. No need to formalize the asymptotic length of the grid.

For retained rows, s=√s2ᵢ≥2 t₀>0. Pick t via the following easy induction on T: for t₀ ≤ s < t T, there is n<T with t n ≤ s < 2*t n. At T+1 either s < t T or choose T. Set u=b/s, lam=s/t, z=R/t, g=∑u x. Handle other rows by selecting n=0 and u=0, or locally restrict each use of u to retained rows.

Prove on Cᵢ that t*(z + lam*g)=Δ. Sum the squared identities first to avoid dividing inside a sum. Then

    t² ∑_{Cᵢ}(8L |z+lam*g|)² ≤ 64 L² ∑ⱼ Δ²
      ≤ p² r⁴ t² ∑ⱼ Δ² = t² N p² vᵢ

because 16 r t²≥1 and 1024 L²≤p²r³. Cancel t². Apply clean_rms_atom. No input named atom, no arbitrary lam or u, no pointwise small phase hypothesis. Feed this to the existing column theorem from 039. Bounding energy by the sum across ALL scales is valid via single_le_sum on squared norms for the scale selected in each row.

## 2. Why dimension surplus supplies the witnesses

Take X : Fin N → Fin r → ℝ and V : Fin N → Fin d → ℝ with orthonormal columns. X here is an orthonormal frame of the true space (not the paper’s unnormalized Gaussian factors), V a frame for W. Write α² r=N. For each i let Xᵢ, Vᵢ be the corresponding rows. Set

    G a k = ∑ j, X j a * V j k
    b i k = α * (V i k − ∑ a, X i a * G a k).

The cleanest reusable lemma is the finite projection identity, for every such frame F and any y:
    ∑ i, (y i − ∑ a, F i a * c a)² = ∑ i, y i² − ∑ a, c a²,
    where c a = ∑ i, F i a * y i.

Proof by expanding the square, commuting the cross term, then evaluating ∑ᵢ FᵢₐFᵢᵦ as the Kronecker delta. Bessel follows by positivity. Also prove ∑ᵢ(∑ₐ Fᵢₐ wₐ)²=∑ₐwₐ² once, which gives the quadratic term of that identity.

Apply projection identity to each column of V against X. Apply Bessel to each column of X against V. Then
    ∑ᵢ s2ᵢ = α² (d − ∑ₐₖ Gₐₖ²) ≥ α² (d−r) ≥ α²
using d≥r+1. Hence N≤r∑ᵢs2ᵢ.
For the pointwise bound, ∑ₐ Xᵢₐ Gₐₖ are coefficients against V of the vector X Xᵢᵀ. By Bessel and the frame norm identity, their squared sum over k is at most ∑ₐXᵢₐ². Thus s2ᵢ ≤ 2α²(∑ₖ Vᵢₖ² + ∑ₐ Xᵢₐ²), exactly a leverage input.

## 3. Combining

With xⱼ=Vᵀtⱼ, Rᵢⱼ=Zᵢⱼ−α∑ₖ Vᵢₖ xⱼₖ, the residual Δ simplifies entrywise to Zᵢⱼ−Eᵢⱼ−α∑ₐₖ Xᵢₐ Gₐₖ xⱼₖ. This is the paper's w+M−αPWt. Use this as an RMS input, not a probabilistic estimate. The conclusion of 1–2 plus 039B is a lower bound on a column norm of the projected, unscaled finite tensor stack. With 1/√N stacking its squared bound is κ²/(2 K2 D r²). It does not establish a lower bound on the least singular value or on every column.
