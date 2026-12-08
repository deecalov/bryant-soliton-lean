import BryantSymmetry.EuclideanDriftSystem
import BryantSymmetry.LocalGeometricSmoothness

/-! Smoothness and positivity of the actual coefficients of the drift system in a chart. -/
noncomputable section
set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
open Set Filter Bundle Manifold
open scoped Topology ContDiff Manifold

namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Integral.Measure
open DifferentialGeometry.Tensor.Coordinates
open BryantVerification.UpstreamAdapter BryantVerification.Killing BryantVerification.ParabolicLp
open BryantVerification.CGHCoordinates
local notation "E" => Model 3
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "M3" => Matrix (Fin 3) (Fin 3) ℝ
set_option maxHeartbeats 1600000
set_option synthInstance.maxHeartbeats 200000
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
private local instance : IsBoundedSMul ℝ (E →L[ℝ] E →L[ℝ] E) :=
  NormedSpace.toIsBoundedSMul (𝕜 := ℝ) («E» := E →L[ℝ] E →L[ℝ] E)

theorem driftCoefficients_smoothAt (a : E → M3) (Γ : E → E →L[ℝ] E →L[ℝ] E) (Z : E → E)
    {y : E} (ha : ∀ i j, ContDiffAt ℝ ∞ (fun x => a x i j) y)
    (hΓ : ContDiffAt ℝ ∞ Γ y) (hZ : ContDiffAt ℝ ∞ Z y) :
    (∀ i k l, ContDiffAt ℝ ∞ (fun x => driftFirstCoefficient (a x) (Γ x) (Z x) i (localModelBasis l) k) y) ∧
    ∀ k l, ContDiffAt ℝ ∞ (fun x => driftZeroCoefficient (a x) Γ (Z x) x (localModelBasis l) k) y := by
  have hDG := hΓ.fderiv_right (m := ∞) (by simp)
  have hGa (v w : E) := (hΓ.clm_apply (contDiffAt_const (c := v))).clm_apply (contDiffAt_const (c := w))
  have hGac (v w : E) (k : Fin 3) := contDiffAt_pi.mp (hGa v w) k
  have hDGac (v w u : E) (k : Fin 3) := contDiffAt_pi.mp
    (((hDG.clm_apply (contDiffAt_const (c := v))).clm_apply
      (contDiffAt_const (c := w))).clm_apply (contDiffAt_const (c := u))) k
  have hGGac (v w u : E) (k : Fin 3) := contDiffAt_pi.mp
    ((hΓ.clm_apply (contDiffAt_const (c := v))).clm_apply (hGa w u)) k
  have hGGbc (v w u : E) (k : Fin 3) := contDiffAt_pi.mp
    ((hΓ.clm_apply (hGa v w)).clm_apply (contDiffAt_const (c := u))) k
  have hGZc (u : E) (k : Fin 3) := contDiffAt_pi.mp
    ((hΓ.clm_apply hZ).clm_apply (contDiffAt_const (c := u))) k
  constructor
  · intro i k l
    unfold driftFirstCoefficient canonicalConnectionFirst
    simp only [two_smul, sub_apply, add_apply, smul_apply, sum_apply, Pi.add_apply,
      Pi.sub_apply, Pi.smul_apply, Finset.sum_apply, ContinuousLinearMap.id_apply, smul_eq_mul]
    have hh := ContDiffAt.sum (s := Finset.univ) fun j _ =>
      (ha i j).mul (hGac (localModelBasis j) (localModelBasis l) k)
    exact ((hh.add hh).sub ((ContDiffAt.sum fun r _ => ContDiffAt.sum fun s _ =>
      (ha r s).mul (hGac (localModelBasis r) (localModelBasis s) i)).mul contDiffAt_const)).add
      ((contDiffAt_pi.mp hZ i).mul contDiffAt_const)
  · intro k l
    unfold driftZeroCoefficient canonicalConnectionZero localHessianZeroth
    simp only [add_apply, sub_apply, smul_apply, sum_apply, ContinuousLinearMap.comp_apply,
      Pi.add_apply, Pi.sub_apply, Pi.smul_apply, Finset.sum_apply, smul_eq_mul, add_zero]
    exact (ContDiffAt.sum fun i _ => ContDiffAt.sum fun j _ =>
      (ha i j).mul (((hDGac _ _ _ k).add (hGGac _ _ _ k)).sub (hGGbc _ _ _ k))).add (hGZc _ k)

variable {M : Type*} [TopologicalSpace M] [ChartedSpace E M]
  [IsManifold (model 3) ∞ M] [T2Space M]

omit [T2Space M] in
theorem local_inverseMetric_smoothAt (g : SmoothRiemannianMetric (model 3) M) (α : M)
    {y : E} (hy : y ∈ (extChartAt (model 3) α).target) (i j : Fin 3) :
    ContDiffAt ℝ ∞ (fun x => (localMetricMatrix g α x)⁻¹ i j) y := by
  have hgram : chartGramFamilyJointSmoothOn (fun _ : ℝ => g) α (univ : Set ℝ) := by
    intro a b t₀ y₀ _ht hy₀
    exact (((chartGramOnE_contDiffOn g α a b).mono interior_subset).contDiffAt
      (isOpen_interior.mem_nhds hy₀)).comp (t₀, y₀) contDiffAt_snd
  have hj := inverseMetric_joint_smooth (fun _ : ℝ => g) α hgram (t := 0) (mem_univ 0) hy i j
  exact hj.comp y (contDiffAt_const.prodMk contDiffAt_id)

/-- All actual coefficients are smooth and the principal matrix is positive definite on
the Euclidean preimage of the chart target. -/
theorem driftEuclideanCoefficients_regular (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3,M;ℝ⟯) (α : M) (c : E) :
    let U := (centeredModelCoordinates c) ⁻¹' (extChartAt (model 3) α).target
    (∀ i j, ContDiffOn ℝ ∞ (fun x => driftEuclideanPrincipal g α c x i j) U) ∧
    (∀ x ∈ U, (driftEuclideanPrincipal g α c x).PosDef) ∧
    (∀ k l i, ContDiffOn ℝ ∞ (driftEuclideanFirst g f α c k l i) U) ∧
    ∀ k l, ContDiffOn ℝ ∞ (driftEuclideanZero g f α c k l) U := by
  dsimp only
  have ha (x : E3) (hx : centeredModelCoordinates c x ∈ (extChartAt (model 3) α).target) :=
    local_inverseMetric_smoothAt g α hx
  have hcoeff (x : E3) (hx : centeredModelCoordinates c x ∈ (extChartAt (model 3) α).target) :=
    driftCoefficients_smoothAt (fun y => (localMetricMatrix g α y)⁻¹) (localConnectionForm g α)
      (localVectorCoordinates α (potentialGradientSection g f)) (ha x hx)
      (localConnectionForm_smoothAt g α hx)
      (localVectorCoordinates_smoothAt α (potentialGradientSection g f)
        (potentialGradientSection g f).contMDiff hx)
  refine ⟨fun i j x hx => ((ha x hx i j).comp x
    (centeredModelCoordinates_contDiff c).contDiffAt).contDiffWithinAt,
    fun x hx => (localMetricMatrix_posDef g α hx).inv, ?_, ?_⟩
  · intro k l i x hx
    exact (((hcoeff x hx).1 i k l).comp x
      (centeredModelCoordinates_contDiff c).contDiffAt).contDiffWithinAt
  · intro k l x hx
    exact (((hcoeff x hx).2 k l).comp x
      (centeredModelCoordinates_contDiff c).contDiffAt).contDiffWithinAt

end BryantVerification.VectorTransport
