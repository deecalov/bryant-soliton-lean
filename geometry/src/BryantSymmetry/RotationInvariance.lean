import BryantSymmetry.InfinitesimalRotations
import BryantVerification.RadialNormalPotentialProfile

/-!
# Orthogonal invariance from infinitesimal rotations

Pure calculus on `ℝ³`.  Suppose every linear vector field `x ↦ a × x` is an infinitesimal
symmetry of a field `G` of symmetric bilinear forms and of a function `V`
(`IsInfinitesimalSymmetry`, Part 58).  Then `G` and `V` are invariant under the whole orthogonal
group (`IsOrthogonallyInvariantTensor`, `IsOrthogonallyInvariantScalar` of the accepted tree).

* At a point `x`, the rotation about `x` gives `G_x(x × v, w) + G_x(v, x × w) = 0`.  For a
  symmetric form with this property and `p ⊥ x`, `p ≠ 0`: `x` is an eigenvector, `x`, `p` and
  `x × p` decompose every vector, and
  `G_x(v, w) = G_x(x, x)/|x|⁴ ⟨x,v⟩⟨x,w⟩ + m (⟨v,w⟩ - ⟨x,v⟩⟨x,w⟩/|x|²)` with
  `m = G_x(p, p)/|p|²`, which equals half of `tr G_x - G_x(x,x)/|x|²` (`planeCoeff`).
* Along the great circle `γ(θ) = cos θ x + sin θ (k × x)` (`γ' = k × γ`) the quantities `V(γ)`,
  `G_γ(γ, γ)` and `G_γ(k × γ, k × γ)` have zero derivative; hence `G_x(x,x)`, `planeCoeff` and
  `V` take the same values at points of the same length.
* Orthogonal maps preserve lengths and inner products, so the explicit form is invariant; at
  the origin the form is a multiple of the inner product.
-/

noncomputable section
open Matrix
namespace BryantVerification.Rotations
open BryantVerification BryantVerification.GlobalRadialChart BryantVerification.CartesianChart

section Algebra
variable {G : (Fin 3 → ℝ) → Matrix (Fin 3) (Fin 3) ℝ} {x : Fin 3 → ℝ}

/-- An axis of a form commuting with the rotation about it is an eigenvector. -/
theorem axis_eigen {a : Fin 3 → ℝ}
    (hstab : ∀ v w, formField G (a ⨯₃ v) w x + formField G v (a ⨯₃ w) x = 0) (u : Fin 3 → ℝ) :
    (a ⬝ᵥ a) * formField G a u x = (a ⬝ᵥ u) * formField G a a x := by
  have hzero : ∀ y, formField G a (a ⨯₃ y) x = 0 := fun y => by
    have h := hstab a y
    rw [cross_self] at h
    have h0 : formField G 0 y x = 0 := by
      have h1 := formField_smul_left (G := G) (0 : ℝ) y y x
      rwa [zero_smul, zero_mul] at h1
    linarith
  have hdec : (a ⬝ᵥ a) • u = (a ⬝ᵥ u) • a - a ⨯₃ (a ⨯₃ u) := by
    rw [cross_cross_eq_smul_sub_smul' a a u]
    abel
  have h := congrArg (fun z => formField G a z x) hdec
  simp only [formField_smul_right, formField_sub_right, hzero] at h
  linarith

/-- The decomposition along `a`, `p` and `a × p` for `p ⊥ a`. -/
theorem plane_decomposition {a p : Fin 3 → ℝ} (hap : a ⬝ᵥ p = 0) (y : Fin 3 → ℝ) :
    ((a ⬝ᵥ a) * (p ⬝ᵥ p)) • y = ((a ⬝ᵥ y) * (p ⬝ᵥ p)) • a + ((p ⬝ᵥ y) * (a ⬝ᵥ a)) • p +
      ((a ⨯₃ p) ⬝ᵥ y) • (a ⨯₃ p) := by
  have hap' : a 0 * p 0 + a 1 * p 1 + a 2 * p 2 = 0 := by
    simpa [dotProduct, Fin.sum_univ_three] using hap
  ext i
  fin_cases i <;> simp [cross_apply, dotProduct, Fin.sum_univ_three]
  · linear_combination ((a 0 * p 0 + a 1 * p 1 + a 2 * p 2) * y 0 -
      (y 0 * p 0 + y 1 * p 1 + y 2 * p 2) * a 0 - (y 0 * a 0 + y 1 * a 1 + y 2 * a 2) * p 0) * hap'
  · linear_combination ((a 0 * p 0 + a 1 * p 1 + a 2 * p 2) * y 1 -
      (y 0 * p 0 + y 1 * p 1 + y 2 * p 2) * a 1 - (y 0 * a 0 + y 1 * a 1 + y 2 * a 2) * p 1) * hap'
  · linear_combination ((a 0 * p 0 + a 1 * p 1 + a 2 * p 2) * y 2 -
      (y 0 * p 0 + y 1 * p 1 + y 2 * p 2) * a 2 - (y 0 * a 0 + y 1 * a 1 + y 2 * a 2) * p 2) * hap'

/-- The explicit form of a symmetric form commuting with the rotation about `a`. -/
theorem explicit_form {a p : Fin 3 → ℝ}
    (hstab : ∀ v w, formField G (a ⨯₃ v) w x + formField G v (a ⨯₃ w) x = 0)
    (hsym : ∀ v w, formField G v w x = formField G w v x) (ha : a ≠ 0) (hap : a ⬝ᵥ p = 0)
    (hp : p ≠ 0) (v w : Fin 3 → ℝ) :
    formField G v w x = formField G a a x / (a ⬝ᵥ a) ^ 2 * (a ⬝ᵥ v) * (a ⬝ᵥ w) +
      formField G p p x / (p ⬝ᵥ p) * (v ⬝ᵥ w - (a ⬝ᵥ v) * (a ⬝ᵥ w) / (a ⬝ᵥ a)) := by
  have haa : a ⬝ᵥ a ≠ 0 := fun h => ha (dotProduct_self_eq_zero.mp h)
  have hpp : p ⬝ᵥ p ≠ 0 := fun h => hp (dotProduct_self_eq_zero.mp h)
  have hD : (a ⬝ᵥ a) * (p ⬝ᵥ p) ≠ 0 := mul_ne_zero haa hpp
  have h_ap : formField G a p x = 0 := by
    have h := axis_eigen hstab p
    rw [hap, zero_mul] at h
    exact (mul_eq_zero.mp h).resolve_left haa
  have h_an : formField G a (a ⨯₃ p) x = 0 := by
    have h := axis_eigen hstab (a ⨯₃ p)
    rw [dot_self_cross, zero_mul] at h
    exact (mul_eq_zero.mp h).resolve_left haa
  have h_pn : formField G p (a ⨯₃ p) x = 0 := by
    have h := hstab p p
    rw [hsym (a ⨯₃ p) p] at h
    linarith
  have h_nn : formField G (a ⨯₃ p) (a ⨯₃ p) x = (a ⬝ᵥ a) * formField G p p x := by
    have h := hstab p (a ⨯₃ p)
    rw [cross_cross_eq_smul_sub_smul' a a p, hap, zero_smul, zero_sub, ← neg_smul,
      formField_smul_right] at h
    linarith
  have dv := plane_decomposition hap v
  have dw := plane_decomposition hap w
  have key : ((a ⬝ᵥ a) * (p ⬝ᵥ p)) * (((a ⬝ᵥ a) * (p ⬝ᵥ p)) * formField G v w x) =
      formField G (((a ⬝ᵥ a) * (p ⬝ᵥ p)) • v) (((a ⬝ᵥ a) * (p ⬝ᵥ p)) • w) x := by
    rw [formField_smul_left, formField_smul_right]
  rw [dv, dw] at key
  simp only [formField_add_left, formField_add_right, formField_smul_left,
    formField_smul_right] at key
  rw [hsym p a, hsym (a ⨯₃ p) a, hsym (a ⨯₃ p) p, h_ap, h_an, h_pn, h_nn] at key
  have hdot : ((a ⬝ᵥ a) * (p ⬝ᵥ p)) * (v ⬝ᵥ w) = (a ⬝ᵥ v) * (p ⬝ᵥ p) * (a ⬝ᵥ w) +
      (p ⬝ᵥ v) * (a ⬝ᵥ a) * (p ⬝ᵥ w) + ((a ⨯₃ p) ⬝ᵥ v) * ((a ⨯₃ p) ⬝ᵥ w) := by
    have h := congrArg (fun z => z ⬝ᵥ w) dv
    simp only [smul_dotProduct, add_dotProduct, smul_eq_mul] at h
    linarith
  have hR : ((a ⬝ᵥ a) * (p ⬝ᵥ p)) * (((a ⬝ᵥ a) * (p ⬝ᵥ p)) *
      (formField G a a x / (a ⬝ᵥ a) ^ 2 * (a ⬝ᵥ v) * (a ⬝ᵥ w) +
        formField G p p x / (p ⬝ᵥ p) * (v ⬝ᵥ w - (a ⬝ᵥ v) * (a ⬝ᵥ w) / (a ⬝ᵥ a)))) =
      (p ⬝ᵥ p) ^ 2 * formField G a a x * (a ⬝ᵥ v) * (a ⬝ᵥ w) +
        (p ⬝ᵥ p) * (a ⬝ᵥ a) ^ 2 * formField G p p x * (v ⬝ᵥ w) -
          (p ⬝ᵥ p) * (a ⬝ᵥ a) * formField G p p x * (a ⬝ᵥ v) * (a ⬝ᵥ w) := by
    field_simp
    ring
  apply mul_left_cancel₀ hD
  apply mul_left_cancel₀ hD
  rw [key, hR]
  linear_combination (-(a ⬝ᵥ a) * formField G p p x) * hdot

end Algebra

/-- The coefficient of the form on the plane orthogonal to `x`. -/
def planeCoeff (G : (Fin 3 → ℝ) → Matrix (Fin 3) (Fin 3) ℝ) (x : Fin 3 → ℝ) : ℝ :=
  ((∑ i, formField G (Pi.single i 1) (Pi.single i 1) x) - formField G x x x / (x ⬝ᵥ x)) / 2

section Trace
variable {G : (Fin 3 → ℝ) → Matrix (Fin 3) (Fin 3) ℝ} {x : Fin 3 → ℝ}

/-- The plane coefficient does not depend on the orthogonal vector used. -/
theorem plane_coefficient_eq {p : Fin 3 → ℝ}
    (hstab : ∀ v w, formField G (x ⨯₃ v) w x + formField G v (x ⨯₃ w) x = 0)
    (hsym : ∀ v w, formField G v w x = formField G w v x) (hx : x ≠ 0) (hxp : x ⬝ᵥ p = 0)
    (hp : p ≠ 0) : formField G p p x / (p ⬝ᵥ p) = planeCoeff G x := by
  have hxx : x ⬝ᵥ x ≠ 0 := fun h => hx (dotProduct_self_eq_zero.mp h)
  have hform := explicit_form hstab hsym hx hxp hp
  have hsum : ∑ i : Fin 3, formField G (Pi.single i 1) (Pi.single i 1) x =
      formField G x x x / (x ⬝ᵥ x) ^ 2 * (x ⬝ᵥ x) +
        formField G p p x / (p ⬝ᵥ p) * (3 - (x ⬝ᵥ x) / (x ⬝ᵥ x)) := by
    rw [Fin.sum_univ_three, hform (Pi.single 0 1) (Pi.single 0 1), hform (Pi.single 1 1) (Pi.single 1 1),
      hform (Pi.single 2 1) (Pi.single 2 1)]
    simp only [dotProduct_single, mul_one, Pi.single_eq_same]
    have hxx' : x ⬝ᵥ x = x 0 * x 0 + x 1 * x 1 + x 2 * x 2 := by
      simp [dotProduct, Fin.sum_univ_three]
    linear_combination (-(formField G x x x / (x ⬝ᵥ x) ^ 2 -
      formField G p p x / (p ⬝ᵥ p) / (x ⬝ᵥ x))) * hxx'
  unfold planeCoeff
  rw [hsum, div_self hxx]
  field_simp
  ring

/-- A nonzero vector of `ℝ³` has a nonzero orthogonal vector. -/
theorem exists_orthogonal (y : Fin 3 → ℝ) : ∃ p : Fin 3 → ℝ, y ⬝ᵥ p = 0 ∧ p ≠ 0 := by
  by_cases h : y 0 = 0 ∧ y 1 = 0
  · refine ⟨Pi.single 0 1, ?_, ?_⟩
    · simp [dotProduct_single, h.1]
    · intro hz
      have := congrFun hz 0
      simp at this
  · refine ⟨![y 1, -y 0, 0], ?_, ?_⟩
    · simp [dotProduct, Fin.sum_univ_three]
      ring
    · intro hz
      apply h
      have h0 := congrFun hz 0
      have h1 := congrFun hz 1
      simp at h0 h1
      exact ⟨h1, h0⟩

/-- The explicit form at a nonzero point. -/
theorem explicit_form_at
    (hstab : ∀ v w, formField G (x ⨯₃ v) w x + formField G v (x ⨯₃ w) x = 0)
    (hsym : ∀ v w, formField G v w x = formField G w v x) (hx : x ≠ 0) (v w : Fin 3 → ℝ) :
    formField G v w x = formField G x x x / (x ⬝ᵥ x) ^ 2 * (x ⬝ᵥ v) * (x ⬝ᵥ w) +
      planeCoeff G x * (v ⬝ᵥ w - (x ⬝ᵥ v) * (x ⬝ᵥ w) / (x ⬝ᵥ x)) := by
  obtain ⟨p, hxp, hp⟩ := exists_orthogonal x
  rw [← plane_coefficient_eq hstab hsym hx hxp hp]
  exact explicit_form hstab hsym hx hxp hp v w

end Trace

section Curves
variable {G : (Fin 3 → ℝ) → Matrix (Fin 3) (Fin 3) ℝ} {V : (Fin 3 → ℝ) → ℝ}

/-- The derivative of a form along curves of base points and vectors. -/
theorem formField_curve_hasDerivAt (hG : ∀ i j, ContDiff ℝ 1 (fun y => G y i j))
    {γ v w : ℝ → Fin 3 → ℝ} {γ' v' w' : Fin 3 → ℝ} {θ : ℝ} (hγ : HasDerivAt γ γ' θ)
    (hv : HasDerivAt v v' θ) (hw : HasDerivAt w w' θ) :
    HasDerivAt (fun s => formField G (v s) (w s) (γ s))
      (fderiv ℝ (formField G (v θ) (w θ)) (γ θ) γ' + formField G v' (w θ) (γ θ) +
        formField G (v θ) w' (γ θ)) θ := by
  have hGd : ∀ i j, HasFDerivAt (fun y => G y i j) (fderiv ℝ (fun y => G y i j) (γ θ)) (γ θ) :=
    fun i j => ((hG i j).differentiable (by norm_num) (γ θ)).hasFDerivAt
  have hF : HasFDerivAt (formField G (v θ) (w θ))
      (∑ i, ∑ j, (v θ i * w θ j) • fderiv ℝ (fun y => G y i j) (γ θ)) (γ θ) := by
    unfold formField tensorEvaluation
    apply HasFDerivAt.fun_sum
    intro i _
    apply HasFDerivAt.fun_sum
    intro j _
    exact (((hGd i j).mul_const (v θ i)).mul_const (w θ j)).congr_fderiv
      (by rw [smul_smul, mul_comm])
  have hvi : ∀ i, HasDerivAt (fun s => v s i) (v' i) θ := fun i => hasDerivAt_pi.mp hv i
  have hwi : ∀ i, HasDerivAt (fun s => w s i) (w' i) θ := fun i => hasDerivAt_pi.mp hw i
  have hcurve : HasDerivAt (fun s => formField G (v s) (w s) (γ s))
      (∑ i, ∑ j, (fderiv ℝ (fun y => G y i j) (γ θ) γ' * v θ i * w θ j +
        G (γ θ) i j * v' i * w θ j + G (γ θ) i j * v θ i * w' j)) θ := by
    unfold formField tensorEvaluation
    apply HasDerivAt.fun_sum
    intro i _
    apply HasDerivAt.fun_sum
    intro j _
    refine ((((hGd i j).comp_hasDerivAt θ hγ).mul (hvi i)).mul (hwi j)).congr_deriv ?_
    simp only [Function.comp_apply, Pi.mul_apply]
    ring
  convert hcurve using 1
  rw [hF.fderiv]
  simp only [_root_.sum_apply, _root_.smul_apply, smul_eq_mul, formField,
    tensorEvaluation]
  rw [← Finset.sum_add_distrib, ← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [← Finset.sum_add_distrib, ← Finset.sum_add_distrib]
  exact Finset.sum_congr rfl fun j _ => by ring

/-- The great circle `cos θ x + sin θ (k × x)` turns with velocity `k × γ`. -/
theorem greatCircle_hasDerivAt {k y : Fin 3 → ℝ} (hk : k ⬝ᵥ k = 1) (hky : k ⬝ᵥ y = 0) (θ : ℝ) :
    HasDerivAt (fun s => Real.cos s • y + Real.sin s • (k ⨯₃ y))
      (k ⨯₃ (Real.cos θ • y + Real.sin θ • (k ⨯₃ y))) θ := by
  have h := ((Real.hasDerivAt_cos θ).smul_const y).fun_add
    ((Real.hasDerivAt_sin θ).smul_const (k ⨯₃ y))
  refine h.congr_deriv ?_
  rw [map_add, map_smul, map_smul, cross_cross_eq_smul_sub_smul' k k y, hky, hk]
  simp only [zero_smul, one_smul, zero_sub, smul_neg, neg_smul]
  abel

/-- The invariants are constant on a great circle of infinitesimal symmetries. -/
theorem greatCircle_invariants (hG : ∀ i j, ContDiff ℝ 1 (fun y => G y i j))
    (hV : ContDiff ℝ 1 V) {k y : Fin 3 → ℝ} (hk : k ⬝ᵥ k = 1) (hky : k ⬝ᵥ y = 0)
    (hsymk : IsInfinitesimalSymmetry G V k) (θ : ℝ) :
    V (Real.cos θ • y + Real.sin θ • (k ⨯₃ y)) = V y ∧
      formField G (Real.cos θ • y + Real.sin θ • (k ⨯₃ y))
        (Real.cos θ • y + Real.sin θ • (k ⨯₃ y)) (Real.cos θ • y + Real.sin θ • (k ⨯₃ y)) =
        formField G y y y ∧
      formField G (k ⨯₃ (Real.cos θ • y + Real.sin θ • (k ⨯₃ y)))
        (k ⨯₃ (Real.cos θ • y + Real.sin θ • (k ⨯₃ y))) (Real.cos θ • y + Real.sin θ • (k ⨯₃ y)) =
        formField G (k ⨯₃ y) (k ⨯₃ y) y := by
  set γ : ℝ → Fin 3 → ℝ := fun s => Real.cos s • y + Real.sin s • (k ⨯₃ y) with hγdef
  have hγ : ∀ s, HasDerivAt γ (k ⨯₃ γ s) s := greatCircle_hasDerivAt hk hky
  have hγ0 : γ 0 = y := by simp [hγdef]
  have hlin : ∀ s, HasDerivAt (fun r => k ⨯₃ γ r) (k ⨯₃ (k ⨯₃ γ s)) s := fun s => by
    exact (LinearMap.toContinuousLinearMap (crossProduct k)).hasFDerivAt.comp_hasDerivAt s (hγ s)
  have hconst : ∀ Q : ℝ → ℝ, (∀ s, HasDerivAt Q 0 s) → Q θ = Q 0 := fun Q hQ =>
    is_const_of_deriv_eq_zero (fun s => (hQ s).differentiableAt) (fun s => (hQ s).deriv) θ 0
  refine ⟨?_, ?_, ?_⟩
  · have h := hconst (fun s => V (γ s)) fun s => by
      have hd := (hV.differentiable (by norm_num) (γ s)).hasFDerivAt.comp_hasDerivAt s (hγ s)
      rw [hsymk.2 (γ s)] at hd
      exact hd
    rw [hγ0] at h
    exact h
  · have h := hconst (fun s => formField G (γ s) (γ s) (γ s)) fun s => by
      have hd := formField_curve_hasDerivAt hG (hγ s) (hγ s) (hγ s)
      rw [hsymk.1 (γ s) (γ s) (γ s)] at hd
      exact hd
    rw [hγ0] at h
    exact h
  · have h := hconst (fun s => formField G (k ⨯₃ γ s) (k ⨯₃ γ s) (γ s)) fun s => by
      have hd := formField_curve_hasDerivAt hG (hγ s) (hlin s) (hlin s)
      rw [hsymk.1 (γ s) (k ⨯₃ γ s) (k ⨯₃ γ s)] at hd
      exact hd
    rw [hγ0] at h
    exact h

end Curves

section Radial
variable {G : (Fin 3 → ℝ) → Matrix (Fin 3) (Fin 3) ℝ} {V : (Fin 3 → ℝ) → ℝ}

theorem dot_self_nonneg (v : Fin 3 → ℝ) : 0 ≤ v ⬝ᵥ v :=
  Finset.sum_nonneg fun i _ => mul_self_nonneg (v i)

theorem stabilizer_of_all (hall : ∀ a, IsInfinitesimalSymmetry G V a) (x a : Fin 3 → ℝ)
    (hax : a ⨯₃ x = 0) :
    ∀ v w, formField G (a ⨯₃ v) w x + formField G v (a ⨯₃ w) x = 0 := by
  intro v w
  have h := (hall a).1 x v w
  rw [hax, map_zero, zero_add] at h
  exact h

/-- Points of the same length, not parallel. -/
theorem radial_invariants_of_cross (hall : ∀ a, IsInfinitesimalSymmetry G V a)
    (hG : ∀ i j, ContDiff ℝ 1 (fun y => G y i j)) (hV : ContDiff ℝ 1 V)
    (hsym : ∀ y i j, G y i j = G y j i) {x y : Fin 3 → ℝ} (hxy : y ⬝ᵥ y = x ⬝ᵥ x)
    (hc : x ⨯₃ y ≠ 0) :
    V y = V x ∧ formField G y y y = formField G x x x ∧ planeCoeff G y = planeCoeff G x := by
  have hsymF : ∀ z v w, formField G v w z = formField G w v z := fun z v w => by
    simp only [formField, tensorEvaluation]
    rw [Finset.sum_comm]
    exact Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => by rw [hsym z j i]; ring
  have hx : x ≠ 0 := by
    intro h
    rw [h, LinearMap.map_zero₂] at hc
    exact hc rfl
  have hy : y ≠ 0 := by
    intro h
    rw [h, map_zero] at hc
    exact hc rfl
  set n := x ⨯₃ y with hn
  have hnn : 0 < n ⬝ᵥ n := by
    rcases (dot_self_nonneg n).lt_or_eq with h | h
    · exact h
    · exact absurd (dotProduct_self_eq_zero.mp h.symm) hc
  set s := Real.sqrt (n ⬝ᵥ n) with hs
  have hs0 : 0 < s := Real.sqrt_pos.mpr hnn
  have hss : s * s = n ⬝ᵥ n := Real.mul_self_sqrt hnn.le
  set k := s⁻¹ • n with hk
  have hkk : k ⬝ᵥ k = 1 := by
    rw [hk, smul_dotProduct, dotProduct_smul, smul_eq_mul, smul_eq_mul, ← hss]
    field_simp
  have hkx : k ⬝ᵥ x = 0 := by
    rw [hk, smul_dotProduct, hn, dotProduct_comm, dot_self_cross, smul_zero]
  have hky : k ⬝ᵥ y = 0 := by
    rw [hk, smul_dotProduct, hn, dotProduct_comm, dot_cross_self, smul_zero]
  have hxx : 0 < x ⬝ᵥ x := by
    rcases (dot_self_nonneg x).lt_or_eq with h | h
    · exact h
    · exact absurd (dotProduct_self_eq_zero.mp h.symm) hx
  -- the angle
  have hcs : (x ⬝ᵥ y) ^ 2 + n ⬝ᵥ n = (x ⬝ᵥ x) ^ 2 := by
    rw [hn, cross_dot_cross, hxy, dotProduct_comm y x]
    ring
  set c := (x ⬝ᵥ y) / (x ⬝ᵥ x) with hcdef
  have hc1 : -1 ≤ c ∧ c ≤ 1 := by
    have h : c ^ 2 ≤ 1 := by
      rw [hcdef, div_pow, div_le_one (by positivity)]
      linarith
    constructor <;> nlinarith [sq_nonneg (c + 1), sq_nonneg (c - 1)]
  set θ := Real.arccos c with hθ
  have hcos : Real.cos θ = c := Real.cos_arccos hc1.1 hc1.2
  have hsin : Real.sin θ = s / (x ⬝ᵥ x) := by
    rw [hθ, Real.sin_arccos, hcdef]
    rw [show 1 - ((x ⬝ᵥ y) / (x ⬝ᵥ x)) ^ 2 = (n ⬝ᵥ n) / (x ⬝ᵥ x) ^ 2 by
      field_simp
      linarith]
    rw [Real.sqrt_div' _ (by positivity), Real.sqrt_sq hxx.le]
  have hend : Real.cos θ • x + Real.sin θ • (k ⨯₃ x) = y := by
    have hkx' : k ⨯₃ x = s⁻¹ • ((x ⬝ᵥ x) • y - (y ⬝ᵥ x) • x) := by
      rw [hk, LinearMap.map_smul₂, hn, cross_cross_eq_smul_sub_smul]
    rw [hcos, hsin, hkx', smul_smul, smul_sub, smul_smul, smul_smul, hcdef, dotProduct_comm y x]
    have hx0 : x ⬝ᵥ x ≠ 0 := hxx.ne'
    have hs1 : s / (x ⬝ᵥ x) * s⁻¹ * (x ⬝ᵥ x) = 1 := by field_simp
    have hs2 : s / (x ⬝ᵥ x) * s⁻¹ * (x ⬝ᵥ y) = (x ⬝ᵥ y) / (x ⬝ᵥ x) := by field_simp
    rw [hs1, hs2, one_smul]
    abel
  obtain ⟨h1, h2, h3⟩ := greatCircle_invariants hG hV hkk hkx (hall k) θ
  rw [hend] at h1 h2 h3
  refine ⟨h1, h2, ?_⟩
  -- the plane coefficients through `k × x` and `k × y`
  have hstabx := stabilizer_of_all hall x x (cross_self x)
  have hstaby := stabilizer_of_all hall y y (cross_self y)
  have hperp : ∀ z, k ⬝ᵥ z = 0 → z ⬝ᵥ (k ⨯₃ z) = 0 ∧ (k ⨯₃ z) ⬝ᵥ (k ⨯₃ z) = z ⬝ᵥ z := by
    intro z hz
    refine ⟨dot_cross_self k z, ?_⟩
    rw [cross_dot_cross, hkk, hz, dotProduct_comm z k, hz]
    ring
  obtain ⟨hpx, hnx⟩ := hperp x hkx
  obtain ⟨hpy, hny⟩ := hperp y hky
  have hnz : ∀ z, z ≠ 0 → (k ⨯₃ z) ⬝ᵥ (k ⨯₃ z) = z ⬝ᵥ z → k ⨯₃ z ≠ 0 := by
    intro z hz hzz h0
    rw [h0, zero_dotProduct] at hzz
    exact hz (dotProduct_self_eq_zero.mp hzz.symm)
  rw [← plane_coefficient_eq hstabx (hsymF x) hx hpx (hnz x hx hnx),
    ← plane_coefficient_eq hstaby (hsymF y) hy hpy (hnz y hy hny), h3, hnx, hny, hxy]

/-- Points of the same length have the same invariants. -/
theorem radial_invariants (hall : ∀ a, IsInfinitesimalSymmetry G V a)
    (hG : ∀ i j, ContDiff ℝ 1 (fun y => G y i j)) (hV : ContDiff ℝ 1 V)
    (hsym : ∀ y i j, G y i j = G y j i) {x y : Fin 3 → ℝ} (hx : x ≠ 0)
    (hxy : y ⬝ᵥ y = x ⬝ᵥ x) :
    V y = V x ∧ formField G y y y = formField G x x x ∧ planeCoeff G y = planeCoeff G x := by
  by_cases hc : x ⨯₃ y = 0
  · -- go through an orthogonal point of the same length
    obtain ⟨p, hxp, hp⟩ := exists_orthogonal x
    have hxx : 0 < x ⬝ᵥ x := by
      rcases (dot_self_nonneg x).lt_or_eq with h | h
      · exact h
      · exact absurd (dotProduct_self_eq_zero.mp h.symm) hx
    have hpp : 0 < p ⬝ᵥ p := by
      rcases (dot_self_nonneg p).lt_or_eq with h | h
      · exact h
      · exact absurd (dotProduct_self_eq_zero.mp h.symm) hp
    set z := Real.sqrt ((x ⬝ᵥ x) / (p ⬝ᵥ p)) • p with hz
    have hzz : z ⬝ᵥ z = x ⬝ᵥ x := by
      rw [hz, smul_dotProduct, dotProduct_smul, smul_eq_mul, smul_eq_mul, ← mul_assoc,
        Real.mul_self_sqrt (by positivity)]
      field_simp
    have hxz : x ⬝ᵥ z = 0 := by rw [hz, dotProduct_smul, hxp, smul_zero]
    -- `y` is parallel to `x`
    have hpar : (x ⬝ᵥ x) • y = (x ⬝ᵥ y) • x := by
      have h := cross_cross_eq_smul_sub_smul' x x y
      rw [hc, map_zero] at h
      exact (sub_eq_zero.mp h.symm).symm
    have hyz : y ⬝ᵥ z = 0 := by
      have h := congrArg (fun u => u ⬝ᵥ z) hpar
      simp only [smul_dotProduct, hxz, smul_eq_mul, mul_zero] at h
      exact (mul_eq_zero.mp h).resolve_left hxx.ne'
    have hcross : ∀ u, u ≠ 0 → u ⬝ᵥ z = 0 → u ⨯₃ z ≠ 0 := by
      intro u hu huz h0
      have h := cross_dot_cross u z u z
      rw [h0, zero_dotProduct, huz, dotProduct_comm z u, huz, hzz] at h
      have hz0 : z ≠ 0 := by
        intro h1
        rw [h1, zero_dotProduct] at hzz
        exact hx (dotProduct_self_eq_zero.mp hzz.symm)
      have hzz' : 0 < z ⬝ᵥ z := by
        rcases (dot_self_nonneg z).lt_or_eq with h2 | h2
        · exact h2
        · exact absurd (dotProduct_self_eq_zero.mp h2.symm) hz0
      have huu : 0 < u ⬝ᵥ u := by
        rcases (dot_self_nonneg u).lt_or_eq with h2 | h2
        · exact h2
        · exact absurd (dotProduct_self_eq_zero.mp h2.symm) hu
      nlinarith
    have hy : y ≠ 0 := by
      intro h
      rw [h, zero_dotProduct] at hxy
      exact hx (dotProduct_self_eq_zero.mp hxy.symm)
    have h1 := radial_invariants_of_cross hall hG hV hsym hzz (hcross x hx hxz)
    have hzy : z ⨯₃ y ≠ 0 := by
      intro h0
      apply hcross y hy hyz
      rw [← cross_anticomm, h0, neg_zero]
    have h2 := radial_invariants_of_cross hall hG hV hsym (hxy.trans hzz.symm) hzy
    exact ⟨h2.1.trans h1.1, h2.2.1.trans h1.2.1, h2.2.2.trans h1.2.2⟩
  · exact radial_invariants_of_cross hall hG hV hsym hxy hc

end Radial

section Invariance
variable {G : (Fin 3 → ℝ) → Matrix (Fin 3) (Fin 3) ℝ} {V : (Fin 3 → ℝ) → ℝ}

theorem orthoMap_dotProduct {Q : Matrix (Fin 3) (Fin 3) ℝ}
    (hQ : ∀ i j, ∑ c, Q c i * Q c j = if i = j then 1 else 0) (a b : Fin 3 → ℝ) :
    orthoMap Q a ⬝ᵥ orthoMap Q b = a ⬝ᵥ b := by
  have h : orthoMap Q a ⬝ᵥ orthoMap Q b = ∑ j, b j * ∑ c, orthoMap Q a c * Q c j := by
    simp only [dotProduct, orthoMap, Finset.mul_sum]
    rw [Finset.sum_comm]
    exact Finset.sum_congr rfl fun c _ => Finset.sum_congr rfl fun j _ => by ring
  rw [h]
  simp only [ortho_contract hQ, dotProduct]
  exact Finset.sum_congr rfl fun j _ => by ring

theorem orthoMap_zero (Q : Matrix (Fin 3) (Fin 3) ℝ) : orthoMap Q 0 = 0 := by
  ext i
  simp [orthoMap]

/-- Full infinitesimal rotational symmetry gives orthogonal invariance. -/
theorem orthogonallyInvariant_of_infinitesimal (hall : ∀ a, IsInfinitesimalSymmetry G V a)
    (hG : ∀ i j, ContDiff ℝ 1 (fun y => G y i j)) (hV : ContDiff ℝ 1 V)
    (hsym : ∀ y i j, G y i j = G y j i) :
    IsOrthogonallyInvariantTensor G ∧ IsOrthogonallyInvariantScalar V := by
  have hsymF : ∀ z v w, formField G v w z = formField G w v z := fun z v w => by
    simp only [formField, tensorEvaluation]
    rw [Finset.sum_comm]
    exact Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => by rw [hsym z j i]; ring
  constructor
  · intro Q hQ x v w
    change formField G (orthoMap Q v) (orthoMap Q w) (orthoMap Q x) = formField G v w x
    by_cases hx : x = 0
    · subst hx
      rw [orthoMap_zero]
      have hst : ∀ a, ∀ v w, formField G (a ⨯₃ v) w 0 + formField G v (a ⨯₃ w) 0 = 0 :=
        fun a => stabilizer_of_all hall 0 a (map_zero _)
      -- the form at the origin is a multiple of the inner product
      have e0 : (Pi.single 0 1 : Fin 3 → ℝ) ≠ 0 := fun h => by simpa using congrFun h 0
      have e1 : (Pi.single 1 1 : Fin 3 → ℝ) ≠ 0 := fun h => by simpa using congrFun h 1
      have e2 : (Pi.single 2 1 : Fin 3 → ℝ) ≠ 0 := fun h => by simpa using congrFun h 2
      have h01 : (Pi.single 0 1 : Fin 3 → ℝ) ⬝ᵥ Pi.single 1 1 = 0 := by simp
      have h20 : (Pi.single 2 1 : Fin 3 → ℝ) ⬝ᵥ Pi.single 0 1 = 0 := by simp
      have F1 := explicit_form (hst (Pi.single 0 1)) (hsymF 0) e0 h01 e1
      have F2 := explicit_form (hst (Pi.single 2 1)) (hsymF 0) e2 h20 e0
      have hc : formField G (Pi.single 1 1) (Pi.single 1 1) 0 =
          formField G (Pi.single 0 1) (Pi.single 0 1) 0 := by
        have h := F2 (Pi.single 1 1) (Pi.single 1 1)
        simp at h
        linarith
      have hmul : ∀ v w, formField G v w 0 =
          formField G (Pi.single 0 1) (Pi.single 0 1) 0 * (v ⬝ᵥ w) := by
        intro v w
        rw [F1 v w, hc]
        simp only [single_dotProduct, dotProduct_single, one_mul, mul_one, Pi.single_eq_same]
        ring
      rw [hmul, hmul v w, orthoMap_dotProduct hQ]
    · have hQx : orthoMap Q x ⬝ᵥ orthoMap Q x = x ⬝ᵥ x := orthoMap_dotProduct hQ x x
      have hQx0 : orthoMap Q x ≠ 0 := by
        intro h
        rw [h, zero_dotProduct] at hQx
        exact hx (dotProduct_self_eq_zero.mp hQx.symm)
      obtain ⟨_, hrad, hplane⟩ := radial_invariants hall hG hV hsym hx hQx
      rw [explicit_form_at (stabilizer_of_all hall _ _ (cross_self _)) (hsymF _) hQx0,
        explicit_form_at (stabilizer_of_all hall _ _ (cross_self _)) (hsymF _) hx v w,
        hrad, hplane, hQx, orthoMap_dotProduct hQ, orthoMap_dotProduct hQ,
        orthoMap_dotProduct hQ]
  · intro Q hQ x
    by_cases hx : x = 0
    · rw [hx, orthoMap_zero]
    · exact (radial_invariants hall hG hV hsym hx (orthoMap_dotProduct hQ x x)).1

end Invariance

end BryantVerification.Rotations
