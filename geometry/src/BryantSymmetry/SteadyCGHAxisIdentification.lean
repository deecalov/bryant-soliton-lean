import BryantSymmetry.CGHAxisFromSoliton
import BryantSymmetry.CGHAxisCompactness
import BryantSymmetry.AxisBilinearLimit
import BryantSymmetry.SteadyAxisAsField
import BryantSymmetry.CoordinateMetricEnergy
import BryantSymmetry.SteadyCGHCompactness
import BryantSymmetry.CGHVectorEuclidean

noncomputable section
set_option autoImplicit false
open Bundle Manifold Filter
open scoped Manifold ContDiff Topology
universe u
namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry.Curvature DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood.FiniteHorn
open DifferentialGeometry.PDE.RicciFlow.Surgery.Topology
open DifferentialGeometry.Geometry.Metric DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.CylinderGradient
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
variable {M : Type u} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3,M;ℝ⟯} {κ : ℝ}


local notation "ST" => WithLp 2 (ℝ × EuclideanSpace ℝ (Fin 3))

/-- Identification of any genuine contraction limit in these very CGH maps.
The three convergence hypotheses remain explicit; none asserts nonzero length,
Ricci-nullness, or an axial direction. -/
theorem steady_cgh_axis_identification_of_limits (h : SteadyNoncollapsed3 g f κ)
    (p : M) (x : ℕ → M)
    (hescape : Tendsto (fun n => (riemannianEDistOf g p (x n)).toReal) atTop atTop)
    {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ} (hphi : StrictMono phi)
    (Phi : PointedCGHMaps (steadyNormalizedSeq h p x) P phi)
    (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi) :
    ∃ C : ℝ, 0 < C ∧ ∀ (A : Type) [TopologicalSpace A] [PreconnectedSpace A]
      (_a₀ : A) (q : A → SpatialNeckCylinder)
      (Z : ∀ a, TangentSpace SpatialNeckCylinderModel (q a)),
      Continuous (fun a => (Z a).2) → ∀ (idx : ℕ → ℕ), StrictMono idx →
      ∀ (Y : ∀ n, A → SourceDomain Phi (idx n)) (t : A → ℝ) (s : A → ℝ),
      (∀ a, Tendsto (fun n =>
        let G := supMetric (sourceMetric Phi hsrc htgt (idx n) (t a))
        let V := steadyCGHAxis h p x Phi (idx n) (t a)
        G.inner (Y n a) (V (Y n a)) (V (Y n a))) atTop
          (𝓝 (unitCylinderMetric.inner (q a) (Z a) (Z a)))) →
      (∀ a, Tendsto (fun n =>
        let G := supMetric (sourceMetric Phi hsrc htgt (idx n) (t a))
        let V := steadyCGHAxis h p x Phi (idx n) (t a)
        ricciTensor G (Y n a) (V (Y n a)) (V (Y n a))) atTop
          (𝓝 (ricciTensor unitCylinderMetric (q a) (Z a) (Z a)))) →
      (∀ a, Tendsto (fun n => metricScalarAt
        (supMetric (sourceMetric Phi hsrc htgt (idx n) (t a))) (Y n a)) atTop (𝓝 (s a))) →
      ∃ σ : ℝ, (σ=1 ∨ σ = -1) ∧ ∀ a, Z a=(0,σ*Real.sqrt C) ∧ Z a ≠ 0 := by
  obtain ⟨C,η,hC,_hη,hid⟩ := steady_cgh_axis_energy_Ricci h p x Phi hsrc htgt
  refine ⟨C,hC,?_⟩
  intro A _ _ a₀ q Z hc idx hidx Y t s hG hRic hs
  have hr := (steady_normalization_scale_diverges h p x hescape).comp
    (hphi.comp hidx).tendsto_atTop
  have hlim (a : A) : unitCylinderMetric.inner (q a) (Z a) (Z a)=C ∧
      ricciTensor unitCylinderMetric (q a) (Z a) (Z a) ≤ 0 := by
    exact axis_scalar_limits hr (hs a) (hG a) (hRic a)
      (fun n => (hid (idx n) (t a) (Y n a)).1)
      (fun n => (hid (idx n) (t a) (Y n a)).2)
  exact cylinder_limit_axis a₀ q Z hc hC (fun a => (hlim a).1) (fun a => (hlim a).2)

end BryantVerification.VectorTransport
