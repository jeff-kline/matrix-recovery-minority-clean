/- Post-052, optional §4.1 bridge from projected tests to ambient tensors.
   Exact targets. V is an orthonormal frame for W. t j is the ambient column.
   Index words by their positions (Fin a), including a=0. -/
noncomputable section
open Finset
namespace MinorityClean

def basisWord {N d a : ℕ} (V : Fin N → Fin d → ℝ)
    (w : Fin a → Fin N) (v : Fin a → Fin d) : ℝ :=
  ∏ h, V (w h) (v h)

def coord {N d : ℕ} (V : Fin N → Fin d → ℝ) (t : Fin N → ℝ) (k : Fin d) : ℝ :=
  ∑ i, V i k * t i

def directional {N d a : ℕ} (V : Fin N → Fin d → ℝ)
    (w : Fin a → Fin N) (t : Fin N → ℝ) (k : Fin d) : ℝ :=
  ∑ b, V (w b) k * ∏ c ∈ univ.erase b, t (w c)

/- This is the actual tensor test at the W-basis input Vₖ. In paper coordinates
   eᵢᵀ(I-W)Vₖ=0, so the residual derivative term is zero. -/
def ambientTest {N d : ℕ} (z t : Fin N → Fin N → ℝ) (V : Fin N → Fin d → ℝ) (i : Fin N)
    (l a : ℕ) (k : Fin d) (w : Fin a → Fin N) : ℂ :=
  (∑ j, phase (l*z i j) * ((coord V (t j) k : ℂ) * (wordProd w (t j) : ℂ)
    - (directional V w (t j) k : ℂ))) / (N:ℂ)

def ambientProjectionTarget : Prop :=
  ∀ {N d : ℕ} (V : Fin N → Fin d → ℝ), IsOrthonormalCols V →
  ∀ (z t : Fin N → Fin N → ℝ) (i : Fin N) (l a : ℕ) (k : Fin d),
  (∀ v : Fin a → Fin d,
    (∑ w : Fin a → Fin N, (basisWord V w v : ℂ) * ambientTest z t V i l a k w)
      = rawTest z (fun j => coord V (t j)) i l a k v) ∧
  (∑ v : Fin a → Fin d, ‖rawTest z (fun j => coord V (t j)) i l a k v‖^2) ≤
    ∑ w : Fin a → Fin N, ‖ambientTest z t V i l a k w‖^2

/- Proof route:
1. Generalize Frames.bessel (or transport via Fintype.equivFin) to any finite row/column
   types. Complex coefficients follow by applying real Bessel to real + imaginary parts
   separately and adding (Complex.sq_norm or Complex.normSq_apply).
2. basisWord has orthonormal columns via Fintype.prod_sum. At v,v' the Gram entry is
   ∏ h, (if v h = v' h then 1 else 0). Equal gives 1, else funext gives a differing
   slot and prod_eq_zero gives 0.
3. For each sample, ∑ w, basisWord V w v * wordProd w t = wordProd v (coord V t)
   by Fintype.prod_sum applied to V i (v h) * t i.
   For directional derivatives, commute sum with ∑ b. Apply prod_sum at each b with
   factors V i (v h) * (if h=b then V i k else t i). Split off h=b as in word_deriv_sum.
   That factor sums to (if v b=k then 1 else 0) by orthonormality. Thus
   ∑ w, basisWord V w v * directional V w t k = wordDeriv v (coord V t) k.
4. Sum over j then apply step 1. Transfer the 052 bound termwise over i,n,l,a
   using x j = coord V (t j). The ambient statement retains the same RHS except
   rawTest becomes ambientTest, and yields an actual tested stack column.
5. Optional residual identity: W Vₖ=Vₖ by ∑ h, V i h * (∑ j,V j h * V j k) = V i k.
   This also explains the zero residual derivative exactly. -/

end MinorityClean
