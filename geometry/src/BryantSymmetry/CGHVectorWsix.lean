import BryantSymmetry.CGHCommonCoefficients
import BryantSymmetry.LocalizedGeometricFamily

noncomputable section
set_option autoImplicit false
open Bundle Manifold Set
open scoped Manifold ContDiff
universe u
namespace BryantVerification.CGHCoordinates
open DifferentialGeometry DifferentialGeometry.Geometry.Curvature DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood.FiniteHorn
open BryantVerification.Killing
open BryantVerification.UpstreamAdapter BryantVerification.VectorTransport BryantVerification.ParabolicLp
set_option maxHeartbeats 1400000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
attribute [local instance] PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact
attribute [local instance] sourceDomTop sourceDomCharted sourceDomSmooth sourceDomT2
  cghSupCharted cghSup_isManifold
local notation "ST" => WithLp 2 (ℝ × EuclideanSpace ℝ (Fin 3))
variable {τ₀ : ℝ}
variable {X : PointedFlowSeq.{u,0,0} (I := I3)} {P : PointedRiemannianManifold.{u,0,0} I3}
  {phi : ℕ → ℕ} (Phi : PointedCGHMaps X P phi) (R : SmoothRiemannianMetric I3 P.M)
  (bf : BumpFamily Phi) (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
  (co : HalfLineMetricConvergenceData Phi R bf hsrc htgt)

/-- The true intrinsic vector equation on the varying CGH sources has one
local W^{2,1}_6 constant. All coefficient hypotheses and the radius are derived. -/
theorem cgh_vector_family_Wsix (hD : X.D = ancientTimeInterval)
    (hτ₀ : τ₀ < 0) (α : P.M) (y₀ : Model 3) (hy₀ : y₀ ∈ (extChartAt (model 3) α).target)
    (b : OrthonormalBasis (Fin 3) ℝ (EuclideanSpace ℝ (Fin 3)))
    (U Q : ∀ k, ℝ → SmoothVectorField (SourceDomain Phi k))
    (hU : ∀ k, ContMDiff (𝓘(ℝ).prod (model 3)) (model 3).tangent ∞
      (fun p : ℝ × SourceDomain Phi k => (⟨p.2,U k p.1 p.2⟩ : TangentBundle (model 3) (SourceDomain Phi k))))
    (hQ : ∀ k, ContMDiff (𝓘(ℝ).prod (model 3)) (model 3).tangent ∞
      (fun p : ℝ × SourceDomain Phi k => (⟨p.2,Q k p.1 p.2⟩ : TangentBundle (model 3) (SourceDomain Phi k))))
    (hpde : ∀ k t x, HasDerivAt (fun s => U k s x)
      (heatVector (supMetric (sourceMetric Phi hsrc htgt k t)) (U k t) x-Q k t x) t) :
    ∃ d : CGHCommonCoefficients Phi R bf hsrc htgt co τ₀ α y₀ b, ∃ C : ℝ, 0 < C ∧
      ∀ (amp src : ℕ → ℝ), (∀ n, 0 ≤ amp n) → (∀ n, 0 ≤ src n) →
      (∀ n k z, z ∈ parabolicCylinder d.radius →
        ‖vectorFamilyEuclidean (U (co.φ (d.start+n))) (d.center n) b τ₀ y₀ k z‖ ≤ amp n) →
      (∀ n k z, z ∈ parabolicCylinder d.radius →
        ‖vectorFamilyEuclidean (Q (co.φ (d.start+n))) (d.center n) b τ₀ y₀ k z‖ ≤ src n) →
      ∀ n r, 0 ≤ r → r < d.radius →
        let u := vectorFamilyEuclidean (U (co.φ (d.start+n))) (d.center n) b τ₀ y₀
        (d.radius-r)^2*(rawSystemT u (parabolicCylinder r)+rawSystemH b u (parabolicCylinder r))+
          (d.radius-r)*rawSystemG b u (parabolicCylinder r)+heatSystemValueNorm u (parabolicCylinder r) ≤
          C*(amp n+(d.radius-r)^2*src n) := by
  obtain ⟨d⟩ := cgh_common_coefficients Phi R bf hsrc htgt co hD hτ₀ α y₀ hy₀ b
  refine ⟨d,?_⟩
  exact localized_geometric_vector_family_Wsix
    (fun n t => supMetric (sourceMetric Phi hsrc htgt (co.φ (d.start+n)) t))
    (fun n => cgh_source_metric_smooth Phi hsrc htgt (co.φ (d.start+n)))
    (fun n => U (co.φ (d.start+n))) (fun n => Q (co.φ (d.start+n))) d.center b τ₀ y₀
    (fun n => hU _) (fun n => hQ _) (fun n => hpde _)
    d.radius_pos d.radius_le_one d.radius_lt_outer d.A_pos d.G_pos.le d.D_pos.le d.S_pos.le d.ε_pos.le
    d.chart d.bounds d.time d.oscillation d.small

end BryantVerification.CGHCoordinates
