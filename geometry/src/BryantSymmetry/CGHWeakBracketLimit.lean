import BryantSymmetry.CGHConnectionConvergence
import BryantSymmetry.WeakBracketLimit
import BryantSymmetry.CGHAxisCovariant
import BryantSymmetry.CGHAxisCoordinates
import BryantSymmetry.CGHAxisCompactness
import BryantSymmetry.CGHAxisFromSoliton
import BryantSymmetry.SteadyCGHAxisSign

/-! The weak limit of the axial bracket in one chart of the same CGH data.

For the actual normalized fields `Uₙ` and axes `Zₙ` in the CGH charts of the soliton:

* `steady_cgh_weak_bracket_member`: for one member, the coordinates of `[Zₙ,Uₙ]` against a
  test function `φ`, with the derivative moved onto `Zₙφ`, give the integrand
  `weakBracketMain - cₙ·weakBracketRicci`; since `[Zₙ,Uₙ] = -cₙ∂ₜUₙ` with `cₙ = rₙ^{-1/2}`,
  the same integral equals `cₙ∫uₙ∂ₜφ`;
* `steady_cgh_weak_bracket_limit`: in a given common chart of the CGH data, fields with
  uniform component C⁰ bounds and the axes converge along one subsequence on a compact set
  of the working cylinder, the connection forms converge to that of the half-line limit,
  `cₙ → 0`, and the limit satisfies `∫ weakBracketMain(v, W, Γ∞, φ, ∇φ) = 0`;
* `steady_normalized_CGH_weak_bracket_limit`: the same from the soliton and an escaping
  sequence alone, on the CGH data that carry the classified R21 cylinder, with the limit
  axis `W` identified pointwise as `±√C` times the axial field of that cylinder.

The limit identity is the weak form of `∇_W v = 0` in one chart. No derivative of the axes,
no convergence of derivatives of the fields and no L⁶ bound of the defect are used. -/
noncomputable section
set_option autoImplicit false
open Bundle Manifold Set Filter MeasureTheory
open scoped Manifold ContDiff Topology
universe u
namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.CheegerGromovCompactness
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
attribute [local instance] PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact
attribute [local instance] PointedFlowData.topology PointedFlowData.charted
  PointedFlowData.smooth PointedFlowData.t2 PointedFlowData.sigmaCompact
attribute [local instance] sourceDomTop sourceDomCharted sourceDomSmooth sourceDomT2
  targetDomTop targetDomCharted targetDomSmooth targetDomT2 cghSupCharted cghSup_isManifold
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST" => WithLp 2 (ℝ × E3)

/-- Component bounds of the complex lift bound the real coordinate vector. -/
theorem coordinates_norm_le_of_lift {N : Type*} [TopologicalSpace N] [ChartedSpace (Model 3) N]
    [IsManifold (model 3) ∞ N] [T2Space N] {U : ℝ → SmoothVectorField N} {α : N}
    {b : OrthonormalBasis (Fin 3) ℝ E3} {τ : ℝ} {y₀ : Model 3} {z : ST} {B : ℝ} (hB : 0 ≤ B)
    (h : ∀ j, ‖vectorFamilyEuclidean U α b τ y₀ j z‖ ≤ B) :
    ‖localVectorCoordinates α (U (shiftedRealCoordinates b τ y₀ z).1)
      (shiftedRealCoordinates b τ y₀ z).2‖ ≤ B := by
  refine (pi_norm_le_iff_of_nonneg hB).mpr fun j => ?_
  simpa only [vectorFamilyEuclidean, complexCoordinateLift, complexModelComponent_apply,
    Complex.norm_real] using h j

variable {τ₀ : ℝ}
variable {M : Type u} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3,M;ℝ⟯} {κ : ℝ}

/-- The axes in the CGH charts form a jointly smooth family. -/
theorem steadyCGHAxis_family_smooth (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M)
    {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ}
    (Phi : PointedCGHMaps (steadyNormalizedSeq h p x) P phi) (k : ℕ) :
    ContMDiff (𝓘(ℝ).prod (model 3)) (model 3).tangent ∞
      (fun q : ℝ × SourceDomain Phi k =>
        (⟨q.2,steadyCGHAxis h p x Phi k q.1 q.2⟩ : TangentBundle (model 3) (SourceDomain Phi k))) := by
  have haxis : steadyCGHAxis h p x Phi k =
      (fun t => cghSupVector Phi k (steadyNativeVector (M := M) h
        ((metricScalarAt g (x (phi k)))⁻¹) 1 (potentialGradientSection g f) t)) := by
    funext t
    unfold steadyCGHAxis
    rw [steadyNativeAxis_eq_vector]
  rw [haxis]
  exact cghSupVector_family_smooth Phi k _ (steadyNativeVector_family_smooth (M := M) h _ _ _)

/-- The PDE of the actual normalized fields in the CGH charts, for a sequence of fields. -/
theorem steady_cgh_vector_heat (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M)
    {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ}
    (Phi : PointedCGHMaps (steadyNormalizedSeq h p x) P phi)
    (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
    (V : ℕ → SmoothVectorField M) (d : ℕ → ℝ) (k : ℕ) (t : ℝ) (z : SourceDomain Phi k) :
    HasDerivAt (fun s => cghSupVector Phi k
        (steadyNativeVector (M := M) h ((metricScalarAt g (x (phi k)))⁻¹) (d k) (V k) s) z)
      (heatVector (supMetric (sourceMetric Phi hsrc htgt k t))
        (cghSupVector Phi k (steadyNativeVector (M := M) h
          ((metricScalarAt g (x (phi k)))⁻¹) (d k) (V k) t)) z -
        cghSupVector Phi k (steadyNativeSource (M := M) h
          ((metricScalarAt g (x (phi k)))⁻¹) (d k) (V k) t) z) t := by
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

/-- The W6 estimate of the actual fields holds for every common chart of the CGH data,
not only for one chosen chart. -/
theorem steady_cgh_vector_sequence_Wsix_at (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M)
    {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ}
    (Phi : PointedCGHMaps (steadyNormalizedSeq h p x) P phi)
    (R : SmoothRiemannianMetric I3 P.M) (bf : BumpFamily Phi)
    (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
    (co : HalfLineMetricConvergenceData Phi R bf hsrc htgt)
    (α : P.M) (y₀ : Model 3) (b : OrthonormalBasis (Fin 3) ℝ E3)
    (a : CGHCommonCoefficients Phi R bf hsrc htgt co τ₀ α y₀ b)
    (V : ℕ → SmoothVectorField M) (d : ℕ → ℝ) :
    let U := fun k t => cghSupVector Phi k
      (steadyNativeVector (M := M) h ((metricScalarAt g (x (phi k)))⁻¹) (d k) (V k) t)
    let Q := fun k t => cghSupVector Phi k
      (steadyNativeSource (M := M) h ((metricScalarAt g (x (phi k)))⁻¹) (d k) (V k) t)
    ∃ C : ℝ, 0 < C ∧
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
  exact localized_geometric_vector_family_Wsix
    (fun n t => supMetric (sourceMetric Phi hsrc htgt (co.φ (a.start+n)) t))
    (fun n => cgh_source_metric_smooth Phi hsrc htgt (co.φ (a.start+n)))
    (fun n t => cghSupVector Phi (co.φ (a.start+n)) (steadyNativeVector (M := M) h
      ((metricScalarAt g (x (phi (co.φ (a.start+n)))))⁻¹) (d (co.φ (a.start+n)))
      (V (co.φ (a.start+n))) t))
    (fun n t => cghSupVector Phi (co.φ (a.start+n)) (steadyNativeSource (M := M) h
      ((metricScalarAt g (x (phi (co.φ (a.start+n)))))⁻¹) (d (co.φ (a.start+n)))
      (V (co.φ (a.start+n))) t))
    a.center b τ₀ y₀
    (fun n => cghSupVector_family_smooth Phi _ _ (steadyNativeVector_family_smooth (M := M) h _ _ _))
    (fun n => cghSupVector_family_smooth Phi _ _ (steadyNativeSource_family_smooth (M := M) h _ _ _))
    (fun n t z => steady_cgh_vector_heat h p x Phi hsrc htgt V d (co.φ (a.start+n)) t z)
    a.radius_pos a.radius_le_one a.radius_lt_outer a.A_pos a.G_pos.le a.D_pos.le a.S_pos.le
    a.ε_pos.le a.chart a.bounds a.time a.oscillation a.small

/-- Compactness of the actual fields in a given common chart, along a further subsequence
of any given sequence of indices. -/
theorem steady_cgh_family_compactness_at (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M)
    {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ}
    (Phi : PointedCGHMaps (steadyNormalizedSeq h p x) P phi)
    (R : SmoothRiemannianMetric I3 P.M) (bf : BumpFamily Phi)
    (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
    (co : HalfLineMetricConvergenceData Phi R bf hsrc htgt)
    (α : P.M) (y₀ : Model 3) (b : OrthonormalBasis (Fin 3) ℝ E3)
    (a : CGHCommonCoefficients Phi R bf hsrc htgt co τ₀ α y₀ b)
    (V : ℕ → SmoothVectorField M) (d : ℕ → ℝ) :
    let U := fun k t => cghSupVector Phi k
      (steadyNativeVector (M := M) h ((metricScalarAt g (x (phi k)))⁻¹) (d k) (V k) t)
    let Q := fun k t => cghSupVector Phi k
      (steadyNativeSource (M := M) h ((metricScalarAt g (x (phi k)))⁻¹) (d k) (V k) t)
    ∀ (A S : ℝ), 0 ≤ A → 0 ≤ S →
    (∀ n k z, z ∈ parabolicCylinder a.radius →
      ‖vectorFamilyEuclidean (U (co.φ (a.start+n))) (a.center n) b τ₀ y₀ k z‖ ≤ A) →
    (∀ n k z, z ∈ parabolicCylinder a.radius →
      ‖vectorFamilyEuclidean (Q (co.φ (a.start+n))) (a.center n) b τ₀ y₀ k z‖ ≤ S) →
    ∀ K : Set ST, IsCompact K → K ⊆ parabolicCylinder (a.radius/2) → ∀ σ₀ : ℕ → ℕ,
    ∃ σ : ℕ → ℕ, StrictMono σ ∧ ∃ v : K → (Fin 3 → ℂ), Continuous v ∧
      TendstoUniformly (fun n (z : K) k =>
        vectorFamilyEuclidean (U (co.φ (a.start+σ₀ (σ n)))) (a.center (σ₀ (σ n))) b τ₀ y₀ k z)
        v atTop := by
  dsimp only
  obtain ⟨C,hC,hW⟩ := steady_cgh_vector_sequence_Wsix_at h p x Phi R bf hsrc htgt co α y₀ b a V d
  intro A S hA hS hval hsource K hK hKR σ₀
  let U := fun k t => cghSupVector Phi k
    (steadyNativeVector (M := M) h ((metricScalarAt g (x (phi k)))⁻¹) (d k) (V k) t)
  let u := fun n => vectorFamilyEuclidean (U (co.φ (a.start+σ₀ n))) (a.center (σ₀ n)) b τ₀ y₀
  have hhalf : 0 < a.radius/2 := half_pos a.radius_pos
  have hlt : a.radius/2 < a.radius := half_lt_self a.radius_pos
  have hδ : 0 < a.radius-a.radius/2 := sub_pos.mpr hlt
  have hU (k : ℕ) := cghSupVector_family_smooth Phi k _
    (steadyNativeVector_family_smooth (M := M) h ((metricScalarAt g (x (phi k)))⁻¹) (d k) (V k))
  apply weighted_Wsix_compactness b hhalf.le (hlt.trans a.radius_lt_outer) hδ hK hKR u
    (fun n => vectorFamilyEuclidean_smoothOn _ (hU _) (a.center (σ₀ n)) b τ₀ y₀ _ (a.chart (σ₀ n)))
    hA (by positivity : 0 ≤ C*(A+(a.radius-a.radius/2)^2*S))
    (fun n k z hz => hval (σ₀ n) k z (parabolicCylinder_mono hhalf.le hlt.le (hKR hz)))
  intro n
  exact hW (fun _ => A) (fun _ => S) (fun _ => hA) (fun _ => hS) hval hsource (σ₀ n) (a.radius/2)
    hhalf.le hlt

/-- Compactness of the actual axes in a given common chart, along a further subsequence of
any given sequence of indices. No C⁰ input is needed. -/
theorem steady_cgh_axis_compactness_at (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M)
    {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ}
    (Phi : PointedCGHMaps (steadyNormalizedSeq h p x) P phi)
    (R : SmoothRiemannianMetric I3 P.M) (bf : BumpFamily Phi)
    (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
    (co : HalfLineMetricConvergenceData Phi R bf hsrc htgt)
    (α : P.M) (y₀ : Model 3) (b : OrthonormalBasis (Fin 3) ℝ E3)
    (a : CGHCommonCoefficients Phi R bf hsrc htgt co τ₀ α y₀ b)
    (K : Set ST) (hK : IsCompact K) (hKR : K ⊆ parabolicCylinder (a.radius/2)) (σ₀ : ℕ → ℕ) :
    ∃ σ : ℕ → ℕ, StrictMono σ ∧ ∃ v : K → (Fin 3 → ℂ), Continuous v ∧
      TendstoUniformly (fun n (z : K) k =>
        vectorFamilyEuclidean (steadyCGHAxis h p x Phi (co.φ (a.start+σ₀ (σ n))))
          (a.center (σ₀ (σ n))) b τ₀ y₀ k z) v atTop := by
  obtain ⟨C,hC,hbound⟩ := steady_cgh_axis_common_C0 h p x Phi R bf hsrc htgt co
  have hval : ∀ n j z, z ∈ parabolicCylinder a.radius →
      ‖vectorFamilyEuclidean (fun t => cghSupVector Phi (co.φ (a.start+n))
        (steadyNativeVector (M := M) h ((metricScalarAt g (x (phi (co.φ (a.start+n)))))⁻¹)
          1 (potentialGradientSection g f) t)) (a.center n) b τ₀ y₀ j z‖ ≤
        Real.sqrt (9*a.A*C) := by
    intro n j z hz
    have hh := hbound τ₀ α y₀ b a n j z hz
    change ‖vectorFamilyEuclidean (fun t => cghSupVector Phi (co.φ (a.start+n))
      (steadyNativeAxis (M := M) h _ t)) _ _ _ _ _ _‖ ≤ _ at hh
    simpa only [steadyNativeAxis_eq_vector] using hh
  have hsource : ∀ n j z, z ∈ parabolicCylinder a.radius →
      ‖vectorFamilyEuclidean (fun t => cghSupVector Phi (co.φ (a.start+n))
        (steadyNativeSource (M := M) h ((metricScalarAt g (x (phi (co.φ (a.start+n)))))⁻¹)
          1 (potentialGradientSection g f) t)) (a.center n) b τ₀ y₀ j z‖ ≤ 0 := by
    intro n j z _
    simp only [steadyNativeAxis_source_zero,cghSupVector_zero,vectorFamilyEuclidean,
      complexCoordinateLift,localVectorCoordinates,Function.comp_apply]
    simp [DifferentialGeometry.Geometry.Connection.chartESectionRepr]
  have hc := steady_cgh_family_compactness_at h p x Phi R bf hsrc htgt co α y₀ b a
    (fun _ => potentialGradientSection g f) (fun _ => 1) (Real.sqrt (9*a.A*C)) 0
    (Real.sqrt_nonneg _) le_rfl hval hsource K hK hKR σ₀
  have haxis (k : ℕ) : steadyCGHAxis h p x Phi k =
      (fun t => cghSupVector Phi k (steadyNativeVector (M := M) h
        ((metricScalarAt g (x (phi k)))⁻¹) 1 (potentialGradientSection g f) t)) := by
    funext t
    unfold steadyCGHAxis
    rw [steadyNativeAxis_eq_vector]
  simp_rw [← haxis] at hc
  exact hc

/-- One member of the sequence: both parts of the weak bracket integrand are integrable,
and the weak bracket integral equals the time defect `c ∫ u ∂ₜφ`, `c = r^{-1/2}`. -/
theorem steady_cgh_weak_bracket_member (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M)
    {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ}
    (Phi : PointedCGHMaps (steadyNormalizedSeq h p x) P phi)
    (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
    (V : SmoothVectorField M) (d : ℝ) (k : ℕ) (α : SourceDomain Phi k)
    (b : OrthonormalBasis (Fin 3) ℝ E3) (τ : ℝ) (y₀ : Model 3)
    (u w : ST → Model 3) (rc : ST → Model 3 →L[ℝ] Model 3)
    (cf : ST → Model 3 →L[ℝ] Model 3 →L[ℝ] Model 3)
    (hu : u = fun z => localVectorCoordinates α (cghSupVector Phi k (steadyNativeVector (M := M) h
      ((metricScalarAt g (x (phi k)))⁻¹) d V (shiftedRealCoordinates b τ y₀ z).1))
      (shiftedRealCoordinates b τ y₀ z).2)
    (hw : w = fun z => localVectorCoordinates α (steadyCGHAxis h p x Phi k
      (shiftedRealCoordinates b τ y₀ z).1) (shiftedRealCoordinates b τ y₀ z).2)
    (hrc : rc = fun z => localRicciEndomorphism (supMetric (sourceMetric Phi hsrc htgt k
      (shiftedRealCoordinates b τ y₀ z).1)) α (shiftedRealCoordinates b τ y₀ z).2)
    (hcf : cf = fun z => localConnectionForm (supMetric (sourceMetric Phi hsrc htgt k
      (shiftedRealCoordinates b τ y₀ z).1)) α (shiftedRealCoordinates b τ y₀ z).2)
    {Ω : Set ST} (hΩ : IsOpen Ω)
    (hchart : ∀ z ∈ Ω, (shiftedRealCoordinates b τ y₀ z).2 ∈ (extChartAt (model 3) α).target)
    (htime : ∀ z ∈ Ω, (shiftedRealCoordinates b τ y₀ z).1 ∈ (steadyNormalizedSeq h p x).D.regular)
    {φ : ST → ℝ} (hφ : ContDiff ℝ 1 φ) (hφc : HasCompactSupport φ) (hφΩ : tsupport φ ⊆ Ω)
    (j : Fin 3) :
    Integrable (fun z => weakBracketMain (u z) (w z) (cf z) (φ z)
      (fun i => fderiv ℝ φ z (heatSpaceDirection (b i))) j) ∧
    Integrable (fun z => weakBracketRicci (u z) (rc z) (φ z) j) ∧
    ∫ z, (weakBracketMain (u z) (w z) (cf z) (φ z)
      (fun i => fderiv ℝ φ z (heatSpaceDirection (b i))) j -
        (Real.sqrt (metricScalarAt g (x (phi k)))⁻¹)⁻¹ * weakBracketRicci (u z) (rc z) (φ z) j) =
      (Real.sqrt (metricScalarAt g (x (phi k)))⁻¹)⁻¹ *
        ∫ z, u z j * fderiv ℝ φ z (heatTimeDirection (V := E3)) := by
  have hUs := cghSupVector_family_smooth Phi k _
    (steadyNativeVector_family_smooth (M := M) h ((metricScalarAt g (x (phi k)))⁻¹) d V)
  have hZs := steadyCGHAxis_family_smooth h p x Phi k
  have hcrd (z : ST) : ContDiffAt ℝ ∞ (shiftedRealCoordinates b τ y₀) z :=
    (contDiff_const.add (realSpaceTimeCoordinates b).contDiff).contDiffAt
  have hgram := metric_smooth_gram_joint (fun t => supMetric (sourceMetric Phi hsrc htgt k t))
    (cgh_source_metric_smooth Phi hsrc htgt k) α
  have hrcc : ContinuousOn rc Ω := by
    intro z hz
    rw [hrc]
    exact ((ricciEndomorphism_joint_smooth _ α hgram (htime z hz) (hchart z hz)).comp z
      (hcrd z)).continuousAt.continuousWithinAt
  have hcfc : ContinuousOn cf Ω := by
    intro z hz
    rw [hcf]
    exact ((connection_joint_smooth _ α hgram (htime z hz) (hchart z hz)).comp z
      (hcrd z)).continuousAt.continuousWithinAt
  have huc : ContinuousOn u Ω := by
    intro z hz
    rw [hu]
    exact (coordinate_space_derivative (fun t => cghSupVector Phi k (steadyNativeVector (M := M) h
      ((metricScalarAt g (x (phi k)))⁻¹) d V t)) hUs α b τ y₀
      (hchart z hz)).1.continuousAt.continuousWithinAt
  have hwc : ContinuousOn w Ω := by
    intro z hz
    rw [hw]
    exact (coordinate_space_derivative (steadyCGHAxis h p x Phi k) hZs α b τ y₀
      (hchart z hz)).1.continuousAt.continuousWithinAt
  have hdφ : Continuous (fun z => (fun i => fderiv ℝ φ z (heatSpaceDirection (b i)) : Fin 3 → ℝ)) :=
    continuous_pi fun i => (hφ.continuous_fderiv one_ne_zero).clm_apply continuous_const
  have hφ0 : ∀ z, z ∉ tsupport φ → φ z = 0 := fun z hz => image_eq_zero_of_notMem_tsupport hz
  have hdφ0 : ∀ z, z ∉ tsupport φ → fderiv ℝ φ z = 0 := fun z hz => fderiv_eq_zero_off_tsupport hz
  refine ⟨?_,?_,?_⟩
  · apply integrable_of_vanishing_off hΩ hφc hφΩ
      (continuousOn_weakBracketMain huc hwc hcfc hφ.continuous.continuousOn hdφ.continuousOn j)
    intro z hz
    simp [weakBracketMain, hφ0 z hz, hdφ0 z hz]
  · apply integrable_of_vanishing_off hΩ hφc hφΩ
      (continuousOn_weakBracketRicci huc hrcc hφ.continuous.continuousOn j)
    intro z hz
    simp [weakBracketRicci, hφ0 z hz]
  · have hid := weak_bracket_identity (fun t => supMetric (sourceMetric Phi hsrc htgt k t)) α b τ y₀
      (steadyCGHAxis h p x Phi k)
      (fun t => cghSupVector Phi k (steadyNativeVector (M := M) h
        ((metricScalarAt g (x (phi k)))⁻¹) d V t)) hZs hUs _
      (fun t => steady_cgh_axis_covariant h p x Phi hsrc htgt k t) u w _ rc cf hu hw rfl hrc hcf
      hΩ hchart hrcc hcfc hφ hφc hφΩ j
    have hdef := weak_time_defect_of_coordinates (steadyCGHAxis h p x Phi k)
      (fun t => cghSupVector Phi k (steadyNativeVector (M := M) h
        ((metricScalarAt g (x (phi k)))⁻¹) d V t)) hUs
      (Real.sqrt (metricScalarAt g (x (phi k)))⁻¹)⁻¹ α b τ y₀ u _ hu rfl hΩ hchart hφ hφc hφΩ j
      (fun z hz => steady_cgh_axis_coordinates h p x Phi V d k α b τ y₀ j z (hchart z hz))
    exact hid.symm.trans hdef

/-- The weak limit of the axial bracket in one given common chart of the CGH data. Fields
with uniform component C⁰ bounds of field and source, and the axes, converge along one
subsequence on a compact set of the working cylinder. The limit satisfies the weak form of
`∇_W v = 0`, with the connection form of the half-line limit `co.gInf`. -/
theorem steady_cgh_weak_bracket_limit (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M)
    (hescape : Tendsto (fun n => (riemannianEDistOf g p (x n)).toReal) atTop atTop)
    {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ} (hphi : StrictMono phi)
    (Phi : PointedCGHMaps (steadyNormalizedSeq h p x) P phi)
    (R : SmoothRiemannianMetric I3 P.M) (bf : BumpFamily Phi)
    (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
    (co : HalfLineMetricConvergenceData Phi R bf hsrc htgt)
    (α : P.M) (y₀ : Model 3) (b : OrthonormalBasis (Fin 3) ℝ E3)
    (a : CGHCommonCoefficients Phi R bf hsrc htgt co τ₀ α y₀ b)
    (V : ℕ → SmoothVectorField M) (d : ℕ → ℝ) :
    let U := fun k t => cghSupVector Phi k
      (steadyNativeVector (M := M) h ((metricScalarAt g (x (phi k)))⁻¹) (d k) (V k) t)
    let Q := fun k t => cghSupVector Phi k
      (steadyNativeSource (M := M) h ((metricScalarAt g (x (phi k)))⁻¹) (d k) (V k) t)
    let c := shiftedRealCoordinates b τ₀ y₀
    ∀ (A S : ℝ), 0 ≤ A → 0 ≤ S →
    (∀ n k z, z ∈ parabolicCylinder a.radius →
      ‖vectorFamilyEuclidean (U (co.φ (a.start+n))) (a.center n) b τ₀ y₀ k z‖ ≤ A) →
    (∀ n k z, z ∈ parabolicCylinder a.radius →
      ‖vectorFamilyEuclidean (Q (co.φ (a.start+n))) (a.center n) b τ₀ y₀ k z‖ ≤ S) →
    ∀ K : Set ST, IsCompact K → K ⊆ parabolicCylinder (a.radius/2) →
    ∀ σ₀ : ℕ → ℕ, StrictMono σ₀ →
    ∃ σ : ℕ → ℕ, StrictMono σ ∧ ∃ v W : ST → Model 3, ContinuousOn v K ∧ ContinuousOn W K ∧
      (∀ z ∈ K, Tendsto (fun n => localVectorCoordinates (a.center (σ₀ (σ n)))
        (U (co.φ (a.start+σ₀ (σ n))) (c z).1) (c z).2) atTop (𝓝 (v z))) ∧
      (∀ z ∈ K, Tendsto (fun n => localVectorCoordinates (a.center (σ₀ (σ n)))
        (steadyCGHAxis h p x Phi (co.φ (a.start+σ₀ (σ n))) (c z).1) (c z).2) atTop (𝓝 (W z))) ∧
      ∀ φ : ST → ℝ, ContDiff ℝ 1 φ → HasCompactSupport φ → tsupport φ ⊆ K → ∀ k : Fin 3,
        ∫ z, weakBracketMain (v z) (W z)
          (localConnectionForm (supMetric (co.gInf (c z).1)) α (c z).2) (φ z)
          (fun j => fderiv ℝ φ z (heatSpaceDirection (b j))) k = 0 := by
  dsimp only
  intro A S hA hS hval hsource K hK hKR σ₀ hσ₀
  classical
  obtain ⟨C,_hC,hbound⟩ := steady_cgh_axis_common_C0 h p x Phi R bf hsrc htgt co
  obtain ⟨σ₁,hσ₁,wK,hwc,hwu⟩ :=
    steady_cgh_axis_compactness_at h p x Phi R bf hsrc htgt co α y₀ b a K hK hKR σ₀
  obtain ⟨σ₂,hσ₂,vK,hvc,hvu⟩ := steady_cgh_family_compactness_at h p x Phi R bf hsrc htgt co
    α y₀ b a V d A S hA hS hval hsource K hK hKR (σ₀ ∘ σ₁)
  have hσ : StrictMono (σ₀ ∘ σ₁ ∘ σ₂) := hσ₀.comp (hσ₁.comp hσ₂)
  have hhalf : 0 < a.radius/2 := half_pos a.radius_pos
  have hKr : K ⊆ parabolicCylinder a.radius :=
    hKR.trans (parabolicCylinder_mono hhalf.le (half_le_self a.radius_pos.le))
  have hro : parabolicCylinder (V := E3) a.radius ⊆ parabolicCylinder a.outer :=
    parabolicCylinder_mono a.radius_pos.le a.radius_lt_outer.le
  let v : ST → Model 3 := fun z => if hz : z ∈ K then (fun k => (vK ⟨z,hz⟩ k).re) else 0
  let W : ST → Model 3 := fun z => if hz : z ∈ K then (fun k => (wK ⟨z,hz⟩ k).re) else 0
  have hv : ∀ z (hz : z ∈ K), v z = fun k => (vK ⟨z,hz⟩ k).re := fun z hz => dif_pos hz
  have hW : ∀ z (hz : z ∈ K), W z = fun k => (wK ⟨z,hz⟩ k).re := fun z hz => dif_pos hz
  have hvK : ContinuousOn v K := by
    rw [continuousOn_iff_continuous_domRestrict]
    have he : K.domRestrict v = fun z : K => (fun k => (vK z k).re : Model 3) := by
      funext z
      exact hv z z.2
    rw [he]
    exact continuous_pi fun k => Complex.continuous_re.comp ((continuous_apply k).comp hvc)
  have hWK : ContinuousOn W K := by
    rw [continuousOn_iff_continuous_domRestrict]
    have he : K.domRestrict W = fun z : K => (fun k => (wK z k).re : Model 3) := by
      funext z
      exact hW z z.2
    rw [he]
    exact continuous_pi fun k => Complex.continuous_re.comp ((continuous_apply k).comp hwc)
  have hvconv : ∀ z ∈ K, Tendsto (fun n => localVectorCoordinates (a.center ((σ₀ ∘ σ₁ ∘ σ₂) n))
      (cghSupVector Phi (co.φ (a.start+(σ₀ ∘ σ₁ ∘ σ₂) n)) (steadyNativeVector (M := M) h
        ((metricScalarAt g (x (phi (co.φ (a.start+(σ₀ ∘ σ₁ ∘ σ₂) n)))))⁻¹)
        (d (co.φ (a.start+(σ₀ ∘ σ₁ ∘ σ₂) n))) (V (co.φ (a.start+(σ₀ ∘ σ₁ ∘ σ₂) n)))
        (shiftedRealCoordinates b τ₀ y₀ z).1))
      (shiftedRealCoordinates b τ₀ y₀ z).2) atTop (𝓝 (v z)) := by
    intro z hz
    rw [hv z hz, tendsto_pi_nhds]
    intro k
    exact (Complex.continuous_re.tendsto _).comp ((tendsto_pi_nhds.mp (hvu.tendsto_at ⟨z,hz⟩)) k)
  have hwconv : ∀ z ∈ K, Tendsto (fun n => localVectorCoordinates (a.center ((σ₀ ∘ σ₁ ∘ σ₂) n))
      (steadyCGHAxis h p x Phi (co.φ (a.start+(σ₀ ∘ σ₁ ∘ σ₂) n)) (shiftedRealCoordinates b τ₀ y₀ z).1)
      (shiftedRealCoordinates b τ₀ y₀ z).2) atTop (𝓝 (W z)) := by
    intro z hz
    rw [hW z hz, tendsto_pi_nhds]
    intro k
    exact (Complex.continuous_re.tendsto _).comp
      (((tendsto_pi_nhds.mp (hwu.tendsto_at ⟨z,hz⟩)) k).comp hσ₂.tendsto_atTop)
  refine ⟨σ₁ ∘ σ₂, hσ₁.comp hσ₂, v, W, hvK, hWK, hvconv, hwconv, ?_⟩
  intro φ hφ hφc hφK k
  have hφΩ : tsupport φ ⊆ parabolicCylinder a.radius := hφK.trans hKr
  have hτ : Tendsto (fun n => a.start+(σ₀ ∘ σ₁ ∘ σ₂) n) atTop atTop :=
    tendsto_atTop_mono (fun n => (hσ.id_le n).trans (Nat.le_add_left _ _)) tendsto_id
  have hr := (steady_normalization_scale_diverges h p x hescape).comp
    (hphi.tendsto_atTop.comp (co.strictMono.tendsto_atTop.comp hτ))
  have hc : Tendsto (fun n => (Real.sqrt (metricScalarAt g
      (x (phi (co.φ (a.start+(σ₀ ∘ σ₁ ∘ σ₂) n)))))⁻¹)⁻¹) atTop (𝓝 0) :=
    tendsto_inv_atTop_zero.comp (Real.tendsto_sqrt_atTop.comp hr)
  have hub : ∀ n, ∀ z ∈ K, ‖localVectorCoordinates (a.center ((σ₀ ∘ σ₁ ∘ σ₂) n))
      (cghSupVector Phi (co.φ (a.start+(σ₀ ∘ σ₁ ∘ σ₂) n)) (steadyNativeVector (M := M) h
        ((metricScalarAt g (x (phi (co.φ (a.start+(σ₀ ∘ σ₁ ∘ σ₂) n)))))⁻¹)
        (d (co.φ (a.start+(σ₀ ∘ σ₁ ∘ σ₂) n))) (V (co.φ (a.start+(σ₀ ∘ σ₁ ∘ σ₂) n)))
        (shiftedRealCoordinates b τ₀ y₀ z).1))
      (shiftedRealCoordinates b τ₀ y₀ z).2‖ ≤ A := fun n z hz =>
    coordinates_norm_le_of_lift (α := a.center ((σ₀ ∘ σ₁ ∘ σ₂) n))
      (U := fun t => cghSupVector Phi (co.φ (a.start+(σ₀ ∘ σ₁ ∘ σ₂) n)) (steadyNativeVector (M := M) h
        ((metricScalarAt g (x (phi (co.φ (a.start+(σ₀ ∘ σ₁ ∘ σ₂) n)))))⁻¹)
        (d (co.φ (a.start+(σ₀ ∘ σ₁ ∘ σ₂) n))) (V (co.φ (a.start+(σ₀ ∘ σ₁ ∘ σ₂) n))) t))
      hA fun j => hval ((σ₀ ∘ σ₁ ∘ σ₂) n) j z (hKr hz)
  have hwb : ∀ n, ∀ z ∈ K, ‖localVectorCoordinates (a.center ((σ₀ ∘ σ₁ ∘ σ₂) n))
      (steadyCGHAxis h p x Phi (co.φ (a.start+(σ₀ ∘ σ₁ ∘ σ₂) n)) (shiftedRealCoordinates b τ₀ y₀ z).1)
      (shiftedRealCoordinates b τ₀ y₀ z).2‖ ≤ Real.sqrt (9*a.A*C) := fun n z hz =>
    coordinates_norm_le_of_lift (α := a.center ((σ₀ ∘ σ₁ ∘ σ₂) n))
      (U := steadyCGHAxis h p x Phi (co.φ (a.start+(σ₀ ∘ σ₁ ∘ σ₂) n))) (Real.sqrt_nonneg _) fun j =>
      hbound τ₀ α y₀ b a ((σ₀ ∘ σ₁ ∘ σ₂) n) j z (hKr hz)
  have hmem := fun n : ℕ => steady_cgh_weak_bracket_member h p x Phi hsrc htgt
    (V (co.φ (a.start+(σ₀ ∘ σ₁ ∘ σ₂) n))) (d (co.φ (a.start+(σ₀ ∘ σ₁ ∘ σ₂) n)))
    (co.φ (a.start+(σ₀ ∘ σ₁ ∘ σ₂) n)) (a.center ((σ₀ ∘ σ₁ ∘ σ₂) n)) b τ₀ y₀ _ _ _ _ rfl rfl rfl rfl
    (parabolicCylinder_open a.radius) (fun z hz => a.chart _ z (hro hz))
    (fun z hz => a.time z hz) hφ hφc hφΩ k
  exact weak_bracket_limit hφ hφc hφK b k _ _ _ _ _ v W
    (fun z => localConnectionForm (supMetric (co.gInf (shiftedRealCoordinates b τ₀ y₀ z).1)) α
      (shiftedRealCoordinates b τ₀ y₀ z).2)
    hc hvconv hwconv
    (fun z hz => cgh_connection_form_tendsto Phi R bf hsrc htgt co rfl α y₀ b a hσ z (hKr hz))
    hA (Real.sqrt_nonneg _) a.S_pos.le a.G_pos.le hub hwb
    (fun n z hz => (a.bounds ((σ₀ ∘ σ₁ ∘ σ₂) n) z (hKr hz)).2.2.2.2)
    (fun n z hz => (a.bounds ((σ₀ ∘ σ₁ ∘ σ₂) n) z (hKr hz)).2.2.1)
    (fun n => (hmem n).1) (fun n => (hmem n).2.1)
    ((tendsto_time_defect_zero hφ hφc hφK _ _ hc hub k).congr fun n => ((hmem n).2.2).symm)

/-- From the soliton and an escaping sequence alone: on the CGH data carrying the
classified R21 cylinder, in every common chart, fields with uniform component C⁰ bounds of
field and source and the actual axes converge along one subsequence on a compact set of
the working cylinder; the limit axis is pointwise `±√C` times the axial field of the
cylinder, hence nonzero, with one sign on every connected compact set, and the limit
field satisfies the weak form of `∇_W v = 0` with the connection form of the half-line
limit. -/
theorem steady_normalized_CGH_weak_bracket_limit (h : SteadyNoncollapsed3 g f κ) (p : M)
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
        ∃ C : ℝ, 0 < C ∧
        ∀ (τ₀ : ℝ), τ₀ < 0 → ∀ (α : P.M) (y₀ : Model 3), y₀ ∈ (extChartAt (model 3) α).target →
        ∀ (b : OrthonormalBasis (Fin 3) ℝ E3),
        ∃ a : CGHCommonCoefficients Phi R bf hsrc htgt co τ₀ α y₀ b,
        ∀ (V : ℕ → SmoothVectorField M) (d : ℕ → ℝ),
        let U := fun k t => cghSupVector Phi k
          (steadyNativeVector (M := M) h ((metricScalarAt g (x (phi k)))⁻¹) (d k) (V k) t)
        let Q := fun k t => cghSupVector Phi k
          (steadyNativeSource (M := M) h ((metricScalarAt g (x (phi k)))⁻¹) (d k) (V k) t)
        let c := shiftedRealCoordinates b τ₀ y₀
        ∀ (A S : ℝ), 0 ≤ A → 0 ≤ S →
        (∀ n k z, z ∈ parabolicCylinder a.radius →
          ‖vectorFamilyEuclidean (U (co.φ (a.start+n))) (a.center n) b τ₀ y₀ k z‖ ≤ A) →
        (∀ n k z, z ∈ parabolicCylinder a.radius →
          ‖vectorFamilyEuclidean (Q (co.φ (a.start+n))) (a.center n) b τ₀ y₀ k z‖ ≤ S) →
        ∀ K : Set ST, IsCompact K → K ⊆ parabolicCylinder (a.radius/2) →
        ∀ σ₀ : ℕ → ℕ, StrictMono σ₀ →
        ∃ σ : ℕ → ℕ, StrictMono σ ∧ ∃ v W : ST → Model 3, ContinuousOn v K ∧ ContinuousOn W K ∧
          (∀ z ∈ K, Tendsto (fun n => localVectorCoordinates (a.center (σ₀ (σ n)))
            (U (co.φ (a.start+σ₀ (σ n))) (c z).1) (c z).2) atTop (𝓝 (v z))) ∧
          (∀ z ∈ K, Tendsto (fun n => localVectorCoordinates (a.center (σ₀ (σ n)))
            (steadyCGHAxis h p x Phi (co.φ (a.start+σ₀ (σ n))) (c z).1) (c z).2) atTop (𝓝 (W z))) ∧
          (∀ z ∈ K, W z ≠ 0 ∧ ∃ τ : ℝ, (τ = 1 ∨ τ = -1) ∧
            r17EuclideanEquiv (trivFromE (model 3) α ((extChartAt (model 3) α).symm (c z).2) (W z)) =
            mfderiv SpatialNeckCylinderModel I3 e (e.symm ((extChartAt (model 3) α).symm (c z).2))
              ((0, τ * Real.sqrt C) : TangentSpace SpatialNeckCylinderModel
                (e.symm ((extChartAt (model 3) α).symm (c z).2)))) ∧
          (IsPreconnected K → ∃ τ : ℝ, (τ = 1 ∨ τ = -1) ∧ ∀ z ∈ K,
            r17EuclideanEquiv (trivFromE (model 3) α ((extChartAt (model 3) α).symm (c z).2) (W z)) =
            mfderiv SpatialNeckCylinderModel I3 e (e.symm ((extChartAt (model 3) α).symm (c z).2))
              ((0, τ * Real.sqrt C) : TangentSpace SpatialNeckCylinderModel
                (e.symm ((extChartAt (model 3) α).symm (c z).2)))) ∧
          ∀ φ : ST → ℝ, ContDiff ℝ 1 φ → HasCompactSupport φ → tsupport φ ⊆ K → ∀ k : Fin 3,
            ∫ z, weakBracketMain (v z) (W z)
              (localConnectionForm (supMetric (co.gInf (c z).1)) α (c z).2) (φ z)
              (fun j => fderiv ℝ φ z (heatSpaceDirection (b j))) k = 0 := by
  obtain ⟨P,phi,hphi,Phi,R,bf,hsrc,htgt,co,_hconn,_hcomp,mark,e,hmark,hmodel⟩ :=
    steady_normalized_cylindrical_extensions h p x hescape
  obtain ⟨C,hC,hlim⟩ := steady_cgh_axis_limit_energy_Ricci h p x hescape hphi Phi R bf hsrc htgt co
  refine ⟨P,phi,hphi,Phi,R,bf,hsrc,htgt,co,mark,e,hmark,hmodel,C,hC,?_⟩
  intro τ₀ hτ₀ α y₀ hy₀ b
  obtain ⟨a⟩ := cgh_common_coefficients Phi R bf hsrc htgt co rfl hτ₀ α y₀ hy₀ b
  refine ⟨a,?_⟩
  intro V d
  dsimp only
  intro A S hA hS hval hsource K hK hKR σ₀ hσ₀
  obtain ⟨σ,hσ,v,W,hvK,hWK,hvc,hwc,hweak⟩ := steady_cgh_weak_bracket_limit h p x hescape hphi
    Phi R bf hsrc htgt co α y₀ b a V d A S hA hS hval hsource K hK hKR σ₀ hσ₀
  have hident : ∀ z ∈ K, W z ≠ 0 ∧ ∃ τ : ℝ, (τ = 1 ∨ τ = -1) ∧
      r17EuclideanEquiv (trivFromE (model 3) α
        ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ₀ y₀ z).2) (W z)) =
      mfderiv SpatialNeckCylinderModel I3 e
        (e.symm ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ₀ y₀ z).2))
        ((0, τ * Real.sqrt C) : TangentSpace SpatialNeckCylinderModel
          (e.symm ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ₀ y₀ z).2))) := by
    intro z hz
    have hzr : z ∈ parabolicCylinder a.radius :=
      parabolicCylinder_mono (half_pos a.radius_pos).le (half_le_self a.radius_pos.le) (hKR hz)
    let c := shiftedRealCoordinates b τ₀ y₀ z
    let q : P.M := (extChartAt (model 3) α).symm c.2
    obtain ⟨hE,hRic⟩ := hlim τ₀ α y₀ b a (σ₀ ∘ σ) (hσ₀.comp hσ) z hzr (W z) (hwc z hz)
    have ht : c.1 < 0 := by
      have h1 := a.time z hzr
      rw [show (steadyNormalizedSeq h p x).D = ancientTimeInterval from rfl,
        ancientTimeInterval_regular] at h1
      exact h1
    let Wv : EuclideanSpace ℝ (Fin 3) := r17EuclideanEquiv (trivFromE (model 3) α q (W z))
    have hE' : (co.gInf c.1).inner q Wv Wv = C :=
      (supMetric_inner (co.gInf c.1) q _ _).symm.trans hE
    have hR' : ricciTensor (co.gInf c.1) q Wv Wv ≤ 0 :=
      (supMetric_ricci (co.gInf c.1) q _ _).symm.trans_le hRic
    obtain ⟨τ,hτ,hWe,hWn⟩ := classified_cylinder_axis_at (co.gInf c.1) e c.1 (by linarith)
      (hmodel c.1 ht.le) hC q Wv hE' hR'
    refine ⟨?_,τ,hτ,hWe⟩
    intro h0
    apply hWn
    change r17EuclideanEquiv (trivFromE (model 3) α q (W z)) = 0
    rw [h0, map_zero, map_zero]
  refine ⟨σ,hσ,v,W,hvK,hWK,hvc,hwc,hident,?_,hweak⟩
  intro hpre
  have := isPreconnected_iff_preconnectedSpace.mp hpre
  have hcoord : Continuous (shiftedRealCoordinates b τ₀ y₀) :=
    continuous_iff_continuousAt.mpr fun z =>
      (shiftedRealCoordinates_hasFDerivAt b τ₀ y₀ z).continuousAt
  have hyc : Continuous (fun z : K => (shiftedRealCoordinates b τ₀ y₀ (z : ST)).2) :=
    continuous_snd.comp (hcoord.comp continuous_subtype_val)
  have hWc : Continuous (fun z : K => W z) := continuousOn_iff_continuous_domRestrict.mp hWK
  have hy : ∀ z : K, (shiftedRealCoordinates b τ₀ y₀ (z : ST)).2 ∈
      (extChartAt (model 3) α).target := by
    intro z
    have hzo : (z : ST) ∈ parabolicCylinder a.outer :=
      parabolicCylinder_mono (by linarith [a.radius_pos])
        (by linarith [a.radius_pos, a.radius_lt_outer]) (hKR z.property)
    exact (cgh_common_chart_point Phi R bf hsrc htgt co α y₀ b a 0 (z : ST) hzo).1
  obtain ⟨τ,hτ,hall⟩ := classified_axis_one_sign e α
    (fun z : K => (shiftedRealCoordinates b τ₀ y₀ (z : ST)).2) (fun z : K => W z) hyc hWc hy hC
    (fun z => (hident z z.2).2)
  exact ⟨τ,hτ,fun z hz => hall ⟨z,hz⟩⟩

end BryantVerification.VectorTransport
