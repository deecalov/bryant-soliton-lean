import BryantSymmetry.NeckLevelSection
import BryantSymmetry.RestrictionHessian
import BryantSymmetry.CylinderScalarLaplacian
import BryantSymmetry.RoundSphereCoordinates
import DifferentialGeometry.Geometry.Operator.JetComparison
import DifferentialGeometry.Geometry.Metric.Coordinates.InnerExpansion
import DifferentialGeometry.Geometry.Operator.HessianAlgebra
import DifferentialGeometry.Geometry.Operator.Restriction

/-!
# The Hessians of the coordinate functions on a level in a neck

Setting: a neck `W` with normalised metric `ĝ`, `ε`-close in `C^{⌈1/ε⌉}` to the unit cylinder
`ḡ = g_{S²} + dz²` on the core, and a function `F` whose normalised gradient `Z = ∇^ĝ P`
(`P` the normalised potential) is `δ`-close to `σ ∂_z` on the core, `e = √δ + 2ε ≤ 1/2`.
Let `s : S² → buffer` be a smooth section of the projection to the sphere (`pr_{S²} ∘ s = id`)
with values in the core and in the level `{P = 0}`, and let `γ` be a metric on `S²` with
`s^* ĝ = λ γ`.

* `bufferCoord ε w = x_w ∘ pr_{S²}`; on the cylinder its Hessian is `-x_w g_{S²}`
  (`hessFun_bufferCoord_cylinder`), its differential is bounded by the cylinder norm
  (`abs_mfderiv_bufferCoord_le`) and so is its gradient (`bufferCoord_grad_le`); its Hessians for
  `ĝ` and for `ḡ` differ by at most `12 ε |v|²_ḡ` (`neck_hessian_bufferCoord_le`, library
  `abs_hessFun_sub_le_of_small_metric_derivatives`).
* `gradFun_neckNormalizedPotential`: `∇^ĝ P = Z`.
* **`neck_section_hessian`**: if `|Hess^ĝ P (v, v)| ≤ K ĝ(v, v)` on the core, then for every unit
  vector `w` and every tangent vector `V` of the sphere,
  `|Hess^γ x_w (V, V) + x_w λ γ(V, V)| ≤ (40 + 8K) e λ γ(V, V)`.
  Proof: the Gauss formula for the Hessian of the restriction to the level of `P` (Part 45),
  `Hess^γ x_w = Hess^ĝ ψ - Hess^ĝ P · ĝ(∇ψ, ∇P) / |∇P|²` with `ψ = bufferCoord`; the first term is
  `-x_w |V|²` up to `12 ε |ds V|²_ḡ`; `ĝ(∇ψ, ∇P) = dψ(Z - σ ∂_z)` is at most `√δ`; `|∇P|² ≥ 1/5`;
  `|ds V|²` is compared with `|V|²` by Part 98.
-/

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology InnerProductSpace RealInnerProductSpace
namespace BryantVerification.NeckLevel
open DifferentialGeometry DifferentialGeometry.Geometry
open DifferentialGeometry.Geometry.Operator DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Metric
open DifferentialGeometry.Geometry.Riemannian
open DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.CylinderGradient BryantVerification.LevelTransfer
open BryantVerification.RoundSphere BryantVerification.CylinderVector
open BryantVerification.LevelGeometry
set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

local notation "g₀" => roundMetric (E := E3) (n := 2)
local notation "g₃" => roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2)
local notation "x[" w "]" => innerCoordFun (E := E3) (n := 2) w
local notation "Gcyl[" ε "]" => unitCylinderMetric.restrictOpen (spatialNeckBuffer ε)

private local instance : NeZero (Module.finrank ℝ (EuclideanSpace ℝ (Fin 2) × ℝ)) :=
  ⟨by simp [Module.finrank_prod]⟩
private local instance : NeZero (Module.finrank ℝ (EuclideanSpace ℝ (Fin 2))) := ⟨by simp⟩

/-- The gradient of a coordinate function of a unit vector has length at most one. -/
theorem gradCoord_inner_le (w : E3) (hw : ‖w‖ = 1) (x : S2) :
    (g₀).inner x (gradFun g₀ x[w] x) (gradFun g₀ x[w] x) ≤ 1 := by
  rw [inner_gradFun_coord, dIncl_gradFun_coord, inner_sub_right, real_inner_smul_right,
    real_inner_self_eq_norm_sq, hw]
  have hc := real_inner_comm w (x : E3)
  nlinarith [sq_nonneg ⟪w, (x : E3)⟫]

/-- The coordinate function `x_w ∘ pr_{S²}` on the buffer of a neck. -/
def bufferCoord (ε : ℝ) (w : E3) : spatialNeckBuffer ε → ℝ := fun x => x[w] x.val.1

theorem bufferCoord_contMDiff (ε : ℝ) (w : E3) :
    ContMDiff SpatialNeckCylinderModel 𝓘(ℝ, ℝ) ∞ (bufferCoord ε w) :=
  (x[w]).contMDiff.comp (contMDiff_fst.comp contMDiff_subtype_val)

/-- The differential of `x_w ∘ pr_{S²}`. -/
theorem mfderiv_bufferCoord (ε : ℝ) (w : E3) (x : spatialNeckBuffer ε)
    (u : TangentSpace SpatialNeckCylinderModel x) :
    mvfderiv SpatialNeckCylinderModel (bufferCoord ε w) x u =
      (g₃).inner x.val.1 (gradFun g₃ x[w] x.val.1) u.1 := by
  have hfst : ContMDiff SpatialNeckCylinderModel (𝓡 2) ∞
      (fun x : spatialNeckBuffer ε => x.val.1) :=
    contMDiff_fst.comp contMDiff_subtype_val
  have hc := mfderiv_comp x (((x[w]).contMDiff x.val.1).mdifferentiableAt (by simp))
    ((hfst x).mdifferentiableAt (by simp))
  change mfderiv SpatialNeckCylinderModel 𝓘(ℝ, ℝ)
    (⇑x[w] ∘ fun x : spatialNeckBuffer ε => x.val.1) x u = _
  rw [hc, inner_gradFun]
  exact congrArg (mfderiv (𝓡 2) 𝓘(ℝ, ℝ) (⇑x[w]) x.val.1) (mfderiv_buffer_fst x u)

/-- The differential of `x_w ∘ pr_{S²}` is bounded by the cylinder norm. -/
theorem abs_mfderiv_bufferCoord_le (ε : ℝ) (w : E3) (hw : ‖w‖ = 1) (x : spatialNeckBuffer ε)
    (u : TangentSpace SpatialNeckCylinderModel x) :
    |mvfderiv SpatialNeckCylinderModel (bufferCoord ε w) x u| ≤
      Real.sqrt ((Gcyl[ε]).inner x u u) := by
  rw [mfderiv_bufferCoord]
  have hcs := abs_inner_le_sqrt_mul_sqrt (g₃) x.val.1 (gradFun g₃ x[w] x.val.1) u.1
  have hg : (g₃).inner x.val.1 (gradFun g₃ x[w] x.val.1) (gradFun g₃ x[w] x.val.1) ≤ 1 :=
    gradCoord_inner_le w hw x.val.1
  have h1 : Real.sqrt ((g₃).inner x.val.1 (gradFun g₃ x[w] x.val.1)
      (gradFun g₃ x[w] x.val.1)) ≤ 1 := Real.sqrt_le_one.mpr hg
  have h2 : Real.sqrt ((g₃).inner x.val.1 u.1 u.1) ≤ Real.sqrt ((Gcyl[ε]).inner x u u) := by
    apply Real.sqrt_le_sqrt
    rw [restrictedUnitCylinder_inner_self]
    nlinarith [sq_nonneg u.2]
  calc _ ≤ _ := hcs
    _ ≤ 1 * Real.sqrt ((Gcyl[ε]).inner x u u) :=
        mul_le_mul h1 h2 (Real.sqrt_nonneg _) zero_le_one
    _ = _ := one_mul _

/-- The cylinder gradient of `x_w ∘ pr_{S²}` has length at most one. -/
theorem bufferCoord_grad_le (ε : ℝ) (w : E3) (hw : ‖w‖ = 1) (x : spatialNeckBuffer ε) :
    (Gcyl[ε]).inner x (gradFun (Gcyl[ε]) (bufferCoord ε w) x)
      (gradFun (Gcyl[ε]) (bufferCoord ε w) x) ≤ 1 := by
  have hb := abs_mfderiv_bufferCoord_le ε w hw x (gradFun (Gcyl[ε]) (bufferCoord ε w) x)
  have hi := inner_gradFun (Gcyl[ε]) (bufferCoord ε w) x (gradFun (Gcyl[ε]) (bufferCoord ε w) x)
  have ht0 := metric_inner_self_nonneg (Gcyl[ε]) x (gradFun (Gcyl[ε]) (bufferCoord ε w) x)
  have h1 : (Gcyl[ε]).inner x (gradFun (Gcyl[ε]) (bufferCoord ε w) x)
      (gradFun (Gcyl[ε]) (bufferCoord ε w) x) ≤ Real.sqrt ((Gcyl[ε]).inner x
        (gradFun (Gcyl[ε]) (bufferCoord ε w) x) (gradFun (Gcyl[ε]) (bufferCoord ε w) x)) := by
    calc _ = mvfderiv SpatialNeckCylinderModel (bufferCoord ε w) x
          (gradFun (Gcyl[ε]) (bufferCoord ε w) x) := hi
      _ ≤ |mvfderiv SpatialNeckCylinderModel (bufferCoord ε w) x
          (gradFun (Gcyl[ε]) (bufferCoord ε w) x)| := le_abs_self _
      _ ≤ _ := hb
  have hs := Real.sq_sqrt ht0
  nlinarith [Real.sqrt_nonneg ((Gcyl[ε]).inner x (gradFun (Gcyl[ε]) (bufferCoord ε w) x)
      (gradFun (Gcyl[ε]) (bufferCoord ε w) x)),
    mul_self_nonneg (Real.sqrt ((Gcyl[ε]).inner x (gradFun (Gcyl[ε]) (bufferCoord ε w) x)
      (gradFun (Gcyl[ε]) (bufferCoord ε w) x)) - 1)]

/-- **The cylinder Hessian of `x_w ∘ pr_{S²}`**: `Hess^ḡ (x_w ∘ pr) (v, v') = -x_w g_{S²}(v, v')`. -/
theorem hessFun_bufferCoord_cylinder (ε : ℝ) (w : E3) (x : spatialNeckBuffer ε)
    (v v' : TangentSpace SpatialNeckCylinderModel x) :
    hessFun (Gcyl[ε]) (bufferCoord ε w) x v v' =
      -(⟪w, (x.val.1 : E3)⟫ * (g₃).inner x.val.1 v.1 v'.1) := by
  have hsm : ContMDiff SpatialNeckCylinderModel 𝓘(ℝ) ∞
      (fun y : SpatialNeckCylinder => x[w] y.1) :=
    (x[w]).contMDiff.comp contMDiff_fst
  have h1 := hessFun_restrictOpen_of_contMDiff unitCylinderMetric (spatialNeckBuffer ε)
    (fun y : SpatialNeckCylinder => x[w] y.1) hsm x v v'
  rw [mfderiv_subtype_val_apply, mfderiv_subtype_val_apply] at h1
  calc hessFun (Gcyl[ε]) (bufferCoord ε w) x v v'
      = hessFun unitCylinderMetric (fun y : SpatialNeckCylinder => x[w] y.1)
          (x : SpatialNeckCylinder) v v' := h1
    _ = _ := by
      rw [unitCylinderMetric_eq_cylinderMetric]
      exact (cylinder_scalar_hessian (g₃) x[w] (x : SpatialNeckCylinder) v v').trans
        (hessFun_coord w x.val.1 v.1 v'.1)

variable {E H N : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  [FiniteDimensional ℝ E] [CompleteSpace E] [TopologicalSpace H]
  {I : ModelWithCorners ℝ E H} [I.Boundaryless]
  [TopologicalSpace N] [ChartedSpace H N] [IsManifold I ∞ N]
  [T2Space N] [SigmaCompactSpace N]
  {g : SmoothRiemannianMetric I N} {mark : SpatialNeckSphere} {p : N} {ε : ℝ}

omit [I.Boundaryless] in
/-- **Hessians for the neck metric and for the cylinder**: on the core,
`|Hess^ĝ ψ (v, v) - Hess^ḡ ψ (v, v)| ≤ 12 ε |v|²_ḡ` for `ψ = x_w ∘ pr_{S²}`. -/
theorem neck_hessian_bufferCoord_le (W : SpatialNeckWitness g mark p ε) (hε1 : ε ≤ 1 / 2)
    (w : E3) (hw : ‖w‖ = 1) (x : spatialNeckBuffer ε) (hx : x ∈ spatialNeckClosedCore ε)
    (v : TangentSpace SpatialNeckCylinderModel x) :
    |hessFun W.normalizedMetric (bufferCoord ε w) x v v -
        hessFun (Gcyl[ε]) (bufferCoord ε w) x v v| ≤ 12 * ε * (Gcyl[ε]).inner x v v := by
  have hceil : 1 ≤ Nat.ceil ε⁻¹ := by
    have hi : (1 : ℝ) ≤ ε⁻¹ := by
      rw [inv_eq_one_div, le_div_iff₀ W.epsilon_pos]
      linarith
    exact_mod_cast hi.trans (Nat.le_ceil ε⁻¹)
  have h := abs_hessFun_sub_le_of_small_metric_derivatives (Gcyl[ε]) W.normalizedMetric
    (bufferCoord ε w) (bufferCoord_contMDiff ε w) x ε hε1
    (fun k hk => (W.metricDerivNorm_lt k (hk.trans hceil) x hx).le) v v
  have hg := bufferCoord_grad_le ε w hw x
  have hv0 := metric_inner_self_nonneg (Gcyl[ε]) x v
  have hsq : Real.sqrt ((Gcyl[ε]).inner x v v) * Real.sqrt ((Gcyl[ε]).inner x v v) =
      (Gcyl[ε]).inner x v v := Real.mul_self_sqrt hv0
  have hs1 : Real.sqrt ((Gcyl[ε]).inner x (gradFun (Gcyl[ε]) (bufferCoord ε w) x)
      (gradFun (Gcyl[ε]) (bufferCoord ε w) x)) ≤ 1 := Real.sqrt_le_one.mpr hg
  have hs0 := Real.sqrt_nonneg ((Gcyl[ε]).inner x (gradFun (Gcyl[ε]) (bufferCoord ε w) x)
      (gradFun (Gcyl[ε]) (bufferCoord ε w) x))
  have hε0 := W.epsilon_pos
  calc _ ≤ _ := h
    _ = 12 * ε * Real.sqrt ((Gcyl[ε]).inner x (gradFun (Gcyl[ε]) (bufferCoord ε w) x)
          (gradFun (Gcyl[ε]) (bufferCoord ε w) x)) *
          (Real.sqrt ((Gcyl[ε]).inner x v v) * Real.sqrt ((Gcyl[ε]).inner x v v)) := by ring
    _ ≤ 12 * ε * 1 * (Gcyl[ε]).inner x v v := by
        rw [hsq]
        exact mul_le_mul_of_nonneg_right
          (mul_le_mul_of_nonneg_left hs1 (by positivity)) hv0
    _ = _ := by ring

omit [I.Boundaryless] in
/-- The gradient of the normalised potential in the normalised metric is `Z`. -/
theorem gradFun_neckNormalizedPotential (W : SpatialNeckWitness g mark p ε)
    (F : N → ℝ) (hF : ContMDiff I 𝓘(ℝ, ℝ) ∞ F) (C : ℝ) (x : spatialNeckBuffer ε) :
    gradFun W.normalizedMetric (neckNormalizedPotential W F hF C) x =
      neckPotentialGradient W F C x := by
  by_contra hne
  have hpos := W.normalizedMetric.pos x
    (gradFun W.normalizedMetric (neckNormalizedPotential W F hF C) x -
      neckPotentialGradient W F C x) (sub_ne_zero.mpr hne)
  have h1 : W.normalizedMetric.inner x
      (gradFun W.normalizedMetric (neckNormalizedPotential W F hF C) x -
        neckPotentialGradient W F C x)
      (gradFun W.normalizedMetric (neckNormalizedPotential W F hF C) x -
        neckPotentialGradient W F C x) =
      W.normalizedMetric.inner x
          (gradFun W.normalizedMetric (neckNormalizedPotential W F hF C) x)
          (gradFun W.normalizedMetric (neckNormalizedPotential W F hF C) x -
            neckPotentialGradient W F C x) -
        W.normalizedMetric.inner x (neckPotentialGradient W F C x)
          (gradFun W.normalizedMetric (neckNormalizedPotential W F hF C) x -
            neckPotentialGradient W F C x) := by
    simp only [map_sub, sub_apply]
    ring
  have h2 : W.normalizedMetric.inner x
      (gradFun W.normalizedMetric (neckNormalizedPotential W F hF C) x)
      (gradFun W.normalizedMetric (neckNormalizedPotential W F hF C) x -
        neckPotentialGradient W F C x) =
      W.normalizedMetric.inner x (neckPotentialGradient W F C x)
        (gradFun W.normalizedMetric (neckNormalizedPotential W F hF C) x -
          neckPotentialGradient W F C x) := by
    rw [inner_gradFun]
    exact neckNormalizedPotential_differential W F hF C x _
  rw [h1, h2, sub_self] at hpos
  exact lt_irrefl 0 hpos

omit [FiniteDimensional ℝ E] [CompleteSpace E] [I.Boundaryless] [T2Space N]
  [SigmaCompactSpace N] in
/-- The spherical part of the differential of a section of the buffer is the identity. -/
theorem section_mfderiv_fst {s : SpatialNeckSphere → spatialNeckBuffer ε}
    (hs : ContMDiff (𝓡 2) SpatialNeckCylinderModel ∞ s) (hπ : ∀ z, (s z).val.1 = z)
    (y : SpatialNeckSphere) (V : TangentSpace (𝓡 2) y) :
    (mfderiv (𝓡 2) SpatialNeckCylinderModel s y V).1 = V := by
  have hfst : ContMDiff SpatialNeckCylinderModel (𝓡 2) ∞
      (fun x : spatialNeckBuffer ε => x.val.1) :=
    contMDiff_fst.comp contMDiff_subtype_val
  have hcomp : (fun x : spatialNeckBuffer ε => x.val.1) ∘ s = id := funext hπ
  have hc := mfderiv_comp y ((hfst _).mdifferentiableAt (by simp))
    ((hs y).mdifferentiableAt (by simp))
  rw [hcomp, mfderiv_id] at hc
  have h := congrArg (fun L => L V) hc
  change V = mfderiv SpatialNeckCylinderModel (𝓡 2) (fun x : spatialNeckBuffer ε => x.val.1)
    (s y) (mfderiv (𝓡 2) SpatialNeckCylinderModel s y V) at h
  rw [mfderiv_buffer_fst] at h
  exact h.symm

omit [FiniteDimensional ℝ E] [CompleteSpace E] [I.Boundaryless] [T2Space N]
  [SigmaCompactSpace N] in
/-- The differential of a section with values in a level of `f` is tangent to the level. -/
theorem section_mfderiv_tangent (f : spatialNeckBuffer ε → ℝ)
    (hf : ContMDiff SpatialNeckCylinderModel 𝓘(ℝ, ℝ) ∞ f)
    {s : SpatialNeckSphere → spatialNeckBuffer ε}
    (hs : ContMDiff (𝓡 2) SpatialNeckCylinderModel ∞ s) (hlevel : ∀ z, f (s z) = 0)
    (y : SpatialNeckSphere) (V : TangentSpace (𝓡 2) y) :
    mfderiv SpatialNeckCylinderModel 𝓘(ℝ, ℝ) f (s y)
      (mfderiv (𝓡 2) SpatialNeckCylinderModel s y V) = 0 := by
  have hc := mfderiv_comp y ((hf (s y)).mdifferentiableAt (by simp))
    ((hs y).mdifferentiableAt (by simp))
  have h0 : mfderiv (𝓡 2) 𝓘(ℝ, ℝ) (f ∘ s) y = 0 := by
    have hfun : f ∘ s = fun _ => (0 : ℝ) := funext hlevel
    rw [hfun, mfderiv_const]
  rw [h0] at hc
  have h := congrArg (fun L => L V) hc
  change (0 : ℝ) = mfderiv SpatialNeckCylinderModel 𝓘(ℝ, ℝ) f (s y)
    (mfderiv (𝓡 2) SpatialNeckCylinderModel s y V) at h
  exact h.symm

/-- The real algebra of the Hessian estimate. -/
theorem neck_hessian_algebra {h A Hc HP Q R0 c gh g0 v2 e ε δs K : ℝ}
    (hG : h = A - HP * Q / R0) (hHc : Hc = -(c * g0))
    (hA : |A - Hc| ≤ 12 * ε * (g0 + v2))
    (hv2 : (1 - e ^ 2) * v2 ≤ e ^ 2 * g0)
    (hlow : (1 - ε) * g0 ≤ gh) (hup : (1 - e ^ 2) * gh ≤ (1 + ε) * g0)
    (hHP : |HP| ≤ K * gh) (hQ : |Q| ≤ δs) (hR0 : 1 / 5 ≤ R0) (hc : |c| ≤ 1)
    (he : e ≤ 1 / 2) (hε0 : 0 ≤ ε) (hεe : 2 * ε ≤ e) (hδs : δs ≤ e) (hK : 0 ≤ K)
    (hg0 : 0 ≤ g0) (hv20 : 0 ≤ v2) :
    |h + c * gh| ≤ (40 + 8 * K) * e * gh := by
  have he0 : 0 ≤ e := by linarith
  have hε1 : ε ≤ 1 / 4 := by linarith
  have hgh : 0 ≤ gh := by nlinarith
  have hg0gh : g0 ≤ 2 * gh := by nlinarith
  have he2 : e ^ 2 ≤ e / 2 := by nlinarith
  have hv2' : v2 ≤ e * g0 := by
    nlinarith [mul_nonneg (by nlinarith : (0 : ℝ) ≤ 1 / 4 - e ^ 2) hv20,
      mul_nonneg (by linarith : (0 : ℝ) ≤ e / 2 - e ^ 2) hg0]
  have hsum : g0 + v2 ≤ 3 * gh := by
    nlinarith [mul_nonneg (by linarith : (0 : ℝ) ≤ 1 / 2 - e) hg0]
  have hAb : |A - Hc| ≤ 18 * e * gh := by
    refine hA.trans ?_
    have h1 : 12 * ε * (g0 + v2) ≤ 12 * ε * (3 * gh) :=
      mul_le_mul_of_nonneg_left hsum (by linarith)
    have h2 : 12 * ε * (3 * gh) ≤ 18 * e * gh := by nlinarith
    linarith
  have hεg0 : ε * g0 ≤ e * gh := by nlinarith [mul_le_mul_of_nonneg_right hεe hg0]
  have hdiff : |gh - g0| ≤ 3 * e * gh := by
    rw [abs_le]
    constructor
    · nlinarith
    · nlinarith [mul_le_mul_of_nonneg_right he2 hgh]
  have hcd : |c * (gh - g0)| ≤ 3 * e * gh := by
    rw [abs_mul]
    have h0 := abs_nonneg (gh - g0)
    calc |c| * |gh - g0| ≤ 1 * |gh - g0| := mul_le_mul_of_nonneg_right hc h0
      _ ≤ 3 * e * gh := by linarith
  have hQR : |HP * Q / R0| ≤ 5 * K * e * gh := by
    have hR0pos : 0 < R0 := by linarith
    rw [abs_div, abs_mul, abs_of_pos hR0pos, div_le_iff₀ hR0pos]
    have hQ0 : 0 ≤ |Q| := abs_nonneg Q
    have h1 : |HP| * |Q| ≤ (K * gh) * e :=
      mul_le_mul hHP (hQ.trans hδs) hQ0 (by positivity)
    have h2 : 0 ≤ K * gh * e := by positivity
    nlinarith
  have hsplit : h + c * gh = (A - Hc) + c * (gh - g0) - HP * Q / R0 := by
    rw [hG, hHc]
    ring
  rw [hsplit]
  have t1 := abs_sub (A - Hc + c * (gh - g0)) (HP * Q / R0)
  have t2 := abs_add_le (A - Hc) (c * (gh - g0))
  have h3 : 0 ≤ K * e * gh := by positivity
  have h4 : 0 ≤ e * gh := by positivity
  nlinarith

omit [I.Boundaryless] in
/-- **The Hessians of the coordinate functions on a section of a neck.** Let `s` be a smooth
section of the buffer over the sphere with values in the core and in the level `{P = 0}`, and
`γ` a metric on the sphere with `s^* ĝ = λ γ`. If `|Hess^ĝ P (v, v)| ≤ K ĝ(v, v)` on the core,
then `|Hess^γ x_w (V, V) + x_w λ γ(V, V)| ≤ (40 + 8K) e λ γ(V, V)` with `e = √δ + 2ε`. -/
theorem neck_section_hessian (W : SpatialNeckWitness g mark p ε) (hε : ε ≤ 1 / 10000)
    (F : N → ℝ) (hF : ContMDiff I 𝓘(ℝ, ℝ) ∞ F) (C : ℝ)
    {δ σ K : ℝ} (hδ0 : 0 ≤ δ) (hσ : σ = 1 ∨ σ = -1) (he : Real.sqrt δ + 2 * ε ≤ 1 / 2)
    (hZ : ∀ x ∈ spatialNeckClosedCore ε,
      (Gcyl[ε]).inner x
        (neckPotentialGradient W F C x - σ • restrictedCylinderAxis (spatialNeckBuffer ε) x)
        (neckPotentialGradient W F C x - σ • restrictedCylinderAxis (spatialNeckBuffer ε) x) ≤ δ)
    (hK0 : 0 ≤ K)
    (hK : ∀ x ∈ spatialNeckClosedCore ε, ∀ v : TangentSpace SpatialNeckCylinderModel x,
      |hessFun W.normalizedMetric (neckNormalizedPotential W F hF C) x v v| ≤
        K * W.normalizedMetric.inner x v v)
    (γ : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere) {lam : ℝ} (hlam : 0 < lam)
    {s : SpatialNeckSphere → spatialNeckBuffer ε}
    (hs : ContMDiff (𝓡 2) SpatialNeckCylinderModel ∞ s)
    (hcore : ∀ z, s z ∈ spatialNeckClosedCore ε) (hπ : ∀ z, (s z).val.1 = z)
    (hlevel : ∀ z, neckNormalizedPotential W F hF C (s z) = 0)
    (hmetric : ∀ (z : SpatialNeckSphere) (a b : TangentSpace (𝓡 2) z),
      W.normalizedMetric.inner (s z) (mfderiv (𝓡 2) SpatialNeckCylinderModel s z a)
        (mfderiv (𝓡 2) SpatialNeckCylinderModel s z b) = lam * γ.inner z a b)
    (w : E3) (hw : ‖w‖ = 1) (y : SpatialNeckSphere) (V : TangentSpace (𝓡 2) y) :
    |hessFun γ x[w] y V V + ⟪w, (y : E3)⟫ * (lam * γ.inner y V V)| ≤
      (40 + 8 * K) * (Real.sqrt δ + 2 * ε) * (lam * γ.inner y V V) := by
  have hε0 := W.epsilon_pos
  have hsδ := Real.sqrt_nonneg δ
  have hδq : Real.sqrt δ ≤ 1 / 2 := by linarith
  have hδ1 : δ ≤ 1 := by nlinarith [Real.sq_sqrt hδ0]
  have he1 : Real.sqrt δ + 2 * ε < 1 := by linarith
  have hx := hcore y
  -- the gradient of the potential and the axis
  have hgradP := gradFun_neckNormalizedPotential W F hF C (s y)
  obtain ⟨Z, hZdef⟩ : ∃ Z : TangentSpace SpatialNeckCylinderModel (s y),
      Z = neckPotentialGradient W F C (s y) := ⟨_, rfl⟩
  obtain ⟨A, hAdef⟩ : ∃ A : TangentSpace SpatialNeckCylinderModel (s y),
      A = restrictedCylinderAxis (spatialNeckBuffer ε) (s y) := ⟨_, rfl⟩
  rw [← hZdef] at hgradP
  have hA1 : A.1 = 0 := by rw [hAdef]; rfl
  have hA2 : A.2 = 1 := by rw [hAdef]; rfl
  have hAA : (Gcyl[ε]).inner (s y) A A = 1 := by
    rw [restrictedUnitCylinder_inner_self, hA1, hA2]
    simp
  have hD := hZ (s y) hx
  rw [← hZdef, ← hAdef] at hD
  obtain ⟨D, hDdef⟩ : ∃ D, D = Z - σ • A := ⟨_, rfl⟩
  rw [← hDdef] at hD
  have hZD : Z = D + σ • A := by rw [hDdef, sub_add_cancel]
  have hσ2 : σ * σ = 1 := by rcases hσ with rfl | rfl <;> norm_num
  have hDD0 := metric_inner_self_nonneg (Gcyl[ε]) (s y) D
  have hcs := abs_inner_le_sqrt_mul_sqrt (Gcyl[ε]) (s y) D A
  rw [hAA, Real.sqrt_one, mul_one] at hcs
  have hsD : Real.sqrt ((Gcyl[ε]).inner (s y) D D) ≤ Real.sqrt δ := Real.sqrt_le_sqrt hD
  have hZZ : (Gcyl[ε]).inner (s y) Z Z = (Gcyl[ε]).inner (s y) D D +
      2 * (σ * (Gcyl[ε]).inner (s y) D A) + σ * σ * (Gcyl[ε]).inner (s y) A A := by
    rw [hZD]
    simp only [map_add, map_smul, add_apply, smul_apply, smul_eq_mul]
    rw [(Gcyl[ε]).symm (s y) A D]
    ring
  have hZlow : 1 / 4 ≤ (Gcyl[ε]).inner (s y) Z Z := by
    have ht := Real.sq_sqrt hDD0
    have hσDA : -Real.sqrt ((Gcyl[ε]).inner (s y) D D) ≤ σ * (Gcyl[ε]).inner (s y) D A := by
      have := abs_le.mp hcs
      rcases hσ with rfl | rfl
      · linarith [this.1]
      · linarith [this.2]
    rw [hZZ, hAA, hσ2]
    nlinarith [Real.sqrt_nonneg ((Gcyl[ε]).inner (s y) D D)]
  -- the metric closeness at `s y`
  have hjet0 : metricDerivNorm 0 W.normalizedMetric (Gcyl[ε]) (Gcyl[ε]) (s y) ≤ ε :=
    (W.metricDerivNorm_lt 0 (Nat.zero_le _) (s y) hx).le
  have hclose (v : TangentSpace SpatialNeckCylinderModel (s y)) :
      |W.normalizedMetric.inner (s y) v v - (Gcyl[ε]).inner (s y) v v| ≤
        ε * (Gcyl[ε]).inner (s y) v v := by
    have hd := metricDifference_abs_le W.normalizedMetric (Gcyl[ε]) (Gcyl[ε]) (s y) v v
    have hv0 := metric_inner_self_nonneg (Gcyl[ε]) (s y) v
    rw [mul_assoc, Real.mul_self_sqrt hv0] at hd
    exact hd.trans (mul_le_mul_of_nonneg_right hjet0 hv0)
  have hZhat : 1 / 5 ≤ W.normalizedMetric.inner (s y) Z Z := by
    have h := abs_le.mp (hclose Z)
    nlinarith [mul_nonneg (by linarith : (0 : ℝ) ≤ 1 - ε)
      (by linarith : (0 : ℝ) ≤ (Gcyl[ε]).inner (s y) Z Z - 1 / 4)]
  have hgrad : gradFun W.normalizedMetric (neckNormalizedPotential W F hF C) (s y) ≠ 0 := by
    rw [hgradP]
    intro h0
    rw [h0] at hZhat
    norm_num at hZhat
  -- the level is the image of the differential of the section
  have hker : ∀ z : TangentSpace SpatialNeckCylinderModel (s y),
      mfderiv SpatialNeckCylinderModel 𝓘(ℝ, ℝ) (neckNormalizedPotential W F hF C) (s y) z = 0 →
        ∃ v : TangentSpace (𝓡 2) y, mfderiv (𝓡 2) SpatialNeckCylinderModel s y v = z := by
    intro z hz
    refine ⟨z.1, ?_⟩
    have h1 := section_mfderiv_fst hs hπ y z.1
    have h2 := section_mfderiv_tangent (neckNormalizedPotential W F hF C)
      (neckNormalizedPotential W F hF C).contMDiff hs hlevel y z.1
    have hd := neck_level_tangent_eq_zero W F hF C hδ1 hσ he1 (s y) hx (hZ _ hx)
      (mfderiv (𝓡 2) SpatialNeckCylinderModel s y z.1 - z)
      (by
        change mfderiv SpatialNeckCylinderModel 𝓘(ℝ, ℝ) (neckNormalizedPotential W F hF C) (s y)
          (mfderiv (𝓡 2) SpatialNeckCylinderModel s y z.1 - z) = 0
        rw [map_sub, h2, hz, sub_zero])
      (by rw [Prod.fst_sub, h1, sub_self])
    exact sub_eq_zero.mp hd
  -- the Gauss formula
  have hmetN : ∀ (z : SpatialNeckSphere) (a b : TangentSpace (𝓡 2) z),
      W.normalizedMetric.inner (s z) (mfderiv (𝓡 2) SpatialNeckCylinderModel s z a)
        (mfderiv (𝓡 2) SpatialNeckCylinderModel s z b) =
      (scaleMetric lam hlam γ).inner z a b := by
    intro z a b
    rw [hmetric, scaleMetric_inner]
  have hG := level_restriction_hessian (scaleMetric lam hlam γ) W.normalizedMetric hs hmetN
    (neckNormalizedPotential W F hF C).contMDiff hlevel y hgrad hker
    (bufferCoord_contMDiff ε w) V V
  have hcomp : bufferCoord ε w ∘ s = (⇑x[w] : SpatialNeckSphere → ℝ) := funext fun z => by
    change x[w] (s z).val.1 = x[w] z
    rw [hπ z]
  rw [hcomp, hessFun_scaleMetric, hgradP] at hG
  -- the tangent vector `u = ds V` of the level
  obtain ⟨u, hudef⟩ : ∃ u, u = mfderiv (𝓡 2) SpatialNeckCylinderModel s y V := ⟨_, rfl⟩
  rw [← hudef] at hG
  have hutan := section_mfderiv_tangent (neckNormalizedPotential W F hF C)
    (neckNormalizedPotential W F hF C).contMDiff hs hlevel y V
  rw [← hudef] at hutan
  have hgh := hmetric y V V
  rw [← hudef] at hgh
  -- the pieces
  have hA := neck_hessian_bufferCoord_le W (by linarith) w hw (s y) hx u
  have hHc := hessFun_bufferCoord_cylinder ε w (s y) u u
  have hv2 := neck_level_vertical_sq W F hF C hδ1 hσ (s y) hx (hZ _ hx) u hutan
  have hb := neck_level_metric_bounds W (by linarith) F hF C hδ1 hσ (s y) hx (hZ _ hx) u hutan
  have hGu := restrictedUnitCylinder_inner_self (s y) u
  rw [hGu] at hA
  have hHP := hK (s y) hx u
  have hQe : W.normalizedMetric.inner (s y) (gradFun W.normalizedMetric (bufferCoord ε w) (s y))
      Z = mvfderiv SpatialNeckCylinderModel (bufferCoord ε w) (s y) D := by
    rw [inner_gradFun, hZD, map_add, map_smul]
    have hA0 : mfderiv SpatialNeckCylinderModel 𝓘(ℝ, ℝ) (bufferCoord ε w) (s y) A = 0 := by
      have h0 := mfderiv_bufferCoord ε w (s y) A
      rw [hA1, map_zero] at h0
      exact h0
    rw [hA0, smul_zero, add_zero]
    rfl
  have hQ : |W.normalizedMetric.inner (s y) (gradFun W.normalizedMetric (bufferCoord ε w) (s y))
      Z| ≤ Real.sqrt δ := by
    rw [hQe]
    exact (abs_mfderiv_bufferCoord_le ε w hw (s y) D).trans hsD
  have hc : |⟪w, ((s y).val.1 : E3)⟫| ≤ 1 := by
    have h1 := abs_real_inner_le_norm w ((s y).val.1 : E3)
    have h2 : ‖((s y).val.1 : E3)‖ = 1 := norm_eq_of_mem_sphere (s y).val.1
    rw [hw, h2, one_mul] at h1
    exact h1
  have halg := neck_hessian_algebra hG hHc hA hv2 hb.1 hb.2 hHP hQ hZhat hc he hε0.le
    (by linarith) (by linarith) hK0 (metric_inner_self_nonneg _ _ _) (sq_nonneg _)
  rw [hgh, hπ y] at halg
  exact halg

end BryantVerification.NeckLevel
