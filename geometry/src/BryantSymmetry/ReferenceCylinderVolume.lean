import BryantSymmetry.CylinderTrialField
import DifferentialGeometry.Geometry.Measure.Product
import DifferentialGeometry.Analysis.Elliptic.Operator.ChartMeasureEquiv
import DifferentialGeometry.Analysis.Integration.Measure.PullbackCross

/-! The unit cylinder metric on the manifold and the chart formula of its volume.

To turn an integral over a chart of the manifold into an integral over the sphere and the
axis, the unit cylinder metric `round + dz²` is carried to the manifold by the
identification `e` (`supRefMetric`, in the supnorm model).

* Its inner product of two carried vectors is the cylinder inner product
  (`supRefMetric_inner_supPush`).
* Its volume is the image of the product of the area of the sphere and the length of the axis
  (`integral_supRefMetric`).
* In a chart, the Lebesgue integral of its density times a function supported in the chart is
  a fixed positive multiple of the integral over the sphere and the axis
  (`chart_slice_integral`). The multiple `modelVolumeFactor` compares the Lebesgue measure of
  the supnorm model with the Haar measure of the chart frame. -/
noncomputable section
set_option autoImplicit false
open Bundle Manifold Set Filter MeasureTheory
open scoped Manifold ContDiff Topology
universe u
namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.Geometry.Operator DifferentialGeometry.Tensor.Coordinates
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood.FiniteHorn
open DifferentialGeometry.PDE.RicciFlow.Surgery.Topology
open DifferentialGeometry.Geometry.Metric DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open DifferentialGeometry.Integral.Measure
open BryantVerification.CylinderGradient
open BryantVerification.ParabolicLp BryantVerification.Killing
open BryantVerification.CGHCoordinates BryantVerification.UpstreamAdapter BryantVerification.Symmetry
open BryantVerification.CylinderVector BryantVerification.Angular
set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "E2" => EuclideanSpace ℝ (Fin 2)
private local instance : Fact (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3)) = 2+1) := ⟨by simp⟩
private local instance : MeasurableSpace SpatialNeckSphere := borel SpatialNeckSphere
private local instance : BorelSpace SpatialNeckSphere := ⟨rfl⟩

/-! ### Measures on equal measurable spaces -/

theorem integral_cast_measure {X : Type*} {m₁ m₂ : MeasurableSpace X} (hm : m₁ = m₂)
    (μ : @Measure X m₁) (f : X → ℝ) :
    ∫ x, f x ∂(cast (congrArg (fun m : MeasurableSpace X => @Measure X m) hm) μ) =
      ∫ x, f x ∂μ := by
  cases hm
  rfl

theorem map_cast_measure {X Y : Type*} {m₁ m₂ : MeasurableSpace X} [MeasurableSpace Y]
    (hm : m₁ = m₂) (μ : @Measure X m₁) (f : X → Y) :
    Measure.map f (cast (congrArg (fun m : MeasurableSpace X => @Measure X m) hm) μ) =
      @Measure.map X Y m₁ _ f μ := by
  cases hm
  rfl

theorem isAddHaarMeasure_cast {G : Type*} [AddGroup G] [TopologicalSpace G]
    {m₁ m₂ : MeasurableSpace G} (hm : m₁ = m₂) (μ : @Measure G m₁)
    (h : @Measure.IsAddHaarMeasure G _ _ m₁ μ) :
    @Measure.IsAddHaarMeasure G _ _ m₂
      (cast (congrArg (fun m : MeasurableSpace G => @Measure G m) hm) μ) := by
  cases hm
  exact h

/-! ### Lebesgue measure and the chart Haar measure of the supnorm model -/

theorem model_borel_eq :
    (borel (Model 3) : MeasurableSpace (Model 3)) = (inferInstance : MeasurableSpace (Model 3)) :=
  (BorelSpace.measurable_eq (α := Model 3)).symm

/-- The chart Haar measure of the supnorm model, on the product measurable space. -/
def modelHaarPi : Measure (Model 3) :=
  cast (congrArg (fun m : MeasurableSpace (Model 3) => @Measure (Model 3) m) model_borel_eq)
    (modelHaar (E := Model 3))

instance modelHaarPi_isAddHaarMeasure : Measure.IsAddHaarMeasure modelHaarPi :=
  isAddHaarMeasure_cast model_borel_eq _ (modelHaar_isAddHaarMeasure (E := Model 3))

/-- The factor between the Lebesgue measure of the supnorm model and its chart Haar
measure. -/
def modelVolumeFactor : ℝ :=
  (Measure.addHaarScalarFactor (volume : Measure (Model 3)) modelHaarPi : NNReal)

theorem modelVolumeFactor_pos : 0 < modelVolumeFactor := by
  unfold modelVolumeFactor
  exact_mod_cast Measure.addHaarScalarFactor_pos_of_isAddHaarMeasure
    (volume : Measure (Model 3)) modelHaarPi

/-- Lebesgue integral of a continuous compactly supported function through the chart Haar
measure. -/
theorem integral_volume_eq_modelHaar {g : Model 3 → ℝ} (hg : Continuous g)
    (hc : HasCompactSupport g) :
    ∫ y, g y ∂(volume : Measure (Model 3)) =
      modelVolumeFactor * ∫ y, g y ∂(modelHaar (E := Model 3)) := by
  rw [Measure.integral_isAddLeftInvariant_eq_smul_of_hasCompactSupport
    (volume : Measure (Model 3)) modelHaarPi hg hc, integral_smul_nnreal_measure]
  unfold modelHaarPi
  rw [integral_cast_measure model_borel_eq]
  rfl

/-! ### The unit cylinder metric on the manifold -/

section Manifold

variable {N : Type*} [TopologicalSpace N] [ChartedSpace (EuclideanSpace ℝ (Fin 3)) N]
  [IsManifold I3 ∞ N] [T2Space N] [SigmaCompactSpace N]

attribute [local instance] cghSupCharted cghSup_isManifold

private local instance : MeasurableSpace N := borel N
private local instance : BorelSpace N := ⟨rfl⟩

variable (e : SpatialNeckCylinder ≃ₘ⟮SpatialNeckCylinderModel, I3⟯ N)

/-- The unit cylinder metric carried to the manifold. -/
def refCylMetric : SmoothRiemannianMetric I3 N :=
  Diffeomorph.pullbackMetricCross (cylinderMetric roundAngularMetric) e.symm

/-- The unit cylinder metric on the manifold, in the supnorm model. -/
def supRefMetric : SmoothRiemannianMetric (model 3) N :=
  supMetric (refCylMetric e)

omit [SigmaCompactSpace N] in
/-- **The reference inner product of two carried vectors is the cylinder inner product.** -/
theorem supRefMetric_inner_supPush (x : N)
    (a b : TangentSpace SpatialNeckCylinderModel (e.symm x)) :
    (supRefMetric e).inner x (supPush e x a) (supPush e x b) =
      (cylinderMetric roundAngularMetric).inner (e.symm x) a b := by
  have h1 : ∀ v : TangentSpace SpatialNeckCylinderModel (e.symm x),
      mfderiv (model 3) I3 (cghSupEquiv N) x (supPush e x v) =
        (mfderiv I3 SpatialNeckCylinderModel e.symm x).inverse v := fun v =>
    (diffeomorph_derivative_isInvertible (cghSupEquiv N) x).self_apply_inverse _
  have h2 : ∀ v : TangentSpace SpatialNeckCylinderModel (e.symm x),
      mfderiv I3 SpatialNeckCylinderModel e.symm x
        ((mfderiv I3 SpatialNeckCylinderModel e.symm x).inverse v) = v := fun v =>
    (diffeomorph_derivative_isInvertible e.symm x).self_apply_inverse v
  have hs : (supRefMetric e).inner x (supPush e x a) (supPush e x b) =
      (refCylMetric e).inner x (mfderiv (model 3) I3 (cghSupEquiv N) x (supPush e x a))
        (mfderiv (model 3) I3 (cghSupEquiv N) x (supPush e x b)) :=
    Diffeomorph.pullbackMetricCross_inner (refCylMetric e) (cghSupEquiv N) x _ _
  rw [hs, h1, h1]
  have hr : (refCylMetric e).inner x
      ((mfderiv I3 SpatialNeckCylinderModel e.symm x).inverse a)
      ((mfderiv I3 SpatialNeckCylinderModel e.symm x).inverse b) =
      (cylinderMetric roundAngularMetric).inner (e.symm x)
        (mfderiv I3 SpatialNeckCylinderModel e.symm x
          ((mfderiv I3 SpatialNeckCylinderModel e.symm x).inverse a))
        (mfderiv I3 SpatialNeckCylinderModel e.symm x
          ((mfderiv I3 SpatialNeckCylinderModel e.symm x).inverse b)) :=
    Diffeomorph.pullbackMetricCross_inner (cylinderMetric roundAngularMetric) e.symm x _ _
  rw [hr, h2, h2]

/-- **The volume of the reference metric is the area of the sphere times the length of the
axis.** -/
theorem integral_supRefMetric {F : N → ℝ} (hF : Continuous F) (hc : HasCompactSupport F) :
    ∫ x, F x ∂(riemannianVolumeMeasure (I := model 3) (M := N) (supRefMetric e)) =
      ∫ θ, ∫ ζ, F (e (θ, ζ)) ∂(volume : Measure ℝ)
        ∂(riemannianVolumeMeasure (I := 𝓡 2) (M := SpatialNeckSphere) roundAngularMetric) := by
  have hμ : IsFiniteMeasure (riemannianVolumeMeasure (I := 𝓡 2) (M := SpatialNeckSphere)
      roundAngularMetric) :=
    riemannianVolumeMeasure_isFiniteMeasure_of_compactSpace roundAngularMetric
  have h1 : riemannianVolumeMeasure (I := model 3) (M := N) (supRefMetric e) =
      Measure.map ((cghSupEquiv N).symm : N → N)
        (riemannianVolumeMeasure (I := I3) (M := N) (refCylMetric e)) :=
    riemannianVolumeMeasure_pullback_cross (refCylMetric e) (cghSupEquiv N)
  have hid : ((cghSupEquiv N).symm : N → N) = id := rfl
  rw [hid, Measure.map_id] at h1
  have h2 : riemannianVolumeMeasure (I := I3) (M := N) (refCylMetric e) =
      @Measure.map SpatialNeckCylinder N (borel SpatialNeckCylinder) _
        (e.symm.symm : SpatialNeckCylinder → N)
        (riemannianVolumeMeasure (I := SpatialNeckCylinderModel) (M := SpatialNeckCylinder)
          (cylinderMetric roundAngularMetric)) :=
    riemannianVolumeMeasure_pullback_cross (cylinderMetric roundAngularMetric) e.symm
  have hp (y : SpatialNeckSphere) (s : ℝ) (v w : TangentSpace (𝓡 2) y) (r t : ℝ) :
      (cylinderMetric roundAngularMetric).inner (y, s) (v, r) (w, t) =
        roundAngularMetric.inner y v w + r * t := by
    change (cylinderMetric roundAngularMetric).inner (y, s)
      ((show EuclideanSpace ℝ (Fin 2) from v), r)
      ((show EuclideanSpace ℝ (Fin 2) from w), t) = _
    exact cylinderMetric_inner _ (y, s) _ _
  have h3 := riemannianVolumeMeasure_product_real_of_inner_eq roundAngularMetric
    (cylinderMetric roundAngularMetric) hp
  rw [h1, h2, h3, map_cast_measure (BorelSpace.measurable_eq (α := SpatialNeckSphere × ℝ))]
  have hem : Measurable (e.symm.symm : SpatialNeckCylinder → N) :=
    e.symm.symm.continuous.measurable
  rw [integral_map hem.aemeasurable hF.aestronglyMeasurable]
  have hcomp : HasCompactSupport (fun q : SpatialNeckCylinder => F (e.symm.symm q)) :=
    hc.comp_isClosedEmbedding e.symm.symm.toHomeomorph.isClosedEmbedding
  have hint : Integrable (fun q : SpatialNeckCylinder => F (e.symm.symm q))
      ((riemannianVolumeMeasure (I := 𝓡 2) (M := SpatialNeckSphere) roundAngularMetric).prod
        (volume : Measure ℝ)) :=
    (hF.comp e.symm.symm.continuous).integrable_of_hasCompactSupport hcomp
  rw [integral_prod _ hint]
  rfl

/-- **The chart formula.** For a continuous function with compact support inside a chart,
the Lebesgue integral over the chart of the reference density times the function is a fixed
multiple of its integral over the sphere and the axis. -/
theorem chart_slice_integral (α : N) {F : N → ℝ} (hF : Continuous F)
    (hc : HasCompactSupport F) (hs : tsupport F ⊆ (chartAt (Model 3) α).source) :
    ∫ y, chartDensity (supRefMetric e) α ((extChartAt (model 3) α).symm y) *
        F ((extChartAt (model 3) α).symm y) *
        Set.indicator (extChartAt (model 3) α).target (fun _ => (1 : ℝ)) y
        ∂(volume : Measure (Model 3)) =
      modelVolumeFactor * ∫ θ, ∫ ζ, F (e (θ, ζ)) ∂(volume : Measure ℝ)
        ∂(riemannianVolumeMeasure (I := 𝓡 2) (M := SpatialNeckSphere) roundAngularMetric) := by
  have hopen : IsOpen (extChartAt (model 3) α).target := isOpen_extChartAt_target (I := model 3) α
  have hsrc : (extChartAt (model 3) α).source = (chartAt (Model 3) α).source :=
    extChartAt_source (I := model 3) α
  have hbase : (trivializationAt (Model 3) (TangentSpace (model 3)) α).baseSet =
      (chartAt (Model 3) α).source := rfl
  -- the compact image of the support
  have hK : IsCompact ((extChartAt (model 3) α) '' tsupport F) :=
    hc.image_of_continuousOn ((continuousOn_extChartAt (I := model 3) α).mono
      (by rw [hsrc]; exact hs))
  have hzero : ∀ y, y ∉ (extChartAt (model 3) α) '' tsupport F →
      chartDensity (supRefMetric e) α ((extChartAt (model 3) α).symm y) *
        F ((extChartAt (model 3) α).symm y) *
        Set.indicator (extChartAt (model 3) α).target (fun _ => (1 : ℝ)) y = 0 := by
    intro y hy
    by_cases hyt : y ∈ (extChartAt (model 3) α).target
    · have hx : (extChartAt (model 3) α).symm y ∉ tsupport F := by
        intro hx
        exact hy ⟨_, hx, (extChartAt (model 3) α).right_inv hyt⟩
      rw [image_eq_zero_of_notMem_tsupport hx, mul_zero, zero_mul]
    · rw [indicator_of_notMem hyt, mul_zero]
  have hcont : Continuous (fun y => chartDensity (supRefMetric e) α
      ((extChartAt (model 3) α).symm y) * F ((extChartAt (model 3) α).symm y) *
      Set.indicator (extChartAt (model 3) α).target (fun _ => (1 : ℝ)) y) := by
    rw [continuous_iff_continuousAt]
    intro y
    by_cases hyt : y ∈ (extChartAt (model 3) α).target
    · have hon : ContinuousOn (fun y => chartDensity (supRefMetric e) α
          ((extChartAt (model 3) α).symm y) * F ((extChartAt (model 3) α).symm y))
          (extChartAt (model 3) α).target := by
        have hd : ContinuousOn (fun y => chartDensity (supRefMetric e) α
            ((extChartAt (model 3) α).symm y)) (extChartAt (model 3) α).target :=
          (chartDensity_continuousOn (supRefMetric e) α).comp
            (continuousOn_extChartAt_symm (I := model 3) α) (fun y hy => by
              rw [hbase, ← hsrc]
              exact (extChartAt (model 3) α).map_target hy)
        exact hd.mul (hF.comp_continuousOn (continuousOn_extChartAt_symm (I := model 3) α))
      refine (hon.continuousAt (hopen.mem_nhds hyt)).congr ?_
      filter_upwards [hopen.mem_nhds hyt] with y' hy'
      rw [indicator_of_mem hy', mul_one]
    · have hy : y ∉ (extChartAt (model 3) α) '' tsupport F := by
        rintro ⟨x, hx, rfl⟩
        exact hyt ((extChartAt (model 3) α).map_source (by rw [hsrc]; exact hs hx))
      refine (continuousAt_const (y := (0 : ℝ))).congr ?_
      filter_upwards [hK.isClosed.isOpen_compl.mem_nhds hy] with y' hy'
      exact (hzero y' hy').symm
  have hcs : HasCompactSupport (fun y => chartDensity (supRefMetric e) α
      ((extChartAt (model 3) α).symm y) * F ((extChartAt (model 3) α).symm y) *
      Set.indicator (extChartAt (model 3) α).target (fun _ => (1 : ℝ)) y) :=
    HasCompactSupport.intro hK hzero
  rw [integral_volume_eq_modelHaar hcont hcs,
    ← DifferentialGeometry.Analysis.Laplacian.ChartMeasureEquiv.integral_riemannianVolumeMeasure_eq_modelHaar_chartTarget_indicator_of_hasCompactSupport
      (supRefMetric e) α hF hc hs,
    integral_supRefMetric e hF hc]

end Manifold

end BryantVerification.VectorTransport
