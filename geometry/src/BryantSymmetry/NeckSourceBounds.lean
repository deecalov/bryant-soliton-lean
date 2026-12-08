import BryantSymmetry.NeckVectorNormalization
import BryantSymmetry.NeckPotentialBounds

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology
namespace BryantVerification.LevelTransfer
open DifferentialGeometry DifferentialGeometry.Geometry
open DifferentialGeometry.Geometry.Operator DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Geometry.Riemannian
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.CylinderGradient BryantVerification.Killing
set_option maxHeartbeats 1400000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {E H N : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  [FiniteDimensional ℝ E] [CompleteSpace E] [TopologicalSpace H]
  {I : ModelWithCorners ℝ E H} [I.Boundaryless]
  [TopologicalSpace N] [ChartedSpace H N] [IsManifold I ∞ N]
  [T2Space N] [SigmaCompactSpace N]
  {g : SmoothRiemannianMetric I N} {mark : SpatialNeckSphere} {p : N} {ε : ℝ}

/-- The source has one additional inverse metric scale relative to the vector. -/
def normalizedNeckSourceAt (W : SpatialNeckWitness g mark p ε) (d : ℝ)
    (x : spatialNeckBuffer ε) (q : TangentSpace I (W.embedding x)) :
    TangentSpace SpatialNeckCylinderModel x :=
  (metricScalarAt g p/2)⁻¹ • normalizedNeckVectorAt W d x q

theorem normalizedNeckSourceAt_reference_bound (W : SpatialNeckWitness g mark p ε)
    (hε : ε ≤ 1/2) {d κ u B : ℝ} (hd : 0 < d) (hκ : 0 < κ) (hB : 0 ≤ B)
    (hr : 1 ≤ (metricScalarAt g p/2)⁻¹)
    (hu : κ*(metricScalarAt g p/2)⁻¹ ≤ u)
    (hden : ((metricScalarAt g p/2)⁻¹)^(15/32:ℝ) ≤ d)
    (x : spatialNeckBuffer ε) (hx : x ∈ spatialNeckClosedCore ε)
    (q : TangentSpace I (W.embedding x))
    (hQ : Real.sqrt (g.inner (W.embedding x) q q) ≤ B*u^(-(9/16:ℝ))) :
    Real.sqrt ((unitCylinderMetric.restrictOpen (spatialNeckBuffer ε)).inner x
      (normalizedNeckSourceAt W d x q) (normalizedNeckSourceAt W d x q)) ≤
      2*B*κ^(-(9/16:ℝ))*((metricScalarAt g p/2)⁻¹)^(-(1/32:ℝ)) := by
  have hr0 : 0 < (metricScalarAt g p/2)⁻¹ := by have := W.scalar_pos; positivity
  have hb := normalizedNeckVectorAt_reference_bound W hε hd x hx q
  rw [normalizedNeckSourceAt,sqrt_inner_smul,abs_of_pos hr0]
  have hs := normalized_source_bound hr hκ hu hden hB (Real.sqrt_nonneg _) hQ
  calc
    _ ≤ (metricScalarAt g p/2)⁻¹ * (2*Real.sqrt (g.inner (W.embedding x) q q)/d) :=
      mul_le_mul_of_nonneg_left hb hr0.le
    _ = 2*((metricScalarAt g p/2)⁻¹/d*Real.sqrt (g.inner (W.embedding x) q q)) := by ring
    _ ≤ 2*(B*κ^(-(9/16:ℝ))*((metricScalarAt g p/2)⁻¹)^(-(1/32:ℝ))) := by linarith
    _ = _ := by ring

end BryantVerification.LevelTransfer

namespace BryantVerification.Symmetry
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.UpstreamAdapter BryantVerification.CylinderGradient BryantVerification.Killing
variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}
attribute [local instance] r17ThreeCharted r17Three_isManifold r17ThreeTangentT2

/-- The true potential is uniformly bounded below by a positive multiple
of the inverse curvature scale on every entire genuine neck core. -/
theorem steady_neck_potential_lower_window (h : SteadyNoncollapsed3 g f kappa) :
    ∃ p₀ : M, ∃ κ : ℝ, 0 < κ ∧ ∀ ε : ℝ, ε ≤ 1/10000 →
      ∀ p : M, ∀ mark : SpatialNeckSphere,
      ∀ W : SpatialNeckWitness (r17ThreeMetric g) mark p ε,
      ∀ x ∈ spatialNeckClosedCore ε,
        κ/(metricScalarAt (r17ThreeMetric g) p/2) ≤ shiftedPotential f p₀ (W.embedding x) := by
  obtain ⟨p₀,a,B,ha,_hB,hu,hcompare⟩ := steady_scalar_potential_comparison h
  refine ⟨p₀,a/4,by positivity,?_⟩
  intro ε hε p mark W x hx
  have hR := neck_scalar_upper W hε x hx
  rw [r17ThreeMetric_scalar,r17ThreeMetric_scalar] at hR
  have hul : 0 < shiftedPotential f p₀ (W.embedding x) := lt_of_lt_of_le zero_lt_one (hu _)
  have hcomp := (div_le_iff₀ hul).mp (hcompare (W.embedding x)).1
  have hm := mul_le_mul_of_nonneg_right hR hul.le
  have hscale : 0 < metricScalarAt (r17ThreeMetric g) p/2 := by have := W.scalar_pos; positivity
  apply (div_le_iff₀ hscale).mpr
  rw [r17ThreeMetric_scalar]
  nlinarith

end BryantVerification.Symmetry

namespace BryantVerification.Symmetry
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.UpstreamAdapter BryantVerification.CylinderGradient BryantVerification.Killing
open BryantVerification.LevelTransfer
variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}
attribute [local instance] r17ThreeCharted r17Three_isManifold r17ThreeTangentT2

theorem steady_neck_inverse_scale_tendsto_atTop (h : SteadyNoncollapsed3 g f kappa)
    (p : ℕ → M) (hp : Tendsto (fun m => paperPotential f (p m)) atTop atTop) :
    Tendsto (fun m => (metricScalarAt (r17ThreeMetric g) (p m)/2)⁻¹) atTop atTop := by
  apply tendsto_atTop.mpr
  intro K
  let T := max K 1
  have hT : 0 < T := lt_of_lt_of_le zero_lt_one (le_max_right _ _)
  obtain ⟨a,ha⟩ := steady_scalar_small_on_high_potential h (show 0 < 1/T by positivity)
  filter_upwards [hp.eventually (eventually_ge_atTop a)] with m hm
  have hh := ha (p m) hm
  have hs : 0 < metricScalarAt (r17ThreeMetric g) (p m)/2 := by
    rw [r17ThreeMetric_scalar]; have := steady_scalar_positive h (p m); positivity
  rw [inv_eq_one_div,le_div_iff₀ hs]
  rw [r17ThreeMetric_scalar]
  have hmul := (le_div_iff₀ hT).mp hh
  have hcmp := mul_le_mul_of_nonneg_right (le_max_left K 1) (steady_scalar_positive h (p m)).le
  nlinarith

/-- Uniform vanishing of the genuinely pulled and rescaled source on every
entire neck core. Only the stated C0 decay of the original source is used. -/
theorem steady_normalized_neck_sources_vanish (h : SteadyNoncollapsed3 g f kappa) :
    ∃ p₀ : M, ∀ B : ℝ, 0 ≤ B → ∀ (p : ℕ → M) (ε d : ℕ → ℝ)
      (mark : ℕ → SpatialNeckSphere)
      (W : ∀ m, SpatialNeckWitness (r17ThreeMetric g) (mark m) (p m) (ε m))
      (Q : ℕ → ∀ q : M, TangentSpace (𝓡 3) q),
      Tendsto (fun m => paperPotential f (p m)) atTop atTop →
      Tendsto ε atTop (𝓝 0) →
      (∀ m, ((metricScalarAt (r17ThreeMetric g) (p m)/2)⁻¹)^(15/32:ℝ) ≤ d m) →
      (∀ m q, Real.sqrt ((r17ThreeMetric g).inner q (Q m q) (Q m q)) ≤
        B*(shiftedPotential f p₀ q)^(-(9/16:ℝ))) →
      ∀ α : ℝ, 0 < α → ∀ᶠ m in atTop, ∀ x ∈ spatialNeckClosedCore (ε m),
        Real.sqrt ((unitCylinderMetric.restrictOpen (spatialNeckBuffer (ε m))).inner x
          (normalizedNeckSourceAt (W m) (d m) x (Q m ((W m).embedding x)))
          (normalizedNeckSourceAt (W m) (d m) x (Q m ((W m).embedding x)))) ≤ α := by
  obtain ⟨p₀,κ,hκ,hwindow⟩ := steady_neck_potential_lower_window h
  refine ⟨p₀,?_⟩
  intro B hB p ε d mark W Q hp hε hden hQ α hα
  let r : ℕ → ℝ := fun m => (metricScalarAt (r17ThreeMetric g) (p m)/2)⁻¹
  have hr := steady_neck_inverse_scale_tendsto_atTop h p hp
  have hdecay : Tendsto (fun m => 2*B*κ^(-(9/16:ℝ))*(r m)^(-(1/32:ℝ))) atTop (𝓝 0) := by
    have hh := ((tendsto_rpow_neg_atTop (by norm_num : 0 < (1/32:ℝ))).comp hr).const_mul
      (2*B*κ^(-(9/16:ℝ)))
    simpa only [mul_zero, Function.comp_apply, r] using hh
  filter_upwards [hε.eventually (Iio_mem_nhds (by norm_num : (0:ℝ)<1/10000)),
    hr.eventually (eventually_ge_atTop 1),hdecay.eventually (Iio_mem_nhds hα)] with m hεm hrm hdm
  intro x hx
  have hdmpos : 0 < d m := (Real.rpow_pos_of_pos (lt_of_lt_of_le zero_lt_one hrm) _).trans_le (hden m)
  have hwin := hwindow (ε m) hεm.le (p m) (mark m) (W m) x hx
  rw [div_eq_mul_inv] at hwin
  have hh := normalizedNeckSourceAt_reference_bound (W m) (by linarith) hdmpos hκ hB
    hrm hwin (hden m) x hx (Q m ((W m).embedding x)) (hQ m ((W m).embedding x))
  exact hh.trans hdm.le

end BryantVerification.Symmetry
