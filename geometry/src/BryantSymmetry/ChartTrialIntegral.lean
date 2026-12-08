import BryantSymmetry.ChartTestCovector
import BryantSymmetry.WeakHeatMemberLocal
import BryantSymmetry.SphereTrialIdentity

/-! Trial families in a chart: their sources tend to zero weakly, and the source integral is
an integral over the sphere, the axis and time.

A field of a chart that is, on a compact set, the chart expression of a continuous field
`w₁E₁ + w₂E₂ + u₀∂z` of the cylinder independent of the axial coordinate, and that solves the
weak heat system of the chart, is approximated by smooth trial families.

* `trial_source_tendsto_zero`: the chart coordinates of the defects of the trial families,
  integrated against a fixed test function, tend to zero.
* `chart_trial_integral`: for the test functions `chartTest` of a field `supCylField e T`, the
  sum over the components of the source integrals is the fixed multiple `modelVolumeFactor` of
  `∫ χ(t) ∫_{S²} ∫_ℝ ⟨T, defect⟩ dz dθ dt`, the inner product being that of the unit cylinder. -/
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
private local instance : MeasurableSpace SpatialNeckSphere := borel SpatialNeckSphere
private local instance : BorelSpace SpatialNeckSphere := ⟨rfl⟩
private local instance : ∀ y : SpatialNeckSphere, NormedAddCommGroup (TangentSpace (𝓡 2) y) :=
  fun _ => inferInstanceAs (NormedAddCommGroup (EuclideanSpace ℝ (Fin 2)))
private local instance : ∀ y : SpatialNeckSphere, NormedSpace ℝ (TangentSpace (𝓡 2) y) :=
  fun _ => inferInstanceAs (NormedSpace ℝ (EuclideanSpace ℝ (Fin 2)))
local notation "μS" =>
  riemannianVolumeMeasure (I := 𝓡 2) (M := SpatialNeckSphere) roundAngularMetric

/-! ### The defect of a trial family as a smooth section -/

/-- The defect of the trial family in the vector heat equation, as a smooth section. -/
def trialSourceSection (f₁ f₂ υ : C^∞⟮SpatialNeckCylinderModel, SpatialNeckCylinder; ℝ⟯)
    (E₁ E₂ : SphereVector) (t : ℝ) : CylinderSection :=
  splitField
    ((2*(1-t))⁻¹ • (sphereLap roundAngularMetric (trialW f₁ f₂ E₁ E₂ t) + trialW f₁ f₂ E₁ E₂ t) -
      trialW (timeDerivMap f₁) (timeDerivMap f₂) E₁ E₂ t)
    ⟨fun θ => ΔG roundAngularMetric (timeSlice υ t) θ * (2*(1-t))⁻¹ - timeDerivMap υ (θ, t),
      ((Δ_g_contMDiff roundAngularMetric (timeSlice υ t)).mul contMDiff_const).sub
        (timeSlice (timeDerivMap υ) t).contMDiff⟩

theorem trialSourceSection_apply
    (f₁ f₂ υ : C^∞⟮SpatialNeckCylinderModel, SpatialNeckCylinder; ℝ⟯) (E₁ E₂ : SphereVector)
    (t : ℝ) (q : SpatialNeckCylinder) :
    trialSourceSection f₁ f₂ υ E₁ E₂ t q = trialSource f₁ f₂ υ E₁ E₂ t q := by
  unfold trialSourceSection
  rw [splitField_apply]
  unfold trialSource trialSourceS trialSourceZ
  refine Prod.ext ?_ ?_
  · change (2*(1-t))⁻¹ • (sphereLap roundAngularMetric (trialW f₁ f₂ E₁ E₂ t) q.1 +
        trialW f₁ f₂ E₁ E₂ t q.1) - trialW (timeDerivMap f₁) (timeDerivMap f₂) E₁ E₂ t q.1 = _
    rw [sphereLap_apply]
    rfl
  · change ΔG roundAngularMetric (timeSlice υ t) q.1 * (2*(1-t))⁻¹ - timeDerivMap υ (q.1, t) = _
    rw [div_eq_mul_inv]
    rfl

/-- The trial family is a combination of two horizontal lifts and the axial field. -/
theorem trialSection_eq_comb (f₁ f₂ υ : C^∞⟮SpatialNeckCylinderModel, SpatialNeckCylinder; ℝ⟯)
    (E₁ E₂ : SphereVector) (t : ℝ) (q : SpatialNeckCylinder) :
    trialSection f₁ f₂ υ E₁ E₂ t q =
      f₁ (q.1, t) • horizontalLift E₁ q + f₂ (q.1, t) • horizontalLift E₂ q +
        υ (q.1, t) • axisSection q := by
  rw [trialSection_apply]
  change ((f₁ (q.1, t) • E₁ q.1 + f₂ (q.1, t) • E₂ q.1, υ (q.1, t)) : E2 × ℝ) =
    f₁ (q.1, t) • ((E₁ q.1, (0:ℝ)) : E2 × ℝ) + f₂ (q.1, t) • ((E₂ q.1, (0:ℝ)) : E2 × ℝ) +
      υ (q.1, t) • (((0 : E2), (1:ℝ)) : E2 × ℝ)
  simp only [Prod.smul_mk, Prod.mk_add_mk, smul_zero, add_zero, smul_eq_mul, mul_one, mul_zero,
    zero_add]

/-- Lebesgue integral on space-time through the shifted coordinates and Fubini. -/
theorem integral_shiftedReal_prod (b : OrthonormalBasis (Fin 3) ℝ E3) (τ : ℝ) (y₀ : Model 3)
    (Ψ : ℝ × Model 3 → ℝ)
    (hΨ : Integrable (fun z : ST => Ψ (shiftedRealCoordinates b τ y₀ z))) :
    ∫ z : ST, Ψ (shiftedRealCoordinates b τ y₀ z) = ∫ t, ∫ y, Ψ (t, y) := by
  have hmp : MeasurePreserving (shiftedRealHomeomorph b τ y₀ : ST → ℝ × Model 3) volume volume :=
    shiftedRealCoordinates_measurePreserving b τ y₀
  have hemb := (shiftedRealHomeomorph b τ y₀).measurableEmbedding
  have hΨ' : Integrable Ψ := (hmp.integrable_comp_emb hemb).mp hΨ
  have h := hmp.integral_comp hemb Ψ
  exact h.trans (integral_prod Ψ hΨ')

section Manifold

variable {N : Type*} [TopologicalSpace N] [ChartedSpace (EuclideanSpace ℝ (Fin 3)) N]
  [IsManifold I3 ∞ N] [T2Space N] [SigmaCompactSpace N]

attribute [local instance] cghSupCharted cghSup_isManifold

variable (e : SpatialNeckCylinder ≃ₘ⟮SpatialNeckCylinderModel, I3⟯ N)

omit [T2Space N] [SigmaCompactSpace N] in
/-- The carried vector depends linearly on the vector. -/
theorem supPush_add (x : N) (a c : TangentSpace SpatialNeckCylinderModel (e.symm x)) :
    supPush e x (a + c) = supPush e x a + supPush e x c := by
  unfold supPush
  rw [map_add, map_add]

omit [T2Space N] [SigmaCompactSpace N] in
theorem supPush_smul (x : N) (r : ℝ) (a : TangentSpace SpatialNeckCylinderModel (e.symm x)) :
    supPush e x (r • a) = r • supPush e x a := by
  unfold supPush
  rw [map_smul, map_smul]

omit [T2Space N] [SigmaCompactSpace N] in
/-- Chart coordinates of a carried section. -/
theorem localVectorCoordinates_supCylField (S : CylinderSection) (α : N) {y : Model 3}
    (hy : y ∈ (extChartAt (model 3) α).target) :
    localVectorCoordinates α (supCylField e S) y =
      trivToE (model 3) α ((extChartAt (model 3) α).symm y)
        (supPush e ((extChartAt (model 3) α).symm y)
          (S (e.symm ((extChartAt (model 3) α).symm y)))) := by
  have hx : (extChartAt (model 3) α).symm y ∈ (extChartAt (model 3) α).source :=
    (extChartAt (model 3) α).map_target hy
  have h := localVectorCoordinates_at α (supCylField e S) hx
  rw [(extChartAt (model 3) α).right_inv hy] at h
  rw [h, supCylField_apply]

omit [T2Space N] [SigmaCompactSpace N] in
/-- **Chart coordinates of a trial family.** -/
theorem trial_coordinates (α : N)
    (f₁ f₂ υ : C^∞⟮SpatialNeckCylinderModel, SpatialNeckCylinder; ℝ⟯) (E₁ E₂ : SphereVector)
    (t : ℝ) {y : Model 3} (hy : y ∈ (extChartAt (model 3) α).target) :
    localVectorCoordinates α (supCylField e (trialSection f₁ f₂ υ E₁ E₂ t)) y =
      f₁ ((e.symm ((extChartAt (model 3) α).symm y)).1, t) •
          localVectorCoordinates α (supCylField e (horizontalLift E₁)) y +
        f₂ ((e.symm ((extChartAt (model 3) α).symm y)).1, t) •
          localVectorCoordinates α (supCylField e (horizontalLift E₂)) y +
        υ ((e.symm ((extChartAt (model 3) α).symm y)).1, t) •
          localVectorCoordinates α (supCylField e axisSection) y := by
  rw [localVectorCoordinates_supCylField e _ α hy, localVectorCoordinates_supCylField e _ α hy,
    localVectorCoordinates_supCylField e _ α hy, localVectorCoordinates_supCylField e _ α hy,
    trialSection_eq_comb, supPush_add, supPush_add, supPush_smul, supPush_smul, supPush_smul,
    map_add, map_add, map_smul, map_smul, map_smul]

/-- The chart coordinates of the defect of a trial family at a point of space-time. -/
def trialChartSource (α : N) (b : OrthonormalBasis (Fin 3) ℝ E3) (τ : ℝ) (y₀ : Model 3)
    (f₁ f₂ υ : C^∞⟮SpatialNeckCylinderModel, SpatialNeckCylinder; ℝ⟯) (E₁ E₂ : SphereVector)
    (z : ST) : Model 3 :=
  trivToE (model 3) α ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ y₀ z).2)
    (supPush e ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ y₀ z).2)
      (trialSource f₁ f₂ υ E₁ E₂ (shiftedRealCoordinates b τ y₀ z).1
        (e.symm ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ y₀ z).2))))

omit [T2Space N] [SigmaCompactSpace N] in
theorem trivFromE_trialChartSource (α : N) (b : OrthonormalBasis (Fin 3) ℝ E3) (τ : ℝ)
    (y₀ : Model 3) (f₁ f₂ υ : C^∞⟮SpatialNeckCylinderModel, SpatialNeckCylinder; ℝ⟯)
    (E₁ E₂ : SphereVector) {z : ST}
    (hy : (shiftedRealCoordinates b τ y₀ z).2 ∈ (extChartAt (model 3) α).target) :
    trivFromE (model 3) α ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ y₀ z).2)
        (trialChartSource e α b τ y₀ f₁ f₂ υ E₁ E₂ z) =
      supPush e ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ y₀ z).2)
        (trialSource f₁ f₂ υ E₁ E₂ (shiftedRealCoordinates b τ y₀ z).1
          (e.symm ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ y₀ z).2))) :=
  trivFromE_trivToE (model 3) α (chartLeviCivitaGoodSet_mem_baseSet (chart_point_good α hy)) _

omit [SigmaCompactSpace N] in
/-- **The sources of trial families tend to zero weakly.** A field of the chart that solves
the weak heat system on a compact set and is there the chart expression of
`w₁E₁ + w₂E₂ + u₀∂z` with continuous `w₁, w₂, u₀`; smooth functions converging to
`w₁, w₂, u₀` uniformly. Then the defects of the trial families, in chart coordinates and
integrated against a fixed test function supported in the compact set, tend to zero. -/
theorem trial_source_tendsto_zero (γ : ℝ → SmoothRiemannianMetric I3 N) {S : Set ℝ}
    (hS1 : ∀ t ∈ S, t < 1)
    (hmodel : ∀ t (ht : t ∈ S), Diffeomorph.pullbackMetricCross (γ t) e =
      scalarOneShrinkingCylinderMetric t (hS1 t ht))
    (α : N) (hgram : chartGramFamilyJointSmoothOn (fun t => supMetric (γ t)) α S)
    (b : OrthonormalBasis (Fin 3) ℝ E3) (τ : ℝ) (y₀ : Model 3) {Ω : Set ST} (hΩ : IsOpen Ω)
    (hchart : ∀ z ∈ Ω, (shiftedRealCoordinates b τ y₀ z).2 ∈ (extChartAt (model 3) α).target)
    (htime : ∀ z ∈ Ω, (shiftedRealCoordinates b τ y₀ z).1 ∈ S)
    {K : Set ST} (hK : IsCompact K) (hKΩ : K ⊆ Ω) (v : ST → Model 3)
    (hweak : ∀ φ : ST → ℝ, ContDiff ℝ 2 φ → HasCompactSupport φ → tsupport φ ⊆ K →
      ∀ k : Fin 3, ∫ z, weakHeatIntegrand (v z) (fderiv ℝ φ z (heatTimeDirection (V := E3)))
        (heatAdjointPrincipal (fun t => supMetric (γ t)) α b τ y₀ φ z)
        (heatAdjointFirst (fun t => supMetric (γ t)) α b τ y₀ φ k z)
        (heatAdjointZero (fun t => supMetric (γ t)) α b τ y₀ φ k z) k = 0)
    (E₁ E₂ : SphereVector) (w₁ w₂ u₀ : SpatialNeckCylinder → ℝ)
    (hw₁ : Continuous w₁) (hw₂ : Continuous w₂) (hu₀ : Continuous u₀)
    (hrep : ∀ z ∈ K, v z =
      w₁ ((e.symm ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ y₀ z).2)).1,
          (shiftedRealCoordinates b τ y₀ z).1) •
        localVectorCoordinates α (supCylField e (horizontalLift E₁))
          (shiftedRealCoordinates b τ y₀ z).2 +
      w₂ ((e.symm ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ y₀ z).2)).1,
          (shiftedRealCoordinates b τ y₀ z).1) •
        localVectorCoordinates α (supCylField e (horizontalLift E₂))
          (shiftedRealCoordinates b τ y₀ z).2 +
      u₀ ((e.symm ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ y₀ z).2)).1,
          (shiftedRealCoordinates b τ y₀ z).1) •
        localVectorCoordinates α (supCylField e axisSection) (shiftedRealCoordinates b τ y₀ z).2)
    (f₁ f₂ υ : ℕ → C^∞⟮SpatialNeckCylinderModel, SpatialNeckCylinder; ℝ⟯) {ε : ℕ → ℝ}
    (hε : Tendsto ε atTop (𝓝 0)) (hε1 : ∀ n, ε n ≤ 1)
    (h₁ : ∀ n q, |f₁ n q - w₁ q| ≤ ε n) (h₂ : ∀ n q, |f₂ n q - w₂ q| ≤ ε n)
    (h₃ : ∀ n q, |υ n q - u₀ q| ≤ ε n)
    {φ : ST → ℝ} (hφ : ContDiff ℝ 2 φ) (hφc : HasCompactSupport φ) (hφK : tsupport φ ⊆ K)
    (k : Fin 3) :
    (∀ n, Integrable (fun z =>
      trialChartSource e α b τ y₀ (f₁ n) (f₂ n) (υ n) E₁ E₂ z k * φ z)) ∧
    Tendsto (fun n => ∫ z, trialChartSource e α b τ y₀ (f₁ n) (f₂ n) (υ n) E₁ E₂ z k * φ z)
      atTop (𝓝 0) := by
  have hU : ∀ n, ContMDiff (𝓘(ℝ).prod (model 3)) (model 3).tangent ∞
      (fun p : ℝ × N => (⟨p.2, supCylField e (trialSection (f₁ n) (f₂ n) (υ n) E₁ E₂ p.1) p.2⟩ :
        TangentBundle (model 3) N)) := fun n =>
    supCylField_jointSmooth e (fun t => trialSection (f₁ n) (f₂ n) (υ n) E₁ E₂ t)
      (trialSection_jointSmooth (f₁ n) (f₂ n) (υ n) E₁ E₂)
  have hpde : ∀ n, ∀ z ∈ Ω, HasDerivAt
      (fun s => supCylField e (trialSection (f₁ n) (f₂ n) (υ n) E₁ E₂ s)
        ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ y₀ z).2))
      (heatVector (supMetric (γ (shiftedRealCoordinates b τ y₀ z).1))
          (supCylField e (trialSection (f₁ n) (f₂ n) (υ n) E₁ E₂
            (shiftedRealCoordinates b τ y₀ z).1))
          ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ y₀ z).2) -
        trivFromE (model 3) α ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ y₀ z).2)
          (trialChartSource e α b τ y₀ (f₁ n) (f₂ n) (υ n) E₁ E₂ z))
      (shiftedRealCoordinates b τ y₀ z).1 := by
    intro n z hz
    rw [trivFromE_trialChartSource e α b τ y₀ (f₁ n) (f₂ n) (υ n) E₁ E₂ (hchart z hz)]
    exact supCylField_trial_hasDerivAt e (f₁ n) (f₂ n) (υ n) E₁ E₂ (γ _) _ (hS1 _ (htime z hz))
      (hmodel _ (htime z hz)) _
  -- pointwise convergence of the functions
  have hpt : ∀ (f : ℕ → C^∞⟮SpatialNeckCylinderModel, SpatialNeckCylinder; ℝ⟯)
      (w : SpatialNeckCylinder → ℝ), (∀ n q, |f n q - w q| ≤ ε n) → ∀ q,
      Tendsto (fun n => f n q) atTop (𝓝 (w q)) := by
    intro f w h q
    rw [tendsto_iff_norm_sub_tendsto_zero]
    exact squeeze_zero (fun n => norm_nonneg _) (fun n => by
      rw [Real.norm_eq_abs]
      exact h n q) hε
  have hconv : ∀ z ∈ K, Tendsto (fun n => localVectorCoordinates α
      (supCylField e (trialSection (f₁ n) (f₂ n) (υ n) E₁ E₂ (shiftedRealCoordinates b τ y₀ z).1))
      (shiftedRealCoordinates b τ y₀ z).2) atTop (𝓝 (v z)) := by
    intro z hz
    rw [hrep z hz]
    have hy := hchart z (hKΩ hz)
    refine Tendsto.congr (fun n => (trial_coordinates e α (f₁ n) (f₂ n) (υ n) E₁ E₂ _ hy).symm) ?_
    exact (((hpt f₁ w₁ h₁ _).smul_const _).add ((hpt f₂ w₂ h₂ _).smul_const _)).add
      ((hpt υ u₀ h₃ _).smul_const _)
  -- continuity on the compact set and the uniform bound
  have hcrd : Continuous (shiftedRealCoordinates b τ y₀) :=
    (contDiff_shiftedRealCoordinates b τ y₀ (n := 0)).continuous
  have hxc : ContinuousOn
      (fun z => (extChartAt (model 3) α).symm (shiftedRealCoordinates b τ y₀ z).2) K :=
    (continuousOn_extChartAt_symm (I := model 3) α).comp
      (continuous_snd.comp hcrd).continuousOn (fun z hz => hchart z (hKΩ hz))
  have hπ : ContinuousOn (fun z : ST =>
      (((e.symm ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ y₀ z).2)).1,
        (shiftedRealCoordinates b τ y₀ z).1) : SpatialNeckCylinder)) K :=
    (continuous_fst.comp_continuousOn (e.symm.continuous.comp_continuousOn hxc)).prodMk
      (continuous_fst.comp hcrd).continuousOn
  have hbw : ∀ {w : SpatialNeckCylinder → ℝ}, Continuous w → ∃ B, ∀ z ∈ K,
      |w ((e.symm ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ y₀ z).2)).1,
        (shiftedRealCoordinates b τ y₀ z).1)| ≤ B := by
    intro w hw
    obtain ⟨B, hB⟩ := hK.exists_bound_of_continuousOn (hw.comp_continuousOn hπ)
    exact ⟨B, fun z hz => by simpa [Real.norm_eq_abs] using hB z hz⟩
  have hbe : ∀ Z : SmoothVectorField N, ∃ C, ∀ z ∈ K,
      ‖localVectorCoordinates α Z (shiftedRealCoordinates b τ y₀ z).2‖ ≤ C := by
    intro Z
    refine hK.exists_bound_of_continuousOn (fun z hz => ?_)
    exact (ContinuousAt.comp (f := fun z : ST => (shiftedRealCoordinates b τ y₀ z).2) (x := z)
      (localVectorCoordinates_smoothAt α Z Z.contMDiff (hchart z (hKΩ hz))).continuousAt
      (continuous_snd.comp hcrd).continuousAt).continuousWithinAt
  obtain ⟨B₁, hB₁⟩ := hbw hw₁
  obtain ⟨B₂, hB₂⟩ := hbw hw₂
  obtain ⟨B₃, hB₃⟩ := hbw hu₀
  obtain ⟨C₁, hC₁⟩ := hbe (supCylField e (horizontalLift E₁))
  obtain ⟨C₂, hC₂⟩ := hbe (supCylField e (horizontalLift E₂))
  obtain ⟨C₃, hC₃⟩ := hbe (supCylField e axisSection)
  have hfb : ∀ (f : ℕ → C^∞⟮SpatialNeckCylinderModel, SpatialNeckCylinder; ℝ⟯)
      (w : SpatialNeckCylinder → ℝ), (∀ n q, |f n q - w q| ≤ ε n) → ∀ n q,
      |f n q| ≤ |w q| + 1 := by
    intro f w h n q
    have h1 := h n q
    have h2 := abs_sub_abs_le_abs_sub (f n q) (w q)
    linarith [hε1 n]
  have hub : ∀ n, ∀ z ∈ K, ‖localVectorCoordinates α
      (supCylField e (trialSection (f₁ n) (f₂ n) (υ n) E₁ E₂ (shiftedRealCoordinates b τ y₀ z).1))
      (shiftedRealCoordinates b τ y₀ z).2‖ ≤ (B₁+1)*C₁ + (B₂+1)*C₂ + (B₃+1)*C₃ := by
    intro n z hz
    have hy := hchart z (hKΩ hz)
    rw [trial_coordinates e α (f₁ n) (f₂ n) (υ n) E₁ E₂ _ hy]
    have hterm : ∀ (r : ℝ) (c : Model 3) {B C : ℝ}, |r| ≤ B + 1 → ‖c‖ ≤ C →
        ‖r • c‖ ≤ (B+1)*C := by
      intro r c B C hr hc
      rw [norm_smul, Real.norm_eq_abs]
      exact mul_le_mul hr hc (norm_nonneg _) ((abs_nonneg _).trans hr)
    have q₁ := hfb f₁ w₁ h₁ n
      ((e.symm ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ y₀ z).2)).1,
        (shiftedRealCoordinates b τ y₀ z).1)
    have q₂ := hfb f₂ w₂ h₂ n
      ((e.symm ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ y₀ z).2)).1,
        (shiftedRealCoordinates b τ y₀ z).1)
    have q₃ := hfb υ u₀ h₃ n
      ((e.symm ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ y₀ z).2)).1,
        (shiftedRealCoordinates b τ y₀ z).1)
    have t1 := hterm _ _ (B := B₁) (C := C₁) (q₁.trans (by linarith [hB₁ z hz])) (hC₁ z hz)
    have t2 := hterm _ _ (B := B₂) (C := C₂) (q₂.trans (by linarith [hB₂ z hz])) (hC₂ z hz)
    have t3 := hterm _ _ (B := B₃) (C := C₃) (q₃.trans (by linarith [hB₃ z hz])) (hC₃ z hz)
    exact (norm_add_le _ _).trans (add_le_add ((norm_add_le _ _).trans (add_le_add t1 t2)) t3)
  refine ⟨fun n => (geometric_weak_heat_member_local (fun t => supMetric (γ t)) α hgram
    (fun t => supCylField e (trialSection (f₁ n) (f₂ n) (υ n) E₁ E₂ t)) (hU n) b τ y₀ hΩ hchart
    htime (trialChartSource e α b τ y₀ (f₁ n) (f₂ n) (υ n) E₁ E₂) (hpde n) hφ hφc
    (hφK.trans hKΩ) k).2.1, ?_⟩
  have hlim := geometric_weak_heat_trial_tendsto (fun t => supMetric (γ t)) α hgram
    (fun n t => supCylField e (trialSection (f₁ n) (f₂ n) (υ n) E₁ E₂ t)) hU b τ y₀ hΩ hchart
    htime (fun n => trialChartSource e α b τ y₀ (f₁ n) (f₂ n) (υ n) E₁ E₂) hpde hK hKΩ v hconv hub
    hφ hφc hφK k
  rw [hweak φ hφ hφc hφK k] at hlim
  exact hlim

/-- **The source integral in a chart is an integral over the sphere, the axis and time.** -/
theorem chart_trial_integral (α : N) (b : OrthonormalBasis (Fin 3) ℝ E3) (τ : ℝ) (y₀ : Model 3)
    (f₁ f₂ υ : C^∞⟮SpatialNeckCylinderModel, SpatialNeckCylinder; ℝ⟯) (E₁ E₂ : SphereVector)
    (T : CylinderSection) {B : Set SpatialNeckSphere} {J : Set ℝ} (hB : IsCompact B)
    (hJ : IsCompact J) (hT : ∀ q : SpatialNeckCylinder, q ∉ B ×ˢ J → T q = 0)
    (hKN : e '' (B ×ˢ J) ⊆ (chartAt (Model 3) α).source) (χ : ℝ → ℝ)
    (hint : ∀ k, Integrable (fun z => trialChartSource e α b τ y₀ f₁ f₂ υ E₁ E₂ z k *
      chartTest e χ (supCylField e T) α b τ y₀ k z)) :
    ∑ k, ∫ z, trialChartSource e α b τ y₀ f₁ f₂ υ E₁ E₂ z k *
        chartTest e χ (supCylField e T) α b τ y₀ k z =
      modelVolumeFactor * ∫ t, χ t * (∫ θ, ∫ ζ, (cylinderMetric roundAngularMetric).inner (θ, ζ)
        (T (θ, ζ)) (trialSource f₁ f₂ υ E₁ E₂ t (θ, ζ)) ∂(volume : Measure ℝ) ∂μS) := by
  -- the pairing as a function on the manifold
  let F : ℝ → N → ℝ := fun t x => (cylinderMetric roundAngularMetric).inner (e.symm x)
    (T (e.symm x)) (trialSource f₁ f₂ υ E₁ E₂ t (e.symm x))
  have hFc : ∀ t, Continuous (F t) := by
    intro t
    have h := (contMDiff_metric_inner (cylinderMetric roundAngularMetric) T
      (trialSourceSection f₁ f₂ υ E₁ E₂ t)).continuous.comp e.symm.continuous
    refine h.congr (fun x => ?_)
    change (cylinderMetric roundAngularMetric).inner (e.symm x) (T (e.symm x))
      (trialSourceSection f₁ f₂ υ E₁ E₂ t (e.symm x)) = _
    rw [trialSourceSection_apply]
  have hKc : IsCompact (e '' (B ×ˢ J)) := (hB.prod hJ).image e.continuous
  have hF0 : ∀ t x, x ∉ e '' (B ×ˢ J) → F t x = 0 := by
    intro t x hx
    have hq : e.symm x ∉ B ×ˢ J := fun hq => hx ⟨e.symm x, hq, e.apply_symm_apply x⟩
    change (cylinderMetric roundAngularMetric).inner (e.symm x) (T (e.symm x))
      (trialSource f₁ f₂ υ E₁ E₂ t (e.symm x)) = 0
    rw [hT _ hq, map_zero]
    rfl
  have hFcs : ∀ t, HasCompactSupport (F t) := fun t => HasCompactSupport.intro hKc (hF0 t)
  have hFs : ∀ t, tsupport (F t) ⊆ (chartAt (Model 3) α).source := fun t =>
    (closure_minimal (fun x hx => by
      by_contra hcon
      exact hx (hF0 t x hcon)) hKc.isClosed).trans hKN
  -- the integrand on space-time
  let Ψ : ℝ × Model 3 → ℝ := fun p => χ p.1 *
    (chartDensity (supRefMetric e) α ((extChartAt (model 3) α).symm p.2) *
      F p.1 ((extChartAt (model 3) α).symm p.2) *
      Set.indicator (extChartAt (model 3) α).target (fun _ => (1 : ℝ)) p.2)
  have hpt : ∀ z : ST, ∑ k, trialChartSource e α b τ y₀ f₁ f₂ υ E₁ E₂ z k *
      chartTest e χ (supCylField e T) α b τ y₀ k z = Ψ (shiftedRealCoordinates b τ y₀ z) := by
    intro z
    by_cases hy : (shiftedRealCoordinates b τ y₀ z).2 ∈ (extChartAt (model 3) α).target
    · rw [chartTest_pairing e χ (supCylField e T) α b τ y₀ hy,
        trivFromE_trialChartSource e α b τ y₀ f₁ f₂ υ E₁ E₂ hy, supCylField_apply,
        supRefMetric_inner_supPush]
      change _ = χ (shiftedRealCoordinates b τ y₀ z).1 * (_ * _ *
        Set.indicator (extChartAt (model 3) α).target (fun _ => (1 : ℝ))
          (shiftedRealCoordinates b τ y₀ z).2)
      rw [indicator_of_mem hy, mul_one]
    · have h0 : ∀ k, chartTest e χ (supCylField e T) α b τ y₀ k z = 0 := by
        intro k
        unfold chartTest chartTestSpace
        rw [indicator_of_notMem hy, mul_zero, mul_zero]
      change _ = χ (shiftedRealCoordinates b τ y₀ z).1 * (_ * _ *
        Set.indicator (extChartAt (model 3) α).target (fun _ => (1 : ℝ))
          (shiftedRealCoordinates b τ y₀ z).2)
      rw [indicator_of_notMem hy, mul_zero, mul_zero]
      exact Finset.sum_eq_zero fun k _ => by rw [h0 k, mul_zero]
  have hsum : ∑ k, ∫ z, trialChartSource e α b τ y₀ f₁ f₂ υ E₁ E₂ z k *
      chartTest e χ (supCylField e T) α b τ y₀ k z =
      ∫ z, Ψ (shiftedRealCoordinates b τ y₀ z) := by
    rw [← integral_finsetSum _ (fun k _ => hint k)]
    exact integral_congr_ae (Eventually.of_forall hpt)
  have hΨi : Integrable (fun z : ST => Ψ (shiftedRealCoordinates b τ y₀ z)) :=
    (integrable_finsetSum _ (fun k _ => hint k)).congr (Eventually.of_forall hpt)
  rw [hsum, integral_shiftedReal_prod b τ y₀ Ψ hΨi, ← integral_const_mul]
  refine integral_congr_ae (Eventually.of_forall fun t => ?_)
  have hslice := chart_slice_integral e α (hFc t) (hFcs t) (hFs t)
  have hinner : ∫ y, Ψ (t, y) = χ t * ∫ y, chartDensity (supRefMetric e) α
      ((extChartAt (model 3) α).symm y) * F t ((extChartAt (model 3) α).symm y) *
      Set.indicator (extChartAt (model 3) α).target (fun _ => (1 : ℝ)) y := by
    change ∫ y, χ t * (chartDensity (supRefMetric e) α ((extChartAt (model 3) α).symm y) *
      F t ((extChartAt (model 3) α).symm y) *
      Set.indicator (extChartAt (model 3) α).target (fun _ => (1 : ℝ)) y) = _
    exact integral_const_mul _ _
  have hcong : ∀ q q' : SpatialNeckCylinder, q = q' →
      (cylinderMetric roundAngularMetric).inner q (T q) (trialSource f₁ f₂ υ E₁ E₂ t q) =
      (cylinderMetric roundAngularMetric).inner q' (T q') (trialSource f₁ f₂ υ E₁ E₂ t q') := by
    intro q q' h
    subst h
    rfl
  have hFe : ∀ (θ : SpatialNeckSphere) (ζ : ℝ), F t (e (θ, ζ)) =
      (cylinderMetric roundAngularMetric).inner (θ, ζ) (T (θ, ζ))
        (trialSource f₁ f₂ υ E₁ E₂ t (θ, ζ)) := fun θ ζ =>
    hcong _ _ (e.symm_apply_apply (θ, ζ))
  simp only [hFe] at hslice
  change ∫ y, Ψ (t, y) = _
  rw [hinner, hslice]
  ring

end Manifold

end BryantVerification.VectorTransport
