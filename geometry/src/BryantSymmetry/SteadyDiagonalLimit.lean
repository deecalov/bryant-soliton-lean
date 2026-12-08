import BryantSymmetry.CGHDiagonalGluing
import BryantSymmetry.CGHZeroField
import BryantSymmetry.SteadyWeakSphereHeat

/-! The limit of the normalized soliton fields along a diagonal sequence.

`steady_normalized_CGH_weakSphereHeat` treats a finite family of common charts, with bounds for
every index and a common start. Here the family is countable and the bounds are only required
from some index on, separately in every chart:

* the bound of the field components holds eventually;
* the source components are eventually bounded by a sequence tending to zero (this also gives
  their eventual uniform bound).

Every chart has a limit along a further subsequence of any sequence: the fields below the
threshold of the chart are replaced by zero (`steady_cgh_truncated_bounds`), which does not
change the limit. A diagonal sequence `μ` then serves all charts (`exists_diagonal_subseq_countable`):
the chart `i` reads the CGH indices `co.φ (μ n)`, the member `μ n - start` of its own
numbering. The limits are continuous, axially invariant and solve the weak heat system of their
chart, and on every window covered by the family they glue to a rough field `(W, u)` of the
sphere solving the split equations weakly (`cgh_weakSphereHeat_diag`). -/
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

section Glue

variable {X : PointedFlowSeq.{u,0,0} (I := I3)} {P : PointedRiemannianManifold.{u,0,0} I3}
  {phi : ℕ → ℕ} (Phi : PointedCGHMaps X P phi) (R : SmoothRiemannianMetric I3 P.M)
  (bf : BumpFamily Phi) (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
  (co : HalfLineMetricConvergenceData Phi R bf hsrc htgt)
  (e : SpatialNeckCylinder ≃ₘ⟮SpatialNeckCylinderModel, I3⟯ P.M)

/-- A common chart has a limit along the sequence of CGH indices `co.φ (μ n)`: the fields
converge on `K` to a continuous limit, axially invariant in the working domain. In the
numbering of the chart the `n`-th member is `μ n - start`. -/
def ChartLimitAlong {τ₀ : ℝ} {α : P.M} {y₀ : Model 3} {b : OrthonormalBasis (Fin 3) ℝ E3}
    (a : CGHCommonCoefficients Phi R bf hsrc htgt co τ₀ α y₀ b)
    (U : ∀ k : ℕ, ℝ → SmoothVectorField (SourceDomain Phi k)) (K : Set ST) (μ : ℕ → ℕ) : Prop :=
  ∃ v : ST → Model 3, ContinuousOn v K ∧
    (∀ z ∈ K, Tendsto (fun n => localVectorCoordinates (a.center (μ n - a.start))
      (U (co.φ (a.start + (μ n - a.start))) (shiftedRealCoordinates b τ₀ y₀ z).1)
      (shiftedRealCoordinates b τ₀ y₀ z).2) atTop (𝓝 (v z))) ∧
    ∀ (θ : SpatialNeckSphere) (q : ℝ × Model 3) (r₁ : ℝ),
      (∀ r ∈ Icc (0:ℝ) 1, q + (r*r₁) • axialDir ∈ (cylStraightening e α θ).domain
        (modelDomain b τ₀ y₀ K (cylStraightening e α θ).O)) →
      (cylStraightening e α θ).field
        (fun x => v ((shiftedRealHomeomorph b τ₀ y₀).symm x)) (q + r₁ • axialDir) =
      (cylStraightening e α θ).field
        (fun x => v ((shiftedRealHomeomorph b τ₀ y₀).symm x)) q

variable {τ₀ : ℝ} {α : P.M} {y₀ : Model 3} {b : OrthonormalBasis (Fin 3) ℝ E3}
  {a : CGHCommonCoefficients Phi R bf hsrc htgt co τ₀ α y₀ b}
  {U : ∀ k : ℕ, ℝ → SmoothVectorField (SourceDomain Phi k)} {K : Set ST}

/-- The limit persists along a further subsequence. -/
theorem ChartLimitAlong.comp {μ σ : ℕ → ℕ} (hσ : StrictMono σ)
    (h : ChartLimitAlong Phi R bf hsrc htgt co e a U K μ) :
    ChartLimitAlong Phi R bf hsrc htgt co e a U K (μ ∘ σ) := by
  obtain ⟨v, hvK, hvc, hinv⟩ := h
  exact ⟨v, hvK, fun z hz => (hvc z hz).comp hσ.tendsto_atTop, hinv⟩

/-- A limit along a tail of a sequence is a limit along the sequence. -/
theorem ChartLimitAlong.of_tail {μ : ℕ → ℕ} {m : ℕ}
    (h : ChartLimitAlong Phi R bf hsrc htgt co e a U K (fun n => μ (n + m))) :
    ChartLimitAlong Phi R bf hsrc htgt co e a U K μ := by
  obtain ⟨v, hvK, hvc, hinv⟩ := h
  refine ⟨v, hvK, fun z hz => ?_, hinv⟩
  exact (tendsto_add_atTop_iff_nat (f := fun n => localVectorCoordinates
    (a.center (μ n - a.start))
    (U (co.φ (a.start + (μ n - a.start))) (shiftedRealCoordinates b τ₀ y₀ z).1)
    (shiftedRealCoordinates b τ₀ y₀ z).2) m).mp (hvc z hz)

/-- **A limit along a further subsequence of any sequence.** Suppose that a family `U'`, which
agrees with `U` from the CGH index `K₀` on, has limits in the chart along a further subsequence
of every increasing sequence of members of the chart. Then every increasing sequence of CGH
indices has a further subsequence along which `U` has a limit in the chart. -/
theorem ChartLimitAlong.exists_subseq
    {U' : ∀ k : ℕ, ℝ → SmoothVectorField (SourceDomain Phi k)} {K₀ : ℕ}
    (hUU' : ∀ k, K₀ ≤ k → U' k = U k)
    (hext : ∀ σ₀ : ℕ → ℕ, StrictMono σ₀ → ∃ σ : ℕ → ℕ, StrictMono σ ∧
      ∃ v : ST → Model 3, ContinuousOn v K ∧
      (∀ z ∈ K, Tendsto (fun n => localVectorCoordinates (a.center (σ₀ (σ n)))
        (U' (co.φ (a.start+σ₀ (σ n))) (shiftedRealCoordinates b τ₀ y₀ z).1)
        (shiftedRealCoordinates b τ₀ y₀ z).2) atTop (𝓝 (v z))) ∧
      ∀ (θ : SpatialNeckSphere) (q : ℝ × Model 3) (r₁ : ℝ),
        (∀ r ∈ Icc (0:ℝ) 1, q + (r*r₁) • axialDir ∈ (cylStraightening e α θ).domain
          (modelDomain b τ₀ y₀ K (cylStraightening e α θ).O)) →
        (cylStraightening e α θ).field
          (fun x => v ((shiftedRealHomeomorph b τ₀ y₀).symm x)) (q + r₁ • axialDir) =
        (cylStraightening e α θ).field
          (fun x => v ((shiftedRealHomeomorph b τ₀ y₀).symm x)) q)
    {μ : ℕ → ℕ} (hμ : StrictMono μ) :
    ∃ σ : ℕ → ℕ, StrictMono σ ∧ ChartLimitAlong Phi R bf hsrc htgt co e a U K (μ ∘ σ) := by
  have hstart : a.start ≤ μ a.start := hμ.id_le a.start
  have hσ₀ : StrictMono (fun n => μ (n + a.start) - a.start) := strictMono_tail_sub hμ hstart
  obtain ⟨σ, hσ, v, hvK, hvc, hinv⟩ := hext _ hσ₀
  refine ⟨fun n => σ n + a.start, fun m n hmn => Nat.add_lt_add_right (hσ hmn) _, v, hvK,
    fun z hz => ?_, hinv⟩
  have hidx : Tendsto (fun n => co.φ (a.start + (μ (σ n + a.start) - a.start))) atTop atTop :=
    co.strictMono.tendsto_atTop.comp (tendsto_atTop_mono (fun n => Nat.le_add_left _ _)
      ((hσ₀.comp hσ).tendsto_atTop))
  refine (hvc z hz).congr' ?_
  filter_upwards [hidx.eventually (eventually_ge_atTop K₀)] with n hn
  show localVectorCoordinates (a.center (μ (σ n + a.start) - a.start))
      (U' (co.φ (a.start + (μ (σ n + a.start) - a.start))) (shiftedRealCoordinates b τ₀ y₀ z).1)
      (shiftedRealCoordinates b τ₀ y₀ z).2 =
    localVectorCoordinates (a.center (μ (σ n + a.start) - a.start))
      (U (co.φ (a.start + (μ (σ n + a.start) - a.start))) (shiftedRealCoordinates b τ₀ y₀ z).1)
      (shiftedRealCoordinates b τ₀ y₀ z).2
  rw [hUU' _ hn]

end Glue

variable {M : Type u} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3,M;ℝ⟯} {κ : ℝ}

variable {τ₀ : ℝ} in
/-- **The weak heat system of a chart limit along a diagonal sequence**, with the bound of the
field components required only from some index on. -/
theorem steady_cgh_weak_heat_limit_diag (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M)
    {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ}
    (Phi : PointedCGHMaps (steadyNormalizedSeq h p x) P phi)
    (R : SmoothRiemannianMetric I3 P.M) (bf : BumpFamily Phi)
    (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
    (co : HalfLineMetricConvergenceData Phi R bf hsrc htgt)
    (α : P.M) (y₀ : Model 3) (b : OrthonormalBasis (Fin 3) ℝ E3)
    (a : CGHCommonCoefficients Phi R bf hsrc htgt co τ₀ α y₀ b)
    (V : ℕ → SmoothVectorField M) (d : ℕ → ℝ) {B : ℝ} (hB : 0 ≤ B)
    (hU : ∀ᶠ n in atTop, ∀ k z, z ∈ parabolicCylinder a.radius →
      ‖vectorFamilyEuclidean (fun t => cghSupVector Phi (co.φ (a.start+n))
        (steadyNativeVector (M := M) h ((metricScalarAt g (x (phi (co.φ (a.start+n)))))⁻¹)
          (d (co.φ (a.start+n))) (V (co.φ (a.start+n))) t)) (a.center n) b τ₀ y₀ k z‖ ≤ B)
    (src : ℕ → ℝ) (hsrc0 : Tendsto src atTop (𝓝 0))
    (hsource : ∀ᶠ n in atTop, ∀ k z, z ∈ parabolicCylinder a.radius →
      ‖vectorFamilyEuclidean (fun t => cghSupVector Phi (co.φ (a.start+n))
        (steadyNativeSource (M := M) h ((metricScalarAt g (x (phi (co.φ (a.start+n)))))⁻¹)
          (d (co.φ (a.start+n))) (V (co.φ (a.start+n))) t)) (a.center n) b τ₀ y₀ k z‖ ≤ src n)
    {K : Set ST} (hK : IsCompact K) (hKr : K ⊆ parabolicCylinder a.radius)
    {μ : ℕ → ℕ} (hμ : StrictMono μ) (v : ST → Model 3)
    (hvconv : ∀ z ∈ K, Tendsto (fun n => localVectorCoordinates (a.center (μ n - a.start))
      (cghSupVector Phi (co.φ (a.start+(μ n - a.start))) (steadyNativeVector (M := M) h
        ((metricScalarAt g (x (phi (co.φ (a.start+(μ n - a.start))))))⁻¹)
        (d (co.φ (a.start+(μ n - a.start))))
        (V (co.φ (a.start+(μ n - a.start)))) (shiftedRealCoordinates b τ₀ y₀ z).1))
      (shiftedRealCoordinates b τ₀ y₀ z).2) atTop (𝓝 (v z)))
    {φ : ST → ℝ} (hφ : ContDiff ℝ 2 φ) (hφc : HasCompactSupport φ) (hφK : tsupport φ ⊆ K)
    (k : Fin 3) :
    ∫ z, weakHeatIntegrand (v z) (fderiv ℝ φ z (heatTimeDirection (V := E3)))
      (heatAdjointPrincipal (fun t => supMetric (co.gInf t)) α b τ₀ y₀ φ z)
      (heatAdjointFirst (fun t => supMetric (co.gInf t)) α b τ₀ y₀ φ k z)
      (heatAdjointZero (fun t => supMetric (co.gInf t)) α b τ₀ y₀ φ k z) k = 0 := by
  obtain ⟨m₀, hm₀⟩ := eventually_atTop.mp hU
  have hstart : a.start ≤ μ (a.start + m₀) := (Nat.le_add_right _ _).trans (hμ.id_le _)
  have hσ : StrictMono (fun n => μ (n + (a.start + m₀)) - a.start) :=
    strictMono_tail_sub hμ hstart
  have hge : ∀ n, m₀ ≤ μ (n + (a.start + m₀)) - a.start := by
    intro n
    have h1 : n + (a.start + m₀) ≤ μ (n + (a.start + m₀)) := hμ.id_le _
    omega
  refine steady_cgh_weak_heat_limit h p x Phi R bf hsrc htgt co α y₀ b a V d src hsrc0 hsource
    hK hKr hσ v (A := B) (fun z hz => ?_) (fun n z hz => ?_) hφ hφc hφK k
  · exact tendsto_reindex (fun j => localVectorCoordinates (a.center j)
      (cghSupVector Phi (co.φ (a.start+j)) (steadyNativeVector (M := M) h
        ((metricScalarAt g (x (phi (co.φ (a.start+j)))))⁻¹) (d (co.φ (a.start+j)))
        (V (co.φ (a.start+j))) (shiftedRealCoordinates b τ₀ y₀ z).1))
      (shiftedRealCoordinates b τ₀ y₀ z).2)
      (σ := fun n => μ n - a.start) (σ' := fun n => μ (n + (a.start + m₀)) - a.start)
      (ρ := fun n => n + (a.start + m₀)) (tendsto_add_atTop_nat _) (fun n => rfl) (hvconv z hz)
  · exact coordinates_norm_le_of_lift
      (α := a.center (μ (n + (a.start + m₀)) - a.start))
      (U := fun t => cghSupVector Phi (co.φ (a.start + (μ (n + (a.start + m₀)) - a.start)))
        (steadyNativeVector (M := M) h
          ((metricScalarAt g (x (phi (co.φ (a.start + (μ (n + (a.start + m₀)) - a.start))))))⁻¹)
          (d (co.φ (a.start + (μ (n + (a.start + m₀)) - a.start))))
          (V (co.φ (a.start + (μ (n + (a.start + m₀)) - a.start)))) t))
      hB fun j => hm₀ _ (hge n) j z (hKr hz)

/-- **The limit of the normalized soliton fields along a diagonal sequence is a weak
solution on the sphere.** From the soliton and an escaping sequence alone, for a countable
family of common charts in each of which the field components are eventually bounded and the
source components are eventually bounded by a sequence tending to zero: along one sequence of
CGH indices the fields converge in every chart to continuous limits `v i`, and on every window
`(a₀, c₀)`, `c₀ ≤ 1`, whose points at one axial height `ζ₀` are covered by the interiors of the
compact sets of the charts, the limits read on the cylinder at that height are one rough field
`(W, u)` of the sphere solving the split equations in the weak sense. -/
theorem steady_normalized_CGH_weakSphereHeat_diag (h : SteadyNoncollapsed3 g f κ) (p : M)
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
        ∀ {ι : Type} (s : Set ι), s.Countable → ∀ (τ : ι → ℝ) (hτ : ∀ i, τ i < 0)
          (α : ι → P.M) (y₀ : ι → Model 3)
          (hy₀ : ∀ i, y₀ i ∈ (extChartAt (model 3) (α i)).target)
          (b : ι → OrthonormalBasis (Fin 3) ℝ E3) (K : ι → Set ST) (B : ι → ℝ),
        (∀ i ∈ s, 0 ≤ B i ∧ IsCompact (K i) ∧ IsPreconnected (K i) ∧
          K i ⊆ parabolicCylinder ((A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)).radius/2) ∧
          (∀ᶠ n in atTop, ∀ k z, z ∈ parabolicCylinder (A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)).radius →
            ‖vectorFamilyEuclidean (U (co.φ ((A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)).start+n)))
              ((A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)).center n) (b i) (τ i) (y₀ i) k z‖ ≤ B i) ∧
          ∃ src : ℕ → ℝ, Tendsto src atTop (𝓝 0) ∧ ∀ᶠ n in atTop, ∀ k z,
            z ∈ parabolicCylinder (A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)).radius →
            ‖vectorFamilyEuclidean (Q (co.φ ((A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)).start+n)))
              ((A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)).center n) (b i) (τ i) (y₀ i) k z‖ ≤ src n) →
        ∃ μ : ℕ → ℕ, StrictMono μ ∧ ∃ v : ι → ST → Model 3,
          (∀ i ∈ s, ContinuousOn (v i) (K i) ∧
            (∀ z ∈ K i, Tendsto (fun n => localVectorCoordinates
            ((A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)).center (μ n - (A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)).start))
            (U (co.φ ((A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)).start +
              (μ n - (A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)).start)))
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
  classical
  obtain ⟨P,phi,hphi,Phi,R,bf,hsrc,htgt,co,mark,e,hmark,hmodel,C,hC,H⟩ :=
    steady_normalized_CGH_cylinder_invariance h p x hescape
  choose A hA using H
  refine ⟨P,phi,hphi,Phi,R,bf,hsrc,htgt,co,mark,e,hmark,hmodel,A,?_⟩
  intro V d
  dsimp only
  intro ι s hs τ hτ α y₀ hy₀ b K B hdata
  -- every chart has a limit along a further subsequence of any sequence
  have hex : ∀ i ∈ s, ∀ μ : ℕ → ℕ, StrictMono μ → ∃ σ : ℕ → ℕ, StrictMono σ ∧
      ChartLimitAlong Phi R bf hsrc htgt co e (A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i))
        (fun k t => cghSupVector Phi k
      (steadyNativeVector (M := M) h ((metricScalarAt g (x (phi k)))⁻¹) (d k) (V k) t)) (K i) (μ ∘ σ) := by
    intro i hi μ hμ
    obtain ⟨hB, hK, hpre, hKR, hU, src, hsrc0, hsource⟩ := hdata i hi
    have hS1 : ∀ᶠ n in atTop, src n ≤ 1 := hsrc0.eventually (eventually_le_nhds zero_lt_one)
    obtain ⟨m₀, hm₀⟩ := eventually_atTop.mp (hU.and (hsource.and hS1))
    have hb := steady_cgh_truncated_bounds h p x Phi R bf hsrc htgt co (A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)) V d hB
      zero_le_one m₀ (fun n hn => (hm₀ n hn).1)
      (fun n hn k z hz => ((hm₀ n hn).2.1 k z hz).trans (hm₀ n hn).2.2)
    have Hk := hA (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)
      (truncatedField (co.φ ((A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)).start + m₀)) V) d
    dsimp only at Hk
    refine ChartLimitAlong.exists_subseq Phi R bf hsrc htgt co e
      (K₀ := co.φ ((A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)).start + m₀))
      (U' := fun k t => cghSupVector Phi k (steadyNativeVector (M := M) h
        ((metricScalarAt g (x (phi k)))⁻¹) (d k)
        (truncatedField (co.φ ((A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)).start + m₀)) V k) t))
      (fun k hk => by simp only [truncatedField_of_le V hk]) (fun σ₀ hσ₀ => ?_) hμ
    obtain ⟨σ, hσ, v, hvK, hvc, _τ, _hτ, _hax, hinv⟩ :=
      Hk (B i) 1 hB zero_le_one hb.1 hb.2 (K i) hK hpre hKR σ₀ hσ₀
    exact ⟨σ, hσ, v, hvK, hvc, hinv⟩
  -- the diagonal sequence
  obtain ⟨μ, hμ, hPμ⟩ := exists_diagonal_subseq_countable hs
    (fun i μ => ChartLimitAlong Phi R bf hsrc htgt co e (A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i))
      (fun k t => cghSupVector Phi k
      (steadyNativeVector (M := M) h ((metricScalarAt g (x (phi k)))⁻¹) (d k) (V k) t)) (K i) μ)
    (fun i μ σ hσ hP => ChartLimitAlong.comp Phi R bf hsrc htgt co e hσ hP) hex
  have hfull : ∀ i ∈ s, ChartLimitAlong Phi R bf hsrc htgt co e (A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i))
      (fun k t => cghSupVector Phi k
      (steadyNativeVector (M := M) h ((metricScalarAt g (x (phi k)))⁻¹) (d k) (V k) t)) (K i) μ := fun i hi => by
    obtain ⟨m, hm⟩ := hPμ i hi
    exact ChartLimitAlong.of_tail Phi R bf hsrc htgt co e hm
  unfold ChartLimitAlong at hfull
  choose! v hv using hfull
  refine ⟨μ, hμ, v, fun i hi => ⟨(hv i hi).1, (hv i hi).2.1⟩, ?_⟩
  intro a₀ c₀ hc ζ₀ hcover
  have hKr : ∀ i ∈ s, K i ⊆ parabolicCylinder (A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)).radius := by
    intro i hi z hz
    have hr := (A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)).radius_pos
    exact parabolicCylinder_mono (by linarith) (by linarith) ((hdata i hi).2.2.2.1 hz)
  exact cgh_weakSphereHeat_diag Phi R bf hsrc htgt co e rfl hmodel
    (fun k t => cghSupVector Phi k
      (steadyNativeVector (M := M) h ((metricScalarAt g (x (phi k)))⁻¹) (d k) (V k) t))
    τ α y₀ b (fun i => A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)) K v hμ s
    (fun i hi => (hdata i hi).2.1)
    hKr
    (fun i hi => (hv i hi).2.1)
    (fun i hi => (hv i hi).2.2)
    (fun i hi φ hφ hφc hφK k => by
      obtain ⟨hB, hK, -, -, hU, src, hsrc0, hsource⟩ := hdata i hi
      exact steady_cgh_weak_heat_limit_diag h p x Phi R bf hsrc htgt co (α i) (y₀ i) (b i)
        (A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)) V d hB hU src hsrc0 hsource hK (hKr i hi) hμ (v i)
        (hv i hi).2.1 hφ hφc hφK k)
    (fun i hi => (hv i hi).1)
    hc ζ₀ hcover

end BryantVerification.VectorTransport
