import BryantSymmetry.SteadyCGHWsix
import BryantSymmetry.CGHVectorEuclidean
import BryantSymmetry.CountableFieldCompactness

noncomputable section
set_option autoImplicit false
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology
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

/-- The actual PDE and W6 estimate also hold for a sequence of different original fields. -/
theorem steady_cgh_vector_sequence_Wsix (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M)
    {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ}
    (Phi : PointedCGHMaps (steadyNormalizedSeq h p x) P phi)
    (R : SmoothRiemannianMetric I3 P.M) (bf : BumpFamily Phi)
    (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
    (co : HalfLineMetricConvergenceData Phi R bf hsrc htgt)
    (hτ₀ : τ₀ < 0) (α : P.M) (y₀ : Model 3) (hy₀ : y₀ ∈ (extChartAt (model 3) α).target)
    (b : OrthonormalBasis (Fin 3) ℝ (EuclideanSpace ℝ (Fin 3)))
    (V : ℕ → SmoothVectorField M) (d : ℕ → ℝ) :
    let U := fun k t => cghSupVector Phi k
      (steadyNativeVector (M := M) h ((metricScalarAt g (x (phi k)))⁻¹) (d k) (V k) t)
    let Q := fun k t => cghSupVector Phi k
      (steadyNativeSource (M := M) h ((metricScalarAt g (x (phi k)))⁻¹) (d k) (V k) t)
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
      ((metricScalarAt g (x (phi k)))⁻¹) (d k) (V k) t))
    (fun k t => cghSupVector Phi k (steadyNativeSource (M := M) h
      ((metricScalarAt g (x (phi k)))⁻¹) (d k) (V k) t)) ?_ ?_ ?_
  · intro k
    exact cghSupVector_family_smooth Phi k _ (steadyNativeVector_family_smooth (M := M) h
      ((metricScalarAt g (x (phi k)))⁻¹) (d k) (V k))
  · intro k
    exact cghSupVector_family_smooth Phi k _ (steadyNativeSource_family_smooth (M := M) h
      ((metricScalarAt g (x (phi k)))⁻¹) (d k) (V k))
  · intro k t z
    apply pullbackVector_heat_family (fun t => sourceMetric Phi hsrc htgt k t)
      (cghSupEquiv (SourceDomain Phi k))
      (fun t => cghVector Phi k (steadyNativeVector (M := M) h
        ((metricScalarAt g (x (phi k)))⁻¹) (d k) (V k) t))
      (fun t => cghVector Phi k (steadyNativeSource (M := M) h
        ((metricScalarAt g (x (phi k)))⁻¹) (d k) (V k) t)) t z
    have hp := steady_cgh_vector_PDE h p x Phi hsrc htgt (V k) d k t z
    have he := steadyPointed_scalar h p (x (phi k))
    dsimp only at hp
    rw [he] at hp
    exact hp

/-- Actual normalized soliton fields, in the very same CGH charts as their
PDE, have a uniformly convergent subsequence on each compact inner cylinder.
The only analytic inputs are uniform component C0 bounds for field and source. -/
theorem steady_cgh_family_compactness (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M)
    {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ}
    (Phi : PointedCGHMaps (steadyNormalizedSeq h p x) P phi)
    (R : SmoothRiemannianMetric I3 P.M) (bf : BumpFamily Phi)
    (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
    (co : HalfLineMetricConvergenceData Phi R bf hsrc htgt)
    (hτ₀ : τ₀ < 0) (α : P.M) (y₀ : Model 3) (hy₀ : y₀ ∈ (extChartAt (model 3) α).target)
    (b : OrthonormalBasis (Fin 3) ℝ (EuclideanSpace ℝ (Fin 3)))
    (V : ℕ → SmoothVectorField M) (d : ℕ → ℝ) :
    let U := fun k t => cghSupVector Phi k
      (steadyNativeVector (M := M) h ((metricScalarAt g (x (phi k)))⁻¹) (d k) (V k) t)
    let Q := fun k t => cghSupVector Phi k
      (steadyNativeSource (M := M) h ((metricScalarAt g (x (phi k)))⁻¹) (d k) (V k) t)
    ∃ a : CGHCommonCoefficients Phi R bf hsrc htgt co τ₀ α y₀ b,
      ∀ (A S : ℝ), 0 ≤ A → 0 ≤ S →
      (∀ n k z, z ∈ parabolicCylinder a.radius →
        ‖vectorFamilyEuclidean (U (co.φ (a.start+n))) (a.center n) b τ₀ y₀ k z‖ ≤ A) →
      (∀ n k z, z ∈ parabolicCylinder a.radius →
        ‖vectorFamilyEuclidean (Q (co.φ (a.start+n))) (a.center n) b τ₀ y₀ k z‖ ≤ S) →
      ∀ K : Set ST, IsCompact K → K ⊆ parabolicCylinder (a.radius/2) →
      ∃ σ : ℕ → ℕ, StrictMono σ ∧ ∃ v : K → (Fin 3 → ℂ), Continuous v ∧
        TendstoUniformly (fun n (z : K) k =>
          vectorFamilyEuclidean (U (co.φ (a.start+σ n))) (a.center (σ n)) b τ₀ y₀ k z) v atTop := by
  dsimp only
  obtain ⟨a,C,hC,hW⟩ := steady_cgh_vector_sequence_Wsix h p x Phi R bf hsrc htgt co hτ₀ α y₀ hy₀ b V d
  refine ⟨a,?_⟩
  intro A S hA hS hval hsource K hK hKR
  let U := fun k t => cghSupVector Phi k
    (steadyNativeVector (M := M) h ((metricScalarAt g (x (phi k)))⁻¹) (d k) (V k) t)
  let u := fun n => vectorFamilyEuclidean (U (co.φ (a.start+n))) (a.center n) b τ₀ y₀
  have hhalf : 0 < a.radius/2 := half_pos a.radius_pos
  have hlt : a.radius/2 < a.radius := half_lt_self a.radius_pos
  have hδ : 0 < a.radius-a.radius/2 := sub_pos.mpr hlt
  have hU (k : ℕ) := cghSupVector_family_smooth Phi k _
    (steadyNativeVector_family_smooth (M := M) h ((metricScalarAt g (x (phi k)))⁻¹) (d k) (V k))
  apply weighted_Wsix_compactness b hhalf.le (hlt.trans a.radius_lt_outer) hδ hK hKR u
    (fun n => vectorFamilyEuclidean_smoothOn _ (hU _) (a.center n) b τ₀ y₀ _ (a.chart n))
    hA (by positivity : 0 ≤ C*(A+(a.radius-a.radius/2)^2*S))
    (fun n k z hz => hval n k z (parabolicCylinder_mono hhalf.le hlt.le (hKR hz)))
  intro n
  exact hW (fun _ => A) (fun _ => S) (fun _ => hA) (fun _ => hS) hval hsource n (a.radius/2) hhalf.le hlt

/-- Actual normalized soliton fields, in the very same CGH charts as their
PDE, have a uniformly convergent subsequence on each compact inner cylinder.
The only analytic inputs are uniform component C0 bounds for field and source. -/
theorem steady_cgh_family_countable_compactness (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M)
    {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ}
    (Phi : PointedCGHMaps (steadyNormalizedSeq h p x) P phi)
    (R : SmoothRiemannianMetric I3 P.M) (bf : BumpFamily Phi)
    (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
    (co : HalfLineMetricConvergenceData Phi R bf hsrc htgt)
    (hτ₀ : τ₀ < 0) (α : P.M) (y₀ : Model 3) (hy₀ : y₀ ∈ (extChartAt (model 3) α).target)
    (b : OrthonormalBasis (Fin 3) ℝ (EuclideanSpace ℝ (Fin 3)))
    (V : ℕ → SmoothVectorField M) (d : ℕ → ℝ) :
    let U := fun k t => cghSupVector Phi k
      (steadyNativeVector (M := M) h ((metricScalarAt g (x (phi k)))⁻¹) (d k) (V k) t)
    let Q := fun k t => cghSupVector Phi k
      (steadyNativeSource (M := M) h ((metricScalarAt g (x (phi k)))⁻¹) (d k) (V k) t)
    ∃ a : CGHCommonCoefficients Phi R bf hsrc htgt co τ₀ α y₀ b,
      ∀ (A S : ℝ), 0 ≤ A → 0 ≤ S →
      (∀ n k z, z ∈ parabolicCylinder a.radius →
        ‖vectorFamilyEuclidean (U (co.φ (a.start+n))) (a.center n) b τ₀ y₀ k z‖ ≤ A) →
      (∀ n k z, z ∈ parabolicCylinder a.radius →
        ‖vectorFamilyEuclidean (Q (co.φ (a.start+n))) (a.center n) b τ₀ y₀ k z‖ ≤ S) →
      ∀ K : ℕ → Set ST, (∀ j, IsCompact (K j)) → (∀ j, K j ⊆ parabolicCylinder (a.radius/2)) →
      ∃ σ : ℕ → ℕ, StrictMono σ ∧ ∀ j, ∃ v : K j → (Fin 3 → ℂ), Continuous v ∧
        TendstoUniformly (fun n (z : K j) k =>
          vectorFamilyEuclidean (U (co.φ (a.start+σ n))) (a.center (σ n)) b τ₀ y₀ k z) v atTop := by
  dsimp only
  obtain ⟨a,C,hC,hW⟩ := steady_cgh_vector_sequence_Wsix h p x Phi R bf hsrc htgt co hτ₀ α y₀ hy₀ b V d
  refine ⟨a,?_⟩
  intro A S hA hS hval hsource K hK hKR
  let U := fun k t => cghSupVector Phi k
    (steadyNativeVector (M := M) h ((metricScalarAt g (x (phi k)))⁻¹) (d k) (V k) t)
  let u := fun n => vectorFamilyEuclidean (U (co.φ (a.start+n))) (a.center n) b τ₀ y₀
  have hhalf : 0 < a.radius/2 := half_pos a.radius_pos
  have hlt : a.radius/2 < a.radius := half_lt_self a.radius_pos
  have hδ : 0 < a.radius-a.radius/2 := sub_pos.mpr hlt
  have hU (k : ℕ) := cghSupVector_family_smooth Phi k _
    (steadyNativeVector_family_smooth (M := M) h ((metricScalarAt g (x (phi k)))⁻¹) (d k) (V k))
  apply countable_weighted_Wsix_compactness b hhalf.le (hlt.trans a.radius_lt_outer) hδ K hK hKR u
    (fun n => vectorFamilyEuclidean_smoothOn _ (hU _) (a.center n) b τ₀ y₀ _ (a.chart n))
    hA (by positivity : 0 ≤ C*(A+(a.radius-a.radius/2)^2*S))
    (fun n k z hz => hval n k z (parabolicCylinder_mono hhalf.le hlt.le hz))
  intro n
  exact hW (fun _ => A) (fun _ => S) (fun _ => hA) (fun _ => hS) hval hsource n (a.radius/2) hhalf.le hlt

/-- The CGH maps and subsequences are outputs of the original soliton data. -/
theorem steady_normalized_CGH_compactness (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M) :
    ∃ (P : PointedRiemannianManifold.{u,0,0} I3) (phi : ℕ → ℕ), StrictMono phi ∧
      ∃ (Phi : PointedCGHMaps (steadyNormalizedSeq h p x) P phi)
        (R : SmoothRiemannianMetric I3 P.M) (bf : BumpFamily Phi)
        (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
        (co : HalfLineMetricConvergenceData Phi R bf hsrc htgt),
      ∀ (τ₀ : ℝ), τ₀ < 0 → ∀ (α : P.M) (y₀ : Model 3), y₀ ∈ (extChartAt (model 3) α).target →
      ∀ (b : OrthonormalBasis (Fin 3) ℝ (EuclideanSpace ℝ (Fin 3)))
        (V : ℕ → SmoothVectorField M) (d : ℕ → ℝ),
    let U := fun k t => cghSupVector Phi k
      (steadyNativeVector (M := M) h ((metricScalarAt g (x (phi k)))⁻¹) (d k) (V k) t)
    let Q := fun k t => cghSupVector Phi k
      (steadyNativeSource (M := M) h ((metricScalarAt g (x (phi k)))⁻¹) (d k) (V k) t)
    ∃ a : CGHCommonCoefficients Phi R bf hsrc htgt co τ₀ α y₀ b,
      ∀ (A S : ℝ), 0 ≤ A → 0 ≤ S →
      (∀ n k z, z ∈ parabolicCylinder a.radius →
        ‖vectorFamilyEuclidean (U (co.φ (a.start+n))) (a.center n) b τ₀ y₀ k z‖ ≤ A) →
      (∀ n k z, z ∈ parabolicCylinder a.radius →
        ‖vectorFamilyEuclidean (Q (co.φ (a.start+n))) (a.center n) b τ₀ y₀ k z‖ ≤ S) →
      ∀ K : ℕ → Set ST, (∀ j, IsCompact (K j)) → (∀ j, K j ⊆ parabolicCylinder (a.radius/2)) →
      ∃ σ : ℕ → ℕ, StrictMono σ ∧ ∀ j, ∃ v : K j → (Fin 3 → ℂ), Continuous v ∧
        TendstoUniformly (fun n (z : K j) k =>
          vectorFamilyEuclidean (U (co.φ (a.start+σ n))) (a.center (σ n)) b τ₀ y₀ k z) v atTop := by
  obtain ⟨P,phi,hphi,Phi,R,bf,hsrc,htgt,co,_hbound,_heq⟩ := steady_normalized_common_bounds h p x
  exact ⟨P,phi,hphi,Phi,R,bf,hsrc,htgt,co,fun τ₀ hτ₀ α y₀ hy₀ b V d =>
    steady_cgh_family_countable_compactness h p x Phi R bf hsrc htgt co hτ₀ α y₀ hy₀ b V d⟩

end BryantVerification.CGHCoordinates
