import BryantSymmetry.BasisOperatorCoordinates
import BryantSymmetry.BasisRicciBounds

noncomputable section
set_option autoImplicit false
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology BigOperators
namespace BryantVerification.CGHCoordinates
open DifferentialGeometry DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Geometry.Operator DifferentialGeometry.Tensor.Coordinates
open BryantVerification.UpstreamAdapter BryantVerification.VectorTransport
set_option maxHeartbeats 800000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
local notation "E" => Model 3
local notation "Idx" => Fin (Module.finrank ℝ E)
variable {M N : Type*} [TopologicalSpace M] [ChartedSpace E M] [IsManifold (model 3) ∞ M]
  [TopologicalSpace N] [ChartedSpace E N] [IsManifold (model 3) ∞ N]
  (g : SmoothRiemannianMetric (model 3) M) (h : SmoothRiemannianMetric (model 3) N)
  (α : M) (β : N) {y : E}

/-- Equality of metric coordinate germs determines the inverse metric germs. -/
theorem inverseGram_germ
    (hg : ∀ i j : Idx, chartGramOnE g α i j =ᶠ[𝓝 y] chartGramOnE h β i j) :
    ∀ i j : Idx, chartInvGramOnE g α i j =ᶠ[𝓝 y] chartInvGramOnE h β i j := by
  have hh : ∀ᶠ z in 𝓝 y, ∀ i j : Idx, chartGramOnE g α i j z = chartGramOnE h β i j z := by
    simpa only [Filter.EventuallyEq,eventually_all] using hg
  intro i j
  filter_upwards [hh] with z hz
  have he : chartGramMatrix g α ((extChartAt (model 3) α).symm z) =
      chartGramMatrix h β ((extChartAt (model 3) β).symm z) := by ext i j; exact hz i j
  change (chartGramMatrix g α ((extChartAt (model 3) α).symm z))⁻¹ i j =
    (chartGramMatrix h β ((extChartAt (model 3) β).symm z))⁻¹ i j
  rw [he]

/-- Christoffel germs depend on the metric germ, including its derivatives. -/
theorem christoffel_germ
    (hg : ∀ i j : Idx, chartGramOnE g α i j =ᶠ[𝓝 y] chartGramOnE h β i j) :
    ∀ i j k : Idx, chartChristoffel g α i j k =ᶠ[𝓝 y] chartChristoffel h β i j k := by
  have hi : ∀ᶠ z in 𝓝 y, ∀ i j : Idx, chartInvGramOnE g α i j z = chartInvGramOnE h β i j z := by
    simpa only [Filter.EventuallyEq,eventually_all] using inverseGram_germ g h α β hg
  have hd : ∀ᶠ z in 𝓝 y, ∀ i j : Idx,
      fderiv ℝ (chartGramOnE g α i j) z = fderiv ℝ (chartGramOnE h β i j) z := by
    simp only [eventually_all]
    exact fun i j => (hg i j).fderiv
  intro i j k
  filter_upwards [hi,hd] with z hz hdz
  simp only [chartChristoffel_eq_sum_invGramOnE_chartChristoffelBracket,
    chartChristoffelBracket,partialDeriv]
  congr 1
  apply Finset.sum_congr rfl; intro l _
  rw [hz,hdz,hdz,hdz]

theorem riemann_germ
    (hg : ∀ i j : Idx, chartGramOnE g α i j =ᶠ[𝓝 y] chartGramOnE h β i j) :
    ∀ i j k l : Idx, chartRiemannTensor g α i j k l =ᶠ[𝓝 y] chartRiemannTensor h β i j k l := by
  have hc := christoffel_germ g h α β hg
  have hc' : ∀ᶠ z in 𝓝 y, ∀ i j k : Idx, chartChristoffel g α i j k z = chartChristoffel h β i j k z := by
    simpa only [Filter.EventuallyEq,eventually_all] using hc
  have hd : ∀ᶠ z in 𝓝 y, ∀ i j k : Idx,
      fderiv ℝ (chartChristoffel g α i j k) z = fderiv ℝ (chartChristoffel h β i j k) z := by
    simp only [eventually_all]; exact fun i j k => (hc i j k).fderiv
  intro i j k l
  filter_upwards [hc',hd] with z hz hdz
  simp only [chartRiemannTensor_def,partialDeriv,hdz,hz]

theorem ricci_germ
    (hg : ∀ i j : Idx, chartGramOnE g α i j =ᶠ[𝓝 y] chartGramOnE h β i j) :
    ∀ i j : Idx, chartRicciTensor g α i j =ᶠ[𝓝 y] chartRicciTensor h β i j := by
  have hh : ∀ᶠ z in 𝓝 y, ∀ i j k l : Idx,
      chartRiemannTensor g α i j k l z = chartRiemannTensor h β i j k l z := by
    simpa only [Filter.EventuallyEq,eventually_all] using riemann_germ g h α β hg
  intro i j
  filter_upwards [hh] with z hz
  simp only [chartRicciTensor_def,hz]

theorem metricMatrix_germ
    (hg : ∀ i j : Idx, chartGramOnE g α i j =ᶠ[𝓝 y] chartGramOnE h β i j) :
    localMetricMatrix g α =ᶠ[𝓝 y] localMetricMatrix h β := by
  have hh : ∀ᶠ z in 𝓝 y, ∀ i j : Idx, chartGramOnE g α i j z = chartGramOnE h β i j z := by
    simpa only [Filter.EventuallyEq,eventually_all] using hg
  filter_upwards [hh] with z hz
  rw [localMetricMatrix_native,localMetricMatrix_native]
  congr 2
  ext i j; exact hz i j

variable [T2Space M] [T2Space N]

theorem connectionForm_germ
    (hα : y ∈ (extChartAt (model 3) α).target) (hβ : y ∈ (extChartAt (model 3) β).target)
    (hg : ∀ i j : Idx, chartGramOnE g α i j =ᶠ[𝓝 y] chartGramOnE h β i j) :
    localConnectionForm g α =ᶠ[𝓝 y] localConnectionForm h β := by
  have hh : ∀ᶠ z in 𝓝 y, ∀ i j k : Idx, chartChristoffel g α i j k z = chartChristoffel h β i j k z := by
    simpa only [Filter.EventuallyEq,eventually_all] using christoffel_germ g h α β hg
  filter_upwards [hh,(isOpen_extChartAt_target α).mem_nhds hα,
    (isOpen_extChartAt_target β).mem_nhds hβ] with z hz hzα hzβ
  rw [localConnectionForm_eq_basisBilinear g α hzα,localConnectionForm_eq_basisBilinear h β hzβ]
  congr 1; funext i j k; exact hz i j k

theorem ricciEndomorphism_germ
    (hα : y ∈ (extChartAt (model 3) α).target) (hβ : y ∈ (extChartAt (model 3) β).target)
    (hg : ∀ i j : Idx, chartGramOnE g α i j =ᶠ[𝓝 y] chartGramOnE h β i j) :
    localRicciEndomorphism g α =ᶠ[𝓝 y] localRicciEndomorphism h β := by
  have hi : ∀ᶠ z in 𝓝 y, ∀ i j : Idx, chartInvGramOnE g α i j z = chartInvGramOnE h β i j z := by
    simpa only [Filter.EventuallyEq,eventually_all] using inverseGram_germ g h α β hg
  have hr : ∀ᶠ z in 𝓝 y, ∀ i j : Idx, chartRicciTensor g α i j z = chartRicciTensor h β i j z := by
    simpa only [Filter.EventuallyEq,eventually_all] using ricci_germ g h α β hg
  filter_upwards [hi,hr,(isOpen_extChartAt_target α).mem_nhds hα,
    (isOpen_extChartAt_target β).mem_nhds hβ] with z hi hr hzα hzβ
  have he (i : Idx) : localRicciEndomorphism g α z (chartModelBasis E i) =
      localRicciEndomorphism h β z (chartModelBasis E i) := by
    apply (chartModelBasis E).repr.injective; ext k
    rw [localRicciEndomorphism_native g α hzα,localRicciEndomorphism_native h β hzβ]
    simp only [hi,hr]
  ext v
  rw [← (chartModelBasis E).sum_repr v]
  simp only [map_sum,map_smul,he]

end BryantVerification.CGHCoordinates
