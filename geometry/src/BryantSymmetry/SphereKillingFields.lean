import DifferentialGeometry.Geometry.Metric.Sphere.Round.ProjectedConnectionLeviCivita
import DifferentialGeometry.Geometry.Metric.LieDerivative.Cartan
import DifferentialGeometry.Geometry.Connection.ChartBridge.Scalar.Gradient
import Mathlib.Analysis.InnerProductSpace.PiL2

/-!
Killing fields of the round sphere.

For a skew operator `A` of `E` (`⟪A u, w⟫ = -⟪u, A w⟫`) the map `x ↦ A x` is tangent to the unit
sphere. The rotation field `U_A = Σ_i ⟪e_i, A x⟫ grad ⟪e_i, x⟫` (an orthonormal basis `e_i` of
`E`, gradients for the round metric) is a smooth tangent field with
`g(U_A, v) = ⟪A x, v⟫`, hence with ambient values `A x`. The Levi-Civita connection of the round
metric is the projection of the ambient derivative (library `projConn_eq_metricCov`), so
`g(∇_v U_A, w) = ⟪A v, w⟫` for tangent `v, w`, and by Cartan's formula
`L_{U_A} g(v, w) = ⟪A v, w⟫ + ⟪v, A w⟫ = 0`: `U_A` is a Killing field. These are the fields
`Ū_a` of Section 3 of Brendle, arXiv 1202.1264, on the round sphere.
-/

noncomputable section
open Bundle Manifold Set Metric
open scoped Manifold ContDiff InnerProductSpace RealInnerProductSpace
set_option maxHeartbeats 1600000

namespace BryantVerification.SphereKilling
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.PDE.DeTurck
open DifferentialGeometry.PDE.RicciFlow.Pullback

section Algebra
variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] {ι : Type*} [Fintype ι]

/-- The rotation in the plane of `b i` and `b j`: `u ↦ ⟪b i, u⟫ b j - ⟪b j, u⟫ b i`. -/
def planeRotation (b : OrthonormalBasis ι ℝ E) (i j : ι) : E →L[ℝ] E :=
  (innerSL ℝ (b i)).smulRight (b j) - (innerSL ℝ (b j)).smulRight (b i)

theorem planeRotation_apply (b : OrthonormalBasis ι ℝ E) (i j : ι) (u : E) :
    planeRotation b i j u = ⟪b i, u⟫ • b j - ⟪b j, u⟫ • b i := by
  simp [planeRotation]

theorem inner_planeRotation (b : OrthonormalBasis ι ℝ E) (i j : ι) (u w : E) :
    ⟪planeRotation b i j u, w⟫ = ⟪b i, u⟫ * ⟪b j, w⟫ - ⟪b j, u⟫ * ⟪b i, w⟫ := by
  rw [planeRotation_apply, inner_sub_left, inner_smul_left, inner_smul_left]
  simp

/-- A plane rotation is skew. -/
theorem planeRotation_skew (b : OrthonormalBasis ι ℝ E) (i j : ι) (u w : E) :
    ⟪planeRotation b i j u, w⟫ = -⟪u, planeRotation b i j w⟫ := by
  rw [inner_planeRotation, real_inner_comm (planeRotation b i j w) u, inner_planeRotation]
  ring


/-- The three rotations of a three-dimensional space with an orthonormal basis `b`. -/
def axisRotation (b : OrthonormalBasis (Fin 3) ℝ E) : Fin 3 → E →L[ℝ] E :=
  ![planeRotation b 1 2, planeRotation b 2 0, planeRotation b 0 1]

/-- Lagrange's identity for the three rotations:
`Σ_k ⟪A_k x, a⟫ ⟪A_k x, c⟫ = ⟪x, x⟫ ⟪a, c⟫ - ⟪x, a⟫ ⟪x, c⟫`. -/
theorem axisRotation_lagrange (b : OrthonormalBasis (Fin 3) ℝ E) (x a c : E) :
    ∑ k, ⟪axisRotation b k x, a⟫ * ⟪axisRotation b k x, c⟫ =
      ⟪x, x⟫ * ⟪a, c⟫ - ⟪x, a⟫ * ⟪x, c⟫ := by
  have hp (y z : E) : ⟪y, z⟫ = ⟪b 0, y⟫ * ⟪b 0, z⟫ + ⟪b 1, y⟫ * ⟪b 1, z⟫ +
      ⟪b 2, y⟫ * ⟪b 2, z⟫ := by
    rw [← b.sum_inner_mul_inner y z, Fin.sum_univ_three, real_inner_comm y, real_inner_comm y,
      real_inner_comm y]
  rw [Fin.sum_univ_three]
  simp only [axisRotation, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two,
    Matrix.head_cons, Matrix.tail_cons, inner_planeRotation]
  rw [hp x x, hp a c, hp x a, hp x c]
  ring

end Algebra

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E]
  {n : ℕ} [Fact (Module.finrank ℝ E = n + 1)]

/-- The rotation field of `A`: the tangent field of the sphere with ambient values `x ↦ A x`
(for a skew `A`). -/
def rotationField (A : E →L[ℝ] E) (x : sphere (0 : E) 1) : TangentSpace (𝓡 n) x :=
  ∑ i, ⟪stdOrthonormalBasis ℝ E i, A (x : E)⟫ •
    gradFun (roundMetric (E := E) (n := n))
      (innerCoordFun (E := E) (n := n) (stdOrthonormalBasis ℝ E i)) x

/-- The rotation field is smooth. -/
theorem rotationField_smooth (A : E →L[ℝ] E) :
    ContMDiff (𝓡 n) (𝓡 n).tangent ∞
      (fun x : sphere (0 : E) 1 =>
        (⟨x, rotationField (n := n) A x⟩ : TangentBundle (𝓡 n) (sphere (0 : E) 1))) := by
  have : IsManifold (𝓡 n) ∞ (sphere (0 : E) 1) :=
    EuclideanSpace.instIsManifoldSphere.of_le le_top
  apply ContMDiff.sum_section
  intro i _
  have hc : ContMDiff (𝓡 n) 𝓘(ℝ, ℝ) ∞
      (fun x : sphere (0 : E) 1 => ⟪stdOrthonormalBasis ℝ E i, A (x : E)⟫) :=
    (((innerSL ℝ (stdOrthonormalBasis ℝ E i)).comp A).contMDiff).comp contMDiff_coe_sphere
  exact hc.smul_section (Connection.gradFun_contMDiff_total_section _
    (innerCoordFun (E := E) (n := n) (stdOrthonormalBasis ℝ E i)).contMDiff)

/-- `g(U_A, v) = ⟪A x, v⟫`. -/
theorem inner_rotationField (A : E →L[ℝ] E) (x : sphere (0 : E) 1) (v : TangentSpace (𝓡 n) x) :
    (roundMetric (E := E) (n := n)).inner x (rotationField (n := n) A x) v =
      ⟪A (x : E), dIncl (n := n) x v⟫ := by
  unfold rotationField
  rw [map_sum, sum_apply]
  simp only [map_smul, smul_apply, smul_eq_mul, inner_gradFun, mfderiv_innerCoordFun]
  have h := (stdOrthonormalBasis ℝ E).sum_inner_mul_inner (A (x : E)) (dIncl (n := n) x v)
  rw [← h]
  apply Finset.sum_congr rfl
  intro i _
  rw [real_inner_comm (A (x : E))]

/-- For a skew `A` the rotation field has the ambient values `A x`. -/
theorem dIncl_rotationField (A : E →L[ℝ] E) (hA : ∀ u : E, ⟪A u, u⟫ = 0)
    (x : sphere (0 : E) 1) : dIncl (n := n) x (rotationField (n := n) A x) = A (x : E) := by
  have hmem1 : dIncl (n := n) x (rotationField (n := n) A x) ∈ (ℝ ∙ (x : E))ᗮ := by
    rw [← range_mvfderiv_subtypeVal (n := n) x]
    exact ⟨_, rfl⟩
  have hmem2 : A (x : E) ∈ (ℝ ∙ (x : E))ᗮ := by
    rw [Submodule.mem_orthogonal_singleton_iff_inner_right, real_inner_comm]
    exact hA x
  set w := dIncl (n := n) x (rotationField (n := n) A x) - A (x : E) with hwdef
  have hw : w ∈ (ℝ ∙ (x : E))ᗮ := Submodule.sub_mem _ hmem1 hmem2
  set v := (dInclEquiv (n := n) x).symm ⟨w, hw⟩ with hvdef
  have hv : dIncl (n := n) x v = w := by
    rw [← dInclEquiv_coe (n := n) x, hvdef, ContinuousLinearEquiv.apply_symm_apply]
  have h1 := inner_rotationField (n := n) A x v
  have h2 : (roundMetric (E := E) (n := n)).inner x (rotationField (n := n) A x) v =
      ⟪dIncl (n := n) x (rotationField (n := n) A x), dIncl (n := n) x v⟫ :=
    roundInner_apply (n := n) x _ _
  rw [h2, hv] at h1
  have h3 : ⟪w, w⟫ = 0 := by
    rw [hwdef, inner_sub_left]
    rw [← hwdef]
    linarith
  exact sub_eq_zero.mp (inner_self_eq_zero.mp h3)

/-- The ambient derivative of the rotation field: `D_v U_A = A v`. -/
theorem ambDeriv_rotationField (A : E →L[ℝ] E) (hA : ∀ u : E, ⟪A u, u⟫ = 0)
    (x : sphere (0 : E) 1) (v : TangentSpace (𝓡 n) x) :
    ambDeriv (n := n) (rotationField (n := n) A) x v = A (dIncl (n := n) x v) := by
  have hfun : dInclField (n := n) (rotationField (n := n) A) = fun y : sphere (0 : E) 1 => A (y : E) :=
    funext (fun y => dIncl_rotationField A hA y)
  have hιC : ContMDiffAt (𝓡 n) 𝓘(ℝ, E) ∞ ((↑) : sphere (0 : E) 1 → E) x :=
    contMDiff_coe_sphere.contMDiffAt
  have hι : HasMFDerivAt (𝓡 n) 𝓘(ℝ, E) ((↑) : sphere (0 : E) 1 → E) x (dIncl (n := n) x) :=
    (hιC.mdifferentiableAt (by simp)).hasMFDerivAt
  have hL : HasMFDerivAt 𝓘(ℝ, E) 𝓘(ℝ, E) A (x : E) A := A.hasFDerivAt.hasMFDerivAt
  have hcomp := (hL.comp x hι).mfderiv
  rw [ambDeriv_apply, hfun]
  change mfderiv (𝓡 n) 𝓘(ℝ, E) (A ∘ ((↑) : sphere (0 : E) 1 → E)) x v = _
  rw [hcomp]
  rfl

omit [FiniteDimensional ℝ E] in
/-- The projection onto a closed subspace preserves the inner product with its vectors. -/
theorem inner_projection_of_mem (K : Submodule ℝ E) [K.HasOrthogonalProjection] (w u : E)
    (hu : u ∈ K) : ⟪(↑(K.orthogonalProjectionOnto w) : E), u⟫ = ⟪w, u⟫ := by
  rw [← Submodule.starProjection_apply]
  have h0 := Submodule.starProjection_inner_eq_zero (K := K) w u hu
  rw [inner_sub_left, sub_eq_zero] at h0
  exact h0.symm

/-- `g(∇_v U_A, w) = ⟪A v, w⟫` for tangent `v, w`. -/
theorem inner_cov_rotationField (A : E →L[ℝ] E) (hA : ∀ u : E, ⟪A u, u⟫ = 0)
    (x : sphere (0 : E) 1) (v w : TangentSpace (𝓡 n) x) :
    (roundMetric (E := E) (n := n)).inner x (projConn (n := n) (rotationField (n := n) A) x v) w =
      ⟪A (dIncl (n := n) x v), dIncl (n := n) x w⟫ := by
  have hw : dIncl (n := n) x w ∈ (ℝ ∙ (x : E))ᗮ := by
    rw [← range_mvfderiv_subtypeVal (n := n) x]
    exact ⟨_, rfl⟩
  rw [show (roundMetric (E := E) (n := n)).inner x (projConn (n := n) (rotationField (n := n) A) x v) w =
      ⟪dIncl (n := n) x (projConn (n := n) (rotationField (n := n) A) x v), dIncl (n := n) x w⟫ from
    roundInner_apply (n := n) x _ _, dIncl_projConn, inner_projection_of_mem _ _ _ hw,
    ambDeriv_rotationField A hA]

/-- For a skew `A`, the rotation field is a Killing field of the round sphere:
`L_{U_A} g = 0`. -/
theorem rotationField_killing (A : E →L[ℝ] E) (hA : ∀ u w : E, ⟪A u, w⟫ = -⟪u, A w⟫)
    (x : sphere (0 : E) 1) (v w : TangentSpace (𝓡 n) x) :
    lieDerivMetric (roundMetric (E := E) (n := n))
      ⟨fun y => rotationField (n := n) A y, rotationField_smooth A⟩ x v w = 0 := by
  have hA0 : ∀ u : E, ⟪A u, u⟫ = 0 := fun u => by
    have h1 := hA u u
    have h2 : ⟪u, A u⟫ = ⟪A u, u⟫ := real_inner_comm _ _
    linarith
  have hY : MDifferentiableAt (𝓡 n) (𝓡 n).tangent
      (fun y => (TotalSpace.mk' (EuclideanSpace ℝ (Fin n)) y (rotationField (n := n) A y))) x :=
    ((rotationField_smooth (n := n) A) x).mdifferentiableAt (by simp)
  have hc (u : TangentSpace (𝓡 n) x) :
      (LeviCivita (roundMetric (E := E) (n := n))) (fun y => rotationField (n := n) A y) x u =
        projConn (n := n) (rotationField (n := n) A) x u :=
    (projConn_eq_metricCov hY u).symm
  rw [cartan_formula_for_lie_deriv_metric]
  change (roundMetric (E := E) (n := n)).inner x
      ((LeviCivita (roundMetric (E := E) (n := n))) (fun y => rotationField (n := n) A y) x v) w +
    (roundMetric (E := E) (n := n)).inner x v
      ((LeviCivita (roundMetric (E := E) (n := n))) (fun y => rotationField (n := n) A y) x w) = 0
  rw [hc v, hc w, (roundMetric (E := E) (n := n)).symm x v, inner_cov_rotationField A hA0,
    inner_cov_rotationField A hA0, hA, real_inner_comm (dIncl (n := n) x v)]
  ring

/-- The three rotation fields of the round two-sphere are Killing fields and satisfy
`Σ_k g(U_k, v) g(U_k, w) = g(v, w)` (identity (11) of Section 3 of the paper, up to the
normalization). -/
theorem sphere_rotation_frame [Fact (Module.finrank ℝ E = 2 + 1)]
    (b : OrthonormalBasis (Fin 3) ℝ E) (x : sphere (0 : E) 1)
    (v w : TangentSpace (𝓡 2) x) :
    ∑ k, (roundMetric (E := E) (n := 2)).inner x (rotationField (n := 2) (axisRotation b k) x) v *
        (roundMetric (E := E) (n := 2)).inner x (rotationField (n := 2) (axisRotation b k) x) w =
      (roundMetric (E := E) (n := 2)).inner x v w := by
  simp only [inner_rotationField]
  rw [axisRotation_lagrange]
  have hx : ⟪(x : E), (x : E)⟫ = 1 := by
    rw [real_inner_self_eq_norm_sq, mem_sphere_zero_iff_norm.mp x.2]
    norm_num
  have hxv (u : TangentSpace (𝓡 2) x) : ⟪(x : E), dIncl (n := 2) x u⟫ = 0 := by
    have hm : dIncl (n := 2) x u ∈ (ℝ ∙ (x : E))ᗮ := by
      rw [← range_mvfderiv_subtypeVal (n := 2) x]
      exact ⟨_, rfl⟩
    exact Submodule.mem_orthogonal_singleton_iff_inner_right.mp hm
  rw [hx, hxv v, hxv w, show (roundMetric (E := E) (n := 2)).inner x v w =
    ⟪dIncl (n := 2) x v, dIncl (n := 2) x w⟫ from roundInner_apply (n := 2) x v w]
  ring

/-- The three rotation fields of the round two-sphere are Killing fields. -/
theorem sphere_rotation_killing [Fact (Module.finrank ℝ E = 2 + 1)]
    (b : OrthonormalBasis (Fin 3) ℝ E) (k : Fin 3) (x : sphere (0 : E) 1)
    (v w : TangentSpace (𝓡 2) x) :
    lieDerivMetric (roundMetric (E := E) (n := 2))
      ⟨fun y => rotationField (n := 2) (axisRotation b k) y,
        rotationField_smooth (axisRotation b k)⟩ x v w = 0 := by
  apply rotationField_killing
  intro u w'
  fin_cases k <;> exact planeRotation_skew b _ _ u w'
end BryantVerification.SphereKilling
