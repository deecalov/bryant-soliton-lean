import BryantSymmetry.NativeCoefficientGerms
import BryantUpstreamAdapter.Hessian
import BryantUpstreamAdapter.Curvature
import BryantVerification.RadialOrdinarySoliton
import BryantVerification.CoordinateGeodesicCurvatureGerms
import DifferentialGeometry.Geometry.Metric.Construction.SmoothMetricFromCoefficients
import Mathlib.Analysis.Calculus.BumpFunction.FiniteDimension

/-!
# The coordinate soliton equation of the accepted tree from the library soliton

Draft, first block: a metric on the model space that agrees near a point of a chart target
with the metric of the chart.
-/

noncomputable section
open Bundle Manifold Set Filter Matrix
open scoped Manifold Topology ContDiff
set_option backward.isDefEq.respectTransparency false
namespace BryantVerification.ChartBridge
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Tensor.Coordinates
open BryantVerification.UpstreamAdapter BryantVerification.GlobalRadialChart
open BryantVerification.CGHCoordinates
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

/-- The bilinear form of a matrix. -/
def matrixBilin (S : Matrix (Fin 3) (Fin 3) ℝ) : (Fin 3 → ℝ) →L[ℝ] (Fin 3 → ℝ) →L[ℝ] ℝ :=
  ∑ i, ∑ j, S i j • (ContinuousLinearMap.proj i : (Fin 3 → ℝ) →L[ℝ] ℝ).smulRight
    (ContinuousLinearMap.proj j : (Fin 3 → ℝ) →L[ℝ] ℝ)

theorem matrixBilin_apply (S : Matrix (Fin 3) (Fin 3) ℝ) (v w : Fin 3 → ℝ) :
    matrixBilin S v w = tensorEvaluation S v w := by
  simp only [matrixBilin, tensorEvaluation, FunLike.coe_sum, Finset.sum_apply,
    FunLike.coe_smul, Pi.smul_apply, ContinuousLinearMap.smulRight_apply,
    ContinuousLinearMap.proj_apply, smul_eq_mul]
  exact Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => by ring

/-- A product with a function supported in an open set where the other factor is smooth is
smooth. -/
theorem contDiff_mul_of_tsupport {χ u : (Fin 3 → ℝ) → ℝ} {U : Set (Fin 3 → ℝ)}
    (hχ : ContDiff ℝ ∞ χ) (hsupp : tsupport χ ⊆ U) (hu : ∀ y ∈ U, ContDiffAt ℝ ∞ u y) :
    ContDiff ℝ ∞ (fun y => χ y * u y) := by
  rw [contDiff_iff_contDiffAt]
  intro y
  by_cases hy : y ∈ U
  · exact hχ.contDiffAt.mul (hu y hy)
  · have hz : χ =ᶠ[𝓝 y] 0 := notMem_tsupport_iff_eventuallyEq.mp (fun h => hy (hsupp h))
    have hz' : (fun y => χ y * u y) =ᶠ[𝓝 y] fun _ => 0 := by
      filter_upwards [hz] with z hz
      simp [hz]
    exact contDiffAt_const.congr_of_eventuallyEq hz'

theorem tensorEvaluation_symm {S : Matrix (Fin 3) (Fin 3) ℝ} (hS : ∀ i j, S i j = S j i)
    (v w : Fin 3 → ℝ) : tensorEvaluation S v w = tensorEvaluation S w v := by
  simp only [tensorEvaluation]
  rw [Finset.sum_comm]
  exact Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => by rw [hS j i]; ring

theorem tensorEvaluation_eq_dot (S : Matrix (Fin 3) (Fin 3) ℝ) (v w : Fin 3 → ℝ) :
    tensorEvaluation S v w = v ⬝ᵥ (S *ᵥ w) := by
  simp only [tensorEvaluation, dotProduct, Matrix.mulVec, Finset.mul_sum]
  exact Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => by ring

theorem tensorEvaluation_one (v w : Fin 3 → ℝ) : tensorEvaluation (1 : Matrix (Fin 3) (Fin 3) ℝ) v w =
    v ⬝ᵥ w := by
  rw [tensorEvaluation_eq_dot, Matrix.one_mulVec]

theorem tensorEvaluation_pos_of_posDef {S : Matrix (Fin 3) (Fin 3) ℝ} (hS : S.PosDef)
    {v : Fin 3 → ℝ} (hv : v ≠ 0) : 0 < tensorEvaluation S v v := by
  rw [tensorEvaluation_eq_dot]
  have h := hS.dotProduct_mulVec_pos hv
  simpa [star_trivial] using h

section Blend
variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M] [IsManifold (model 3) ∞ M]
  [RiemannianBundle (fun p : M => TangentSpace (model 3) p)]
  [IsContMDiffRiemannianBundle (model 3) ∞ (Model 3) (fun p : M => TangentSpace (model 3) p)]

/-- The blend of the metric of the chart with the coordinate inner product. -/
def blendForm (α : M) {y₀ : Model 3} (χ : ContDiffBump y₀) (y : Model 3) :
    (Fin 3 → ℝ) →L[ℝ] (Fin 3 → ℝ) →L[ℝ] ℝ :=
  χ y • matrixBilin (riemannianChartMetric (N := 3) α y) + (1 - χ y) • matrixBilin 1

omit [IsContMDiffRiemannianBundle (model 3) ∞ (Model 3) (fun p : M => TangentSpace (model 3) p)] in
theorem blendForm_apply (α : M) {y₀ : Model 3} (χ : ContDiffBump y₀) (y v w : Model 3) :
    blendForm α χ y v w = χ y * tensorEvaluation (riemannianChartMetric (N := 3) α y) v w +
      (1 - χ y) * (v ⬝ᵥ w) := by
  simp only [blendForm, _root_.add_apply, _root_.smul_apply,
    matrixBilin_apply, smul_eq_mul, tensorEvaluation_one]

omit [IsContMDiffRiemannianBundle (model 3) ∞ (Model 3) (fun p : M => TangentSpace (model 3) p)] in
theorem blendForm_symm (α : M) {y₀ : Model 3} (χ : ContDiffBump y₀) (y v w : Model 3) :
    blendForm α χ y v w = blendForm α χ y w v := by
  rw [blendForm_apply, blendForm_apply,
    tensorEvaluation_symm (riemannianChartMetric_symm (N := 3) α y) v w, dotProduct_comm]

omit [IsContMDiffRiemannianBundle (model 3) ∞ (Model 3) (fun p : M => TangentSpace (model 3) p)] in
theorem blendForm_pos (α : M) {y₀ : Model 3} (χ : ContDiffBump y₀)
    (hχ : tsupport χ ⊆ (extChartAt (model 3) α).target) (y : Model 3) {v : Model 3}
    (hv : v ≠ 0) : 0 < blendForm α χ y v v := by
  rw [blendForm_apply]
  have hdot : 0 < v ⬝ᵥ v := by
    rcases (Finset.sum_nonneg fun i _ => mul_self_nonneg (v i) : 0 ≤ v ⬝ᵥ v).lt_or_eq with h | h
    · exact h
    · exact absurd (dotProduct_self_eq_zero.mp h.symm) hv
  have h0 := χ.nonneg (x := y)
  have h1 := χ.le_one (x := y)
  rcases h0.lt_or_eq with hpos | hzero
  · have hy : y ∈ (extChartAt (model 3) α).target :=
      hχ (subset_tsupport _ (ne_of_gt hpos))
    have hG := tensorEvaluation_pos_of_posDef (riemannianChartMetric_posDef (N := 3) α hy) hv
    nlinarith
  · rw [← hzero]
    simpa using hdot

theorem frameVec_model (x₀ : Model 3) (i : Fin (Module.finrank ℝ (Model 3))) (x : Model 3) :
    frameVec (I := model 3) x₀ i x = frameVec (I := model 3) x₀ i x₀ := by
  simp only [frameVec, TangentBundle.symmL_model_space]
  rfl

/-- The blended metric on the model space. -/
theorem exists_blend_metric (α : M) {y₀ : Model 3} (χ : ContDiffBump y₀)
    (hχ : tsupport χ ⊆ (extChartAt (model 3) α).target) :
    ∃ g' : SmoothRiemannianMetric (model 3) (Model 3),
      ∀ (y : Model 3) (v w : TangentSpace (model 3) y), g'.inner y v w = blendForm α χ y v w := by
  apply smoothMetric_of_localCoeff (I := model 3) (M := Model 3) (fun y => blendForm α χ y)
    (fun y v w => blendForm_symm α χ y v w) (fun y v hv => blendForm_pos α χ hχ y hv)
  intro x₀ i j
  refine (contMDiff_iff_contDiff.mpr ?_).contMDiffOn
  have hcd : ContDiff ℝ ∞ (fun x =>
      χ x * tensorEvaluation (riemannianChartMetric (N := 3) α x)
        (frameVec (I := model 3) x₀ i x₀) (frameVec (I := model 3) x₀ j x₀) +
      (1 - χ x) * (frameVec (I := model 3) x₀ i x₀ ⬝ᵥ frameVec (I := model 3) x₀ j x₀)) := by
    apply ContDiff.add
    · apply contDiff_mul_of_tsupport χ.contDiff hχ
      intro y hy
      unfold tensorEvaluation
      exact ContDiffAt.sum fun a _ => ContDiffAt.sum fun b _ =>
        ((riemannianChartMetric_contDiffAt (N := 3) α hy a b).mul contDiffAt_const).mul
          contDiffAt_const
    · exact (contDiff_const.sub χ.contDiff).mul contDiff_const
  convert hcd using 1
  funext x
  have h1 := frameVec_model x₀ i x
  have h2 := frameVec_model x₀ j x
  rw [h1, h2]
  exact blendForm_apply α χ x _ _

end Blend

section HessianGerm
variable {M N : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M] [IsManifold (model 3) ∞ M]
  [TopologicalSpace N] [ChartedSpace (Model 3) N] [IsManifold (model 3) ∞ N]

/-- The coordinate Hessian of the library depends only on the germs of the Gram matrix and of
the function in the chart. -/
theorem chartHessian_germ (g : SmoothRiemannianMetric (model 3) M)
    (h : SmoothRiemannianMetric (model 3) N) (α : M) (β : N) {f : M → ℝ} {k : N → ℝ}
    {y : Model 3}
    (hg : ∀ i j : Fin (Module.finrank ℝ (Model 3)),
      chartGramOnE g α i j =ᶠ[𝓝 y] chartGramOnE h β i j)
    (hf : scalarOnE (I := model 3) α f =ᶠ[𝓝 y] scalarOnE (I := model 3) β k)
    (i j : Fin (Module.finrank ℝ (Model 3))) :
    partialDeriv i (partialDeriv j (scalarOnE (I := model 3) α f)) y -
        ∑ l, chartChristoffel g α i j l y * partialDeriv l (scalarOnE (I := model 3) α f) y =
      partialDeriv i (partialDeriv j (scalarOnE (I := model 3) β k)) y -
        ∑ l, chartChristoffel h β i j l y * partialDeriv l (scalarOnE (I := model 3) β k) y := by
  have hd : ∀ m, partialDeriv m (scalarOnE (I := model 3) α f) =ᶠ[𝓝 y]
      partialDeriv m (scalarOnE (I := model 3) β k) := fun m => by
    filter_upwards [hf.eventuallyEq_nhds] with z hz
    simp only [partialDeriv]
    rw [hz.fderiv_eq]
  have hc := christoffel_germ g h α β hg
  congr 1
  · simp only [partialDeriv]
    rw [(hd j).fderiv_eq]
  · refine Finset.sum_congr rfl fun l _ => ?_
    rw [(hc i j l).eq_of_nhds, (hd l).eq_of_nhds]

end HessianGerm

/-- Two bilinear forms agreeing on a basis agree. -/
theorem bilin_eq_of_basis {ι : Type*} (b : Module.Basis ι ℝ (Fin 3 → ℝ))
    {B₁ B₂ : (Fin 3 → ℝ) →L[ℝ] (Fin 3 → ℝ) →L[ℝ] ℝ} (h : ∀ k l, B₁ (b k) (b l) = B₂ (b k) (b l))
    (v w : Fin 3 → ℝ) : B₁ v w = B₂ v w := by
  have h1 : ∀ k, B₁ (b k) = B₂ (b k) := fun k =>
    ContinuousLinearMap.coe_injective (b.ext fun l => h k l)
  have h2 : B₁ = B₂ := ContinuousLinearMap.coe_injective (b.ext h1)
  rw [h2]

section Identities
variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M] [IsManifold (model 3) ∞ M]
  [T2Space M]
  [RiemannianBundle (fun p : M => TangentSpace (model 3) p)]
  [IsContMDiffRiemannianBundle (model 3) ∞ (Model 3) (fun p : M => TangentSpace (model 3) p)]

omit [IsManifold (model 3) ∞ M] [T2Space M]
  [RiemannianBundle (fun p : M => TangentSpace (model 3) p)]
  [IsContMDiffRiemannianBundle (model 3) ∞ (Model 3) (fun p : M => TangentSpace (model 3) p)] in
theorem exists_bump (α : M) {y₀ : Model 3} (hy₀ : y₀ ∈ (extChartAt (model 3) α).target) :
    ∃ χ : ContDiffBump y₀, tsupport χ ⊆ (extChartAt (model 3) α).target := by
  obtain ⟨ε, hε, hball⟩ := Metric.isOpen_iff.mp (isOpen_extChartAt_target α) y₀ hy₀
  refine ⟨⟨ε / 4, ε / 2, by positivity, by linarith⟩, ?_⟩
  rw [ContDiffBump.tsupport_eq]
  exact (Metric.closedBall_subset_ball (by linarith)).trans hball

omit [T2Space M] in
/-- The metric on lifted coordinate vectors is the metric of the chart. -/
theorem lift_inner (α : M) {y : Model 3} (hy : y ∈ (extChartAt (model 3) α).target)
    (v w : Model 3) :
    (smoothMetric (N := 3) (M := M)).inner ((extChartAt (model 3) α).symm y)
      (coordinateTangentLift (N := 3) α ((extChartAt (model 3) α).symm y) v)
      (coordinateTangentLift (N := 3) α ((extChartAt (model 3) α).symm y) w) =
    tensorEvaluation (riemannianChartMetric (N := 3) α y) v w := by
  set x := (extChartAt (model 3) α).symm y with hxdef
  have hx : x ∈ (extChartAt (model 3) α).source := (extChartAt (model 3) α).map_target hy
  have hsum : ∀ u : Model 3, coordinateTangentLift (N := 3) α x u =
      ∑ i, u i • coordinateFrame (N := 3) α i x := by
    intro u
    have hu : u = ∑ i, u i • (Pi.single i 1 : Model 3) := by
      ext k
      simp [Pi.single_apply]
    conv_lhs => rw [hu]
    rw [map_sum]
    exact Finset.sum_congr rfl fun i _ => by
      rw [map_smul, coordinateFrame_eq_lift α x hx i]
  rw [hsum v, hsum w]
  have hG : ∀ i j, riemannianChartMetric (N := 3) α y i j =
      (smoothMetric (N := 3) (M := M)).inner x (coordinateFrame (N := 3) α i x)
        (coordinateFrame (N := 3) α j x) := fun i j => rfl
  simp only [tensorEvaluation, hG, map_sum, map_smul, FunLike.coe_sum, Finset.sum_apply,
    FunLike.coe_smul, Pi.smul_apply, smul_eq_mul, Finset.mul_sum]
  rw [Finset.sum_comm]
  refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
  ring

omit [T2Space M] in
theorem chartGramOnE_eq_tensor (α : M) {y : Model 3} (hy : y ∈ (extChartAt (model 3) α).target)
    (k l : Fin (Module.finrank ℝ (Model 3))) :
    chartGramOnE (smoothMetric (N := 3) (M := M)) α k l y =
      tensorEvaluation (riemannianChartMetric (N := 3) α y) (chartModelBasis (Model 3) k)
        (chartModelBasis (Model 3) l) := by
  rw [chartGramOnE_def, chartGramMatrix_apply]
  exact lift_inner α hy _ _

omit [IsManifold (model 3) ∞ M] [T2Space M]
  [RiemannianBundle (fun p : M => TangentSpace (model 3) p)]
  [IsContMDiffRiemannianBundle (model 3) ∞ (Model 3) (fun p : M => TangentSpace (model 3) p)] in
theorem chartGramOnE_model (g' : SmoothRiemannianMetric (model 3) (Model 3)) (β y : Model 3)
    (k l : Fin (Module.finrank ℝ (Model 3))) :
    chartGramOnE g' β k l y =
      g'.inner y (chartModelBasis (Model 3) k) (chartModelBasis (Model 3) l) := by
  rw [chartGramOnE_def, chartGramMatrix_apply, model_chartBasisVec, model_chartBasisVec]
  simp [model]

omit [T2Space M] in
theorem gram_germ (α : M) {y₀ : Model 3} (hy₀ : y₀ ∈ (extChartAt (model 3) α).target)
    (χ : ContDiffBump y₀) (g' : SmoothRiemannianMetric (model 3) (Model 3))
    (hg' : ∀ (y : Model 3) (v w : TangentSpace (model 3) y),
      g'.inner y v w = blendForm α χ y v w) :
    ∀ k l : Fin (Module.finrank ℝ (Model 3)),
      chartGramOnE (smoothMetric (N := 3) (M := M)) α k l =ᶠ[𝓝 y₀] chartGramOnE g' y₀ k l := by
  intro k l
  have h1 : ∀ᶠ y in 𝓝 y₀, χ y = 1 := by
    filter_upwards [Metric.closedBall_mem_nhds y₀ χ.rIn_pos] with y hy using
      χ.one_of_mem_closedBall hy
  filter_upwards [h1, (isOpen_extChartAt_target α).mem_nhds hy₀] with y hy1 hyt
  rw [chartGramOnE_eq_tensor α hyt, chartGramOnE_model, hg', blendForm_apply, hy1]
  ring

omit [T2Space M]
  [IsContMDiffRiemannianBundle (model 3) ∞ (Model 3) (fun p : M => TangentSpace (model 3) p)] in
theorem metric_germ (α : M) {y₀ : Model 3} (χ : ContDiffBump y₀)
    (g' : SmoothRiemannianMetric (model 3) (Model 3))
    (hg' : ∀ (y : Model 3) (v w : TangentSpace (model 3) y),
      g'.inner y v w = blendForm α χ y v w) :
    coordinateMetric g' =ᶠ[𝓝 y₀] riemannianChartMetric (N := 3) α := by
  filter_upwards [Metric.closedBall_mem_nhds y₀ χ.rIn_pos] with y hy
  have h1 := χ.one_of_mem_closedBall hy
  ext i j
  simp only [coordinateMetric]
  rw [hg', blendForm_apply, h1]
  simp [tensorEvaluation, Pi.single_apply]

/-- The Ricci tensor of the library on the coordinate frame of a chart is the coordinate Ricci
tensor of the accepted tree, at every point of the chart. -/
theorem ricci_chart_identity (α : M) {y₀ : Model 3}
    (hy₀ : y₀ ∈ (extChartAt (model 3) α).target) (a b : Fin 3) :
    ricciTensor (smoothMetric (N := 3) (M := M)) ((extChartAt (model 3) α).symm y₀)
      (coordinateFrame (N := 3) α a ((extChartAt (model 3) α).symm y₀))
      (coordinateFrame (N := 3) α b ((extChartAt (model 3) α).symm y₀)) =
    ricci (riemannianChartMetric (N := 3) α) (riemannianChartInverse (N := 3) α) y₀ a b := by
  obtain ⟨χ, hχ⟩ := exists_bump α hy₀
  obtain ⟨g', hg'⟩ := exists_blend_metric α χ hχ
  set x₀ := (extChartAt (model 3) α).symm y₀ with hx₀def
  have hx₀ : x₀ ∈ (extChartAt (model 3) α).source := (extChartAt (model 3) α).map_target hy₀
  have hgerm := gram_germ α hy₀ χ g' hg'
  have hb : ∀ k l, ((ricciTensor (smoothMetric (N := 3) (M := M)) x₀).bilinearComp
      (coordinateTangentLift (N := 3) α x₀) (coordinateTangentLift (N := 3) α x₀))
        (chartModelBasis (Model 3) k) (chartModelBasis (Model 3) l) =
      ricciTensor g' y₀ (chartModelBasis (Model 3) k) (chartModelBasis (Model 3) l) := by
    intro k l
    rw [ContinuousLinearMap.bilinearComp_apply]
    have h1 := ricciTensor_chartBasisVec_alpha_eq (I := model 3)
      (smoothMetric (N := 3) (M := M)) α k l
      ((mem_chartLeviCivitaGoodSet_iff_mem_extChartAt_source α x₀).mpr hx₀)
    have h2 := ricciTensor_chartBasisVec_alpha_eq (I := model 3) g' y₀ k l
      ((mem_chartLeviCivitaGoodSet_iff_mem_extChartAt_source y₀ y₀).mpr
        (mem_extChartAt_source y₀))
    have hy : extChartAt (model 3) α x₀ = y₀ := (extChartAt (model 3) α).right_inv hy₀
    have hyy : extChartAt (model 3) y₀ y₀ = y₀ := by simp [model]
    rw [hy] at h1
    rw [hyy, model_chartBasisVec, model_chartBasisVec] at h2
    have h3 := (ricci_germ (smoothMetric (N := 3) (M := M)) g' α y₀ hgerm k l).eq_of_nhds
    exact h1.trans (h3.trans h2.symm)
  have hall := bilin_eq_of_basis (chartModelBasis (Model 3)) hb (Pi.single a 1) (Pi.single b 1)
  rw [ContinuousLinearMap.bilinearComp_apply] at hall
  rw [coordinateFrame_eq_lift α x₀ hx₀, coordinateFrame_eq_lift α x₀ hx₀, hall]
  refine (ricciTensor_coordinate g' y₀ a b).trans ?_
  have hm := metric_germ α χ g' hg'
  apply ricci_eq_of_metric_germ hm
  filter_upwards [hm] with y hy
  simp only [riemannianChartInverse]
  rw [hy]

omit [T2Space M] [RiemannianBundle (fun p : M => TangentSpace (model 3) p)]
  [IsContMDiffRiemannianBundle (model 3) ∞ (Model 3) (fun p : M => TangentSpace (model 3) p)] in
/-- A smooth function on the model space agreeing with a function in a chart near a point. -/
theorem exists_chart_potential (α : M) {y₀ : Model 3} (χ : ContDiffBump y₀)
    (hχ : tsupport χ ⊆ (extChartAt (model 3) α).target) {f : M → ℝ}
    (hf : ContMDiff (model 3) 𝓘(ℝ, ℝ) ∞ f) :
    ∃ f' : C^∞⟮model 3, Model 3; ℝ⟯,
      ∀ y, f' y = χ y * riemannianChartPotential (N := 3) f α y := by
  have hcd : ContDiff ℝ ∞ (fun y => χ y * riemannianChartPotential (N := 3) f α y) :=
    contDiff_mul_of_tsupport χ.contDiff hχ fun y hy => riemannianChartPotential_contDiffAt hf α hy
  exact ⟨⟨_, contMDiff_iff_contDiff.mpr hcd⟩, fun y => rfl⟩

omit [T2Space M] [RiemannianBundle (fun p : M => TangentSpace (model 3) p)]
  [IsContMDiffRiemannianBundle (model 3) ∞ (Model 3) (fun p : M => TangentSpace (model 3) p)] in
theorem centered_lift (x₀ : M) (v : Model 3) :
    coordinateTangentLift (N := 3) x₀ x₀ v = v := by
  have h := centeredChartTangentEquiv_symm_apply (I := model 3) x₀ v
  have h2 := congrFun (Bundle.Trivialization.symm_continuousLinearEquivAt_eq (R := ℝ)
    (trivializationAt (Model 3) (TangentSpace (model 3)) x₀)
    (FiberBundle.mem_baseSet_trivializationAt' x₀)) v
  unfold centeredChartTangentEquiv at h
  rw [h2] at h
  exact h

omit [T2Space M] in
/-- The covariant Hessian of the library on the coordinate frame at the center of a chart is the
coordinate Hessian of the accepted tree. -/
theorem hessian_center_identity (f : C^∞⟮model 3, M; ℝ⟯) (x₀ : M) (a b : Fin 3) :
    hessFun (smoothMetric (N := 3) (M := M)) f x₀ (coordinateFrame (N := 3) x₀ a x₀)
        (coordinateFrame (N := 3) x₀ b x₀) =
      hess (riemannianChartMetric (N := 3) x₀) (riemannianChartInverse (N := 3) x₀)
        (riemannianChartPotential (N := 3) (f : M → ℝ) x₀) (extChartAt (model 3) x₀ x₀) a b := by
  set y₀ := extChartAt (model 3) x₀ x₀ with hy₀def
  have hy₀ : y₀ ∈ (extChartAt (model 3) x₀).target :=
    (extChartAt (model 3) x₀).map_source (mem_extChartAt_source x₀)
  obtain ⟨χ, hχ⟩ := exists_bump x₀ hy₀
  obtain ⟨g', hg'⟩ := exists_blend_metric x₀ χ hχ
  obtain ⟨f', hf'⟩ := exists_chart_potential x₀ χ hχ f.contMDiff
  have hgerm := gram_germ x₀ hy₀ χ g' hg'
  have hχ1 : ∀ᶠ y in 𝓝 y₀, χ y = 1 := by
    filter_upwards [Metric.closedBall_mem_nhds y₀ χ.rIn_pos] with y hy using
      χ.one_of_mem_closedBall hy
  have hpot : (f' : Model 3 → ℝ) =ᶠ[𝓝 y₀] riemannianChartPotential (N := 3) (f : M → ℝ) x₀ := by
    filter_upwards [hχ1] with y hy
    rw [hf', hy, one_mul]
  have hfgerm : scalarOnE (I := model 3) x₀ (f : M → ℝ) =ᶠ[𝓝 y₀]
      scalarOnE (I := model 3) y₀ (f' : Model 3 → ℝ) := by
    rw [model_scalarOnE]
    filter_upwards [hpot] with y hy
    rw [hy]
    rfl
  have hb : ∀ k l, hessFun (smoothMetric (N := 3) (M := M)) f x₀ (chartModelBasis (Model 3) k)
      (chartModelBasis (Model 3) l) =
      hessFun g' f' y₀ (chartModelBasis (Model 3) k) (chartModelBasis (Model 3) l) := by
    intro k l
    have h1 := hessFun_basis_apply (I := model 3) (smoothMetric (N := 3) (M := M))
      (f : M → ℝ) x₀ k l
    have h2 := hessFun_basis_apply (I := model 3) g' (f' : Model 3 → ℝ) y₀ k l
    simp only [centeredChartTangentBasis_apply, centeredChartTangentEquiv_symm_apply] at h1 h2
    have hyy : extChartAt (model 3) y₀ y₀ = y₀ := by simp [model]
    rw [h1, h2, chartHessianTensor_def, chartHessianTensor_def, hyy, ← hy₀def]
    simp only [chartIteratedPartialDeriv_def]
    exact chartHessian_germ (smoothMetric (N := 3) (M := M)) g' x₀ y₀ hgerm hfgerm k l
  have hall : (hessFun (smoothMetric (N := 3) (M := M)) f x₀ :
      (Fin 3 → ℝ) →ₗ[ℝ] (Fin 3 → ℝ) →ₗ[ℝ] ℝ) =
      (hessFun g' f' y₀ : (Fin 3 → ℝ) →ₗ[ℝ] (Fin 3 → ℝ) →ₗ[ℝ] ℝ) :=
    LinearMap.ext_basis (chartModelBasis (Model 3)) (chartModelBasis (Model 3)) hb
  have hx₀ : x₀ ∈ (extChartAt (model 3) x₀).source := mem_extChartAt_source x₀
  rw [coordinateFrame_eq_lift x₀ x₀ hx₀, coordinateFrame_eq_lift x₀ x₀ hx₀, centered_lift,
    centered_lift]
  have he := congrArg (fun B : (Fin 3 → ℝ) →ₗ[ℝ] (Fin 3 → ℝ) →ₗ[ℝ] ℝ =>
    B (Pi.single a 1) (Pi.single b 1)) hall
  refine he.trans ((hessFun_coordinate g' f' y₀ a b).trans ?_)
  have hm := metric_germ x₀ χ g' hg'
  apply hess_eq_of_metric_potential_germ hm _ hpot
  simp only [riemannianChartInverse]
  rw [hm.eq_of_nhds]

/-- The coordinate soliton equation at the centers of the charts. -/
theorem centered_chart_equation {f : C^∞⟮model 3, M; ℝ⟯}
    (hs : gradientRicciSoliton (smoothMetric (N := 3) (M := M)) f 0) (x₀ : M) (a b : Fin 3) :
    ricci (riemannianChartMetric (N := 3) x₀) (riemannianChartInverse (N := 3) x₀)
        (extChartAt (model 3) x₀ x₀) a b +
      hess (riemannianChartMetric (N := 3) x₀) (riemannianChartInverse (N := 3) x₀)
        (riemannianChartPotential (N := 3) (f : M → ℝ) x₀) (extChartAt (model 3) x₀ x₀) a b =
      0 := by
  have hx₀ : x₀ ∈ (extChartAt (model 3) x₀).source := mem_extChartAt_source x₀
  have h1 := ricci_chart_identity x₀ ((extChartAt (model 3) x₀).map_source hx₀) a b
  rw [(extChartAt (model 3) x₀).left_inv hx₀] at h1
  rw [← h1, ← hessian_center_identity f x₀ a b]
  have h2 := hs x₀ (coordinateFrame (N := 3) x₀ a x₀) (coordinateFrame (N := 3) x₀ b x₀)
  rw [h2]
  ring

end Identities

section Equation
variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M] [IsManifold (model 3) ∞ M]
  [RiemannianBundle (fun p : M => TangentSpace (model 3) p)]
  [IsContMDiffRiemannianBundle (model 3) ∞ (Model 3) (fun p : M => TangentSpace (model 3) p)]

/-- The normal-pullback soliton equation from the centered chart equations (the proof of the
accepted `IsSteadyGradientRicciSoliton.normal_pullback` uses only the centers). -/
theorem normal_pullback_of_centered {f : M → ℝ}
    (hf : ContMDiff (model 3) 𝓘(ℝ, ℝ) ∞ f)
    (hcent : ∀ (p : M) (a b : Fin 3),
      ricci (riemannianChartMetric (N := 3) p) (riemannianChartInverse (N := 3) p)
          (extChartAt (model 3) p p) a b +
        hess (riemannianChartMetric (N := 3) p) (riemannianChartInverse (N := 3) p)
          (riemannianChartPotential (N := 3) f p) (extChartAt (model 3) p p) a b = 0)
    {Φ : (Fin 3 → ℝ) → M} (hΦ : ContMDiff 𝓘(ℝ, Fin 3 → ℝ) 𝓘(ℝ, Fin 3 → ℝ) ∞ Φ)
    {x : Fin 3 → ℝ} (hd : Function.Injective (normalDifferential Φ x)) (σ ν : Fin 3) :
    ricci (normalPullbackMetric Φ) (fun y => (normalPullbackMetric Φ y)⁻¹) x σ ν +
      hess (normalPullbackMetric Φ) (fun y => (normalPullbackMetric Φ y)⁻¹)
        (fun y => f (Φ y)) x σ ν = 0 := by
  let p := Φ x
  have hx : Φ x ∈ (extChartAt 𝓘(ℝ, Fin 3 → ℝ) p).source := mem_extChartAt_source p
  rw [normalMapChart_ricci hΦ p hx hd σ ν, normalMapChart_hessian hf hΦ p hx hd σ ν]
  have hswap : (∑ a, ∑ b, hess (riemannianChartMetric p) (riemannianChartInverse p)
      (riemannianChartPotential f p) (normalMapChart Φ p x) a b *
        coordinateJacobian (normalMapChart Φ p) x a σ *
          coordinateJacobian (normalMapChart Φ p) x b ν) =
      ∑ a, ∑ b, hess (riemannianChartMetric p) (riemannianChartInverse p)
        (riemannianChartPotential f p) (normalMapChart Φ p x) b a *
          coordinateJacobian (normalMapChart Φ p) x a ν *
            coordinateJacobian (normalMapChart Φ p) x b σ := by
    rw [Finset.sum_comm]
    exact Finset.sum_congr rfl fun a _ => Finset.sum_congr rfl fun b _ => by ring
  rw [hswap, ← Finset.sum_add_distrib]
  apply Finset.sum_eq_zero
  intro a _
  rw [← Finset.sum_add_distrib]
  apply Finset.sum_eq_zero
  intro b _
  have heq := hcent p b a
  change ricci (riemannianChartMetric p) (riemannianChartInverse p) (normalMapChart Φ p x) b a +
    hess (riemannianChartMetric p) (riemannianChartInverse p) (riemannianChartPotential f p)
      (normalMapChart Φ p x) b a = 0 at heq
  rw [← add_mul, ← add_mul, heq, zero_mul, zero_mul]

/-- The squared Euclidean distance. -/
def sqDist (y z : Model 3) : ℝ := ∑ i, (z i - y i) ^ 2

/-- A smooth map of the model space into the ball of radius `s` around `y`, fixing `y` with
identity differential there. -/
def compress (y : Model 3) (s : ℝ) (z : Model 3) : Model 3 :=
  (s / Real.sqrt (s ^ 2 + sqDist y z)) • (z - y) + y

omit [IsManifold (model 3) ∞ M] in
theorem sqDist_nonneg (y z : Model 3) : 0 ≤ sqDist y z :=
  Finset.sum_nonneg fun _ _ => sq_nonneg _

omit [IsManifold (model 3) ∞ M] in
theorem sqDist_contDiff (y : Model 3) : ContDiff ℝ ∞ (sqDist y) := by
  unfold sqDist
  exact ContDiff.sum fun i _ => ((contDiff_apply ℝ ℝ i).sub contDiff_const).pow 2

omit [IsManifold (model 3) ∞ M] in
theorem compress_coeff_contDiff (y : Model 3) {s : ℝ} (hs : 0 < s) :
    ContDiff ℝ ∞ (fun z => s / Real.sqrt (s ^ 2 + sqDist y z)) := by
  have hpos : ∀ z, 0 < s ^ 2 + sqDist y z := fun z => by
    have := sqDist_nonneg y z
    positivity
  apply contDiff_const.div
  · exact (contDiff_const.add (sqDist_contDiff y)).sqrt fun z => (hpos z).ne'
  · intro z
    exact (Real.sqrt_pos.mpr (hpos z)).ne'

omit [IsManifold (model 3) ∞ M] in
theorem compress_contDiff (y : Model 3) {s : ℝ} (hs : 0 < s) : ContDiff ℝ ∞ (compress y s) := by
  unfold compress
  exact ((compress_coeff_contDiff y hs).smul (contDiff_id.sub contDiff_const)).add contDiff_const

omit [IsManifold (model 3) ∞ M] in
theorem compress_self (y : Model 3) (s : ℝ) : compress y s y = y := by
  simp [compress]

omit [IsManifold (model 3) ∞ M] in
theorem compress_mem (y : Model 3) {s : ℝ} (hs : 0 < s) (z : Model 3) :
    ‖compress y s z - y‖ < s := by
  have hd := sqDist_nonneg y z
  have hpos : 0 < s ^ 2 + sqDist y z := by positivity
  have hsq : 0 < Real.sqrt (s ^ 2 + sqDist y z) := Real.sqrt_pos.mpr hpos
  have hcoord : ∀ i, |z i - y i| ≤ Real.sqrt (sqDist y z) := fun i => by
    rw [← Real.sqrt_sq_eq_abs]
    apply Real.sqrt_le_sqrt
    unfold sqDist
    exact Finset.single_le_sum (f := fun j => (z j - y j) ^ 2) (fun j _ => sq_nonneg _)
      (Finset.mem_univ i)
  have hlt : s * Real.sqrt (sqDist y z) < s * Real.sqrt (s ^ 2 + sqDist y z) := by
    apply mul_lt_mul_of_pos_left _ hs
    exact Real.sqrt_lt_sqrt hd (by linarith [sq_pos_of_pos hs])
  have hc : s / Real.sqrt (s ^ 2 + sqDist y z) * Real.sqrt (sqDist y z) < s := by
    rw [div_mul_eq_mul_div, div_lt_iff₀ hsq]
    linarith
  simp only [compress, add_sub_cancel_right]
  refine lt_of_le_of_lt ?_ hc
  refine (pi_norm_le_iff_of_nonneg (by positivity)).mpr fun i => ?_
  rw [Pi.smul_apply, smul_eq_mul, Real.norm_eq_abs, abs_mul, abs_of_pos (by positivity)]
  exact mul_le_mul_of_nonneg_left ((hcoord i).trans' (by simp)) (by positivity)

omit [IsManifold (model 3) ∞ M] in
theorem compress_hasFDerivAt (y : Model 3) {s : ℝ} (hs : 0 < s) :
    HasFDerivAt (compress y s) (ContinuousLinearMap.id ℝ (Model 3)) y := by
  have hc := ((compress_coeff_contDiff y hs).differentiable (by simp) y).hasFDerivAt
  have hu : HasFDerivAt (fun z : Model 3 => z - y) (ContinuousLinearMap.id ℝ (Model 3)) y :=
    (hasFDerivAt_id y).sub_const y
  have h := (hc.smul hu).add_const y
  have hy1 : s / Real.sqrt (s ^ 2 + sqDist y y) = 1 := by
    have h0 : sqDist y y = 0 := by simp [sqDist]
    rw [h0, add_zero, Real.sqrt_sq hs.le, div_self hs.ne']
  have h0 : (fderiv ℝ (fun z => s / Real.sqrt (s ^ 2 + sqDist y z)) y).smulRight (y - y) = 0 := by
    ext v
    simp
  rw [hy1, one_smul, h0, add_zero] at h
  unfold compress
  exact h

/-- The coordinate soliton equation at every point of every chart, from the centered ones: the
compressed inverse of the chart is a global smooth map with identity Jacobian in the chart and
injective differential, and the transformation law of the accepted tree is applied twice. -/
theorem chart_equation_of_centered {f : M → ℝ} (hf : ContMDiff (model 3) 𝓘(ℝ, ℝ) ∞ f)
    (hcent : ∀ (p : M) (a b : Fin 3),
      ricci (riemannianChartMetric (N := 3) p) (riemannianChartInverse (N := 3) p)
          (extChartAt (model 3) p p) a b +
        hess (riemannianChartMetric (N := 3) p) (riemannianChartInverse (N := 3) p)
          (riemannianChartPotential (N := 3) f p) (extChartAt (model 3) p p) a b = 0)
    (α : M) {y : Model 3} (hy : y ∈ (extChartAt (model 3) α).target) (i j : Fin 3) :
    ricci (riemannianChartMetric (N := 3) α) (riemannianChartInverse (N := 3) α) y i j +
      hess (riemannianChartMetric (N := 3) α) (riemannianChartInverse (N := 3) α)
        (riemannianChartPotential (N := 3) f α) y i j = 0 := by
  obtain ⟨s, hs, hball⟩ := Metric.isOpen_iff.mp (isOpen_extChartAt_target α) y hy
  have hρt : ∀ z, compress y s z ∈ (extChartAt (model 3) α).target := fun z =>
    hball (by rw [Metric.mem_ball, dist_eq_norm]; exact compress_mem y hs z)
  set Φ : (Fin 3 → ℝ) → M := fun z => (extChartAt (model 3) α).symm (compress y s z) with hΦdef
  have hΦ : ContMDiff 𝓘(ℝ, Fin 3 → ℝ) 𝓘(ℝ, Fin 3 → ℝ) ∞ Φ :=
    (contMDiffOn_extChartAt_symm α).comp_contMDiff (compress_contDiff y hs).contMDiff hρt
  have hchart : normalMapChart Φ α = compress y s :=
    funext fun z => (extChartAt (model 3) α).right_inv (hρt z)
  have hΦy : Φ y = (extChartAt (model 3) α).symm y := by
    simp only [hΦdef, compress_self]
  have hsrc : Φ y ∈ (extChartAt (model 3) α).source := by
    rw [hΦy]
    exact (extChartAt (model 3) α).map_target hy
  have hJ : coordinateJacobian (normalMapChart Φ α) y = 1 := by
    rw [hchart]
    ext a b
    simp only [coordinateJacobian, (compress_hasFDerivAt y hs).fderiv,
      ContinuousLinearMap.id_apply, Pi.single_apply, Matrix.one_apply]
  have hd : Function.Injective (normalDifferential Φ y) := by
    have hext : MDifferentiableAt 𝓘(ℝ, Fin 3 → ℝ) 𝓘(ℝ, Fin 3 → ℝ) (extChartAt (model 3) α) (Φ y) :=
      mdifferentiableAt_extChartAt (by simpa only [extChartAt_source] using hsrc)
    have hΦd : MDifferentiableAt 𝓘(ℝ, Fin 3 → ℝ) 𝓘(ℝ, Fin 3 → ℝ) Φ y :=
      (hΦ y).mdifferentiableAt (by simp)
    have hcomp := mfderiv_comp y hext hΦd
    have hfun : (extChartAt (model 3) α ∘ Φ) = compress y s := hchart
    rw [hfun, mfderiv_eq_fderiv, (compress_hasFDerivAt y hs).fderiv] at hcomp
    intro u v huv
    have h1 : u = mfderiv 𝓘(ℝ, Fin 3 → ℝ) 𝓘(ℝ, Fin 3 → ℝ) (extChartAt (model 3) α) (Φ y)
        (normalDifferential Φ y u) := congrArg (fun L => L u) hcomp
    have h2 : v = mfderiv 𝓘(ℝ, Fin 3 → ℝ) 𝓘(ℝ, Fin 3 → ℝ) (extChartAt (model 3) α) (Φ y)
        (normalDifferential Φ y v) := congrArg (fun L => L v) hcomp
    rw [h1, h2, huv]
  have hpull := normal_pullback_of_centered hf hcent hΦ hd i j
  rw [normalMapChart_ricci hΦ α hsrc hd i j, normalMapChart_hessian hf hΦ α hsrc hd i j, hJ,
    hchart, compress_self] at hpull
  simpa [Matrix.one_apply] using hpull

end Equation

section Final
variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M] [IsManifold (model 3) ∞ M]
  [T2Space M]
  [RiemannianBundle (fun p : M => TangentSpace (model 3) p)]
  [IsContMDiffRiemannianBundle (model 3) ∞ (Model 3) (fun p : M => TangentSpace (model 3) p)]

/-- **The coordinate soliton equation of the accepted tree from the library's steady
soliton.** -/
theorem isSteadyGradientRicciSoliton_of_library {f : C^∞⟮model 3, M; ℝ⟯}
    (hs : gradientRicciSoliton (smoothMetric (N := 3) (M := M)) f 0) :
    IsSteadyGradientRicciSoliton (N := 3) (f : M → ℝ) :=
  ⟨f.contMDiff, fun α _ hy i j =>
    chart_equation_of_centered f.contMDiff (centered_chart_equation hs) α hy i j⟩

/-- The coordinate Ricci tensor of the accepted tree at a point, in the frame `normalFrameEquiv`,
is the Ricci tensor of the library. -/
theorem riemannianRicciTensor_eval (p : M) (v w : Model 3) :
    tensorEvaluation (riemannianRicciTensor (N := 3) p) v w =
      ricciTensor (smoothMetric (N := 3) (M := M)) p v w := by
  have hp : p ∈ (extChartAt (model 3) p).source := mem_extChartAt_source p
  have hR : ∀ a b, riemannianRicciTensor (N := 3) p a b =
      ricciTensor (smoothMetric (N := 3) (M := M)) p (Pi.single a 1) (Pi.single b 1) := by
    intro a b
    have h1 := ricci_chart_identity p ((extChartAt (model 3) p).map_source hp) a b
    rw [(extChartAt (model 3) p).left_inv hp, coordinateFrame_eq_lift p p hp,
      coordinateFrame_eq_lift p p hp, centered_lift, centered_lift] at h1
    exact h1.symm
  have hv : v = ∑ a, v a • (Pi.single a 1 : Model 3) := by
    ext k
    simp [Pi.single_apply]
  have hw : w = ∑ b, w b • (Pi.single b 1 : Model 3) := by
    ext k
    simp [Pi.single_apply]
  conv_rhs => rw [hv, hw]
  simp only [map_sum, map_smul, FunLike.coe_sum, Finset.sum_apply, FunLike.coe_smul,
    Pi.smul_apply, smul_eq_mul, tensorEvaluation, hR, Finset.mul_sum]
  rw [Finset.sum_comm]
  refine Finset.sum_congr rfl fun a _ => Finset.sum_congr rfl fun b _ => ?_
  ring

end Final

end BryantVerification.ChartBridge
