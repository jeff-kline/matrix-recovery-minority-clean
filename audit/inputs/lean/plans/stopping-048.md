# Theorem 4 §4.1 “Accumulating the tests” | Finite determinant argument

Independent of the tensor definitions. Recommended after Huber and surplus. Real square G on a fixed finite ambient space S and rectangular B with columns indexed by S, rows by test output. G=I+r⁴ A, B=r² D(W). The next matrix is G+BᵀB. Let q(G,v)=vᵀGv.

## Concrete main lemma

    0 < q(G,v)  and  G.PosDef  imply
    det G * (q(G,v) + ∑ j, ((B *ᵥ v) j)^2) ≤ q(G,v) * det (G+Bᵀ*B).

Thus if q≤2 and ∑(Bv)²≥2a then det(G+BᵀB)≥(1+a) det G. No inverse-order comparisons or common v across time steps. In the paper an input basis column in W from 042 supplies a unit v with q≤2 and ∑(Bv)²≥κ² r²/(2 K2 D). Use a=κ²r²/(4 K2 D). The coordinates of W may change at every step, but G is always on S.

### Proof and pinned v4.36.0 references

1. H=B G⁻¹ Bᵀ is PSD by Matrix.PosDef.inv, .posSemidef and Matrix.PosSemidef.mul_mul_conjTranspose_same (real transpose). Matrix.det_add_mul (LinearAlgebra/Matrix/SchurComplement.lean:435) with U=Bᵀ, V=B gives det(G+BᵀB)=det(G)*det(1+H). hG.det_pos supplies IsUnit G.det.
2. For H PSD, det(1+H)≥1+trace H. Use spectral decomposition hH.isHermitian.spectral_theorem (Analysis/Matrix/Spectrum.lean:143), trace_eq_sum_eigenvalues (line 240), PosSemidef.eigenvalues_nonneg. Conjugation maps 1 to 1. As in the proof of charpoly_eq at line 157, conjugate I+diagonal by the unitary, then det_mul_comm and the unitary relation reduce to the diagonal determinant ∏(1+λ). Induct over the finset for ∏(1+λ)≥1+∑λ, using λ≥0. If easier, start with a separate lemma on the eigenvalues of H and prove the bridge later.
3. For row b of B prove (b·v)²≤q(G,v) (b·G⁻¹b). Use positivity of q(G, (b·v) v − q(G,v) (G⁻¹ b)), expand by bilinearity and G(G⁻¹b)=b, then divide by q(G,v)>0. Equivalent: write y=G⁻¹ b and first prove the Cauchy lemma for q(G,...) and vectors v,y. The cross terms agree by symmetry. Sum over rows, obtaining ∑(Bv)²≤q(G,v)*trace H. Matrix.PosSemidef.dotProduct_mulVec_nonneg is available. Combine with 1–2.
4. For the iteration cap, products alone suffice. Let G(0)=1, G(t+1)=G(t)+B(t)ᵀB(t) while nonterminal. If all T=r² steps are nonterminal, induction gives (1+a)^T ≤ det G(T). Assume det G(T) ≤ U^d and U^d < (1+a)^T, contradiction. An optional concrete upper bound follows from IsHermitian.det_eq_prod_eigenvalues and each eigenvalue ≤ U where d=dim S. A finite sufficient comparison uses U ≤ (1+a)^k, a>0 and k*d<T. This is the paper's O(r log r) vs Ω(r² log r) without any limit formalization.
5. Optional rank conclusion: if rank W(t)≥r at every step (external signal-passing estimate) and the witness v exists whenever rank W(t)>r, the result is ∃ t<T with rank W(t)=r. Do not impose witness conditions at terminal steps.

Prefer the actual determinant update inequality before writing an abstract iteration shell. If the spectral identity takes too long, keep the PSD trace-to-det inequality as an explicit assumption and mark it conditional. Leave stochastic spectral bounds, the passage from the true signal space into S and the uniform concentration event outside the formal claim.
