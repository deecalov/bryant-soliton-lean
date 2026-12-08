import BryantSymmetry.CGHChartGluing
import BryantSymmetry.CGHSourceDecay

/-! Truncation of a family of fields.

The normalized field and the normalized source of the zero field vanish, so their coordinate
components in a common chart are zero. Replacing the fields of the indices below a threshold
by zero therefore turns bounds that hold from some index on into bounds for every index
(`steady_cgh_truncated_bounds`), while the fields of the later indices are unchanged. -/
noncomputable section
set_option autoImplicit false
open Bundle Manifold Set Filter MeasureTheory
open scoped Manifold ContDiff Topology
universe u
namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood.FiniteHorn
open DifferentialGeometry.PDE.RicciFlow.Surgery.Topology
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.EternalFlow
open BryantVerification.Killing BryantVerification.ParabolicLp BryantVerification.CGHCoordinates
set_option maxHeartbeats 1600000
set_option synthInstance.maxHeartbeats 200000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {τ₀ : ℝ}
variable {M : Type u} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3,M;ℝ⟯} {κ : ℝ}
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST" => WithLp 2 (ℝ × E3)

/-- The fields of the indices below `K₀` replaced by zero. -/
def truncatedField (K₀ : ℕ) (V : ℕ → SmoothVectorField M) : ℕ → SmoothVectorField M :=
  fun k => if K₀ ≤ k then V k else 0

omit [T2Space M] [SigmaCompactSpace M] in
theorem truncatedField_of_le {K₀ k : ℕ} (V : ℕ → SmoothVectorField M) (hk : K₀ ≤ k) :
    truncatedField K₀ V k = V k := if_pos hk

omit [T2Space M] [SigmaCompactSpace M] in
theorem truncatedField_of_lt {K₀ k : ℕ} (V : ℕ → SmoothVectorField M) (hk : k < K₀) :
    truncatedField K₀ V k = 0 := if_neg (not_le.mpr hk)

section Native
attribute [local instance] r17ThreeCharted r17Three_isManifold r17ThreeTangentT2

/-- The normalized field of the zero field is zero. -/
theorem steadyNativeVector_zero (h : SteadyNoncollapsed3 g f κ) (r d t : ℝ) :
    steadyNativeVector (M := M) h r d 0 t = 0 := by
  unfold steadyNativeVector
  ext y
  simp [normalizedSolitonVector, normalizedPullbackVector, pullbackVector]

/-- The normalized source of the zero field is zero. -/
theorem steadyNativeSource_zero (h : SteadyNoncollapsed3 g f κ) (r d t : ℝ) :
    steadyNativeSource (M := M) h r d 0 t = 0 := by
  have hz : vectorDriftField g f (0 : SmoothVectorField M) = 0 := by
    ext y
    rw [vectorDriftField_apply]
    exact congrFun (map_zero (vectorDriftLinearMap g f)) y
  have hz₀ : vectorDriftField
      (Diffeomorph.pullbackMetricCross (r17ThreeMetric g) (r17ThreeEquiv M).symm)
      ((r17ThreePotential f).comp (r17ThreeEquiv M).symm.toContMDiffMap)
      (0 : SmoothVectorField M) = 0 := by
    rw [compatibleSteadyMetric_eq, compatibleSteadyPotential_eq, hz]
  unfold steadyNativeSource normalizedSolitonSource
  rw [hz₀]
  ext y
  simp [normalizedSolitonVector, normalizedPullbackVector, pullbackVector]

end Native

section CGH
attribute [local instance] PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact
attribute [local instance] PointedFlowData.topology PointedFlowData.charted
  PointedFlowData.smooth PointedFlowData.t2 PointedFlowData.sigmaCompact
attribute [local instance] sourceDomTop sourceDomCharted sourceDomSmooth sourceDomT2
  targetDomTop targetDomCharted targetDomSmooth targetDomT2 cghSupCharted cghSup_isManifold

/-- The components of the normalized zero field in a common chart vanish. -/
theorem steady_cgh_zero_vector_component (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M)
    {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ}
    (Phi : PointedCGHMaps (steadyNormalizedSeq h p x) P phi)
    (R : SmoothRiemannianMetric I3 P.M) (bf : BumpFamily Phi)
    (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
    (co : HalfLineMetricConvergenceData Phi R bf hsrc htgt)
    {α : P.M} {y₀ : Model 3} {b : OrthonormalBasis (Fin 3) ℝ E3}
    (a : CGHCommonCoefficients Phi R bf hsrc htgt co τ₀ α y₀ b) (n : ℕ) (r d : ℝ) (j : Fin 3)
    {z : ST} (hz : z ∈ parabolicCylinder a.radius) :
    ‖vectorFamilyEuclidean (fun t => cghSupVector Phi (co.φ (a.start+n))
      (steadyNativeVector (M := M) h r d 0 t)) (a.center n) b τ₀ y₀ j z‖ ≤ 0 := by
  have hro : parabolicCylinder (V := E3) a.radius ⊆ parabolicCylinder a.outer :=
    parabolicCylinder_mono a.radius_pos.le a.radius_lt_outer.le
  have hbound := a.bounds n z hz
  have he : (supMetric (sourceMetric Phi hsrc htgt (co.φ (a.start+n))
      (shiftedRealCoordinates b τ₀ y₀ z).1)).inner
      ((extChartAt (model 3) (a.center n)).symm (shiftedRealCoordinates b τ₀ y₀ z).2)
      (cghSupVector Phi (co.φ (a.start+n)) (steadyNativeVector (M := M) h r d 0
        (shiftedRealCoordinates b τ₀ y₀ z).1)
        ((extChartAt (model 3) (a.center n)).symm (shiftedRealCoordinates b τ₀ y₀ z).2))
      (cghSupVector Phi (co.φ (a.start+n)) (steadyNativeVector (M := M) h r d 0
        (shiftedRealCoordinates b τ₀ y₀ z).1)
        ((extChartAt (model 3) (a.center n)).symm (shiftedRealCoordinates b τ₀ y₀ z).2)) ≤ 0 := by
    rw [cghSupVector_inner, steadyNativeVector_zero]
    simp
  have hh := localVectorCoordinates_bound _ (a.center n) b _ (a.chart n z (hro hz)) a.A_pos
    le_rfl hbound.1 hbound.2.1 he j
  rw [mul_zero, Real.sqrt_zero] at hh
  simpa only [vectorFamilyEuclidean, complexCoordinateLift, complexModelComponent_apply,
    Complex.norm_real, Real.norm_eq_abs] using hh

/-- The components of the normalized source of the zero field in a common chart vanish. -/
theorem steady_cgh_zero_source_component (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M)
    {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ}
    (Phi : PointedCGHMaps (steadyNormalizedSeq h p x) P phi)
    (R : SmoothRiemannianMetric I3 P.M) (bf : BumpFamily Phi)
    (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
    (co : HalfLineMetricConvergenceData Phi R bf hsrc htgt)
    {α : P.M} {y₀ : Model 3} {b : OrthonormalBasis (Fin 3) ℝ E3}
    (a : CGHCommonCoefficients Phi R bf hsrc htgt co τ₀ α y₀ b) (n : ℕ) (r d : ℝ) (j : Fin 3)
    {z : ST} (hz : z ∈ parabolicCylinder a.radius) :
    ‖vectorFamilyEuclidean (fun t => cghSupVector Phi (co.φ (a.start+n))
      (steadyNativeSource (M := M) h r d 0 t)) (a.center n) b τ₀ y₀ j z‖ ≤ 0 := by
  have hro : parabolicCylinder (V := E3) a.radius ⊆ parabolicCylinder a.outer :=
    parabolicCylinder_mono a.radius_pos.le a.radius_lt_outer.le
  have hbound := a.bounds n z hz
  have he : (supMetric (sourceMetric Phi hsrc htgt (co.φ (a.start+n))
      (shiftedRealCoordinates b τ₀ y₀ z).1)).inner
      ((extChartAt (model 3) (a.center n)).symm (shiftedRealCoordinates b τ₀ y₀ z).2)
      (cghSupVector Phi (co.φ (a.start+n)) (steadyNativeSource (M := M) h r d 0
        (shiftedRealCoordinates b τ₀ y₀ z).1)
        ((extChartAt (model 3) (a.center n)).symm (shiftedRealCoordinates b τ₀ y₀ z).2))
      (cghSupVector Phi (co.φ (a.start+n)) (steadyNativeSource (M := M) h r d 0
        (shiftedRealCoordinates b τ₀ y₀ z).1)
        ((extChartAt (model 3) (a.center n)).symm (shiftedRealCoordinates b τ₀ y₀ z).2)) ≤ 0 := by
    rw [cghSupVector_inner, steadyNativeSource_zero]
    simp
  have hh := localVectorCoordinates_bound _ (a.center n) b _ (a.chart n z (hro hz)) a.A_pos
    le_rfl hbound.1 hbound.2.1 he j
  rw [mul_zero, Real.sqrt_zero] at hh
  simpa only [vectorFamilyEuclidean, complexCoordinateLift, complexModelComponent_apply,
    Complex.norm_real, Real.norm_eq_abs] using hh

/-- **Bounds from some index on become bounds for every index after truncation.** If the
components of the normalized fields and sources in a common chart are bounded for the indices
`n ≥ m₀` of the chart, then for the fields truncated below the CGH index `co.φ (a.start+m₀)`
the same bounds hold for every `n`. -/
theorem steady_cgh_truncated_bounds (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M)
    {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ}
    (Phi : PointedCGHMaps (steadyNormalizedSeq h p x) P phi)
    (R : SmoothRiemannianMetric I3 P.M) (bf : BumpFamily Phi)
    (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
    (co : HalfLineMetricConvergenceData Phi R bf hsrc htgt)
    {α : P.M} {y₀ : Model 3} {b : OrthonormalBasis (Fin 3) ℝ E3}
    (a : CGHCommonCoefficients Phi R bf hsrc htgt co τ₀ α y₀ b)
    (V : ℕ → SmoothVectorField M) (d : ℕ → ℝ) {B S : ℝ} (hB : 0 ≤ B) (hS : 0 ≤ S) (m₀ : ℕ)
    (hU : ∀ n, m₀ ≤ n → ∀ k z, z ∈ parabolicCylinder a.radius →
      ‖vectorFamilyEuclidean (fun t => cghSupVector Phi (co.φ (a.start+n))
        (steadyNativeVector (M := M) h ((metricScalarAt g (x (phi (co.φ (a.start+n)))))⁻¹)
          (d (co.φ (a.start+n))) (V (co.φ (a.start+n))) t)) (a.center n) b τ₀ y₀ k z‖ ≤ B)
    (hQ : ∀ n, m₀ ≤ n → ∀ k z, z ∈ parabolicCylinder a.radius →
      ‖vectorFamilyEuclidean (fun t => cghSupVector Phi (co.φ (a.start+n))
        (steadyNativeSource (M := M) h ((metricScalarAt g (x (phi (co.φ (a.start+n)))))⁻¹)
          (d (co.φ (a.start+n))) (V (co.φ (a.start+n))) t)) (a.center n) b τ₀ y₀ k z‖ ≤ S) :
    (∀ n k z, z ∈ parabolicCylinder a.radius →
      ‖vectorFamilyEuclidean (fun t => cghSupVector Phi (co.φ (a.start+n))
        (steadyNativeVector (M := M) h ((metricScalarAt g (x (phi (co.φ (a.start+n)))))⁻¹)
          (d (co.φ (a.start+n))) (truncatedField (co.φ (a.start+m₀)) V (co.φ (a.start+n))) t))
        (a.center n) b τ₀ y₀ k z‖ ≤ B) ∧
    (∀ n k z, z ∈ parabolicCylinder a.radius →
      ‖vectorFamilyEuclidean (fun t => cghSupVector Phi (co.φ (a.start+n))
        (steadyNativeSource (M := M) h ((metricScalarAt g (x (phi (co.φ (a.start+n)))))⁻¹)
          (d (co.φ (a.start+n))) (truncatedField (co.φ (a.start+m₀)) V (co.φ (a.start+n))) t))
        (a.center n) b τ₀ y₀ k z‖ ≤ S) := by
  refine ⟨fun n k z hz => ?_, fun n k z hz => ?_⟩
  · by_cases hn : m₀ ≤ n
    · rw [truncatedField_of_le V (co.strictMono.monotone (Nat.add_le_add_left hn _))]
      exact hU n hn k z hz
    · rw [truncatedField_of_lt V (co.strictMono (Nat.add_lt_add_left (not_le.mp hn) _))]
      exact (steady_cgh_zero_vector_component h p x Phi R bf hsrc htgt co a n _ _ k hz).trans hB
  · by_cases hn : m₀ ≤ n
    · rw [truncatedField_of_le V (co.strictMono.monotone (Nat.add_le_add_left hn _))]
      exact hQ n hn k z hz
    · rw [truncatedField_of_lt V (co.strictMono (Nat.add_lt_add_left (not_le.mp hn) _))]
      exact (steady_cgh_zero_source_component h p x Phi R bf hsrc htgt co a n _ _ k hz).trans hS

end CGH

end BryantVerification.VectorTransport
