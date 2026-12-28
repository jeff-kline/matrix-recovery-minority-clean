# §4.1 | From tests on a row direction to a column norm bound

This adds a coordinate statement between surplus_detection and the actual operator. It is optional after proving parameter existence. Two independently useful stages, in order. All coordinates below use an orthonormal basis of W, d=dim W. x j k are the coordinates of the projection of tⱼ into W. Use only the selected scale of each retained row. Coordinates outside the retained rows can instead be multiplied by zero.

## A. Contract output first, retain input columns

For a row direction u i : Fin d → ℝ of unit length on retained rows define

    g i j := ∑ k, u i k * x j k
    B i l a k := (∑ j, phase (l*z i j) *
      ((x j k : ℂ) * (g i j : ℂ)^a − (a:ℂ) * (u i k:ℂ) * (g i j:ℂ)^(a−1))) / N

This is the row component of D applied to the k-th basis vector of W, contracted on its *output* with uᵢ^⊗a. The residual derivative term vanishes on that input. The point is that the input index k is common across all rows, while the contraction on the output can be different for every i. No need to formalize tensor products at this stage.

1. If ∑ k, (u i k)^2 = 1, prove
       ∑ k, (u i k:ℂ) * B i l a k = defect (moment (z i) (g i) l) a.
   Move the finite sum inside via Finset.mul_sum, Finset.sum_div and sum_comm. For each j use the two identities ∑ u x = g and ∑ u u = 1 after casting. The a=0 term vanishes by multiplication.
2. Prove generic Cauchy: for real unit u and complex b,
       ‖∑ k, (u k:ℂ) * b k‖² ≤ ∑ k, ‖b k‖².
   Apply norm_sum_le, norm_mul, Complex.norm_real, Real.norm_eq_abs, Real.sum_mul_le_sqrt_mul_sqrt on |u k| and ‖b k‖. Simplify squared absolute values, sqrt 1, square both sides. No complex inner product API.
3. Define E i k := ∑ l ∈ range (L+1), ∑ a ∈ range m, ‖B i l a k‖². Set energy i := ∑ k, E i k. Now htest follows by (1), (2) and Finset.single_le_sum twice. From d ≤ D*r and
       ∀ k, ∑ i, E i k ≤ (N:ℝ)*op^2
   obtain hE by sum_comm. This last hypothesis is the bound for each basis column of the contracted stack. If unit directions are only supplied on retained rows, zero out E on the other rows or extend u there by zero. No assertion that scalar_detection identifies a common direction.

End result: a lower bound on the size of at least one basis column of the contracted stack, rather than assuming htest and hE. More concretely, setting op² to the largest column energy divided by N is legitimate for d>0. The assumption relating that column to the original tensor operator remains unproved until stage B.

## B. Optional full output tensor contraction in coordinates

Use words w : Fin a → Fin d. Define P(w,t)=∏ b, t (w b), and Q(w,t,k)=∑ b, (if w b=k then 1 else 0) * ∏ c ∈ univ.erase b, t(w c). Q is the actual directional derivative in the k-th coordinate. The needed identities for each sample are
    ∑ w, P(w,u) * P(w,t) = (∑ k, u k*t k)^a
    ∑ w, P(w,u) * Q(w,t,k) = a * u k * (∑ h, u h*t h)^(a−1).
For the first apply finite product-of-sums expansion (Fintype.prod_sum) to f b h = u h*t h. The same identity with t=u gives the unit squared norm of the output contraction. For the second, commute sum over w with sum over b. At fixed b apply the SAME product-of-sums expansion to f c h = u h * (if c=b then (if h=k then 1 else 0) else t h). Split the product at b by Finset.mul_prod_erase, the other a−1 sums equal ∑ u t. This avoids derivatives and reindexing by recursive words.

For raw test columns
    A i l a k w := avgⱼ phase(l*zᵢⱼ) * (xⱼₖ P(w,xⱼ) − Q(w,xⱼ,k)),
the two identities imply ∑ w, P(w,uᵢ) A i l a k w = B i l a k. Apply (A2) on the word type. Thus ∑ᵢ Eᵢₖ ≤ ∑ᵢₗₐw ‖A i l a k w‖². It is enough to take the norm of this explicit finite column stack. Passing from the projected tensor stack at selected scales to the unprojected full operator in the paper still uses orthogonal projection and inclusion of blocks unless those maps are formalized as well.

