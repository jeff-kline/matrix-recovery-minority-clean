# Stable recovery for arbitrary bounded offsets, working proof

One paper. Independent check needed. All norms without a subscript are Euclidean or operator norms. Fix p>0 and B finite. For all sufficiently small c(p)>0, log⁴ N ≤ r ≤ N^c, M=XYᵀ/√r with independent standard Gaussian factors N by r. Read Z=M+E+w in full. E is ANY fixed array in [−B,B], chosen before the factors. For initialization only, each row has pN zeros or more. The estimator does not know their positions. Take |w|≤ε≤r^(−C(p)), chosen even after observing everything. The initialization gives normalized Frobenius error ≤r^(−10), with high probability, simultaneously in w. The polynomial exponents may depend strongly on p.

For the linear accuracy finish assume the zeros contain an independent Bernoulli mask of fixed density 2p (reduce p as necessary), with offsets still allowed to depend on that mask but not the factors. A deterministic alternative is stated below. After O(log(1/η)) convex fits we get normalized Frobenius error O_p(ε+η), for any numerical tolerance η>0. At ε=0 this is arbitrary precision, not a finite exact-real output. The aim is a qualitative polynomial time theorem for fixed p. No alphabet, density, amplitude gap, incoherence or rank restriction on E.

## 1. Standardization

Let α=√(N/r), U=X/√N, P the true column projector, t_j=Z_:j/α=Uy_j+d_j+n_j with d_j=E_:j/α and n_j=w_:j/α. Use brackets for the empirical mean over j. Throughout 'poly' denotes a fixed polynomial in r, with degree depending only on p. Suppress constants depending on B,p. Base error h=N^(−1/4)+ε. We can demand poly(r) h ≤ r^(−A) for any fixed A used below, by selecting c small and C large last.

With high probability all ∥t_j∥=O(√r), max row norms of X,Y are O(√r), ∥UᵀU−I∥=O(poly(r)h), and max_j ∥Uᵀd_j∥=O(poly(r)h) by Gaussian tails. Moreover the empirical second moment Q=⟨t tᵀ⟩ satisfies ∥(Q−I)U∥_F=O(poly(r)h). Indeed ⟨d yᵀ⟩ has expected squared Frobenius norm O(r²/N), and the other terms follow from these bounds and Gaussian covariance concentration. Let S be the spectral projector of Q in [1/2,2]. Then rank S=O(r), ∥(I−S)U∥_F≤poly(r)h and α∥S e_i∥≤C_B for every i, since S≤2Q and each observed row has bounded RMS. In what follows use W both for a subspace of S and its orthogonal projector.

## 2. A linear test for signal directions

For a current W define residuals R_ij=Z_ij−α e_iᵀ W t_j. Use frequencies ω=ℓ/s₀ with 0≤ℓ≤L=L(p) and s₀ on a dyadic grid from 1/(4√r) to a constant above C_B. For a=0,...,m−1 (even m=m(p) chosen later), set f=exp(iωR_ij) and form the following complex linear test on real u∈S, taking values in the tensor power of order a:
 
 D_{i,a,ω}(W)u =
 ⟨ f [(uᵀt)t^⊗a − ∂_u(t^⊗a) − iωα e_iᵀ(I−W)u t^⊗a] ⟩.

The derivative inserts u once summed over a positions. Stack all tests with factor 1/√N into D(W). Work with real and imaginary parts. Its operator norm is ≤poly(r) since α∥S e_i∥ is bounded.

Claim: simultaneously for every W⊂S, ∥D(W)SU∥_F ≤ poly(r)h.
First omit w. For u=Ue_b the conditional mean given X of each unscaled test is O(poly(r)h) for any fixed vector l=αWe_i of bounded norm in R_ij=Z_ij−lᵀt_j. Indeed integration by parts in y_jb gives exactly the displayed derivatives, since ∂_b R_ij=α U_ib−lᵀu. The leftover uᵀt−y_jb is bounded in mean square by poly(r)h² on the stated X event. Here the derivative term must be retained, even when W almost contains U.

The empirical deviation bound is uniform in all such l. For each i,b,a,ω and each of the finitely many tensor terms, separate the scalar coefficient lᵀu. The remaining averages have form ⟨H_j exp(−iω lᵀt_j)⟩ with H_j independent across j conditional on X and tensor norms bounded by poly(r) after truncating ∥y_j∥ at C√r (superpolynomially small tail cost). For each tensor coordinate, symmetrization and scalar contraction on sine and cosine bound its expected supremum deviation by
 C(1+|ω|√r) (Σ_j E|H_{j,coordinate}|²)^(1/2)/N.
Indeed use weighted Rademacher contraction and the supremum over the ball of linear forms. Summing coordinatewise expectations directly would lose dimension. Instead take second moments using bounded differences per coordinate with fixed data for the symmetrized signs, sum the squares and apply Jensen. Equivalently first symmetrize in tensor norm, then use the conditional second-moment argument for signs. Thus the expected norm supremum is poly(r)/√N. Bounded differences on whole columns and a union bound give poly(r)N^(−1/4) uniformly. Reintroducing w costs poly(r)ε by Lipschitz bounds for bounded l. Replacing U by SU costs poly(r)h in the stack, because the only large coefficient α is multiplied by e_iᵀ(I−S)U and the squared norm is averaged over i. This proves the claim without any independence assumption on W chosen from the data.


## 3. Every extra direction creates a detectable violation somewhere

Assume ∥(I−W)U∥_F≤r^(−20) and dim W>r. Let b_i=α W(I−P)e_i, s_i=∥b_i∥. Then
  ⟨s_i²⟩_i = tr(W(I−P))/r ≥ 1/r.
Every s_i ≤ C_B+O(1) since α∥P e_i∥=O(1). Thus at least Ω(N/r) rows have s_i≥1/(2√r). Crucially, on average in RMS over i,j,
  R_ij+b_iᵀ t_j−E_ij = w_ij+M_ij−α e_iᵀP W t_j
is O(r^(−20)+poly(r)h), by ∥P(I−W)∥_F=O(r^(−20)), ∥t_j∥≤C√r, and ∥P d_j∥≤poly(r)h. Discard rows where this has row RMS >r^(−2), costing o(N/r) rows. Increase the top of the dyadic grid by the absolute leverage constant if necessary.

On each remaining large row take v=b_i/s_i ∈ W and s₀≤s_i<2s₀. Write g_j=vᵀt_j, λ=s_i/s₀. Suppose that all corresponding unscaled test norms on v are ≤κ (a small constant depending only on p). Contract with v^⊗a. The residual derivative disappears identically. Thus for every ℓ≤L,
  |⟨exp(iℓR/s₀) [g^(a+1)−a g^(a−1)]⟩| ≤ κ.
By induction through m this forces each weighted moment of g to differ from the standard Gaussian moment times ⟨exp(iℓR/s₀)⟩ by O_m(κ). At ℓ=0 this bounds the empirical absolute mth moment since m is even. Taylor's theorem for exp(iℓλg) through order m−1 therefore gives
  |⟨exp(iℓ(R/s₀+λg))⟩| ≤ exp(−ℓ²/2)+p/8
by choosing m sufficiently large after L, then κ small. Indeed (2L)^m E|G|^m/m! tends to zero for standard normal G. Apply the nonnegative trigonometric polynomial
  F(x)=|Σ_{k=0}^L exp(ikx)/(L+1)|².
Its coefficients sum to one and are at most 1/(L+1). Hence the average of F((R+s_i g)/s₀) is <p/2 for L sufficiently large. Yet on at least p of the entries E_ij=0, so nonnegativity, F(0)=1, and the row RMS bound imply average ≥p−O_L(r^(−3/2)). Contradiction.

The direction v may vary by row. Summing squared Hilbert–Schmidt norms over these rows gives ∥D(W)W∥_F²≥c_p,B/r. Since rank S=O(r), ∥D(W)W∥≥c'_p,B/r.

## 4. No accumulation of angle losses

Start A=0 on S. At each step let W be the spectral subspace of A with eigenvalues ≤r^(−4). If dim W≤r, stop. Otherwise replace A by A+D(W)*D(W) on S. After at most r² steps the true space is still within r^(−20) of W at each step: this follows from the uniform claim, tr(UᵀSASU)≤r²(poly(r)h)², the spectral cutoff and the initial bound on S, taking c small and C large. Thus W cannot have dimension below r. Whenever dim W>r the log determinant of I+r⁴A increases by at least log(1+c r²) by the determinant lemma and the preceding operator lower bound on W. But for ≤r² steps log det ≤ O(r log r) by the polynomial bounds and the dimension. Therefore the algorithm stops by r² steps with dimension r. No separation of neighboring eigenvalues is needed. Output WZ. Its normalized Frobenius distance to M is ≤r^(−10), using ∥W−P∥_F=O(r^(−20)), the bound on Pd_j, and ∥Z∥_F=O(N).

The stacked Gram operator is computable with polynomially many real operations for fixed p, even by writing all tensor coordinates explicitly. Pairwise tensor inner products can instead be evaluated by differentiating powers of inner products. Numerical implementation is not asserted here.


## 5. Stable finish by a constrained local Huber fit

The only additional hypothesis is a subset H of zero offsets with constant minimum row and column fractions and clean tangent lower bound ∥H∘L∥_F² ≥ γ ∥L∥_F² on the tangent at M, for constant γ>0. A Bernoulli mask gives this by the usual projected-coordinate Bernstein argument (projection squared leverage O(r/N)). More generally take any fixed binary H with minimum degrees ≥pN and ∥H−qJ∥=o(N/r) for some q∈[0,1]. Write L=AYᵀ+XDᵀ with XᵀA=0. Each diagonal square on H dominates cpN times the corresponding factor norm squared by Gaussian concentration on all the fixed neighborhoods. The cross term from qJ vanishes. The other cross term is bounded by ∥H−qJ∥ (Σ_i∥a_i∥²∥x_i∥² Σ_j∥d_j∥²∥y_j∥²)^(1/2) by expanding indices and Cauchy–Schwarz, hence negligible. This also proves the bound for Bernoulli H.

Given any estimate with RMS ≤δ≤r^(−10), assume ε≤δ. Reset the two factors, allowing polynomial losses in this reset. Compute an orthonormal top-r column basis V of the estimate. Then ∥(I−VVᵀ)X∥ ≤ C√(Nr)δ by the singular values of Y and best approximation. Write X=√N V T+L with T=VᵀX/√N well conditioned. For each column j regress Z_:j on √(N/r)V by least absolute deviations over coefficients of norm ≤C√r. In the exact design X T^(−1)/√r the true coefficient is Ty_j. Uniformly on the coefficient ball changing to the computed design costs ≤C√r δ in average absolute prediction error by the bound on L.

For any column j the ideal absolute objective over a displacement z from Ty_j gains at least c_p∥z∥/√r in average, apart from 2ε. Indeed on H use the uniform Gaussian lower bound for average absolute projections on the neighborhood (sphere net and sample covariance). Elsewhere use the subgradient sign(E_ij) with sign(0)=0. The norm of N^(−1)Σ_{i outside H_j} sign(E_ij)x_i is O(√(r/N)) simultaneously by Gaussian tails since the signs are fixed. This handles all displacements and all data-dependent V. Thus coefficient errors are O_p(rδ). Convert them in the analysis by T^(−1), giving a design Y' with max row error O_p(rδ). Now regress rows on the computed column factors divided by √r with coefficient radius C'√r (large enough for T^(−ᵀ)x_i). In the aligned coordinates this design change costs O_p(rδ) in average absolute prediction, giving row coefficient errors O_p(r^(3/2)δ). Consequently in a common gauge both computed factors X',Y' differ from X,Y by at most O_p(r²δ) per row. Neither their product M' nor their tangent space requires knowing T.

Let L' be the tangent at M'. It has a projector at operator distance O_p(r²δ) from the true tangent projector, by the column and row subspace bounds and the tangent projection formula. Therefore the clean lower bound holds on L' with γ/2. In L' there is a comparison point
 Q₀=M'+(X−X')Y'ᵀ/√r+X'(Y−Y')ᵀ/√r
with ∥Q₀−M∥_max=O_p(r⁴δ²) and ∥Q₀−M'∥_max≤r³δ.

Minimize the sum of Huber losses of Z−Q with threshold τ=4r³δ over Q∈L' and ∥Q−M'∥_max≤r³δ. The box is convex and contains Q₀. Throughout it the clean loss is quadratic. On every other entry convexity suffices. Thus for the minimizer, writing Δ=Q−Q₀,
 (γ/4)∥Δ∥_F² ≤ ⟨clip(Z−Q₀,±τ),Δ⟩.
Replacing the clipped residual by F=clip(E,±τ) costs at most N(ε+O_p(r⁴δ²))∥Δ∥_F. The projection of F onto the true tangent has Frobenius norm O(τ√(Nr)) with high probability, uniformly in τ: for each row and column use the Gaussian norm tail on its product with Y or X, then divide by the corresponding least singular value. For uniformity split at all nonzero absolute E values. Between consecutive breakpoints F/τ is affine in 1/τ so only O(N²) endpoints and limits are needed. Replacing the tangent projector costs O_p(r²δ)Nτ. Hence
 RMS(Q−M) ≤ C_p[ε+r⁵δ²+r³δ√(r/N)] ≤ C_p ε+δ/4.
Start δ=r^(−10). Halve δ until it is at most a sufficiently large constant times max(ε,η). Approximate LAD solves within δ in average loss and Huber solves within N²δ² times a sufficiently small constant give the same conclusion with slack. These are convex linear or quadratic programs. All random good events are uniform in iterates and perturbations. This finish has no residual error floor. It is distinct from a claim of exact finite termination at ε=0.


## 6. Subsampling and growing amplitudes (extension for review)

Let K=max(r,B,1/q), where q is the Bernoulli sampling probability independent of E, X,Y,H. Assume K≤N^c, ε≤K^(−C) with c small and C large depending only on p. The same O_p(ε+η) conclusion holds. Thus one may take r=B=1/q=N^c for some c(p)>0. Here q is unrelated to the centering constant for H in §5. This also includes an independent Gaussian product nuisance under a Bernoulli bad mask, since its maximum entry is O(√log N) with high probability. We detail the changes to prevent uniformity problems with the random subspaces.

Use K in all polynomial budgets. Put t_j=(M+E)_:j/α for analysis, and let t'_j be the inverse probability weighted zero-filled readings divided by α. Denote by G the sampling mask. With high probability
 ∥[t'_j−t_j]∥_op/√N ≤ poly(K) h,  max_j(∥t_j∥+∥t'_j∥)≤poly(K).
Indeed each centered summand entry before division by α is bounded by poly(K) since max|M_ij|≤O(√r) on the row norm event, so conditional Hoeffding on two sphere nets suffices. For w use Frobenius. In particular for any projector J of rank ≤poly(K) the column RMS of ∥J(t'_j−t_j)∥ is ≤poly(K)h, simultaneously. Form Q and S from t' as in §1. The covariance changes in operator norm by poly(K)h, rank S≤O(K³) by comparison with the ideal covariance (its trace is O(rK²) and its eigenvalues on that many leading dimensions must be at least 1/4 by the operator error), and α∥S e_i∥≤O(K²) by the same row bound. Take grid extending to 100K³.

In D use **S t'_j in all tensor and linear factors**, the residual Z_ij−αe_iᵀ W t'_j on observed entries only, and weights G_ij/q in the average. The derivative for u∈S is unchanged. Replace t' by t in projected factors and residual correction with error poly(K)h even on a single row of tests, by the simultaneous RMS bound, the polynomial Lipschitz constants and 1/q≤K. Replace Z_ij by the noiseless raw M_ij+E_ij as well. To drop G/q, apply the tensor symmetrization proof of §2 to unprojected tensors of the ideal t_j conditional on X,Y and E. The only randomness here is independent mask entries along a row. Use all l in the ball of radius 100K³ for the residual, and tensor degrees 0 through m, with and without the scalar raw phase. Project tensors afterward, contracting with u or inserting u as necessary. This costs poly(K)h in the tests uniformly. Thus D differs in operator norm by poly(K)h from §2's full noiseless tests with output tensors projected by S^⊗a and inputs restricted to S, regardless of dependence on the observed data. The true-space bound follows. The contradiction of §3 uses only contractions with v∈W⊂S and so applies to these projected tests.

More explicitly use leakage tolerance K^(−40) in §3. The large-row fraction is at least cK^(−5), since s_i≤O(K²) and its mean square is ≥1/r. The residual RMS is ≤O(K^(−38))+poly(K)h, so rows of RMS >K^(−2) remain negligible. Consequently ∥D(W)W∥_op²≥c'K^(−8) on any such extra-dimensional W. In §4 take cutoff K^(−12), cap K⁵ iterations. This gives a log determinant gain Ω(log K) versus an upper bound O(K³ log K), and the signal leakage stays below K^(−40) after choosing c,C. Returning W times the inverse-probability filled matrix gives RMS ≤K^(−20) by the projected RMS estimate.

In §5 take δ≤K^(−20). On the true tangent both G and G∘H give normalized squared norms between constants after dividing by q, by projected-coordinate Bernstein applied to G−q and (G−q)∘H, using the clean lower bound before subsampling. All neighborhood sizes on sampled clean edges are Ω(qN). In LAD use losses divided by qN. The same Gaussian inequalities apply conditional on both masks and E, with N replaced by qN. Each design perturbation estimate may lose 1/q≤K. More explicitly the column reset costs O(K²δ) in average loss and yields O(K³δ) coefficient errors. The row reset costs O(K⁴δ) and yields O(K⁵δ) coefficient errors. Thus both aligned errors are ≤O(K⁵δ), the comparison point is within O(K^10 δ²) of truth entrywise, and tangent projection distance is O(K⁵δ), negligible even after dividing by q. Use box K⁶δ and threshold 4K⁶δ. The Huber inequality on observed entries has lower bound c q∥Δ∥_F². The perturbation term is ≤C qN(ε+O(K^10 δ²))∥Δ∥_F by Cauchy–Schwarz, the sampled tangent upper bound and |G|≤2qN². The projection of G∘F onto the true tangent is ≤O(τ√(qNr)) by degree bounds and the same Gaussian argument. The change of tangent costs O(K⁵δ)Nτ even ignoring sampling. Dividing by qN gives RMS ≤ C_p[ε+K^12 δ²+K⁶δ√(r/(qN))], which contracts as before. Huber numerical loss tolerance is now a small constant times qN²δ².
