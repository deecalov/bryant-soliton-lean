import BryantSymmetry.SteadyNativeRegularity
import BryantSymmetry.CGHModelConvergence
import BryantSymmetry.VectorFamilyEuclideanPDE

noncomputable section
set_option autoImplicit false
open Bundle Manifold Set
open scoped Manifold ContDiff
universe u
namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry.Curvature DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood.FiniteHorn
open DifferentialGeometry.PDE.RicciFlow.Surgery.Topology
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.CGHCoordinates
open BryantVerification.ParabolicLp BryantVerification.Killing
set_option maxHeartbeats 300000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
attribute [local instance] PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact
attribute [local instance] PointedFlowData.topology PointedFlowData.charted
  PointedFlowData.smooth PointedFlowData.t2 PointedFlowData.sigmaCompact
attribute [local instance] sourceDomTop sourceDomCharted sourceDomSmooth sourceDomT2
  targetDomTop targetDomCharted targetDomSmooth targetDomT2 cghSupCharted cghSup_isManifold
variable {X : PointedFlowSeq.{u,0,0} (I := I3)} {P : PointedRiemannianManifold.{u,0,0} I3}
  {phi : ℕ → ℕ} (Phi : PointedCGHMaps X P phi)

def cghSupVector (k : ℕ) (V : VectorSection I3 (X.term (phi k)).M) :
    SmoothVectorField (SourceDomain Phi k) :=
  pullbackVector (cghSupEquiv (SourceDomain Phi k)) (cghVector Phi k V)

theorem cghSupVector_family_smooth (k : ℕ) (U : ℝ → VectorSection I3 (X.term (phi k)).M)
    (hU : ContMDiff (𝓘(ℝ).prod I3) I3.tangent ∞
      (fun p : ℝ × (X.term (phi k)).M => (⟨p.2,U p.1 p.2⟩ : TangentBundle I3 (X.term (phi k)).M))) :
    ContMDiff (𝓘(ℝ).prod (model 3)) (model 3).tangent ∞
      (fun p : ℝ × SourceDomain Phi k => (⟨p.2,cghSupVector Phi k (U p.1) p.2⟩ :
        TangentBundle (model 3) (SourceDomain Phi k))) :=
  fixed_pullbackVector_family_smooth (cghSupEquiv (SourceDomain Phi k))
    (fun t => cghVector Phi k (U t))
    (fixed_pullbackVector_family_smooth (sourceTargetDiff Phi k)
      (fun t => openVector (targetOpen Phi k) (U t)) (openVector_family_smooth _ U hU))

theorem cghSupVector_heat_family (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
    (k : ℕ) (U Q : ℝ → VectorSection I3 (X.term (phi k)).M) (t : ℝ) (x : SourceDomain Phi k)
    (h : HasDerivAt (fun s => U s (Phi.map k (x : P.M)))
      (heatVector ((X.term (phi k)).S.base.metric t) (U t) (Phi.map k (x : P.M))-
        Q t (Phi.map k (x : P.M))) t) :
    HasDerivAt (fun s => cghSupVector Phi k (U s) x)
      (heatVector (supMetric (sourceMetric Phi hsrc htgt k t)) (cghSupVector Phi k (U t)) x-
        cghSupVector Phi k (Q t) x) t :=
  pullbackVector_heat_family (fun t => sourceMetric Phi hsrc htgt k t)
    (cghSupEquiv (SourceDomain Phi k)) (fun t => cghVector Phi k (U t))
    (fun t => cghVector Phi k (Q t)) t x
    (cghVector_heat_family Phi hsrc htgt k U Q t x h)

section Steady
variable {M : Type u} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3,M;ℝ⟯} {κ : ℝ}
theorem steady_cgh_complex_PDE (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M)
    {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ}
    (Phi : PointedCGHMaps (steadyNormalizedSeq h p x) P phi)
    (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
    (V : SmoothVectorField M) (d : ℕ → ℝ) (k : ℕ) (α : SourceDomain Phi k)
    (b : OrthonormalBasis (Fin 3) ℝ (EuclideanSpace ℝ (Fin 3))) (τ : ℝ) (y₀ : Model 3)
    (j : Fin 3) (z : WithLp 2 (ℝ × EuclideanSpace ℝ (Fin 3)))
    (hy : (shiftedRealCoordinates b τ y₀ z).2 ∈ (extChartAt (model 3) α).target) :
    let r := (metricScalarAt g (x (phi k)))⁻¹
    let U := fun t => cghSupVector Phi k (steadyNativeVector (M := M) h r (d k) V t)
    let Q := fun t => cghSupVector Phi k (steadyNativeSource (M := M) h r (d k) V t)
    let m := fun z => supMetric (sourceMetric Phi hsrc htgt k (shiftedRealCoordinates b τ y₀ z).1)
    let y := fun z => (shiftedRealCoordinates b τ y₀ z).2
    rawHeatSystemOperator b (geometricPrincipal m α y) (geometricFirst m α y) (geometricZero m α y)
      (vectorFamilyEuclidean U α b τ y₀) j z = -vectorFamilyEuclidean Q α b τ y₀ j z := by
  dsimp only
  exact vectorFamily_Euclidean_complex_PDE
    (fun t => supMetric (sourceMetric Phi hsrc htgt k t))
    (fun t => cghSupVector Phi k (steadyNativeVector (M := M) h
      ((metricScalarAt g (x (phi k)))⁻¹) (d k) V t))
    (fun t => cghSupVector Phi k (steadyNativeSource (M := M) h
      ((metricScalarAt g (x (phi k)))⁻¹) (d k) V t))
    (cghSupVector_family_smooth Phi k _ (steadyNativeVector_family_smooth (M := M) h
      ((metricScalarAt g (x (phi k)))⁻¹) (d k) V))
    (fun t z => pullbackVector_heat_family (fun t => sourceMetric Phi hsrc htgt k t)
      (cghSupEquiv (SourceDomain Phi k))
      (fun t => cghVector Phi k (steadyNativeVector (M := M) h
        ((metricScalarAt g (x (phi k)))⁻¹) (d k) V t))
      (fun t => cghVector Phi k (steadyNativeSource (M := M) h
        ((metricScalarAt g (x (phi k)))⁻¹) (d k) V t)) t z
      (by
        have hp := steady_cgh_vector_PDE h p x Phi hsrc htgt V d k t z
        have he := steadyPointed_scalar h p (x (phi k))
        dsimp only at hp
        rw [he] at hp
        exact hp)) α b τ y₀ j z hy

end Steady
end BryantVerification.VectorTransport
