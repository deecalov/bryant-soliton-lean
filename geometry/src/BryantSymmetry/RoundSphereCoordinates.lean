import BryantSymmetry.SphereKillingFields
import DifferentialGeometry.Geometry.Operator.OrthonormalTrace
import DifferentialGeometry.Geometry.Operator.Laplacian.LeviCivitaIdentification
import DifferentialGeometry.Geometry.Metric.Conformal.VectorField
import DifferentialGeometry.Geometry.Metric.TensorInner.Tensor0S.Coordinates.MetricComparison

/-!
# The coordinate functions of the round two-sphere

On the round unit sphere `S² ⊂ ℝ³` let `x_w = ⟪w, ·⟫` be the restriction of a linear function
(library `innerCoordFun`). This module computes, for the round metric `g₀` of the library:

* the ambient value of the gradient: `∇x_w = w - x_w(x) x` (`dIncl_gradFun_coord`);
* the Hessian: `Hess x_w = -x_w g₀` (`hessFun_coord`);
* the Laplacian: `Δx_w = -2 x_w` (`laplacian_coord`), so `x_w` is an eigenfunction of the
  Laplacian with eigenvalue `2`;
* the gradient `∇x_w` is a conformal vector field, `L_{∇x_w} g₀ = -2 x_w g₀`
  (`gradG_coord_conformal`).

The Levi-Civita connection of the round metric is the projection of the ambient derivative
(library `projConn_eq_metricCov`), and the ambient derivative of `y ↦ w - ⟪w, y⟫ y` is
`u ↦ -⟪w, u⟫ y - ⟪w, y⟫ u`; its tangential part is `-x_w u`. These facts are used in the proof of
Lemma 2.10 of [Brendle, arXiv 1202.1264](https://arxiv.org/abs/1202.1264): the first
eigenfunctions of a round level are the coordinate functions, and their gradients are the
conformal fields of the Kazdan–Warner identity.
-/

noncomputable section
open Bundle Manifold Set Metric
open scoped Manifold ContDiff InnerProductSpace RealInnerProductSpace
set_option maxHeartbeats 1600000

namespace BryantVerification.RoundSphere
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.PDE.DeTurck DifferentialGeometry.PDE.RicciFlow.Pullback
open BryantVerification.SphereKilling

/-- The ambient space of the round two-sphere. -/
abbrev E3 : Type := EuclideanSpace ℝ (Fin (2 + 1))

/-- The round unit two-sphere. -/
abbrev S2 : Type := sphere (0 : E3) 1

instance factFinrankE3 : Fact (Module.finrank ℝ E3 = 2 + 1) := ⟨by simp⟩

local notation "g₀" => roundMetric (E := E3) (n := 2)
local notation "x[" w "]" => innerCoordFun (E := E3) (n := 2) w

/-- Tangent vectors are orthogonal to the point. -/
theorem inner_point_dIncl (x : S2) (u : TangentSpace (𝓡 2) x) :
    ⟪(x : E3), dIncl (n := 2) x u⟫ = 0 := by
  have hm : dIncl (n := 2) x u ∈ (ℝ ∙ (x : E3))ᗮ := by
    rw [← range_mvfderiv_subtypeVal (n := 2) x]
    exact ⟨_, rfl⟩
  exact Submodule.mem_orthogonal_singleton_iff_inner_right.mp hm

/-- The point has norm one. -/
theorem inner_point_self (x : S2) : ⟪(x : E3), (x : E3)⟫ = 1 := by
  rw [real_inner_self_eq_norm_sq, mem_sphere_zero_iff_norm.mp x.2]
  norm_num

/-- A tangent vector is determined by its inner products with the tangent vectors. -/
theorem dIncl_eq_of_inner {x : S2} {Y : TangentSpace (𝓡 2) x} {u : E3}
    (hu : ⟪(x : E3), u⟫ = 0)
    (h : ∀ v : TangentSpace (𝓡 2) x,
      ⟪dIncl (n := 2) x Y, dIncl (n := 2) x v⟫ = ⟪u, dIncl (n := 2) x v⟫) :
    dIncl (n := 2) x Y = u := by
  have hmem1 : dIncl (n := 2) x Y ∈ (ℝ ∙ (x : E3))ᗮ := by
    rw [← range_mvfderiv_subtypeVal (n := 2) x]
    exact ⟨_, rfl⟩
  have hmem2 : u ∈ (ℝ ∙ (x : E3))ᗮ :=
    Submodule.mem_orthogonal_singleton_iff_inner_right.mpr hu
  set w := dIncl (n := 2) x Y - u with hwdef
  have hw : w ∈ (ℝ ∙ (x : E3))ᗮ := Submodule.sub_mem _ hmem1 hmem2
  set v := (dInclEquiv (n := 2) x).symm ⟨w, hw⟩ with hvdef
  have hv : dIncl (n := 2) x v = w := by
    rw [← dInclEquiv_coe (n := 2) x, hvdef, ContinuousLinearEquiv.apply_symm_apply]
  have h1 := h v
  rw [hv] at h1
  have h3 : ⟪w, w⟫ = 0 := by
    rw [hwdef, inner_sub_left, ← hwdef]
    linarith
  exact sub_eq_zero.mp (inner_self_eq_zero.mp h3)

/-- `g₀(∇x_w, v) = ⟪w, v⟫`. -/
theorem inner_gradFun_coord (w : E3) (x : S2) (v : TangentSpace (𝓡 2) x) :
    (g₀).inner x (gradFun g₀ x[w] x) v = ⟪w, dIncl (n := 2) x v⟫ := by
  rw [inner_gradFun, mfderiv_innerCoordFun]

/-- **The gradient of a coordinate function**: its ambient value is `w - ⟪w, x⟫ x`. -/
theorem dIncl_gradFun_coord (w : E3) (x : S2) :
    dIncl (n := 2) x (gradFun g₀ x[w] x) = w - ⟪w, (x : E3)⟫ • (x : E3) := by
  apply dIncl_eq_of_inner
  · have hc := real_inner_comm w (x : E3)
    rw [inner_sub_right, real_inner_smul_right, inner_point_self, hc]
    ring
  · intro v
    rw [← roundMetric_inner, inner_gradFun_coord, inner_sub_left, real_inner_smul_left,
      inner_point_dIncl, mul_zero, sub_zero]

/-- The ambient derivative of the gradient of a coordinate function:
`D_v ∇x_w = -⟪w, v⟫ x - ⟪w, x⟫ v`. -/
theorem ambDeriv_gradFun_coord (w : E3) (x : S2) (v : TangentSpace (𝓡 2) x) :
    ambDeriv (n := 2) (gradFun g₀ x[w]) x v =
      -(⟪w, (x : E3)⟫ • dIncl (n := 2) x v + ⟪w, dIncl (n := 2) x v⟫ • (x : E3)) := by
  let F : E3 → E3 := fun z => w - ⟪w, z⟫ • z
  have hfun : dInclField (n := 2) (gradFun g₀ x[w]) = F ∘ ((↑) : S2 → E3) :=
    funext fun y => dIncl_gradFun_coord w y
  have h1 : HasFDerivAt (fun z : E3 => ⟪w, z⟫) (innerSL ℝ w) (x : E3) :=
    (innerSL ℝ w).hasFDerivAt
  have hF : HasFDerivAt F
      (0 - (⟪w, (x : E3)⟫ • ContinuousLinearMap.id ℝ E3 + (innerSL ℝ w).smulRight (x : E3)))
      (x : E3) :=
    (hasFDerivAt_const w (x : E3)).sub (h1.smul (hasFDerivAt_id (x : E3)))
  have hιC : ContMDiffAt (𝓡 2) 𝓘(ℝ, E3) ∞ ((↑) : S2 → E3) x :=
    contMDiff_coe_sphere.contMDiffAt
  have hι : HasMFDerivAt (𝓡 2) 𝓘(ℝ, E3) ((↑) : S2 → E3) x (dIncl (n := 2) x) :=
    (hιC.mdifferentiableAt (by simp)).hasMFDerivAt
  have hcomp := (hF.hasMFDerivAt.comp x hι).mfderiv
  rw [ambDeriv_apply, hfun]
  change mfderiv (𝓡 2) 𝓘(ℝ, E3) (F ∘ ((↑) : S2 → E3)) x v = _
  rw [hcomp]
  change (0 - (⟪w, (x : E3)⟫ • ContinuousLinearMap.id ℝ E3 + (innerSL ℝ w).smulRight (x : E3)))
      (dIncl (n := 2) x v) = _
  simp

/-- `g₀(∇_v ∇x_w, u) = -x_w g₀(v, u)` for the projected connection. -/
theorem inner_cov_gradFun_coord (w : E3) (x : S2) (v u : TangentSpace (𝓡 2) x) :
    (g₀).inner x (projConn (n := 2) (gradFun g₀ x[w]) x v) u =
      -(⟪w, (x : E3)⟫ * (g₀).inner x v u) := by
  have hu : dIncl (n := 2) x u ∈ (ℝ ∙ (x : E3))ᗮ := by
    rw [← range_mvfderiv_subtypeVal (n := 2) x]
    exact ⟨_, rfl⟩
  simp only [roundMetric_inner]
  rw [dIncl_projConn, inner_projection_of_mem _ _ _ hu, ambDeriv_gradFun_coord, inner_neg_left,
    inner_add_left, real_inner_smul_left, real_inner_smul_left, inner_point_dIncl]
  ring

/-- The gradient of a coordinate function is a smooth section. -/
theorem gradFun_coord_mdifferentiableAt (w : E3) (x : S2) :
    MDifferentiableAt (𝓡 2) (𝓡 2).tangent
      (fun y => (TotalSpace.mk' (EuclideanSpace ℝ (Fin 2)) y (gradFun g₀ x[w] y))) x :=
  ((Connection.gradFun_contMDiff_total_section g₀ (x[w]).contMDiff) x).mdifferentiableAt
    (by simp)

/-- The Levi-Civita derivative of the gradient of a coordinate function is the projected
derivative. -/
theorem cov_gradFun_coord (w : E3) (x : S2) (v : TangentSpace (𝓡 2) x) :
    (LeviCivita g₀) (fun y => gradFun g₀ x[w] y) x v =
      projConn (n := 2) (gradFun g₀ x[w]) x v :=
  (projConn_eq_metricCov (gradFun_coord_mdifferentiableAt w x) v).symm

/-- **The Hessian of a coordinate function**: `Hess x_w = -x_w g₀`. -/
theorem hessFun_coord (w : E3) (x : S2) (v u : TangentSpace (𝓡 2) x) :
    hessFun g₀ x[w] x v u = -(⟪w, (x : E3)⟫ * (g₀).inner x v u) := by
  rw [hessFun_eq_cov_grad g₀ (x[w]).contMDiff x v u]
  change (g₀).inner x ((LeviCivita g₀) (fun b => gradFun g₀ x[w] b) x v) u = _
  rw [cov_gradFun_coord, inner_cov_gradFun_coord]

/-- **The Laplacian of a coordinate function**: `Δx_w = -2 x_w`. -/
theorem laplacian_coord (w : E3) (x : S2) :
    ΔG g₀ x[w] x = -(2 * ⟪w, (x : E3)⟫) := by
  rw [show ΔG g₀ x[w] x = laplacian (LeviCivita g₀) g₀ x[w] x from
    (laplacian_levi_eq g₀ (x[w]).contMDiff x).symm]
  obtain ⟨B, hB⟩ := Tensor0SBundle.exists_orthonormal_basis (I := 𝓡 2) g₀ x
  rw [laplacian_eq_sum_hessFun g₀ _ (x[w]).contMDiff x B hB]
  have hcard : (Module.finrank ℝ (TangentSpace (𝓡 2) x) : ℝ) = 2 := by
    change ((Module.finrank ℝ (EuclideanSpace ℝ (Fin 2)) : ℕ) : ℝ) = 2
    rw [finrank_euclideanSpace_fin]
    norm_num
  simp only [hessFun_coord, hB, if_true, mul_one, Finset.sum_const, Finset.card_univ,
    Fintype.card_fin, nsmul_eq_mul]
  rw [hcard]
  ring

/-- **The gradient of a coordinate function is conformal**: `L_{∇x_w} g₀ = -2 x_w g₀`. -/
theorem gradG_coord_conformal (w : E3) :
    IsConformalVectorField g₀ (gradG g₀ x[w]) := by
  refine ⟨fun y => -(2 * ⟪w, (y : E3)⟫), fun x v u => ?_⟩
  change (g₀).inner x ((LeviCivita g₀) (fun y => gradFun g₀ x[w] y) x v) u +
      (g₀).inner x v ((LeviCivita g₀) (fun y => gradFun g₀ x[w] y) x u) = _
  rw [cov_gradFun_coord, cov_gradFun_coord, inner_cov_gradFun_coord,
    (roundMetric (E := E3) (n := 2)).symm x v (projConn (n := 2) (gradFun g₀ x[w]) x u),
    inner_cov_gradFun_coord, (roundMetric (E := E3) (n := 2)).symm x u v]
  ring

end BryantVerification.RoundSphere
