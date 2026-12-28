# Outside review of the lead proposal (Claude, 27 December 2026)

Read: README, transfer, X-review, R, H-review, R-review, PRIORITY, probes, rounds, and the cited passages of Mausberg's chapter. H and X in part. Pencil checks only, nothing run. Informed, not blind.

## 1. Distance theorem: I find no gap

Exchange count, translation argument and the "only if" half all check. "Only if" needs the full Gortler-Healy-Thurston theorem (generic global rigidity is a property of the graph).

A self-contained route to the two facts taken from arXiv 2007.12649, for d >= 2: the real configuration space without coincident points is connected and lengths are analytic there, so the Zariski closure of the length image is irreducible. The complex branch divisors (p_i-p_j).(p_i-p_j)=0 are reduced and distinct for distinct edges, so a small loop around one flips that length alone. In d=1 the form is a perfect square and there is no flip, which is why d=1 fails. To be written out carefully.

## 2. Prior work the packet does not cite

* Yang, Jian, Wu, Liu, "Beyond Triangle Inequality", ACM Trans. Sensor Networks 9(2), art. 26, 2013, doi 10.1145/2422966.2422983. Definition 2.1: ordinary distances, outlier = true length + a continuous random variable. Lemma 3.5 / Theorem 3.8: an embeddable graph contains no outlier almost surely, iff it is redundantly rigid.
  Consequence (my deduction): for independent continuous errors, a globally rigid clean graph B on n >= d+2 points is redundantly rigid by Hendrickson, every embeddable redundantly rigid subgraph is clean, so B and the configuration are identified with unknown error locations. The random-error case of the headline is therefore a short corollary.
* Weber et al., "Gordian", UCB/EECS-2019-1, Theorem 3.5: a graph that stays globally rigid after deleting any 2s edges tolerates s arbitrary edge attacks. This is the worst-case comparator.
* d'Orsi et al., "Consistent Estimation for PCA and Sparse Regression with Oblivious Outliers", arXiv 2111.02966, Theorem 2.1. Same independence hypothesis, already named. Efficient approximate recovery with inlier probability alpha, noise entries independent and symmetric.

## 3. What is left as new, as far as I can tell

EVERY fixed error vector, including equal offsets, rather than almost every one. For almost every error vector a dimension count suffices in any irreducible model: the errors on the g added coordinates must lie in a fibre of dimension <= dim V_C - rank(C cap B) <= l-1 < g. No sign symmetry is needed, and squared distances are fine too.

So the squared-distance counterexample lives on a measure-zero set of error vectors. Say so wherever the contrast is stated.

## 4. The squared counterexample is correct, and has a structural cause

The 128-point count is right (2023 clean, at least 2073 fitted).

Cause: cross squared distances of K_{m,n} have the form u_i + v_j + (rank <= d). When m+n <= (d+1)(d+2)/2 the squared measurement variety of K_{m,n} is all such matrices. Dimensions agree: d(m+n-2-d)+m+n-1 against mn-(m-d-1)(n-d-1) from Bolker-Roth. Hence it is invariant under every shift u_i+v_j, in particular a common offset.

Smaller example: d=9, n=55, groups 27 and 28. Clean edges: all those meeting 10 anchors, 5 in each group, 10*45+45 = 495, globally rigid by trilateration. Add a small constant c to every other squared distance. The competitor fits at least 22*23 = 506 readings, the truth 495.

Both examples need high dimension. Whether squared distances fail in the plane or in space is open here. No nonzero shift preserves the squared variety of K_{d+2} (any d >= 2), or of K_{3,4} in the plane.

## 5. Stability comes free for distances

The README says there is no finite-precision guarantee. For distances that is too pessimistic.

**Claim.** Fix B globally rigid, d >= 2, n >= d+2, and nonzero offsets e. For almost every configuration p there are eps0, K > 0 such that if clean readings have error <= eps <= eps0 (and the offsets are also perturbed by <= eps), every q minimising the number of readings missed by more than eps is within K*eps of p up to isometry.

Proof. Otherwise take eps_k -> 0 and q_k agreeing within eps_k on a fixed set C, |C| >= |B|, staying away from p up to isometry. Translate each component of C so that q_k stays bounded and pass to a limit q. It agrees exactly on C, so by the exact theorem q is congruent to p and C = B. B is connected, so q_k -> p up to isometry, a contradiction. Near p only B can be fitted, and B is infinitesimally rigid at p, which gives the linear rate.

For matrices the same argument needs an a priori entry bound. eps0 depends on p and is not quantified. The modulo-one and dense-alphabet statements get nothing from this argument. Note that dense alphabets (rational offsets on every entry) show how much the exact-data statements draw on infinite precision.

## 6. Matrix theorem

The deterministic transfer is sound: if B generically determines the matrix and has no coloop, every fixed error vector is corrected. The D+1 random statement also needs all D+1 single deletions to be bases at once. Mausberg's Theorem 58.10 does not state this. The proposed repair (cut, degree and zero-pattern estimates each survive one extra missing cell) looks right on reading; I did not verify the chapter. With slack (1+eps)D the exact +1 can be avoided.

The log-uniform converse is the weakest part per page. I would drop it.

## 7. Suggested central theorem

Let V be an irreducible variety, B a set of coordinates that generically determines the point and has no coloop. Fixed unknown errors cost the same as erasures unless some competing coordinate projection V_C, |C| >= |B|, is invariant under a translation supported on the corrupted coordinates it uses. Linear codes: always possible. Lengths, d >= 2, and low-rank matrices: never. Squared lengths: happens for large bipartite graphs. Converse over the reals needs a realisability condition.

Next tests, in order: (a) full reading of the 2013 paper and its citations; (b) decide squared distances for d=2; (c) quantify eps0 for random configurations.
