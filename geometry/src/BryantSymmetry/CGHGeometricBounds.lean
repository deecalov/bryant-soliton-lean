import BryantSymmetry.CommonGeometricSpatialBounds
import BryantSymmetry.HeatEntryEllipticity

noncomputable section
set_option autoImplicit false
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology
universe u
namespace BryantVerification.CGHCoordinates
open DifferentialGeometry DifferentialGeometry.Geometry.Curvature DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood.FiniteHorn
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open DifferentialGeometry.PDE.RicciFlow.Surgery.Topology
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry
open BryantVerification.ParabolicLp BryantVerification.VectorTransport
set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
attribute [local instance] PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact
attribute [local instance] cghSupCharted cghSup_isManifold
variable {X : PointedFlowSeq.{u,0,0} (I := I3)} {P : PointedRiemannianManifold.{u,0,0} I3}
  {phi : ℕ → ℕ} (Phi : PointedCGHMaps X P phi) (R : SmoothRiemannianMetric I3 P.M)
  (bf : BumpFamily Phi) (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
  (co : HalfLineMetricConvergenceData Phi R bf hsrc htgt)

/-- The actual CGH metric extensions have common analytic spatial bounds in
the corresponding supnorm charts, on every compact ancient time window. -/
theorem cgh_common_geometric_spatial_bounds (hD : X.D = ancientTimeInterval)
    (α : P.M) {K : Set (Model 3)} (hK : IsCompact K)
    (hKt : K ⊆ (extChartAt (model 3) α).target) {a b : ℝ} (hab : a < b) (hb : b < 0) :
    CommonGeometricSpatialBounds
      (fun n t => supMetric (gSeqExt Phi R bf hsrc htgt (co.φ n) t)) α K (Icc a b) := by
  have hreg : Iio (0:ℝ) ⊆ X.D.regular := by rw [hD]; exact Subset.rfl
  have hcarrier : X.D.carrier = Iic (0:ℝ) := by rw [hD]; rfl
  have hwin : Icc a b ⊆ X.D.regular := fun t ht => hreg (lt_of_le_of_lt ht.2 hb)
  have hg := co.metricSmooth Phi hcarrier hreg
  obtain ⟨m,hm⟩ := exists_nat_ge (-a)
  have hconv : ∀ K' : Set P.M, IsCompact K' → ∀ r : ℕ, ∀ ε : ℝ, 0 < ε →
      ∃ N : ℕ, ∀ n ≥ N, ∀ t ∈ Icc a b,
        metricDerivNormSupOn K' r (gSeqExt Phi R bf hsrc htgt (co.φ n) t) (co.gInf t) R < ε := by
    intro K' hK' r ε hε
    obtain ⟨N,hN⟩ := (co.convergenceOn m).convergence K' hK' r ε hε
    exact ⟨N,fun n hn t ht => hN n hn t ⟨by linarith [ht.1],by linarith [ht.2]⟩⟩
  exact common_geometric_spatial_bounds (supMetric R) _ _ (supMetric_smooth _ hg) hwin
    isCompact_Icc (uniqueDiffOn_Icc hab) (supMetric_uniform_convergence R _ _ _ hconv) α hK hKt

end BryantVerification.CGHCoordinates
