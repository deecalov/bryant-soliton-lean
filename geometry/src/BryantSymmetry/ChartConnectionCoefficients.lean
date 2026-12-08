import BryantSymmetry.ChartVectorTest
import DifferentialGeometry.Analysis.Integration.Measure.Chart.Density

/-! Explicit smooth flux and value coefficients of the weak connection system. -/
noncomputable section
set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology BigOperators Matrix

namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Integral.Measure DifferentialGeometry.Tensor.Coordinates
open BryantVerification.UpstreamAdapter BryantVerification.Killing
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
set_option maxHeartbeats 900000

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]
local notation "Base" => Model 3
local notation "Dim" => Module.finrank ℝ Base
local notation "Euc" => EuclideanSpace ℝ (Fin Dim)
private local instance : NeZero Dim := ⟨by simp [Model]⟩
private local instance : IsBoundedSMul ℝ (Base →L[ℝ] Base →L[ℝ] Base) :=
  NormedSpace.toIsBoundedSMul (𝕜 := ℝ) (E := Base →L[ℝ] Base →L[ℝ] Base)

def chartEnergyWeight (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (α : M) (z : Euc) : ℝ :=
  chartDensity g α (energyChartPoint α z) * Real.exp (-f (energyChartPoint α z))

def chartTestCovariant (g : SmoothRiemannianMetric (model 3) M) (α : M)
    (ψ : Euc → Base) (z : Euc) (i : Fin 3) : Base :=
  fderiv ℝ ψ z (toEuclidean (localModelBasis i)) +
    localConnectionForm g α ((toEuclidean (E := Base)).symm z) (localModelBasis i) (ψ z)

def chartEnergySlope (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (α : M) (ψ : Euc → Base) (i k : Fin 3) (z : Euc) : ℝ :=
  chartEnergyWeight g f α z * ∑ j : Fin 3, ∑ l : Fin 3,
    (localMetricMatrix g α ((toEuclidean (E := Base)).symm z))⁻¹ i j *
      localMetricMatrix g α ((toEuclidean (E := Base)).symm z) k l * chartTestCovariant g α ψ z j l

def chartEnergyValueCoeff (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (α : M) (ψ : Euc → Base) (k : Fin 3) (z : Euc) : ℝ :=
  ∑ i : Fin 3, ∑ l : Fin 3, chartEnergySlope g f α ψ i l z *
    localConnectionForm g α ((toEuclidean (E := Base)).symm z) (localModelBasis i) (localModelBasis k) l

def chartEnergyDerivCoeff (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (α : M) (ψ : Euc → Base) (k : Fin 3) (m : Fin Dim) (z : Euc) : ℝ :=
  ∑ i : Fin 3, chartEnergySlope g f α ψ i k z * toEuclidean (localModelBasis i) m

omit [T2Space M] in
theorem chartEnergyWeight_smooth (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (α : M) :
    ContDiffOn ℝ ∞ (chartEnergyWeight g f α)
      (toEuclidean (E := Base) '' (extChartAt (model 3) α).target) := by
  have hmap : MapsTo (toEuclidean (E := Base)).symm
      (toEuclidean (E := Base) '' (extChartAt (model 3) α).target) (extChartAt (model 3) α).target := by
    rintro z ⟨y, hy, rfl⟩
    simpa using hy
  have hρ := (chartDensityOnE_contDiffOn g α).comp
    (toEuclidean (E := Base)).symm.contDiff.contDiffOn hmap
  have hf := (scalarOnE_contDiffOn α f.contMDiff).comp
    (toEuclidean (E := Base)).symm.contDiff.contDiffOn hmap
  exact hρ.mul (Real.contDiff_exp.comp_contDiffOn hf.neg)

theorem chartTestCovariant_smooth (g : SmoothRiemannianMetric (model 3) M)
    (α : M) {ψ : Euc → Base} (hψ : ContDiff ℝ ∞ ψ) (i : Fin 3) :
    ContDiffOn ℝ ∞ (fun z => chartTestCovariant g α ψ z i)
      (toEuclidean (E := Base) '' (extChartAt (model 3) α).target) := by
  have hΓ : ContDiffOn ℝ ∞ (fun z => localConnectionForm g α ((toEuclidean (E := Base)).symm z))
      (toEuclidean (E := Base) '' (extChartAt (model 3) α).target) := by
    intro z hz
    have hy : (toEuclidean (E := Base)).symm z ∈ (extChartAt (model 3) α).target := by
      obtain ⟨y, hy, rfl⟩ := hz
      simpa using hy
    exact ((localConnectionForm_smoothAt g α hy).comp z
      (toEuclidean (E := Base)).symm.contDiff.contDiffAt).contDiffWithinAt
  have hd : ContDiff ℝ ∞ (fun z => fderiv ℝ ψ z (toEuclidean (localModelBasis i))) :=
    (hψ.fderiv_right (m := ∞) (by rw [ENat.coe_top_add_one])).clm_apply contDiff_const
  exact hd.contDiffOn.add ((hΓ.clm_apply contDiffOn_const).clm_apply hψ.contDiffOn)

theorem chartEnergySlope_smooth (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (α : M) {ψ : Euc → Base} (hψ : ContDiff ℝ ∞ ψ) (i k : Fin 3) :
    ContDiffOn ℝ ∞ (chartEnergySlope g f α ψ i k)
      (toEuclidean (E := Base) '' (extChartAt (model 3) α).target) := by
  have hG (k l : Fin 3) : ContDiffOn ℝ ∞
      (fun z => localMetricMatrix g α ((toEuclidean (E := Base)).symm z) k l)
      (toEuclidean (E := Base) '' (extChartAt (model 3) α).target) := by
    intro z hz
    obtain ⟨y, hy, rfl⟩ := hz
    exact ((energy_localMetricMatrix_smoothAt g α k l (by simpa using hy)).comp _
      (toEuclidean (E := Base)).symm.contDiff.contDiffAt).contDiffWithinAt
  have hI (i j : Fin 3) : ContDiffOn ℝ ∞
      (fun z => (localMetricMatrix g α ((toEuclidean (E := Base)).symm z))⁻¹ i j)
      (toEuclidean (E := Base) '' (extChartAt (model 3) α).target) := by
    intro z hz
    obtain ⟨y, hy, rfl⟩ := hz
    exact ((local_inverseMetric_smoothAt g α (by simpa using hy) i j).comp _
      (toEuclidean (E := Base)).symm.contDiff.contDiffAt).contDiffWithinAt
  exact (chartEnergyWeight_smooth g f α).mul (ContDiffOn.sum fun j _ => ContDiffOn.sum fun l _ =>
    ((hI i j).mul (hG k l)).mul (contDiffOn_pi.mp (chartTestCovariant_smooth g α hψ j) l))

theorem chartEnergyValueCoeff_smooth (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (α : M) {ψ : Euc → Base} (hψ : ContDiff ℝ ∞ ψ) (k : Fin 3) :
    ContDiffOn ℝ ∞ (chartEnergyValueCoeff g f α ψ k)
      (toEuclidean (E := Base) '' (extChartAt (model 3) α).target) := by
  apply ContDiffOn.sum
  intro i _
  apply ContDiffOn.sum
  intro l _
  apply (chartEnergySlope_smooth g f α hψ i l).mul
  intro z hz
  obtain ⟨y, hy, rfl⟩ := hz
  exact (contDiffAt_pi.mp ((((localConnectionForm_smoothAt g α (by simpa using hy)).comp _
    (toEuclidean (E := Base)).symm.contDiff.contDiffAt).clm_apply contDiffAt_const).clm_apply
      contDiffAt_const) l).contDiffWithinAt

theorem chartEnergyDerivCoeff_smooth (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (α : M) {ψ : Euc → Base} (hψ : ContDiff ℝ ∞ ψ)
    (k : Fin 3) (m : Fin Dim) :
    ContDiffOn ℝ ∞ (chartEnergyDerivCoeff g f α ψ k m)
      (toEuclidean (E := Base) '' (extChartAt (model 3) α).target) :=
  ContDiffOn.sum fun i _ => (chartEnergySlope_smooth g f α hψ i k).mul contDiffOn_const

end BryantVerification.VectorTransport
