/- §7 graph expansion and §12 two-sided tail bound. Specs.
   nbr s i indexes opposite-side neighbors in the observed graph.
   Input centered spectral bound specialized to all indicator vectors.
   L²/D * |S| as in the paper. No randomness or regular degree needed. -/
noncomputable section
open Finset
namespace MinorityClean

def crowded {N : ℕ} (nbr : Bool → Fin N → Finset (Fin N)) (c D : ℝ)
    (s : Bool) (S : Finset (Fin N)) : Finset (Fin N) :=
  univ.filter fun i => c*D ≤ (((nbr s i) ∩ S).card:ℝ)

def graphExpansionTarget : Prop :=
  ∀ {N : ℕ} (nbr : Bool → Fin N → Finset (Fin N)) (c D L M : ℝ),
  0 < N → 0 < c → 0 < D → 2*M ≤ c*N →
  (∀ s (S : Finset (Fin N)),
    (∑ i, ((((nbr s i) ∩ S).card:ℝ) / D - (S.card:ℝ) / N)^2) ≤ L^2/D * S.card) →
  ∀ s (S : Finset (Fin N)), (S.card:ℝ) ≤ M →
    ((crowded nbr c D s S).card:ℝ) ≤ 4*L^2/(c^2*D) * S.card

/- Apply graphExpansionTarget and tail_count. The only input about the local fit
   besides the invariant is the estimate of Section 11 via qOld, and the defining
   property of the ceil(cD)-th largest neighbor error. -/
def graphTailTarget : Prop :=
  ∀ {N : ℕ} (nbr : Bool → Fin N → Finset (Fin N)) (c D L M A h C : ℝ)
    (e qOld : ℕ → Bool → Fin N → ℝ),
  0 < N → 0 < c → 0 < D → 0 ≤ M → 2*M ≤ c*N → 4*L^2/(c^2*D) ≤ 1 →
  0 ≤ C → 1 + 2*C ≤ A → 0 < h →
  (∀ s (S : Finset (Fin N)),
    (∑ i, ((((nbr s i) ∩ S).card:ℝ) / D - (S.card:ℝ) / N)^2) ≤ L^2/D * S.card) →
  (∀ t s, ((exceed (e t s) A h 0).card:ℝ) ≤ M) →
  (∀ t s i, e (t+1) s i ≤ C*(h+qOld t s i)) →
  (∀ t s i, c*D ≤ (((nbr s i).filter (fun j => qOld t s i ≤ e t (!s) j)).card:ℝ)) →
  ∀ (t : ℕ) (s : Bool) (j : ℕ), j ≤ t →
    ((exceed (e t s) A h j).card:ℝ) ≤ M*(4*L^2/(c^2*D))^j

/- Proof: each crowded index contributes ≥ c²/4. For inclusion in tail_count use
   e_{new}>A^(j+1)h ⇒ qOld>A^j h, since h≤A^j h. Thus each neighbor counted in
   the qOld hypothesis is strictly above A^j h. Option: append final_risk to obtain
   a graph-to-risk corollary. Avoid changing ≥qOld to >qOld at ties. -/

end MinorityClean
