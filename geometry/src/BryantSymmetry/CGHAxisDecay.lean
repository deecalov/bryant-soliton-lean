import BryantSymmetry.CGHAxisLp
import BryantSymmetry.SteadyCGHCompactness

noncomputable section
set_option autoImplicit false
open Bundle Manifold MeasureTheory Set Filter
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
attribute [local instance] PointedFlowData.topology PointedFlowData.charted
  PointedFlowData.smooth PointedFlowData.t2 PointedFlowData.sigmaCompact
attribute [local instance] sourceDomTop sourceDomCharted sourceDomSmooth sourceDomT2
  cghSupCharted cghSup_isManifold
local notation "ST" => WithLp 2 (ℝ × EuclideanSpace ℝ (Fin 3))
variable {τ₀ : ℝ}
variable {M : Type u} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3,M;ℝ⟯} {κ : ℝ}

/-- The component time norm is controlled by the genuine system norms. -/
theorem raw_time_component_le_TG (b : OrthonormalBasis (Fin 3) ℝ (EuclideanSpace ℝ (Fin 3)))
    (u : Fin 3 → ST → ℂ) (Ω : Set ST) (j : Fin 3) :
    lpNorm (Ω.indicator (rawHeatTime (u j))) 6 volume ≤ rawSystemT u Ω+rawSystemG b u Ω := by
  have ht : lpNorm (Ω.indicator (rawHeatTime (u j))) 6 volume ≤ rawSystemT u Ω :=
    Finset.single_le_sum (f := fun k : Fin 3 => lpNorm (Ω.indicator (rawHeatTime (u k))) 6 volume)
      (fun _ _ => lpNorm_nonneg) (Finset.mem_univ j)
  exact ht.trans (le_add_of_nonneg_right (Finset.sum_nonneg fun _ _ => Finset.sum_nonneg fun _ _ => lpNorm_nonneg))

/-- The original soliton commutator vanishes in L6 in the exact SAME CGH charts
as the actual vector PDE and compactness theorem; varying V_n are allowed. -/
theorem steady_cgh_axis_defect_vanishes (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M)
    {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ}
    (Phi : PointedCGHMaps (steadyNormalizedSeq h p x) P phi)
    (R : SmoothRiemannianMetric I3 P.M) (bf : BumpFamily Phi)
    (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
    (co : HalfLineMetricConvergenceData Phi R bf hsrc htgt)
    (hscale : Tendsto (fun k => (metricScalarAt g (x (phi k)))⁻¹) atTop atTop)
    (hτ₀ : τ₀ < 0) (α : P.M) (y₀ : Model 3) (hy₀ : y₀ ∈ (extChartAt (model 3) α).target)
    (b : OrthonormalBasis (Fin 3) ℝ (EuclideanSpace ℝ (Fin 3)))
    (V : ℕ → SmoothVectorField M) (d : ℕ → ℝ) :
    let U := fun k t => cghSupVector Phi k
      (steadyNativeVector (M := M) h ((metricScalarAt g (x (phi k)))⁻¹) (d k) (V k) t)
    let Q := fun k t => cghSupVector Phi k
      (steadyNativeSource (M := M) h ((metricScalarAt g (x (phi k)))⁻¹) (d k) (V k) t)
    ∃ a : CGHCommonCoefficients Phi R bf hsrc htgt co τ₀ α y₀ b,
      ∀ (A S : ℝ), 0 ≤ A → 0 ≤ S →
      (∀ n j z, z ∈ parabolicCylinder a.radius →
        ‖vectorFamilyEuclidean (U (co.φ (a.start+n))) (a.center n) b τ₀ y₀ j z‖ ≤ A) →
      (∀ n j z, z ∈ parabolicCylinder a.radius →
        ‖vectorFamilyEuclidean (Q (co.φ (a.start+n))) (a.center n) b τ₀ y₀ j z‖ ≤ S) →
      let D := fun n j => vectorFamilyBracketEuclidean (steadyCGHAxis h p x Phi (co.φ (a.start+n)))
        (U (co.φ (a.start+n))) (a.center n) b τ₀ y₀ j
      (∀ n j, MemLp ((parabolicCylinder (a.radius/2)).indicator (D n j)) 6 volume) ∧
      ∀ j, Tendsto (fun n => lpNorm ((parabolicCylinder (a.radius/2)).indicator (D n j)) 6 volume) atTop (𝓝 0) := by
  dsimp only
  obtain ⟨a,C,hC,hW⟩ := steady_cgh_vector_sequence_Wsix h p x Phi R bf hsrc htgt co hτ₀ α y₀ hy₀ b V d
  refine ⟨a,?_⟩
  intro A S hA hS hval hsource
  let idx := fun n => co.φ (a.start+n)
  let r := fun n => (metricScalarAt g (x (phi (idx n))))⁻¹
  let U := fun k t => cghSupVector Phi k
    (steadyNativeVector (M := M) h ((metricScalarAt g (x (phi k)))⁻¹) (d k) (V k) t)
  let u := fun n => vectorFamilyEuclidean (U (idx n)) (a.center n) b τ₀ y₀
  have hhalf : 0 < a.radius/2 := half_pos a.radius_pos
  have hlt : a.radius/2 < a.radius := half_lt_self a.radius_pos
  have hδ : 0 < a.radius-a.radius/2 := sub_pos.mpr hlt
  have hLp (n : ℕ) (j : Fin 3) := steady_cgh_axis_Lsix h p x Phi (V (idx n)) (d (idx n))
    (idx n) (a.center n) b τ₀ y₀ hhalf.le (hlt.trans a.radius_lt_outer) (a.chart n) j
  let L := C*(A+(a.radius-a.radius/2)^2*S)
  let B := L/(a.radius-a.radius/2)^2+L/(a.radius-a.radius/2)
  have hbound (n : ℕ) (j : Fin 3) :
      lpNorm ((parabolicCylinder (a.radius/2)).indicator (rawHeatTime (u n j))) 6 volume ≤ B := by
    have hn := hW (fun _ => A) (fun _ => S) (fun _ => hA) (fun _ => hS) hval hsource n (a.radius/2) hhalf.le hlt
    exact (raw_time_component_le_TG b (u n) _ j).trans (raw_weighted_norm_controls_gradient b (u n) _ hδ hn)
  have hi : StrictMono idx := co.strictMono.comp (fun _ _ hh => Nat.add_lt_add_left hh a.start)
  have hr : Tendsto r atTop atTop := hscale.comp hi.tendsto_atTop
  refine ⟨fun n j => (hLp n j).1,fun j => ?_⟩
  apply squeeze_zero (g := fun n => (Real.sqrt (r n))⁻¹*B) (fun _ => lpNorm_nonneg)
  · intro n
    rw [(hLp n j).2]
    exact mul_le_mul_of_nonneg_left (hbound n j) (by positivity)
  · simpa using (tendsto_inv_atTop_zero.comp (Real.tendsto_sqrt_atTop.comp hr)).mul_const B

end BryantVerification.CGHCoordinates
