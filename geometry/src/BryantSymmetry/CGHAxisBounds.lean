import BryantSymmetry.SteadyCGHAxisEnergy
import BryantSymmetry.SteadyAxisAsField
import BryantSymmetry.CoordinateMetricEnergy
import BryantSymmetry.SteadyCGHCompactness
import BryantSymmetry.CGHVectorEuclidean

noncomputable section
set_option autoImplicit false
open Bundle Manifold
open scoped Manifold ContDiff
universe u
namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry.Curvature DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood.FiniteHorn
open DifferentialGeometry.PDE.RicciFlow.Surgery.Topology
open BryantVerification.ParabolicLp BryantVerification.Killing
open BryantVerification.CGHCoordinates BryantVerification.UpstreamAdapter BryantVerification.Symmetry
set_option maxHeartbeats 1200000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
attribute [local instance] PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact
attribute [local instance] PointedFlowData.topology PointedFlowData.charted
  PointedFlowData.smooth PointedFlowData.t2 PointedFlowData.sigmaCompact
attribute [local instance] sourceDomTop sourceDomCharted sourceDomSmooth sourceDomT2
  targetDomTop targetDomCharted targetDomSmooth targetDomT2 cghSupCharted cghSup_isManifold
variable {τ₀ : ℝ}
variable {M : Type u} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3,M;ℝ⟯} {κ : ℝ}


local notation "ST" => WithLp 2 (ℝ × EuclideanSpace ℝ (Fin 3))

theorem steady_cgh_axis_scalar_pos (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M)
    {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ}
    (Phi : PointedCGHMaps (steadyNormalizedSeq h p x) P phi)
    (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
    (k : ℕ) (t : ℝ) (y : SourceDomain Phi k) :
    0 < metricScalarAt (supMetric (sourceMetric Phi hsrc htgt k t)) y := by
  rw [cghSupMetric_scalar,steadyNormalizedSeq_metric_scalar]
  simpa only [inv_inv] using steadyNativeMetric_scalar_pos h
    (inv_pos.mpr (steady_scalar_positive h (x (phi k)))) t (Phi.map k (y : P.M))

/-- Uniform chart C0 control of the actual axis is derived, not assumed. -/
theorem steady_cgh_axis_common_C0 (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M)
    {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ}
    (Phi : PointedCGHMaps (steadyNormalizedSeq h p x) P phi)
    (R : SmoothRiemannianMetric I3 P.M) (bf : BumpFamily Phi)
    (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
    (co : HalfLineMetricConvergenceData Phi R bf hsrc htgt) :
    ∃ C : ℝ, 0 < C ∧ ∀ (τ₀ : ℝ) (α : P.M) (y₀ : Model 3)
      (b : OrthonormalBasis (Fin 3) ℝ (EuclideanSpace ℝ (Fin 3)))
      (a : CGHCommonCoefficients Phi R bf hsrc htgt co τ₀ α y₀ b) (n : ℕ) (j : Fin 3) (z : ST),
      z ∈ parabolicCylinder a.radius →
      ‖vectorFamilyEuclidean (steadyCGHAxis h p x Phi (co.φ (a.start+n)))
        (a.center n) b τ₀ y₀ j z‖ ≤ Real.sqrt (9*a.A*C) := by
  obtain ⟨C,η,hC,_hη,hid⟩ := steady_cgh_axis_energy_Ricci h p x Phi hsrc htgt
  refine ⟨C,hC,?_⟩
  intro τ₀ α y₀ b a n j z hz
  let c := shiftedRealCoordinates b τ₀ y₀ z
  let k := co.φ (a.start+n)
  let G := supMetric (sourceMetric Phi hsrc htgt k c.1)
  let Z := steadyCGHAxis h p x Phi k c.1
  have hchart := a.chart n z (parabolicCylinder_mono a.radius_pos.le a.radius_lt_outer.le hz)
  have hbound := a.bounds n z hz
  have he : G.inner ((extChartAt (model 3) (a.center n)).symm c.2)
      (Z ((extChartAt (model 3) (a.center n)).symm c.2))
      (Z ((extChartAt (model 3) (a.center n)).symm c.2)) ≤ C := by
    have hh := (hid k c.1 ((extChartAt (model 3) (a.center n)).symm c.2)).1
    have hp := steady_cgh_axis_scalar_pos h p x Phi hsrc htgt k c.1
      ((extChartAt (model 3) (a.center n)).symm c.2)
    have hr : 0 < (metricScalarAt g (x (phi k)))⁻¹ := inv_pos.mpr (steady_scalar_positive h _)
    have hnon := mul_nonneg (inv_pos.mpr hr).le hp.le
    linarith
  have hh := localVectorCoordinates_bound G (a.center n) b Z hchart a.A_pos hC.le hbound.1 hbound.2.1 he j
  simpa only [vectorFamilyEuclidean,complexCoordinateLift,complexModelComponent_apply,Complex.norm_real,Real.norm_eq_abs]
    using hh

end BryantVerification.VectorTransport
