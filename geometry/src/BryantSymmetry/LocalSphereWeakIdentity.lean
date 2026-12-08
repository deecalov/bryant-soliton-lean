import BryantSymmetry.ChartTrialIntegral

/-! The weak sphere identities from the weak heat system of one chart.

`CylinderChartWeak` collects the data of one chart of a manifold identified with the
cylinder: the metrics are carried by the shrinking cylinder on a set of times, and a field
`v` solves the weak heat system of the chart on a compact set. `ChartRepresents` says that on
this compact set `v` is the chart expression of a field `w₁E₁ + w₂E₂ + u₀∂z` of the cylinder
that does not depend on the axial coordinate, with continuous `w₁, w₂, u₀`.

For a smooth field `Y` (function `φ`) of the sphere, a time cut-off `χ` and an axial cut-off
`ζ` with `∫ζ ≠ 0`, whose product support lies in the compact set, the continuous
coefficients satisfy the weak equations paired with `Y` (`φ`) and `χ`
(`local_vector_pairing_identity`, `local_scalar_pairing_identity`). The proof approximates
the coefficients uniformly by smooth functions; the defects of the trial families tend to
zero weakly in the chart (`trial_source_tendsto_zero`), are computed on the sphere
(`chart_trial_integral`, `trial_vector_identity`), and the result is continuous for the
uniform norm (`spherePairing_tendsto`). -/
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
open DifferentialGeometry.Integral.Measure DifferentialGeometry.Analysis.Laplacian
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

/-! ### Uniform approximation by smooth functions -/

/-- A continuous function on `S² × ℝ` is uniformly approximated by smooth functions. -/
theorem exists_smooth_uniform_approx {w : SpatialNeckCylinder → ℝ} (hw : Continuous w) {δ : ℝ}
    (hδ : 0 < δ) :
    ∃ f : C^∞⟮SpatialNeckCylinderModel, SpatialNeckCylinder; ℝ⟯, ∀ q, |f q - w q| ≤ δ := by
  obtain ⟨g, hg⟩ := exists_contMDiffMap_forall_mem_convex_of_local_const
    (I := SpatialNeckCylinderModel) (n := ⊤) (t := fun q => Metric.ball (w q) δ)
    (fun q => convex_ball _ _)
    (fun q => ⟨w q, by
      filter_upwards [hw.continuousAt.eventually (Metric.ball_mem_nhds (w q) hδ)] with y hy
      exact Metric.mem_ball_comm.mp hy⟩)
  refine ⟨g, fun q => ?_⟩
  have h := hg q
  rw [Metric.mem_ball, Real.dist_eq] at h
  exact h.le

/-- A sequence of smooth functions converging uniformly to a continuous function. -/
theorem exists_smooth_uniform_seq {w : SpatialNeckCylinder → ℝ} (hw : Continuous w) :
    ∃ f : ℕ → C^∞⟮SpatialNeckCylinderModel, SpatialNeckCylinder; ℝ⟯,
      ∀ n q, |f n q - w q| ≤ 1/((n:ℝ)+1) := by
  choose f hf using fun n : ℕ =>
    exists_smooth_uniform_approx hw (δ := 1/((n:ℝ)+1)) (by positivity)
  exact ⟨f, hf⟩

/-! ### Sections weighted by a function of the axial coordinate -/

/-- A section of the cylinder multiplied by a smooth function of the axial coordinate. -/
def axialWeightLift (ζ : ℝ → ℝ) (hζ : ContDiff ℝ ∞ ζ) (T : CylinderSection) : CylinderSection :=
  ⟨fun q => ζ q.2 • T q, (hζ.contMDiff.comp contMDiff_snd).smul_section T.contMDiff⟩

theorem axialWeightLift_apply (ζ : ℝ → ℝ) (hζ : ContDiff ℝ ∞ ζ) (T : CylinderSection)
    (q : SpatialNeckCylinder) : axialWeightLift ζ hζ T q = ζ q.2 • T q := rfl

theorem axialWeightLift_eq_zero (ζ : ℝ → ℝ) (hζ : ContDiff ℝ ∞ ζ) (T : CylinderSection)
    {B : Set SpatialNeckSphere} (hT : ∀ q : SpatialNeckCylinder, q.1 ∉ B → T q = 0)
    {q : SpatialNeckCylinder} (hq : q ∉ B ×ˢ tsupport ζ) : axialWeightLift ζ hζ T q = 0 := by
  rw [axialWeightLift_apply]
  by_cases h1 : q.1 ∈ B
  · have h2 : q.2 ∉ tsupport ζ := fun h2 => hq ⟨h1, h2⟩
    rw [image_eq_zero_of_notMem_tsupport h2, zero_smul]
  · rw [hT q h1, smul_zero]

section Manifold

variable {N : Type*} [TopologicalSpace N] [ChartedSpace (EuclideanSpace ℝ (Fin 3)) N]
  [IsManifold I3 ∞ N] [T2Space N] [SigmaCompactSpace N]

attribute [local instance] cghSupCharted cghSup_isManifold

variable (e : SpatialNeckCylinder ≃ₘ⟮SpatialNeckCylinderModel, I3⟯ N)

/-- One chart of a manifold identified with the cylinder, with a field solving its weak heat
system on a compact set. -/
structure CylinderChartWeak (γ : ℝ → SmoothRiemannianMetric I3 N) (S : Set ℝ) (α : N)
    (b : OrthonormalBasis (Fin 3) ℝ E3) (τ : ℝ) (y₀ : Model 3) (Ω K : Set ST)
    (v : ST → Model 3) : Prop where
  time_lt : ∀ t ∈ S, t < 1
  metric_eq : ∀ t (ht : t ∈ S), Diffeomorph.pullbackMetricCross (γ t) e =
    scalarOneShrinkingCylinderMetric t (time_lt t ht)
  gram : chartGramFamilyJointSmoothOn (fun t => supMetric (γ t)) α S
  isOpen : IsOpen Ω
  chart : ∀ z ∈ Ω, (shiftedRealCoordinates b τ y₀ z).2 ∈ (extChartAt (model 3) α).target
  time : ∀ z ∈ Ω, (shiftedRealCoordinates b τ y₀ z).1 ∈ S
  isCompact : IsCompact K
  subset : K ⊆ Ω
  weak : ∀ φ : ST → ℝ, ContDiff ℝ 2 φ → HasCompactSupport φ → tsupport φ ⊆ K →
    ∀ k : Fin 3, ∫ z, weakHeatIntegrand (v z) (fderiv ℝ φ z (heatTimeDirection (V := E3)))
      (heatAdjointPrincipal (fun t => supMetric (γ t)) α b τ y₀ φ z)
      (heatAdjointFirst (fun t => supMetric (γ t)) α b τ y₀ φ k z)
      (heatAdjointZero (fun t => supMetric (γ t)) α b τ y₀ φ k z) k = 0

/-- On the compact set the field of the chart is the chart expression of
`w₁E₁ + w₂E₂ + u₀∂z`, a field of the cylinder independent of the axial coordinate. -/
def ChartRepresents (α : N) (b : OrthonormalBasis (Fin 3) ℝ E3) (τ : ℝ) (y₀ : Model 3)
    (K : Set ST) (v : ST → Model 3) (E₁ E₂ : SphereVector)
    (w₁ w₂ u₀ : SpatialNeckCylinder → ℝ) : Prop :=
  ∀ z ∈ K, v z =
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
      localVectorCoordinates α (supCylField e axisSection) (shiftedRealCoordinates b τ y₀ z).2

/-- **The core of the passage to the sphere.** Trial families converging uniformly to the
coefficients, and a test section `T` of the cylinder whose support, with that of the time
cut-off, lies in the compact set: if the pairing of the defects with `T`, integrated over the
sphere, the axis and time, is `c·I n` with `c ≠ 0` and `I n → I₀`, then `I₀ = 0`. -/
theorem local_pairing_core {γ : ℝ → SmoothRiemannianMetric I3 N} {S : Set ℝ} {α : N}
    {b : OrthonormalBasis (Fin 3) ℝ E3} {τ : ℝ} {y₀ : Model 3} {Ω K : Set ST}
    {v : ST → Model 3} (hC : CylinderChartWeak e γ S α b τ y₀ Ω K v)
    {E₁ E₂ : SphereVector} {w₁ w₂ u₀ : SpatialNeckCylinder → ℝ}
    (hw₁ : Continuous w₁) (hw₂ : Continuous w₂) (hu₀ : Continuous u₀)
    (hrep : ChartRepresents e α b τ y₀ K v E₁ E₂ w₁ w₂ u₀)
    (f₁ f₂ υ : ℕ → C^∞⟮SpatialNeckCylinderModel, SpatialNeckCylinder; ℝ⟯)
    (h₁ : ∀ n q, |f₁ n q - w₁ q| ≤ 1/((n:ℝ)+1)) (h₂ : ∀ n q, |f₂ n q - w₂ q| ≤ 1/((n:ℝ)+1))
    (h₃ : ∀ n q, |υ n q - u₀ q| ≤ 1/((n:ℝ)+1))
    (T : CylinderSection) {B : Set SpatialNeckSphere} {J : Set ℝ} (hB : IsCompact B)
    (hJ : IsCompact J) (hT : ∀ q : SpatialNeckCylinder, q ∉ B ×ˢ J → T q = 0)
    (hKN : e '' (B ×ˢ J) ⊆ (chartAt (Model 3) α).source)
    {χ : ℝ → ℝ} (hχ : ContDiff ℝ ∞ χ) (hχc : HasCompactSupport χ)
    (hbox : (shiftedRealHomeomorph b τ y₀) ⁻¹'
      (tsupport χ ×ˢ ((extChartAt (model 3) α) '' (e '' (B ×ˢ J)))) ⊆ K)
    {c : ℝ} (hc : c ≠ 0) (I : ℕ → ℝ) {I₀ : ℝ}
    (hI : ∀ n, ∫ t, χ t * (∫ θ, ∫ ζ, (cylinderMetric roundAngularMetric).inner (θ, ζ)
      (T (θ, ζ)) (trialSource (f₁ n) (f₂ n) (υ n) E₁ E₂ t (θ, ζ)) ∂(volume : Measure ℝ) ∂μS) =
      c * I n)
    (hlim : Tendsto I atTop (𝓝 I₀)) : I₀ = 0 := by
  have hKNc : IsCompact (e '' (B ×ˢ J)) := (hB.prod hJ).image e.continuous
  have hZ0 : ∀ x, x ∉ e '' (B ×ˢ J) → supCylField e T x = 0 := by
    intro x hx
    have hq : e.symm x ∉ B ×ˢ J := fun hq => hx ⟨e.symm x, hq, e.apply_symm_apply x⟩
    rw [supCylField_apply, hT _ hq]
    unfold supPush
    rw [map_zero, map_zero]
  have hε : Tendsto (fun n : ℕ => 1/((n:ℝ)+1)) atTop (𝓝 0) :=
    tendsto_one_div_add_atTop_nhds_zero_nat
  have hε1 : ∀ n : ℕ, 1/((n:ℝ)+1) ≤ 1 := fun n => by
    rw [div_le_one (by positivity)]
    linarith [(Nat.cast_nonneg n : (0:ℝ) ≤ n)]
  have hφ : ∀ k, ContDiff ℝ 2 (chartTest e χ (supCylField e T) α b τ y₀ k) := fun k =>
    (chartTest_contDiff e hχ (supCylField e T) α hKNc hKN hZ0 b τ y₀ k).of_le (by decide)
  have hφs := fun k => chartTest_support e hχc (supCylField e T) α hKNc hKN hZ0 b τ y₀ k
  have hA := fun k => trial_source_tendsto_zero e γ hC.time_lt hC.metric_eq α hC.gram b τ y₀
    hC.isOpen hC.chart hC.time hC.isCompact hC.subset v hC.weak E₁ E₂ w₁ w₂ u₀ hw₁ hw₂ hu₀ hrep
    f₁ f₂ υ hε hε1 h₁ h₂ h₃ (hφ k) (hφs k).1 ((hφs k).2.trans hbox) k
  have hsum : Tendsto (fun n => ∑ k, ∫ z,
      trialChartSource e α b τ y₀ (f₁ n) (f₂ n) (υ n) E₁ E₂ z k *
        chartTest e χ (supCylField e T) α b τ y₀ k z) atTop (𝓝 0) := by
    have h := tendsto_finsetSum (Finset.univ : Finset (Fin 3)) (fun k _ => (hA k).2)
    simpa using h
  have heq : ∀ n, ∑ k, ∫ z, trialChartSource e α b τ y₀ (f₁ n) (f₂ n) (υ n) E₁ E₂ z k *
      chartTest e χ (supCylField e T) α b τ y₀ k z = modelVolumeFactor * (c * I n) := by
    intro n
    rw [chart_trial_integral e α b τ y₀ (f₁ n) (f₂ n) (υ n) E₁ E₂ T hB hJ hT hKN χ
      (fun k => (hA k).1 n), hI n]
  have hlim2 : Tendsto (fun n => modelVolumeFactor * (c * I n)) atTop
      (𝓝 (modelVolumeFactor * (c * I₀))) := (hlim.const_mul c).const_mul _
  have h0 := tendsto_nhds_unique (hsum.congr heq) hlim2
  have hm := modelVolumeFactor_pos.ne'
  rcases mul_eq_zero.mp h0.symm with h | h
  · exact absurd h hm
  · rcases mul_eq_zero.mp h with h | h
    · exact absurd h hc
    · exact h

/-- **The weak vector equation on the sphere, from one chart.** -/
theorem local_vector_pairing_identity {γ : ℝ → SmoothRiemannianMetric I3 N} {S : Set ℝ} {α : N}
    {b : OrthonormalBasis (Fin 3) ℝ E3} {τ : ℝ} {y₀ : Model 3} {Ω K : Set ST}
    {v : ST → Model 3} (hC : CylinderChartWeak e γ S α b τ y₀ Ω K v)
    {E₁ E₂ : SphereVector} {w₁ w₂ u₀ : SpatialNeckCylinder → ℝ}
    (hw₁ : Continuous w₁) (hw₂ : Continuous w₂) (hu₀ : Continuous u₀)
    (hrep : ChartRepresents e α b τ y₀ K v E₁ E₂ w₁ w₂ u₀)
    (Y : SphereVector) {B : Set SpatialNeckSphere} (hB : IsCompact B)
    (hY : ∀ θ, θ ∉ B → Y θ = 0)
    {χ : ℝ → ℝ} (hχ : ContDiff ℝ ∞ χ) (hχc : HasCompactSupport χ) (hχ1 : tsupport χ ⊆ Iio 1)
    {ζ : ℝ → ℝ} (hζ : ContDiff ℝ ∞ ζ) (hζc : HasCompactSupport ζ) (hζ0 : ∫ s, ζ s ≠ 0)
    (hKN : e '' (B ×ˢ tsupport ζ) ⊆ (chartAt (Model 3) α).source)
    (hbox : (shiftedRealHomeomorph b τ y₀) ⁻¹'
      (tsupport χ ×ˢ ((extChartAt (model 3) α) '' (e '' (B ×ˢ tsupport ζ)))) ⊆ K) :
    (spherePairing w₁ (fun θ => roundAngularMetric.inner θ (E₁ θ) (Y θ)) (deriv χ) +
        spherePairing w₂ (fun θ => roundAngularMetric.inner θ (E₂ θ) (Y θ)) (deriv χ)) +
      (spherePairing w₁ (fun θ => roundAngularMetric.inner θ (E₁ θ)
          ((sphereLap roundAngularMetric Y + Y) θ)) (fun t => χ t/(2*(1-t))) +
        spherePairing w₂ (fun θ => roundAngularMetric.inner θ (E₂ θ)
          ((sphereLap roundAngularMetric Y + Y) θ)) (fun t => χ t/(2*(1-t)))) = 0 := by
  obtain ⟨f₁, h₁⟩ := exists_smooth_uniform_seq hw₁
  obtain ⟨f₂, h₂⟩ := exists_smooth_uniform_seq hw₂
  obtain ⟨υ, h₃⟩ := exists_smooth_uniform_seq hu₀
  have hε : Tendsto (fun n : ℕ => 1/((n:ℝ)+1)) atTop (𝓝 0) :=
    tendsto_one_div_add_atTop_nhds_zero_nat
  have hac : ∀ A C : SphereVector,
      Continuous (fun θ => roundAngularMetric.inner θ (A θ) (C θ)) := fun A C =>
    (contMDiff_metric_inner roundAngularMetric A C).continuous
  have hdχ : Continuous (deriv χ) := hχ.continuous_deriv (by simp)
  have hκ := continuous_shrink_kernel hχ.continuous hχ1
  have hκc := hasCompactSupport_shrink_kernel hχc
  have hT : ∀ q : SpatialNeckCylinder, q ∉ B ×ˢ tsupport ζ →
      axialWeightLift ζ hζ (horizontalLift Y) q = 0 := fun q hq =>
    axialWeightLift_eq_zero ζ hζ (horizontalLift Y) (B := B) (fun q hq => by
      rw [horizontalLift_apply, hY q.1 hq]
      rfl) hq
  -- the pairing of the defect with the test section
  have hin : ∀ (n : ℕ) (t : ℝ) (θ : SpatialNeckSphere) (s : ℝ),
      (cylinderMetric roundAngularMetric).inner (θ, s)
        (axialWeightLift ζ hζ (horizontalLift Y) (θ, s))
        (trialSource (f₁ n) (f₂ n) (υ n) E₁ E₂ t (θ, s)) =
      ζ s * roundAngularMetric.inner θ (Y θ) (trialSourceS (f₁ n) (f₂ n) E₁ E₂ t θ) := by
    intro n t θ s
    rw [axialWeightLift_apply, map_smul, smul_apply, smul_eq_mul, cylinderMetric_inner,
      horizontalLift_apply]
    change ζ s * (roundAngularMetric.inner θ (Y θ) (trialSourceS (f₁ n) (f₂ n) E₁ E₂ t θ) +
      0 * trialSourceZ (υ n) t θ) = _
    rw [zero_mul, add_zero]
  have hI : ∀ n, ∫ t, χ t * (∫ θ, ∫ s, (cylinderMetric roundAngularMetric).inner (θ, s)
      (axialWeightLift ζ hζ (horizontalLift Y) (θ, s))
      (trialSource (f₁ n) (f₂ n) (υ n) E₁ E₂ t (θ, s)) ∂(volume : Measure ℝ) ∂μS) =
      (∫ s, ζ s) * ((spherePairing (f₁ n) (fun θ => roundAngularMetric.inner θ (E₁ θ) (Y θ))
          (deriv χ) +
        spherePairing (f₂ n) (fun θ => roundAngularMetric.inner θ (E₂ θ) (Y θ)) (deriv χ)) +
      (spherePairing (f₁ n) (fun θ => roundAngularMetric.inner θ (E₁ θ)
          ((sphereLap roundAngularMetric Y + Y) θ)) (fun t => χ t/(2*(1-t))) +
        spherePairing (f₂ n) (fun θ => roundAngularMetric.inner θ (E₂ θ)
          ((sphereLap roundAngularMetric Y + Y) θ)) (fun t => χ t/(2*(1-t))))) := by
    intro n
    rw [← trial_vector_identity (f₁ n) (f₂ n) E₁ E₂ Y hχ hχc hχ1, ← integral_const_mul]
    refine integral_congr_ae (Eventually.of_forall fun t => ?_)
    have h1 : ∫ θ, ∫ s, (cylinderMetric roundAngularMetric).inner (θ, s)
        (axialWeightLift ζ hζ (horizontalLift Y) (θ, s))
        (trialSource (f₁ n) (f₂ n) (υ n) E₁ E₂ t (θ, s)) ∂(volume : Measure ℝ) ∂μS =
        (∫ s, ζ s) * ∫ θ, roundAngularMetric.inner θ (Y θ)
          (trialSourceS (f₁ n) (f₂ n) E₁ E₂ t θ) ∂μS := by
      rw [← integral_const_mul]
      refine integral_congr_ae (Eventually.of_forall fun θ => ?_)
      simp only [hin]
      exact integral_mul_const _ _
    change χ t * _ = _
    rw [h1]
    ring
  have hlim := ((spherePairing_tendsto (fun n => (f₁ n).contMDiff.continuous) hw₁ hε h₁
      (hac E₁ Y) hdχ hχc.deriv).add
    (spherePairing_tendsto (fun n => (f₂ n).contMDiff.continuous) hw₂ hε h₂
      (hac E₂ Y) hdχ hχc.deriv)).add
    ((spherePairing_tendsto (fun n => (f₁ n).contMDiff.continuous) hw₁ hε h₁
      (hac E₁ (sphereLap roundAngularMetric Y + Y)) hκ hκc).add
    (spherePairing_tendsto (fun n => (f₂ n).contMDiff.continuous) hw₂ hε h₂
      (hac E₂ (sphereLap roundAngularMetric Y + Y)) hκ hκc))
  exact local_pairing_core e hC hw₁ hw₂ hu₀ hrep f₁ f₂ υ h₁ h₂ h₃
    (axialWeightLift ζ hζ (horizontalLift Y)) hB hζc.isCompact hT hKN hχ hχc hbox hζ0 _ hI hlim

/-- **The weak scalar equation on the sphere, from one chart.** -/
theorem local_scalar_pairing_identity {γ : ℝ → SmoothRiemannianMetric I3 N} {S : Set ℝ} {α : N}
    {b : OrthonormalBasis (Fin 3) ℝ E3} {τ : ℝ} {y₀ : Model 3} {Ω K : Set ST}
    {v : ST → Model 3} (hC : CylinderChartWeak e γ S α b τ y₀ Ω K v)
    {E₁ E₂ : SphereVector} {w₁ w₂ u₀ : SpatialNeckCylinder → ℝ}
    (hw₁ : Continuous w₁) (hw₂ : Continuous w₂) (hu₀ : Continuous u₀)
    (hrep : ChartRepresents e α b τ y₀ K v E₁ E₂ w₁ w₂ u₀)
    (φ : SmoothScalar roundAngularMetric) {B : Set SpatialNeckSphere} (hB : IsCompact B)
    (hφ : ∀ θ, θ ∉ B → φ.toFun θ = 0)
    {χ : ℝ → ℝ} (hχ : ContDiff ℝ ∞ χ) (hχc : HasCompactSupport χ) (hχ1 : tsupport χ ⊆ Iio 1)
    {ζ : ℝ → ℝ} (hζ : ContDiff ℝ ∞ ζ) (hζc : HasCompactSupport ζ) (hζ0 : ∫ s, ζ s ≠ 0)
    (hKN : e '' (B ×ˢ tsupport ζ) ⊆ (chartAt (Model 3) α).source)
    (hbox : (shiftedRealHomeomorph b τ y₀) ⁻¹'
      (tsupport χ ×ˢ ((extChartAt (model 3) α) '' (e '' (B ×ˢ tsupport ζ)))) ⊆ K) :
    spherePairing u₀ φ.toFun (deriv χ) +
      spherePairing u₀ φ.laplacian.toFun (fun t => χ t/(2*(1-t))) = 0 := by
  obtain ⟨f₁, h₁⟩ := exists_smooth_uniform_seq hw₁
  obtain ⟨f₂, h₂⟩ := exists_smooth_uniform_seq hw₂
  obtain ⟨υ, h₃⟩ := exists_smooth_uniform_seq hu₀
  have hε : Tendsto (fun n : ℕ => 1/((n:ℝ)+1)) atTop (𝓝 0) :=
    tendsto_one_div_add_atTop_nhds_zero_nat
  have hdχ : Continuous (deriv χ) := hχ.continuous_deriv (by simp)
  have hκ := continuous_shrink_kernel hχ.continuous hχ1
  have hκc := hasCompactSupport_shrink_kernel hχc
  have hT : ∀ q : SpatialNeckCylinder, q ∉ B ×ˢ tsupport ζ →
      axialWeightLift ζ hζ (verticalLift φ.toContMDiffMap) q = 0 := fun q hq =>
    axialWeightLift_eq_zero ζ hζ (verticalLift φ.toContMDiffMap) (B := B) (fun q hq => by
      rw [verticalLift_apply]
      change ((0 : E2), φ.toFun q.1) = 0
      rw [hφ q.1 hq]
      rfl) hq
  have hin : ∀ (n : ℕ) (t : ℝ) (θ : SpatialNeckSphere) (s : ℝ),
      (cylinderMetric roundAngularMetric).inner (θ, s)
        (axialWeightLift ζ hζ (verticalLift φ.toContMDiffMap) (θ, s))
        (trialSource (f₁ n) (f₂ n) (υ n) E₁ E₂ t (θ, s)) =
      ζ s * (φ.toFun θ * trialSourceZ (υ n) t θ) := by
    intro n t θ s
    rw [axialWeightLift_apply, map_smul, smul_apply, smul_eq_mul, cylinderMetric_inner,
      verticalLift_apply]
    change ζ s * (roundAngularMetric.inner θ (0 : TangentSpace (𝓡 2) θ)
        (trialSourceS (f₁ n) (f₂ n) E₁ E₂ t θ) + φ.toFun θ * trialSourceZ (υ n) t θ) = _
    rw [map_zero]
    change ζ s * (0 + φ.toFun θ * trialSourceZ (υ n) t θ) = _
    rw [zero_add]
  have hI : ∀ n, ∫ t, χ t * (∫ θ, ∫ s, (cylinderMetric roundAngularMetric).inner (θ, s)
      (axialWeightLift ζ hζ (verticalLift φ.toContMDiffMap) (θ, s))
      (trialSource (f₁ n) (f₂ n) (υ n) E₁ E₂ t (θ, s)) ∂(volume : Measure ℝ) ∂μS) =
      (∫ s, ζ s) * (spherePairing (υ n) φ.toFun (deriv χ) +
        spherePairing (υ n) φ.laplacian.toFun (fun t => χ t/(2*(1-t)))) := by
    intro n
    rw [← trial_scalar_identity (υ n) φ hχ hχc hχ1, ← integral_const_mul]
    refine integral_congr_ae (Eventually.of_forall fun t => ?_)
    have h1 : ∫ θ, ∫ s, (cylinderMetric roundAngularMetric).inner (θ, s)
        (axialWeightLift ζ hζ (verticalLift φ.toContMDiffMap) (θ, s))
        (trialSource (f₁ n) (f₂ n) (υ n) E₁ E₂ t (θ, s)) ∂(volume : Measure ℝ) ∂μS =
        (∫ s, ζ s) * ∫ θ, φ.toFun θ * trialSourceZ (υ n) t θ ∂μS := by
      rw [← integral_const_mul]
      refine integral_congr_ae (Eventually.of_forall fun θ => ?_)
      simp only [hin]
      exact integral_mul_const _ _
    change χ t * _ = _
    rw [h1]
    ring
  have hlim := (spherePairing_tendsto (fun n => (υ n).contMDiff.continuous) hu₀ hε h₃
      φ.smooth.continuous hdχ hχc.deriv).add
    (spherePairing_tendsto (fun n => (υ n).contMDiff.continuous) hu₀ hε h₃
      φ.laplacian.smooth.continuous hκ hκc)
  exact local_pairing_core e hC hw₁ hw₂ hu₀ hrep f₁ f₂ υ h₁ h₂ h₃
    (axialWeightLift ζ hζ (verticalLift φ.toContMDiffMap)) hB hζc.isCompact hT hKN hχ hχc hbox
    hζ0 _ hI hlim

end Manifold

end BryantVerification.VectorTransport
