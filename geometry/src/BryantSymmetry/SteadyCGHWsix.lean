import BryantSymmetry.CGHVectorWsix
import BryantSymmetry.CGHVectorEuclidean

noncomputable section
set_option autoImplicit false
open Bundle Manifold Set
open scoped Manifold ContDiff
universe u
namespace BryantVerification.CGHCoordinates
open DifferentialGeometry DifferentialGeometry.Geometry.Curvature DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood.FiniteHorn
open BryantVerification.Symmetry BryantVerification.Killing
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
variable {M : Type u} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3,M;ℝ⟯} {κ : ℝ}

/-- Common local W^{2,1}_6 control for the actual normalized soliton fields
and their actual transported sources, in the same CGH maps and indices.
No coordinate PDE, measurability or small-radius certificate is assumed. -/
theorem steady_cgh_family_Wsix (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M)
    {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ}
    (Phi : PointedCGHMaps (steadyNormalizedSeq h p x) P phi)
    (R : SmoothRiemannianMetric I3 P.M) (bf : BumpFamily Phi)
    (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
    (co : HalfLineMetricConvergenceData Phi R bf hsrc htgt)
    (hτ₀ : τ₀ < 0) (α : P.M) (y₀ : Model 3) (hy₀ : y₀ ∈ (extChartAt (model 3) α).target)
    (b : OrthonormalBasis (Fin 3) ℝ (EuclideanSpace ℝ (Fin 3)))
    (V : SmoothVectorField M) (d : ℕ → ℝ) :
    let U := fun k t => cghSupVector Phi k
      (steadyNativeVector (M := M) h ((metricScalarAt g (x (phi k)))⁻¹) (d k) V t)
    let Q := fun k t => cghSupVector Phi k
      (steadyNativeSource (M := M) h ((metricScalarAt g (x (phi k)))⁻¹) (d k) V t)
    ∃ a : CGHCommonCoefficients Phi R bf hsrc htgt co τ₀ α y₀ b, ∃ C : ℝ, 0 < C ∧
      ∀ (amp src : ℕ → ℝ), (∀ n, 0 ≤ amp n) → (∀ n, 0 ≤ src n) →
      (∀ n k z, z ∈ parabolicCylinder a.radius →
        ‖vectorFamilyEuclidean (U (co.φ (a.start+n))) (a.center n) b τ₀ y₀ k z‖ ≤ amp n) →
      (∀ n k z, z ∈ parabolicCylinder a.radius →
        ‖vectorFamilyEuclidean (Q (co.φ (a.start+n))) (a.center n) b τ₀ y₀ k z‖ ≤ src n) →
      ∀ n r, 0 ≤ r → r < a.radius →
        let u := vectorFamilyEuclidean (U (co.φ (a.start+n))) (a.center n) b τ₀ y₀
        (a.radius-r)^2*(rawSystemT u (parabolicCylinder r)+rawSystemH b u (parabolicCylinder r))+
          (a.radius-r)*rawSystemG b u (parabolicCylinder r)+heatSystemValueNorm u (parabolicCylinder r) ≤
          C*(amp n+(a.radius-r)^2*src n) := by
  dsimp only
  refine cgh_vector_family_Wsix Phi R bf hsrc htgt co rfl hτ₀ α y₀ hy₀ b
    (fun k t => cghSupVector Phi k (steadyNativeVector (M := M) h
      ((metricScalarAt g (x (phi k)))⁻¹) (d k) V t))
    (fun k t => cghSupVector Phi k (steadyNativeSource (M := M) h
      ((metricScalarAt g (x (phi k)))⁻¹) (d k) V t)) ?_ ?_ ?_
  · intro k
    exact cghSupVector_family_smooth Phi k _ (steadyNativeVector_family_smooth (M := M) h
      ((metricScalarAt g (x (phi k)))⁻¹) (d k) V)
  · intro k
    exact cghSupVector_family_smooth Phi k _ (steadyNativeSource_family_smooth (M := M) h
      ((metricScalarAt g (x (phi k)))⁻¹) (d k) V)
  · intro k t z
    apply pullbackVector_heat_family (fun t => sourceMetric Phi hsrc htgt k t)
      (cghSupEquiv (SourceDomain Phi k))
      (fun t => cghVector Phi k (steadyNativeVector (M := M) h
        ((metricScalarAt g (x (phi k)))⁻¹) (d k) V t))
      (fun t => cghVector Phi k (steadyNativeSource (M := M) h
        ((metricScalarAt g (x (phi k)))⁻¹) (d k) V t)) t z
    have hp := steady_cgh_vector_PDE h p x Phi hsrc htgt V d k t z
    have he := steadyPointed_scalar h p (x (phi k))
    dsimp only at hp
    rw [he] at hp
    exact hp

/-- The entire CGH family and its common local estimate exist from the
original soliton data. CGH convergence is not an additional hypothesis. -/
theorem steady_normalized_CGH_Wsix (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M) :
    ∃ (P : PointedRiemannianManifold.{u,0,0} I3) (phi : ℕ → ℕ), StrictMono phi ∧
      ∃ (Phi : PointedCGHMaps (steadyNormalizedSeq h p x) P phi)
        (R : SmoothRiemannianMetric I3 P.M) (bf : BumpFamily Phi)
        (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
        (co : HalfLineMetricConvergenceData Phi R bf hsrc htgt),
      ∀ (τ₀ : ℝ), τ₀ < 0 → ∀ (α : P.M) (y₀ : Model 3), y₀ ∈ (extChartAt (model 3) α).target →
      ∀ (b : OrthonormalBasis (Fin 3) ℝ (EuclideanSpace ℝ (Fin 3)))
        (V : SmoothVectorField M) (d : ℕ → ℝ),
    let U := fun k t => cghSupVector Phi k
      (steadyNativeVector (M := M) h ((metricScalarAt g (x (phi k)))⁻¹) (d k) V t)
    let Q := fun k t => cghSupVector Phi k
      (steadyNativeSource (M := M) h ((metricScalarAt g (x (phi k)))⁻¹) (d k) V t)
    ∃ a : CGHCommonCoefficients Phi R bf hsrc htgt co τ₀ α y₀ b, ∃ C : ℝ, 0 < C ∧
      ∀ (amp src : ℕ → ℝ), (∀ n, 0 ≤ amp n) → (∀ n, 0 ≤ src n) →
      (∀ n k z, z ∈ parabolicCylinder a.radius →
        ‖vectorFamilyEuclidean (U (co.φ (a.start+n))) (a.center n) b τ₀ y₀ k z‖ ≤ amp n) →
      (∀ n k z, z ∈ parabolicCylinder a.radius →
        ‖vectorFamilyEuclidean (Q (co.φ (a.start+n))) (a.center n) b τ₀ y₀ k z‖ ≤ src n) →
      ∀ n r, 0 ≤ r → r < a.radius →
        let u := vectorFamilyEuclidean (U (co.φ (a.start+n))) (a.center n) b τ₀ y₀
        (a.radius-r)^2*(rawSystemT u (parabolicCylinder r)+rawSystemH b u (parabolicCylinder r))+
          (a.radius-r)*rawSystemG b u (parabolicCylinder r)+heatSystemValueNorm u (parabolicCylinder r) ≤
          C*(amp n+(a.radius-r)^2*src n) := by
  obtain ⟨P,phi,hphi,Phi,R,bf,hsrc,htgt,co,_hbound,_heq⟩ := steady_normalized_common_bounds h p x
  exact ⟨P,phi,hphi,Phi,R,bf,hsrc,htgt,co,fun τ₀ hτ₀ α y₀ hy₀ b V d =>
    steady_cgh_family_Wsix h p x Phi R bf hsrc htgt co hτ₀ α y₀ hy₀ b V d⟩

end BryantVerification.CGHCoordinates
