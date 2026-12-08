import BryantSymmetry.CylinderGlobalLimit

/-! Gluing of the chart limits for the actual normalized soliton.

`steady_normalized_CGH_common_subsequence` gives one sequence of indices for a finite family of
common charts, with arbitrary centre times. `chartCylField_axial_glue` glues the chart limits
on the cylinder. Together: along one sequence of indices, the limits of all charts of the
family define one field on the covered part of the cylinder — two charts give the same
vector at the same time and point — and this field does not depend on the axial coordinate
along every connected axial interval covered by the working domains of the charts. -/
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
open BryantVerification.CylinderGradient
open BryantVerification.ParabolicLp BryantVerification.Killing
open BryantVerification.CGHCoordinates BryantVerification.UpstreamAdapter BryantVerification.Symmetry
set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST" => WithLp 2 (ℝ × E3)

attribute [local instance] PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact
attribute [local instance] PointedFlowData.topology PointedFlowData.charted
  PointedFlowData.smooth PointedFlowData.t2 PointedFlowData.sigmaCompact
attribute [local instance] sourceDomTop sourceDomCharted sourceDomSmooth sourceDomT2
  targetDomTop targetDomCharted targetDomSmooth targetDomT2 cghSupCharted cghSup_isManifold

variable {M : Type u} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3,M;ℝ⟯} {κ : ℝ}

/-- **The glued limit is independent of the axial coordinate.** From the soliton and an
escaping sequence alone, for a finite family of common charts with uniform component C⁰ bounds
of field and source: along one sequence of indices the fields converge in every chart to
continuous limits `v i`, and the limits read on the cylinder (`chartCylField`) coincide at any
two points `(θ, z₁)`, `(θ, z₂)` of a connected axial interval covered by the working domains
of the charts, in whichever charts the two points are read. -/
theorem steady_normalized_CGH_axial_gluing (h : SteadyNoncollapsed3 g f κ) (p : M)
    (x : ℕ → M)
    (hescape : Tendsto (fun n => (riemannianEDistOf g p (x n)).toReal) atTop atTop) :
    ∃ (P : PointedRiemannianManifold.{u,0,0} I3) (phi : ℕ → ℕ), StrictMono phi ∧
      ∃ (Phi : PointedCGHMaps (steadyNormalizedSeq h p x) P phi)
        (R : SmoothRiemannianMetric I3 P.M) (bf : BumpFamily Phi)
        (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
        (co : HalfLineMetricConvergenceData Phi R bf hsrc htgt)
        (mark : SpatialNeckSphere)
        (e : SpatialNeckCylinder ≃ₘ⟮SpatialNeckCylinderModel, I3⟯ P.M),
        e (mark, 0) = P.basepoint ∧
        (∀ s : ℝ, ∀ hs : s ≤ 0, Diffeomorph.pullbackMetricCross (co.gInf s) e =
          scalarOneShrinkingCylinderMetric s (hs.trans_lt (by norm_num))) ∧
        ∃ A : ∀ (τ₀ : ℝ), τ₀ < 0 → ∀ (α : P.M) (y₀ : Model 3),
          y₀ ∈ (extChartAt (model 3) α).target → ∀ b : OrthonormalBasis (Fin 3) ℝ E3,
          CGHCommonCoefficients Phi R bf hsrc htgt co τ₀ α y₀ b,
        ∀ (V : ℕ → SmoothVectorField M) (d : ℕ → ℝ),
        let U := fun k t => cghSupVector Phi k
          (steadyNativeVector (M := M) h ((metricScalarAt g (x (phi k)))⁻¹) (d k) (V k) t)
        let Q := fun k t => cghSupVector Phi k
          (steadyNativeSource (M := M) h ((metricScalarAt g (x (phi k)))⁻¹) (d k) (V k) t)
        ∀ {ι : Type} [DecidableEq ι] (s : Finset ι) (τ : ι → ℝ) (hτ : ∀ i, τ i < 0)
          (α : ι → P.M) (y₀ : ι → Model 3)
          (hy₀ : ∀ i, y₀ i ∈ (extChartAt (model 3) (α i)).target)
          (b : ι → OrthonormalBasis (Fin 3) ℝ E3) (K : ι → Set ST) (B S : ι → ℝ) (N : ℕ),
        (∀ i ∈ s, 0 ≤ B i ∧ 0 ≤ S i ∧ IsCompact (K i) ∧ IsPreconnected (K i) ∧
          K i ⊆ parabolicCylinder ((A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)).radius/2) ∧
          (A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)).start ≤ N ∧
          (∀ n k z, z ∈ parabolicCylinder (A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)).radius →
            ‖vectorFamilyEuclidean (U (co.φ ((A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)).start+n)))
              ((A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)).center n) (b i) (τ i) (y₀ i) k z‖ ≤ B i) ∧
          (∀ n k z, z ∈ parabolicCylinder (A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)).radius →
            ‖vectorFamilyEuclidean (Q (co.φ ((A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)).start+n)))
              ((A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)).center n) (b i) (τ i) (y₀ i) k z‖ ≤ S i)) →
        ∃ μ : ℕ → ℕ, StrictMono μ ∧ ∃ v : ι → ST → Model 3,
          (∀ i ∈ s, ContinuousOn (v i) (K i) ∧
            (∀ z ∈ K i, Tendsto (fun n => localVectorCoordinates
            ((A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)).center (μ n + N - (A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)).start))
            (U (co.φ ((A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)).start +
              (μ n + N - (A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)).start)))
              (shiftedRealCoordinates (b i) (τ i) (y₀ i) z).1)
            (shiftedRealCoordinates (b i) (τ i) (y₀ i) z).2) atTop (𝓝 (v i z)))) ∧
          ∀ (t : ℝ) (θ : SpatialNeckSphere) (D : Set ℝ), IsPreconnected D →
            (∀ z ∈ D, ∃ i ∈ s, (t, cylCoord θ (θ, z)) ∈ (cylStraightening e (α i) θ).domain
              (modelDomain (b i) (τ i) (y₀ i) (K i) (cylStraightening e (α i) θ).O)) →
            ∀ z₁ ∈ D, ∀ z₂ ∈ D, ∀ i₁ ∈ s, ∀ i₂ ∈ s,
            (t, cylCoord θ (θ, z₁)) ∈ (cylStraightening e (α i₁) θ).domain
              (modelDomain (b i₁) (τ i₁) (y₀ i₁) (K i₁) (cylStraightening e (α i₁) θ).O) →
            (t, cylCoord θ (θ, z₂)) ∈ (cylStraightening e (α i₂) θ).domain
              (modelDomain (b i₂) (τ i₂) (y₀ i₂) (K i₂) (cylStraightening e (α i₂) θ).O) →
            chartCylField e (α i₁) θ (b i₁) (τ i₁) (y₀ i₁) (v i₁) (t, cylCoord θ (θ, z₁)) =
              chartCylField e (α i₂) θ (b i₂) (τ i₂) (y₀ i₂) (v i₂) (t, cylCoord θ (θ, z₂)) := by
  obtain ⟨P,phi,hphi,Phi,R,bf,hsrc,htgt,co,mark,e,hmark,hmodel,A,H⟩ :=
    steady_normalized_CGH_common_subsequence h p x hescape
  refine ⟨P,phi,hphi,Phi,R,bf,hsrc,htgt,co,mark,e,hmark,hmodel,A,?_⟩
  intro V d
  dsimp only
  intro ι _ s τ hτ α y₀ hy₀ b K B S N hdata
  obtain ⟨μ, hμ, Hμ⟩ := H V d s τ hτ α y₀ hy₀ b K B S N hdata
  choose! v hv using Hμ
  refine ⟨μ, hμ, v, fun i hi => ⟨(hv i hi).1, (hv i hi).2.1⟩, ?_⟩
  intro t θ D hD hcov z₁ hz₁ z₂ hz₂ i₁ hi₁ i₂ hi₂ hp₁ hp₂
  refine chartCylField_axial_glue Phi R bf hsrc htgt co e
    (fun k t => cghSupVector Phi k
      (steadyNativeVector (M := M) h ((metricScalarAt g (x (phi k)))⁻¹) (d k) (V k) t))
    τ α y₀ b (fun i => A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)) K v (μ := μ) (N := N)
    (s : Set ι) ?_ ?_ ?_ ?_ hD ?_ hz₁ hz₂ (Finset.mem_coe.mpr hi₁) (Finset.mem_coe.mpr hi₂) hp₁ hp₂
  · exact fun i hi => (hdata i (Finset.mem_coe.mp hi)).2.2.2.2.2.1
  · intro i hi z hz
    have hr := (A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)).radius_pos
    have hro := (A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)).radius_lt_outer
    exact parabolicCylinder_mono (by linarith) (by linarith)
      ((hdata i (Finset.mem_coe.mp hi)).2.2.2.2.1 hz)
  · exact fun i hi => (hv i (Finset.mem_coe.mp hi)).2.1
  · exact fun i hi => (hv i (Finset.mem_coe.mp hi)).2.2
  · intro z hz
    obtain ⟨i, hi, hp⟩ := hcov z hz
    exact ⟨i, Finset.mem_coe.mpr hi, hp⟩

end BryantVerification.VectorTransport
