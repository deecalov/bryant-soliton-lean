import BryantSymmetry.NeckGradientEstimate
import DifferentialGeometry.Geometry.Flow.RicciFlow.Perelman.KappaSolutions.UnitCylinderConnector
import DifferentialGeometry.Geometry.Metric.Evaluation
import Mathlib.Topology.Order.IntermediateValue

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold Topology ContDiff
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 600000
namespace BryantVerification.CylinderGradient
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Metric
open DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

theorem unitCylinder_axis_inner (U : TopologicalSpace.Opens SpatialNeckCylinder)
    (x : U) (v : TangentSpace SpatialNeckCylinderModel x) :
    (unitCylinderMetric.restrictOpen U).inner x (restrictedCylinderAxis U x) v = v.2 := by
  rcases x with ⟨⟨y, z⟩, hx⟩
  rcases v with ⟨V, a⟩
  change unitCylinderMetric.inner (y, z) (0, 1) (V, a) = a
  rw [unitCylinderMetric_inner]
  simp

theorem orient_axis_estimate {ε d : ℝ} (hε : 0 < ε) (hd : d < 1)
    (mark : SpatialNeckSphere)
    (Z : ∀ x : spatialNeckBuffer ε, TangentSpace SpatialNeckCylinderModel x)
    (hc : Continuous (fun x => (Z x).2))
    (he : ∀ x ∈ spatialNeckClosedCore ε, ∃ σ : ℝ, (σ = 1 ∨ σ = -1) ∧
      (unitCylinderMetric.restrictOpen (spatialNeckBuffer ε)).inner x
        (Z x - σ • restrictedCylinderAxis (spatialNeckBuffer ε) x)
        (Z x - σ • restrictedCylinderAxis (spatialNeckBuffer ε) x) ≤ d) :
    ∃ σ : ℝ, (σ = 1 ∨ σ = -1) ∧ ∀ x ∈ spatialNeckClosedCore ε,
      (unitCylinderMetric.restrictOpen (spatialNeckBuffer ε)).inner x
        (Z x - σ • restrictedCylinderAxis (spatialNeckBuffer ε) x)
        (Z x - σ • restrictedCylinderAxis (spatialNeckBuffer ε) x) ≤ d := by
  let b := spatialNeckCentralPoint ε hε mark
  have hb : b ∈ spatialNeckClosedCore ε :=
    spatialNeckCentralDomain_subset_core ε hε (spatialNeckCentralPoint_mem ε hε mark)
  have hsign (x : spatialNeckBuffer ε) (σ : ℝ) (hσ : σ = 1 ∨ σ = -1)
      (hs : (unitCylinderMetric.restrictOpen (spatialNeckBuffer ε)).inner x
        (Z x - σ • restrictedCylinderAxis (spatialNeckBuffer ε) x)
        (Z x - σ • restrictedCylinderAxis (spatialNeckBuffer ε) x) ≤ d) : 0 < σ * (Z x).2 := by
    rw [restrictedUnitCylinder_axis_distance] at hs
    have hq := metric_inner_self_nonneg (unitCylinderMetric.restrictOpen (spatialNeckBuffer ε)) x (Z x)
    rcases hσ with rfl | rfl <;> nlinarith
  have hnz (x : spatialNeckBuffer ε) (hx : x ∈ spatialNeckClosedCore ε) : (Z x).2 ≠ 0 := by
    obtain ⟨σ, hσ, hs⟩ := he x hx
    have hh := hsign x σ hσ hs
    intro hz
    rw [hz, mul_zero] at hh
    exact (lt_irrefl 0) hh
  obtain ⟨σ, hσ, hs⟩ := he b hb
  have hbpos := hsign b σ hσ hs
  have hpos (x : spatialNeckBuffer ε) (hx : x ∈ spatialNeckClosedCore ε) : 0 < σ * (Z x).2 := by
    obtain ⟨β, hβ, hβ0, hβ1, hcore, _hlength⟩ :=
      unitCylinder_exists_short_core_connector ε b x hb hx
    have hcont : ContinuousOn (fun t : ℝ => σ * (Z (β t)).2) (Icc 0 1) :=
      continuous_const.continuousOn.mul (hc.comp_continuousOn hβ.continuousOn)
    by_contra hp
    have hleft : 0 ≤ σ * (Z (β 0)).2 := by rw [hβ0]; exact hbpos.le
    have hright : σ * (Z (β 1)).2 ≤ 0 := by rw [hβ1]; linarith
    obtain ⟨t, ht, hzero⟩ := intermediate_value_Icc' zero_le_one hcont ⟨hright, hleft⟩
    have hσne : σ ≠ 0 := by rcases hσ with rfl | rfl <;> norm_num
    exact hnz (β t) (hcore t) ((mul_eq_zero.mp hzero).resolve_left hσne)
  refine ⟨σ, hσ, fun x hx => ?_⟩
  obtain ⟨τ, hτ, heτ⟩ := he x hx
  have hxp := hpos x hx
  have hxt := hsign x τ hτ heτ
  have heq : τ = σ := by
    rcases hτ with rfl | rfl <;> rcases hσ with rfl | rfl <;> norm_num at * <;> linarith
  rwa [← heq]

variable {E H N : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  [FiniteDimensional ℝ E] [CompleteSpace E] [TopologicalSpace H]
  {I : ModelWithCorners ℝ E H} [I.Boundaryless]
  [TopologicalSpace N] [ChartedSpace H N] [IsManifold I ∞ N]
  [T2Space N] [SigmaCompactSpace N]
  {g : SmoothRiemannianMetric I N} {mark : SpatialNeckSphere} {p : N} {ε : ℝ}

theorem neckPotentialGradient_axis_continuous (W : SpatialNeckWitness g mark p ε)
    (F : N → ℝ) (hF : ContMDiff I 𝓘(ℝ, ℝ) ∞ F) (C : ℝ) :
    Continuous (fun x => (neckPotentialGradient W F C x).2) := by
  let G := unitCylinderMetric.restrictOpen (spatialNeckBuffer ε)
  have hgrad := gradFun_contMDiff_total_section W.normalizedMetric
    (hF.comp W.smooth_embedding.contMDiff)
  have haxis := contMDiff_restrictedCylinderAxis (I := 𝓡 2) (spatialNeckBuffer ε)
  have hh := (contMDiff_metric_inner G ⟨_, haxis⟩ ⟨_, hgrad⟩).continuous
  change Continuous (fun x => G.inner x (restrictedCylinderAxis (spatialNeckBuffer ε) x)
    (gradFun W.normalizedMetric (F ∘ W.embedding) x)) at hh
  simp only [G, unitCylinder_axis_inner] at hh
  exact continuous_const.mul hh

theorem neck_gradient_oriented_estimate (W : SpatialNeckWitness g mark p ε)
    (hε : ε ≤ 1 / 10000) (F : N → ℝ) (hF : ContMDiff I 𝓘(ℝ, ℝ) ∞ F)
    {C η : ℝ} (hC : 0 < C) (hη : 1 ≤ η)
    (hid : ∀ y, metricScalarAt g y + g.inner y (gradFun g F y) (gradFun g F y) = C)
    (hR : ∀ y, 0 ≤ metricScalarAt g y)
    (hRic : ∀ y, 2 * ricciTensor g y (gradFun g F y) (gradFun g F y) ≤ η * metricScalarAt g y ^ 2)
    (hsmall : (2 + 8 * η) * metricScalarAt g p / C + 5186 * ε < 1) :
    ∃ σ : ℝ, (σ = 1 ∨ σ = -1) ∧ ∀ x ∈ spatialNeckClosedCore ε,
      (unitCylinderMetric.restrictOpen (spatialNeckBuffer ε)).inner x
        (neckPotentialGradient W F C x - σ • restrictedCylinderAxis (spatialNeckBuffer ε) x)
        (neckPotentialGradient W F C x - σ • restrictedCylinderAxis (spatialNeckBuffer ε) x) ≤
      (2 + 8 * η) * metricScalarAt g p / C + 5186 * ε :=
  orient_axis_estimate W.epsilon_pos hsmall mark (neckPotentialGradient W F C)
    (neckPotentialGradient_axis_continuous W F hF C)
    (neck_gradient_axis_estimate W hε F hF hC hη hid hR hRic)

end BryantVerification.CylinderGradient
