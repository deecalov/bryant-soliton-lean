import BryantSymmetry.ChartLocalWeak
import BryantSymmetry.SphereFrameExtension

/-! Reading a field of a chart on the cylinder, and continuity of the rough field.

`chartReading e T α y c` is the unit cylinder inner product of a section `T` of the cylinder
with the vector of chart coordinates `c` at the chart point `y`, computed on the manifold
with the reference metric. It is continuous in `(y, c)` on the chart.

If a rough field `(W, u)` of the sphere is read from a continuous field `v` of a chart
(`cylVector e α y (v z) = (W t θ, u t θ)` on a compact set `K`), then near every point
`(t₀, θ₀)` whose chart point at some axial height lies in the interior of `K`, the pairings
`⟨W t θ, Y θ⟩` with smooth fields and the function `u t θ` are continuous in `(t, θ)`
(`rough_continuousAt_of_chart`). -/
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
local notation "ST" => WithLp 2 (ℝ × E3)
private local instance : Fact (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3)) = 2+1) := ⟨by simp⟩
private local instance : ∀ y : SpatialNeckSphere, NormedAddCommGroup (TangentSpace (𝓡 2) y) :=
  fun _ => inferInstanceAs (NormedAddCommGroup (EuclideanSpace ℝ (Fin 2)))
private local instance : ∀ y : SpatialNeckSphere, NormedSpace ℝ (TangentSpace (𝓡 2) y) :=
  fun _ => inferInstanceAs (NormedSpace ℝ (EuclideanSpace ℝ (Fin 2)))

section Manifold

variable {N : Type*} [TopologicalSpace N] [ChartedSpace (EuclideanSpace ℝ (Fin 3)) N]
  [IsManifold I3 ∞ N] [T2Space N]

attribute [local instance] cghSupCharted cghSup_isManifold

variable (e : SpatialNeckCylinder ≃ₘ⟮SpatialNeckCylinderModel, I3⟯ N)

/-- The unit cylinder inner product of a section with the vector of chart coordinates `c` at
the chart point `y`, through the reference metric. -/
def chartReading (T : CylinderSection) (α : N) (y c : Model 3) : ℝ :=
  (supRefMetric e).inner ((extChartAt (model 3) α).symm y)
    (supCylField e T ((extChartAt (model 3) α).symm y))
    (trivFromE (model 3) α ((extChartAt (model 3) α).symm y) c)

omit [T2Space N] in
/-- The carried image of the vector read on the cylinder is the vector of the chart. -/
theorem supPush_cylVector (α : N) (y c : Model 3) :
    supPush e ((extChartAt (model 3) α).symm y) (cylVector e α y c) =
      trivFromE (model 3) α ((extChartAt (model 3) α).symm y) c := by
  unfold supPush cylVector
  rw [(diffeomorph_derivative_isInvertible e.symm
    ((extChartAt (model 3) α).symm y)).inverse_apply_self]
  have h2 := (diffeomorph_derivative_isInvertible (cghSupEquiv N)
    ((extChartAt (model 3) α).symm y)).inverse_apply_self
    (trivFromE (model 3) α ((extChartAt (model 3) α).symm y) c)
  rw [cghSupEquiv_mfderiv] at h2
  rw [cghSupEquiv_mfderiv]
  exact h2

/-- **The reading is the cylinder inner product with the vector read on the cylinder.** -/
theorem chartReading_eq (T : CylinderSection) (α : N) (y c : Model 3) :
    chartReading e T α y c =
      (cylinderMetric roundAngularMetric).inner (e.symm ((extChartAt (model 3) α).symm y))
        (T (e.symm ((extChartAt (model 3) α).symm y))) (cylVector e α y c) := by
  unfold chartReading
  rw [supCylField_apply, ← supPush_cylVector, supRefMetric_inner_supPush]

/-- The reading is continuous in the chart point and the coordinates. -/
theorem chartReading_continuousOn (T : CylinderSection) (α : N) :
    ContinuousOn (fun p : Model 3 × Model 3 => chartReading e T α p.1 p.2)
      ((extChartAt (model 3) α).target ×ˢ univ) := by
  have hopen : IsOpen (extChartAt (model 3) α).target := isOpen_extChartAt_target (I := model 3) α
  -- the coefficients of the reading
  have hA : ∀ k : Fin 3, ContinuousOn (fun y : Model 3 =>
      (supRefMetric e).inner ((extChartAt (model 3) α).symm y)
        (supCylField e T ((extChartAt (model 3) α).symm y))
        (trivFromE (model 3) α ((extChartAt (model 3) α).symm y) (localModelBasis k)))
      (extChartAt (model 3) α).target := by
    intro k y hy
    have hi : ContDiffAt ℝ ∞ (fun y => ∑ l, localVectorCoordinates α (supCylField e T) y l *
        localMetricMatrix (supRefMetric e) α y l k) y :=
      ContDiffAt.sum fun l _ =>
        (contDiffAt_pi.1 (localVectorCoordinates_smoothAt α (supCylField e T)
          (supCylField e T).contMDiff hy) l).mul
          (localMetricMatrix_contDiffAt (supRefMetric e) α l k hy)
    refine (hi.continuousAt.congr ?_).continuousWithinAt
    filter_upwards [hopen.mem_nhds hy] with y' hy'
    exact (refInner_coordinate (supRefMetric e) (supCylField e T) α k hy').symm
  have hlin : ∀ p : Model 3 × Model 3, chartReading e T α p.1 p.2 =
      ∑ k, p.2 k * (supRefMetric e).inner ((extChartAt (model 3) α).symm p.1)
        (supCylField e T ((extChartAt (model 3) α).symm p.1))
        (trivFromE (model 3) α ((extChartAt (model 3) α).symm p.1) (localModelBasis k)) := by
    intro p
    unfold chartReading
    have hc : trivFromE (model 3) α ((extChartAt (model 3) α).symm p.1) p.2 =
        ∑ k, p.2 k • trivFromE (model 3) α ((extChartAt (model 3) α).symm p.1)
          (localModelBasis k) := by
      have h := congrArg (trivFromE (model 3) α ((extChartAt (model 3) α).symm p.1))
        (localModelBasis_sum p.2)
      simpa only [map_sum, map_smul] using h.symm
    rw [hc, map_sum]
    refine Finset.sum_congr rfl fun k _ => ?_
    rw [map_smul, smul_eq_mul]
  rw [show (fun p : Model 3 × Model 3 => chartReading e T α p.1 p.2) = fun p =>
      ∑ k, p.2 k * (supRefMetric e).inner ((extChartAt (model 3) α).symm p.1)
        (supCylField e T ((extChartAt (model 3) α).symm p.1))
        (trivFromE (model 3) α ((extChartAt (model 3) α).symm p.1) (localModelBasis k))
    from funext hlin]
  refine continuousOn_finsetSum _ fun k _ => ?_
  exact (((continuous_apply k).comp continuous_snd).continuousOn).mul
    ((hA k).comp continuous_fst.continuousOn (fun p hp => hp.1))

/-- **Continuity of the rough field read from a chart.** -/
theorem rough_continuousAt_of_chart {α : N} {b : OrthonormalBasis (Fin 3) ℝ E3} {τ : ℝ}
    {y₀ : Model 3} {K : Set ST} {v : ST → Model 3}
    (hchart : ∀ z ∈ K, (shiftedRealCoordinates b τ y₀ z).2 ∈ (extChartAt (model 3) α).target)
    (hv : ContinuousOn v K)
    (W : ℝ → RoughSphereVector) (u : ℝ → SpatialNeckSphere → ℝ)
    (hrep : ∀ z ∈ K, (cylVector e α (shiftedRealCoordinates b τ y₀ z).2 (v z) : E2 × ℝ) =
      (W (shiftedRealCoordinates b τ y₀ z).1
        (e.symm ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ y₀ z).2)).1,
      u (shiftedRealCoordinates b τ y₀ z).1
        (e.symm ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ y₀ z).2)).1))
    {t₀ : ℝ} {θ₀ : SpatialNeckSphere} {ζ₀ : ℝ}
    (hsrc : e (θ₀, ζ₀) ∈ (chartAt (Model 3) α).source)
    (hint : (shiftedRealHomeomorph b τ y₀).symm (t₀, extChartAt (model 3) α (e (θ₀, ζ₀))) ∈
      interior K) :
    (∀ Y : SphereVector, ContinuousAt (fun p : ℝ × SpatialNeckSphere =>
      roundAngularMetric.inner p.2 (W p.1 p.2) (Y p.2)) (t₀, θ₀)) ∧
    ContinuousAt (fun p : ℝ × SpatialNeckSphere => u p.1 p.2) (t₀, θ₀) := by
  have hsrcE : (extChartAt (model 3) α).source = (chartAt (Model 3) α).source :=
    extChartAt_source (I := model 3) α
  have hopen : IsOpen (extChartAt (model 3) α).target := isOpen_extChartAt_target (I := model 3) α
  -- the point of space-time over `(t, θ)` at the axial height `ζ₀`
  let zmap : ℝ × SpatialNeckSphere → ST := fun p =>
    (shiftedRealHomeomorph b τ y₀).symm (p.1, extChartAt (model 3) α (e (p.2, ζ₀)))
  have hecont : ContinuousAt (fun p : ℝ × SpatialNeckSphere => e (p.2, ζ₀)) (t₀, θ₀) :=
    (e.continuous.comp (continuous_snd.prodMk continuous_const)).continuousAt
  have hycont : ContinuousAt (fun p : ℝ × SpatialNeckSphere =>
      extChartAt (model 3) α (e (p.2, ζ₀))) (t₀, θ₀) :=
    ContinuousAt.comp (f := fun p : ℝ × SpatialNeckSphere => e (p.2, ζ₀))
      (x := ((t₀, θ₀) : ℝ × SpatialNeckSphere))
      ((continuousOn_extChartAt (I := model 3) α).continuousAt
        ((isOpen_extChartAt_source (I := model 3) α).mem_nhds (by rw [hsrcE]; exact hsrc)))
      hecont
  have hzcont : ContinuousAt zmap (t₀, θ₀) :=
    ContinuousAt.comp (f := fun p : ℝ × SpatialNeckSphere =>
        ((p.1, extChartAt (model 3) α (e (p.2, ζ₀))) : ℝ × Model 3))
      (x := ((t₀, θ₀) : ℝ × SpatialNeckSphere))
      (shiftedRealHomeomorph b τ y₀).symm.continuous.continuousAt
      (continuousAt_fst.prodMk hycont)
  have hev : ∀ᶠ p in 𝓝 ((t₀, θ₀) : ℝ × SpatialNeckSphere), zmap p ∈ K ∧
      e (p.2, ζ₀) ∈ (chartAt (Model 3) α).source := by
    have h1 : ∀ᶠ p in 𝓝 ((t₀, θ₀) : ℝ × SpatialNeckSphere), zmap p ∈ interior K :=
      hzcont.eventually (isOpen_interior.mem_nhds hint)
    have h2 : ∀ᶠ p in 𝓝 ((t₀, θ₀) : ℝ × SpatialNeckSphere),
        e (p.2, ζ₀) ∈ (chartAt (Model 3) α).source :=
      hecont.eventually ((chartAt (Model 3) α).open_source.mem_nhds hsrc)
    filter_upwards [h1, h2] with p hp1 hp2
    exact ⟨interior_subset hp1, hp2⟩
  -- the coordinates of the point
  have hcoord : ∀ p : ℝ × SpatialNeckSphere, shiftedRealCoordinates b τ y₀ (zmap p) =
      (p.1, extChartAt (model 3) α (e (p.2, ζ₀))) := fun p =>
    (shiftedRealHomeomorph b τ y₀).apply_symm_apply _
  have hq : ∀ p : ℝ × SpatialNeckSphere, e (p.2, ζ₀) ∈ (chartAt (Model 3) α).source →
      (shiftedRealCoordinates b τ y₀ (zmap p)).1 = p.1 ∧
      (e.symm ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ y₀ (zmap p)).2)).1 =
        p.2 := by
    intro p hp
    rw [hcoord p]
    refine ⟨rfl, ?_⟩
    change (e.symm ((extChartAt (model 3) α).symm (extChartAt (model 3) α (e (p.2, ζ₀))))).1 = p.2
    rw [(extChartAt (model 3) α).left_inv (by rw [hsrcE]; exact hp), e.symm_apply_apply]
  -- continuity of a reading along the points
  have hread : ∀ T : CylinderSection, ContinuousAt (fun p : ℝ × SpatialNeckSphere =>
      chartReading e T α (shiftedRealCoordinates b τ y₀ (zmap p)).2 (v (zmap p))) (t₀, θ₀) := by
    intro T
    have hz₀ : zmap (t₀, θ₀) ∈ interior K := hint
    have hvz : ContinuousAt (fun p : ℝ × SpatialNeckSphere => v (zmap p)) (t₀, θ₀) :=
      ContinuousAt.comp (f := zmap) (x := ((t₀, θ₀) : ℝ × SpatialNeckSphere))
        (hv.continuousAt (mem_interior_iff_mem_nhds.mp hz₀)) hzcont
    have hyz : ContinuousAt (fun p : ℝ × SpatialNeckSphere =>
        (shiftedRealCoordinates b τ y₀ (zmap p)).2) (t₀, θ₀) :=
      hycont.congr (Eventually.of_forall fun p => by
        beta_reduce
        rw [hcoord p])
    have hR := (chartReading_continuousOn e T α).continuousAt
      (x := ((shiftedRealCoordinates b τ y₀ (zmap (t₀, θ₀))).2, v (zmap (t₀, θ₀))))
      ((hopen.prod isOpen_univ).mem_nhds
        ⟨hchart _ (interior_subset hz₀), mem_univ _⟩)
    exact ContinuousAt.comp (f := fun p : ℝ × SpatialNeckSphere =>
        (((shiftedRealCoordinates b τ y₀ (zmap p)).2, v (zmap p)) : Model 3 × Model 3))
      (x := ((t₀, θ₀) : ℝ × SpatialNeckSphere)) hR (hyz.prodMk hvz)
  -- the readings are the pairings of the rough field
  have hval : ∀ (T : CylinderSection) (z : ST), z ∈ K →
      chartReading e T α (shiftedRealCoordinates b τ y₀ z).2 (v z) =
      (cylinderMetric roundAngularMetric).inner
        (e.symm ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ y₀ z).2))
        (T (e.symm ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ y₀ z).2)))
        ((W (shiftedRealCoordinates b τ y₀ z).1
          (e.symm ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ y₀ z).2)).1,
        u (shiftedRealCoordinates b τ y₀ z).1
          (e.symm ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ y₀ z).2)).1) :
          E2 × ℝ) := by
    intro T z hz
    rw [chartReading_eq, hrep z hz]
  refine ⟨fun Y => ?_, ?_⟩
  · refine (hread (horizontalLift Y)).congr ?_
    filter_upwards [hev] with p hp
    obtain ⟨h1, h2⟩ := hq p hp.2
    rw [hval _ _ hp.1, cylinderMetric_inner, horizontalLift_apply]
    change roundAngularMetric.inner _ (Y _) (W _ _) + 0 * u _ _ = _
    rw [zero_mul, add_zero, roundAngularMetric.symm]
    have hG : ∀ (t t' : ℝ) (θ θ' : SpatialNeckSphere), t = t' → θ = θ' →
        roundAngularMetric.inner θ (W t θ) (Y θ) = roundAngularMetric.inner θ' (W t' θ') (Y θ') := by
      intro t t' θ θ' ht hθ
      subst ht
      subst hθ
      rfl
    exact hG _ _ _ _ h1 h2
  · refine (hread axisSection).congr ?_
    filter_upwards [hev] with p hp
    obtain ⟨h1, h2⟩ := hq p hp.2
    rw [hval _ _ hp.1, cylinderMetric_inner, axisSection_apply]
    change roundAngularMetric.inner _ (0 : TangentSpace (𝓡 2) _) (W _ _) + 1 * u _ _ = _
    rw [map_zero]
    change 0 + 1 * u _ _ = _
    rw [zero_add, one_mul, h1, h2]

end Manifold

end BryantVerification.VectorTransport
