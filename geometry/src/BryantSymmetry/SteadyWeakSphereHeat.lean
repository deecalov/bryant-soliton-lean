import BryantSymmetry.CGHWeakSphereHeat

/-! The weak sphere equations for the limit of the actual normalized soliton fields.

`steady_normalized_CGH_common_subsequence` gives, for a finite family of common charts with
uniform component bounds, one sequence of indices along which the fields converge in every
chart to continuous limits that are axially invariant in their working domains. When the
coordinate sources of every chart tend to zero, `steady_cgh_weak_heat_limit` gives the weak
heat system of every limit, and `cgh_weakSphereHeat` glues the limits on any window whose
points at one axial height are covered by the interiors of the compact sets of the family.

So in `steady_normalized_CGH_weakSphereHeat` the continuity of the chart limits, their axial
invariance and their weak heat identities are no longer hypotheses: what remains is the
uniform bounds, the decay of the sources and the cover. -/
noncomputable section
set_option autoImplicit false
open Bundle Manifold Set Filter MeasureTheory Metric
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

attribute [local instance] PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact
attribute [local instance] PointedFlowData.topology PointedFlowData.charted
  PointedFlowData.smooth PointedFlowData.t2 PointedFlowData.sigmaCompact
attribute [local instance] sourceDomTop sourceDomCharted sourceDomSmooth sourceDomT2
  targetDomTop targetDomCharted targetDomSmooth targetDomT2 cghSupCharted cghSup_isManifold

variable {M : Type u} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3,M;ℝ⟯} {κ : ℝ}

/-- **The limit of the normalized soliton fields is a weak solution on the sphere.** From the
soliton and an escaping sequence alone, for a finite family of common charts with uniform
component C⁰ bounds of field and source and with coordinate sources tending to zero: along one
sequence of indices the fields converge in every chart to continuous limits `v i`, and on
every window `(a₀, c₀)`, `c₀ ≤ 1`, whose points at one axial height `ζ₀` are covered by the
interiors of the compact sets of the charts, the limits read on the cylinder at that height
are one rough field `(W, u)` of the sphere solving the split equations in the weak sense. -/
theorem steady_normalized_CGH_weakSphereHeat (h : SteadyNoncollapsed3 g f κ) (p : M)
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
        (∀ i ∈ s, ∃ src : ℕ → ℝ, Tendsto src atTop (𝓝 0) ∧ ∀ᶠ n in atTop, ∀ k z,
          z ∈ parabolicCylinder (A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)).radius →
            ‖vectorFamilyEuclidean (Q (co.φ ((A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)).start+n)))
              ((A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)).center n) (b i) (τ i) (y₀ i) k z‖ ≤
              src n) →
        ∃ μ : ℕ → ℕ, StrictMono μ ∧ ∃ v : ι → ST → Model 3,
          (∀ i ∈ s, ContinuousOn (v i) (K i) ∧
            (∀ z ∈ K i, Tendsto (fun n => localVectorCoordinates
            ((A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)).center (μ n + N - (A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)).start))
            (U (co.φ ((A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)).start +
              (μ n + N - (A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)).start)))
              (shiftedRealCoordinates (b i) (τ i) (y₀ i) z).1)
            (shiftedRealCoordinates (b i) (τ i) (y₀ i) z).2) atTop (𝓝 (v i z)))) ∧
          ∀ {a₀ c₀ : ℝ}, c₀ ≤ 1 → ∀ ζ₀ : ℝ,
            (∀ t ∈ Ioo a₀ c₀, ∀ θ : SpatialNeckSphere, ∃ i ∈ s,
              e (θ, ζ₀) ∈ (chartAt (Model 3) (α i)).source ∧
              (shiftedRealHomeomorph (b i) (τ i) (y₀ i)).symm
                (t, extChartAt (model 3) (α i) (e (θ, ζ₀))) ∈ interior (K i)) →
            ∃ (W : ℝ → RoughSphereVector) (u : ℝ → SpatialNeckSphere → ℝ),
              WeakSphereVectorHeat a₀ c₀ W ∧ WeakSphereScalarHeat a₀ c₀ u ∧
              ∀ (t : ℝ) (θ : SpatialNeckSphere), ∀ i ∈ s,
                e (θ, ζ₀) ∈ (chartAt (Model 3) (α i)).source →
                (shiftedRealHomeomorph (b i) (τ i) (y₀ i)).symm
                  (t, extChartAt (model 3) (α i) (e (θ, ζ₀))) ∈ interior (K i) →
                chartCylField e (α i) θ (b i) (τ i) (y₀ i) (v i) (t, cylCoord θ (θ, ζ₀)) =
                  ((W t θ : E2), u t θ) := by
  obtain ⟨P,phi,hphi,Phi,R,bf,hsrc,htgt,co,mark,e,hmark,hmodel,A,H⟩ :=
    steady_normalized_CGH_common_subsequence h p x hescape
  refine ⟨P,phi,hphi,Phi,R,bf,hsrc,htgt,co,mark,e,hmark,hmodel,A,?_⟩
  intro V d
  dsimp only
  intro ι _ s τ hτ α y₀ hy₀ b K B S N hdata hdecay
  obtain ⟨μ, hμ, Hμ⟩ := H V d s τ hτ α y₀ hy₀ b K B S N hdata
  choose! v hv using Hμ
  refine ⟨μ, hμ, v, fun i hi => ⟨(hv i hi).1, (hv i hi).2.1⟩, ?_⟩
  intro a₀ c₀ hc ζ₀ hcover
  have hKr : ∀ i ∈ s, K i ⊆ parabolicCylinder
      (A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)).radius := by
    intro i hi z hz
    have hr := (A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)).radius_pos
    exact parabolicCylinder_mono (by linarith) (by linarith) ((hdata i hi).2.2.2.2.1 hz)
  suffices hweak : ∀ i ∈ (s : Set ι), ∀ φ : ST → ℝ, ContDiff ℝ 2 φ → HasCompactSupport φ →
      tsupport φ ⊆ K i → ∀ k : Fin 3,
      ∫ z, weakHeatIntegrand (v i z) (fderiv ℝ φ z (heatTimeDirection (V := E3)))
        (heatAdjointPrincipal (fun t => supMetric (co.gInf t)) (α i) (b i) (τ i) (y₀ i) φ z)
        (heatAdjointFirst (fun t => supMetric (co.gInf t)) (α i) (b i) (τ i) (y₀ i) φ k z)
        (heatAdjointZero (fun t => supMetric (co.gInf t)) (α i) (b i) (τ i) (y₀ i) φ k z) k = 0 by
    obtain ⟨W, u, hW, hu, hread⟩ := cgh_weakSphereHeat Phi R bf hsrc htgt co e rfl hmodel
      (fun k t => cghSupVector Phi k
        (steadyNativeVector (M := M) h ((metricScalarAt g (x (phi k)))⁻¹) (d k) (V k) t))
      τ α y₀ b (fun i => A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)) K v (μ := μ) (N₀ := N)
      (s : Set ι)
      (fun i hi => (hdata i (Finset.mem_coe.mp hi)).2.2.2.2.2.1)
      (fun i hi => (hdata i (Finset.mem_coe.mp hi)).2.2.1)
      (fun i hi => hKr i (Finset.mem_coe.mp hi))
      (fun i hi => (hv i (Finset.mem_coe.mp hi)).2.1)
      (fun i hi => (hv i (Finset.mem_coe.mp hi)).2.2)
      hweak
      (fun i hi => (hv i (Finset.mem_coe.mp hi)).1)
      hc ζ₀
      (fun t ht θ => by
        obtain ⟨i, hi, h1, h2⟩ := hcover t ht θ
        exact ⟨i, Finset.mem_coe.mpr hi, h1, h2⟩)
    exact ⟨W, u, hW, hu, fun t θ i hi h1 h2 => hread t θ i (Finset.mem_coe.mpr hi) h1 h2⟩
  -- the weak heat system of every chart limit
  intro i hi φ hφ hφc hφK k
  have hi' : i ∈ s := Finset.mem_coe.mp hi
  obtain ⟨hB, -, hKc, -, -, hN, hval, -⟩ := hdata i hi'
  obtain ⟨src, hsrc0, hsource⟩ := hdecay i hi'
  refine steady_cgh_weak_heat_limit h p x Phi R bf hsrc htgt co (α i) (y₀ i) (b i)
    (A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)) V d src hsrc0 hsource hKc (hKr i hi')
    (strictMono_shift hμ hN) (v i) (A := B i) (hv i hi').2.1 ?_ hφ hφc hφK k
  intro n z hz
  exact coordinates_norm_le_of_lift
    (α := (A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)).center
      (μ n + N - (A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)).start))
    (U := fun t => cghSupVector Phi
      (co.φ ((A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)).start +
        (μ n + N - (A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)).start)))
      (steadyNativeVector (M := M) h
        ((metricScalarAt g (x (phi (co.φ ((A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)).start +
          (μ n + N - (A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)).start))))))⁻¹)
        (d (co.φ ((A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)).start +
          (μ n + N - (A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)).start))))
        (V (co.φ ((A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)).start +
          (μ n + N - (A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)).start)))) t))
    hB fun j => hval (μ n + N - (A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)).start) j z
      (hKr i hi' hz)

end BryantVerification.VectorTransport
