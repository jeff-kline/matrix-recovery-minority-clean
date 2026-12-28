# Parallel lane | Theorem 4 §4.2 “A convex correction”

Independent module. Prefer arbitrary finite ι, [Fintype ι], n=card ι>0. For the paper take ι=Fin N × Fin N so n=N². All inner products and energies below are unnormalized SUMS. No probability assumptions or limits are needed. Use finite sums of reals and the existing Cauchy inequality. The statement targets the actual Huber loss and the factor-two improvement. Constants below are conservative sufficient conditions.

## Definitions and hypotheses

    clip τ x = max (−τ) (min τ x)
    hub τ x = x * clip τ x − (clip τ x)^2/2
    Z i = M i + E i + w i
    Δ i = Q i − Q₀ i
    A = sqrt ((∑ i, Δ i ^2) / n)     (or bind A≥0 with ∑ Δ²=n*A²)
    F i = clip τ (E i)

Parameters 0<γ≤1, 0<δ, 0≤ε≤γδ/16, τ≥δ (paper τ=4r³δ). Data M,E,w,M',Q₀,Q : ι → ℝ, C : Finset ι.

1. ∀ i, |w i| ≤ ε and |Q₀ i−M i| ≤ γδ/256. ∀ i∈C, E i=0.
2. Both candidate and comparison in box: ∀ i, |Q i−M' i| ≤ τ/4 and |Q₀ i−M' i| ≤ τ/4.
3. Clean tangent lower bound on the displacement: (γ/2)∑ Δ² ≤ ∑_{i∈C} Δ².
4. Clipped projected score: ∑ i, F i * Δ i ≤ n * (γδ/256) * A. This is an external input controlled by the projected norm in the paper. Keep it visibly about F=clip(E), not about the residual.
5. The actual summed loss at Q is ≤ summed loss at Q₀ + γ n δ²/4096.

Conclusion: ∑ i, (Q i−M i)² ≤ n*(δ/2)². Stronger intermediate: A ≤ 4ε/γ + δ/16. Noise bound is the step's stopping condition. γδ/256 for the deterministic approximation and the projected gross score is valid with the paper's asymptotic slack for r large. No assumption that gross errors are centered.

## Proof decomposition

- Prove clip is 1-Lipschitz for τ≥0 by splitting min and max. For any y with |y|≤τ, hub τ x ≥ x*y − y²/2. Three cases x<−τ, inside, x>τ. Thus hub τ (x−d) ≥ hub τ x − clip τ x*d (take y=clip τ x). If both arguments are in [−τ,τ], exact equality holds after adding d²/2 to the RHS. Can also prove equivalence with the usual piecewise formula.
- Here x=Z−Q₀, d=Δ. Clean entries satisfy |x|≤ε+γδ/256, |d|≤τ/2, so both arguments are in the box. Sum the support inequality with the extra quadratic term over C. With (3),(5),
      (γ/4)n A² ≤ ∑ clip τ (Z−Q₀) Δ + γ n δ²/4096.
- Lipschitz implies |clip τ (Z−Q₀)−F|≤ε+γδ/256 pointwise. Cauchy gives ∑ |Δ| ≤ n A (square both sides then use ∑ Δ²=nA²). With (4) divide the whole inequality by n to obtain
      (γ/4) A² ≤ (ε+γδ/128) A + γ δ²/4096.
- If A>4ε/γ+δ/16 then (γ/4)A > ε+γδ/64. Multiply by A. Leftover (γδ/128)A > γδ²/2048 exceeds the tolerance. Contradiction. Hence A≤4ε/γ+δ/16≤5δ/16.
- Sum (Q−M)² ≤ 2Δ²+2(Q₀−M)². The RMS squared is ≤[2(5/16)²+2(1/256)²]δ² < δ²/4. This avoids Minkowski and sqrt. Any equivalent tighter estimate is fine.

## Optional bridge

For (4), if ∑ F Δ=∑ G Δ for some G with ∑ G² ≤ n(γδ/256)², ordinary finite Cauchy supplies it. This is the actual projection input. Do not claim that the Gaussian projection bound, clean tangent geometry, existence of the comparison point or an optimizer is verified. If convenient, derive the γ/2 clean bound from a lower bound on the original tangent and a small Frobenius transfer error in a separate lemma.
