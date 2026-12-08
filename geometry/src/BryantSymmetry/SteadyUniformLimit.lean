import BryantSymmetry.SteadyDiagonalLimit
import BryantSymmetry.UniformChartLimits

/-! The limit of the normalized soliton fields along a diagonal sequence, with uniform
convergence and the limit of the axes.

`steady_normalized_CGH_weakSphereHeat_diag` records pointwise limits in the charts. The
compactness theorems behind it give more: uniform convergence on the compact set of every
chart, of the fields and of the actual normalized axes. `steady_normalized_CGH_uniform_limit`
keeps both along the same diagonal sequence:

* in every chart of the countable family the fields converge uniformly on its compact set to
  the continuous limit `v i`;
* the actual axes converge uniformly there to `sg·√C` times the coordinates of the axial field
  of the cylinder, with one sign `sg = ±1` on the (connected) compact set of the chart.

These are the statements needed to pass from the limit back to the fields themselves. The
weak sphere equations of the glued limit are as before. -/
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

/-- Uniform convergence of a tail is uniform convergence of the sequence. -/
theorem tendstoUniformlyOn_of_tail {α β : Type*} [PseudoMetricSpace β] (F : ℕ → α → β)
    {f : α → β} {s : Set α} (m : ℕ) (h : TendstoUniformlyOn (fun n => F (n + m)) f atTop s) :
    TendstoUniformlyOn F f atTop s := by
  rw [Metric.tendstoUniformlyOn_iff] at h ⊢
  intro ε hε
  obtain ⟨N, hN⟩ := eventually_atTop.mp (h ε hε)
  refine eventually_atTop.mpr ⟨N + m, fun n hn => ?_⟩
  have h1 := hN (n - m) (by omega)
  have h2 : n - m + m = n := by omega
  intro x hx
  have h3 := h1 x hx
  rw [h2] at h3
  exact h3

/-- A common chart has a uniform limit along the sequence of CGH indices `co.φ (μ n)`: the
fields `U` converge uniformly on `K` to a continuous limit, axially invariant in the working
domain, and the fields `Z` converge uniformly on `K` to `sg·√C` times the coordinates of the
axial field of the cylinder, `sg = ±1`. -/
def ChartUniformLimit {τ₀ : ℝ} {α : P.M} {y₀ : Model 3} {b : OrthonormalBasis (Fin 3) ℝ E3}
    (a : CGHCommonCoefficients Phi R bf hsrc htgt co τ₀ α y₀ b)
    (U Z : ∀ k : ℕ, ℝ → SmoothVectorField (SourceDomain Phi k)) (Cc : ℝ) (K : Set ST)
    (μ : ℕ → ℕ) : Prop :=
  ∃ v : ST → Model 3, ContinuousOn v K ∧
    TendstoUniformlyOn (fun n z => localVectorCoordinates (a.center (μ n - a.start))
      (U (co.φ (a.start + (μ n - a.start))) (shiftedRealCoordinates b τ₀ y₀ z).1)
      (shiftedRealCoordinates b τ₀ y₀ z).2) v atTop K ∧
    (∀ (θ : SpatialNeckSphere) (q : ℝ × Model 3) (r₁ : ℝ),
      (∀ r ∈ Icc (0:ℝ) 1, q + (r*r₁) • axialDir ∈ (cylStraightening e α θ).domain
        (modelDomain b τ₀ y₀ K (cylStraightening e α θ).O)) →
      (cylStraightening e α θ).field
        (fun x => v ((shiftedRealHomeomorph b τ₀ y₀).symm x)) (q + r₁ • axialDir) =
      (cylStraightening e α θ).field
        (fun x => v ((shiftedRealHomeomorph b τ₀ y₀).symm x)) q) ∧
    ∃ sg : ℝ, (sg = 1 ∨ sg = -1) ∧
      TendstoUniformlyOn (fun n z => localVectorCoordinates (a.center (μ n - a.start))
        (Z (co.φ (a.start + (μ n - a.start))) (shiftedRealCoordinates b τ₀ y₀ z).1)
        (shiftedRealCoordinates b τ₀ y₀ z).2)
        (fun z => (sg * Real.sqrt Cc) • localVectorCoordinates α (supAxisField e)
          (shiftedRealCoordinates b τ₀ y₀ z).2) atTop K

variable {τ₀ : ℝ} {α : P.M} {y₀ : Model 3} {b : OrthonormalBasis (Fin 3) ℝ E3}
  {a : CGHCommonCoefficients Phi R bf hsrc htgt co τ₀ α y₀ b}
  {U Z : ∀ k : ℕ, ℝ → SmoothVectorField (SourceDomain Phi k)} {Cc : ℝ} {K : Set ST}

/-- The uniform limit persists along a further subsequence. -/
theorem ChartUniformLimit.comp {μ σ : ℕ → ℕ} (hσ : StrictMono σ)
    (h : ChartUniformLimit Phi R bf hsrc htgt co e a U Z Cc K μ) :
    ChartUniformLimit Phi R bf hsrc htgt co e a U Z Cc K (μ ∘ σ) := by
  obtain ⟨v, hvK, hvu, hinv, sg, hsg, hzu⟩ := h
  refine ⟨v, hvK, ?_, hinv, sg, hsg, ?_⟩
  · exact tendstoUniformlyOn_reindex (fun k z => localVectorCoordinates (a.center k)
      (U (co.φ (a.start + k)) (shiftedRealCoordinates b τ₀ y₀ z).1)
      (shiftedRealCoordinates b τ₀ y₀ z).2) (σ := fun n => μ n - a.start)
      (σ' := fun n => (μ ∘ σ) n - a.start) (ρ := σ) hσ.tendsto_atTop (fun n => rfl) hvu
  · exact tendstoUniformlyOn_reindex (fun k z => localVectorCoordinates (a.center k)
      (Z (co.φ (a.start + k)) (shiftedRealCoordinates b τ₀ y₀ z).1)
      (shiftedRealCoordinates b τ₀ y₀ z).2) (σ := fun n => μ n - a.start)
      (σ' := fun n => (μ ∘ σ) n - a.start) (ρ := σ) hσ.tendsto_atTop (fun n => rfl) hzu

/-- A uniform limit along a tail of a sequence is a uniform limit along the sequence. -/
theorem ChartUniformLimit.of_tail {μ : ℕ → ℕ} {m : ℕ}
    (h : ChartUniformLimit Phi R bf hsrc htgt co e a U Z Cc K (fun n => μ (n + m))) :
    ChartUniformLimit Phi R bf hsrc htgt co e a U Z Cc K μ := by
  obtain ⟨v, hvK, hvu, hinv, sg, hsg, hzu⟩ := h
  refine ⟨v, hvK, ?_, hinv, sg, hsg, ?_⟩
  · exact tendstoUniformlyOn_of_tail (fun n z => localVectorCoordinates
      (a.center (μ n - a.start))
      (U (co.φ (a.start + (μ n - a.start))) (shiftedRealCoordinates b τ₀ y₀ z).1)
      (shiftedRealCoordinates b τ₀ y₀ z).2) m hvu
  · exact tendstoUniformlyOn_of_tail (fun n z => localVectorCoordinates
      (a.center (μ n - a.start))
      (Z (co.φ (a.start + (μ n - a.start))) (shiftedRealCoordinates b τ₀ y₀ z).1)
      (shiftedRealCoordinates b τ₀ y₀ z).2) m hzu

/-- **A uniform limit along a further subsequence of any sequence.** A family `U'` agreeing
with `U` from the CGH index `K₀` on has, with `Z`, pointwise limits in the chart along a
further subsequence of every increasing sequence of members of the chart, and the complex
components of `U'` and of `Z` converge uniformly on `K` along a further subsequence of every
sequence. Then every increasing sequence of CGH indices has a further subsequence along which
the chart has a uniform limit. -/
theorem ChartUniformLimit.exists_subseq
    {U' : ∀ k : ℕ, ℝ → SmoothVectorField (SourceDomain Phi k)} {K₀ : ℕ}
    (hUU' : ∀ k, K₀ ≤ k → U' k = U k)
    (hext : ∀ σ₀ : ℕ → ℕ, StrictMono σ₀ → ∃ σ : ℕ → ℕ, StrictMono σ ∧
      ∃ v : ST → Model 3, ContinuousOn v K ∧
      (∀ z ∈ K, Tendsto (fun n => localVectorCoordinates (a.center (σ₀ (σ n)))
        (U' (co.φ (a.start+σ₀ (σ n))) (shiftedRealCoordinates b τ₀ y₀ z).1)
        (shiftedRealCoordinates b τ₀ y₀ z).2) atTop (𝓝 (v z))) ∧
      ∃ sg : ℝ, (sg = 1 ∨ sg = -1) ∧
      (∀ z ∈ K, Tendsto (fun n => localVectorCoordinates (a.center (σ₀ (σ n)))
        (Z (co.φ (a.start+σ₀ (σ n))) (shiftedRealCoordinates b τ₀ y₀ z).1)
        (shiftedRealCoordinates b τ₀ y₀ z).2) atTop
        (𝓝 ((sg * Real.sqrt Cc) • localVectorCoordinates α (supAxisField e)
          (shiftedRealCoordinates b τ₀ y₀ z).2))) ∧
      ∀ (θ : SpatialNeckSphere) (q : ℝ × Model 3) (r₁ : ℝ),
        (∀ r ∈ Icc (0:ℝ) 1, q + (r*r₁) • axialDir ∈ (cylStraightening e α θ).domain
          (modelDomain b τ₀ y₀ K (cylStraightening e α θ).O)) →
        (cylStraightening e α θ).field
          (fun x => v ((shiftedRealHomeomorph b τ₀ y₀).symm x)) (q + r₁ • axialDir) =
        (cylStraightening e α θ).field
          (fun x => v ((shiftedRealHomeomorph b τ₀ y₀).symm x)) q)
    (hcompU : ∀ σ₀ : ℕ → ℕ, ∃ σ : ℕ → ℕ, StrictMono σ ∧ ∃ w : K → (Fin 3 → ℂ), Continuous w ∧
      TendstoUniformly (fun n (z : K) k =>
        vectorFamilyEuclidean (U' (co.φ (a.start+σ₀ (σ n)))) (a.center (σ₀ (σ n))) b τ₀ y₀ k z)
        w atTop)
    (hcompZ : ∀ σ₀ : ℕ → ℕ, ∃ σ : ℕ → ℕ, StrictMono σ ∧ ∃ w : K → (Fin 3 → ℂ), Continuous w ∧
      TendstoUniformly (fun n (z : K) k =>
        vectorFamilyEuclidean (Z (co.φ (a.start+σ₀ (σ n)))) (a.center (σ₀ (σ n))) b τ₀ y₀ k z)
        w atTop)
    {μ : ℕ → ℕ} (hμ : StrictMono μ) :
    ∃ σ : ℕ → ℕ, StrictMono σ ∧
      ChartUniformLimit Phi R bf hsrc htgt co e a U Z Cc K (μ ∘ σ) := by
  have hstart : a.start ≤ μ a.start := hμ.id_le a.start
  have hσ₀ : StrictMono (fun n => μ (n + a.start) - a.start) := strictMono_tail_sub hμ hstart
  obtain ⟨σ₁, hσ₁, v, hvK, hvc, sg, hsg, hzc, hinv⟩ := hext _ hσ₀
  obtain ⟨σ₂, hσ₂, w, -, hwu⟩ := hcompU (fun n => μ (σ₁ n + a.start) - a.start)
  obtain ⟨σ₃, hσ₃, w', -, hwz⟩ := hcompZ (fun n => μ (σ₁ (σ₂ n) + a.start) - a.start)
  have hU2 : TendstoUniformlyOn (fun n z => localVectorCoordinates
      (a.center (μ (σ₁ (σ₂ n) + a.start) - a.start))
      (U' (co.φ (a.start + (μ (σ₁ (σ₂ n) + a.start) - a.start)))
        (shiftedRealCoordinates b τ₀ y₀ z).1)
      (shiftedRealCoordinates b τ₀ y₀ z).2) v atTop K :=
    tendstoUniformlyOn_of_complex_lift hwu (fun z hz => (hvc z hz).comp hσ₂.tendsto_atTop)
  have hZ3 : TendstoUniformlyOn (fun n z => localVectorCoordinates
      (a.center (μ (σ₁ (σ₂ (σ₃ n)) + a.start) - a.start))
      (Z (co.φ (a.start + (μ (σ₁ (σ₂ (σ₃ n)) + a.start) - a.start)))
        (shiftedRealCoordinates b τ₀ y₀ z).1)
      (shiftedRealCoordinates b τ₀ y₀ z).2)
      (fun z => (sg * Real.sqrt Cc) • localVectorCoordinates α (supAxisField e)
        (shiftedRealCoordinates b τ₀ y₀ z).2) atTop K :=
    tendstoUniformlyOn_of_complex_lift hwz
      (fun z hz => (hzc z hz).comp (hσ₂.comp hσ₃).tendsto_atTop)
  have hU3 := tendstoUniformlyOn_reindex (fun k z => localVectorCoordinates (a.center k)
    (U' (co.φ (a.start + k)) (shiftedRealCoordinates b τ₀ y₀ z).1)
    (shiftedRealCoordinates b τ₀ y₀ z).2)
    (σ := fun n => μ (σ₁ (σ₂ n) + a.start) - a.start)
    (σ' := fun n => μ (σ₁ (σ₂ (σ₃ n)) + a.start) - a.start) (ρ := σ₃) hσ₃.tendsto_atTop
    (fun n => rfl) hU2
  refine ⟨fun n => σ₁ (σ₂ (σ₃ n)) + a.start,
    fun m n hmn => Nat.add_lt_add_right (hσ₁ (hσ₂ (hσ₃ hmn))) _, v, hvK, ?_, hinv, sg, hsg, hZ3⟩
  have hidx : Tendsto (fun n => co.φ (a.start + (μ (σ₁ (σ₂ (σ₃ n)) + a.start) - a.start)))
      atTop atTop :=
    co.strictMono.tendsto_atTop.comp (tendsto_atTop_mono (fun n => Nat.le_add_left _ _)
      ((((hσ₀.comp hσ₁).comp hσ₂).comp hσ₃).tendsto_atTop))
  refine hU3.congr ?_
  filter_upwards [hidx.eventually (eventually_ge_atTop K₀)] with n hn
  intro z _
  show localVectorCoordinates (a.center (μ (σ₁ (σ₂ (σ₃ n)) + a.start) - a.start))
      (U' (co.φ (a.start + (μ (σ₁ (σ₂ (σ₃ n)) + a.start) - a.start)))
        (shiftedRealCoordinates b τ₀ y₀ z).1)
      (shiftedRealCoordinates b τ₀ y₀ z).2 =
    localVectorCoordinates (a.center (μ (σ₁ (σ₂ (σ₃ n)) + a.start) - a.start))
      (U (co.φ (a.start + (μ (σ₁ (σ₂ (σ₃ n)) + a.start) - a.start)))
        (shiftedRealCoordinates b τ₀ y₀ z).1)
      (shiftedRealCoordinates b τ₀ y₀ z).2
  rw [hUU' _ hn]

end Glue

variable {M : Type u} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3,M;ℝ⟯} {κ : ℝ}

/-- **The limit of the normalized soliton fields along a diagonal sequence, with uniform
convergence and the limit of the axes.** The hypotheses and the glued weak solution are those
of `steady_normalized_CGH_weakSphereHeat_diag`. In addition, in every chart of the family the
fields converge to `v i` uniformly on the compact set of the chart, the limit is axially
invariant in the working domain, and the actual normalized
axes converge uniformly there to `sg·√C` times the coordinates of the axial field of the
cylinder, with one sign `sg = ±1` per chart. -/
theorem steady_normalized_CGH_uniform_limit (h : SteadyNoncollapsed3 g f κ) (p : M)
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
        ∃ C : ℝ, 0 < C ∧ ∃ A : ∀ (τ₀ : ℝ), τ₀ < 0 → ∀ (α : P.M) (y₀ : Model 3),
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
            TendstoUniformlyOn (fun n z => localVectorCoordinates
              ((A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)).center (μ n - (A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)).start))
              (U (co.φ ((A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)).start + (μ n - (A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)).start)))
                (shiftedRealCoordinates (b i) (τ i) (y₀ i) z).1)
              (shiftedRealCoordinates (b i) (τ i) (y₀ i) z).2) (v i) atTop (K i) ∧
            (∀ (θ : SpatialNeckSphere) (q : ℝ × Model 3) (r₁ : ℝ),
              (∀ r ∈ Icc (0:ℝ) 1, q + (r*r₁) • axialDir ∈ (cylStraightening e (α i) θ).domain
                (modelDomain (b i) (τ i) (y₀ i) (K i) (cylStraightening e (α i) θ).O)) →
              (cylStraightening e (α i) θ).field
                (fun x => v i ((shiftedRealHomeomorph (b i) (τ i) (y₀ i)).symm x))
                (q + r₁ • axialDir) =
              (cylStraightening e (α i) θ).field
                (fun x => v i ((shiftedRealHomeomorph (b i) (τ i) (y₀ i)).symm x)) q) ∧
            ∃ sg : ℝ, (sg = 1 ∨ sg = -1) ∧
            TendstoUniformlyOn (fun n z => localVectorCoordinates
              ((A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)).center (μ n - (A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)).start))
              (steadyCGHAxis h p x Phi (co.φ ((A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)).start + (μ n - (A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)).start)))
                (shiftedRealCoordinates (b i) (τ i) (y₀ i) z).1)
              (shiftedRealCoordinates (b i) (τ i) (y₀ i) z).2)
              (fun z => (sg * Real.sqrt C) • localVectorCoordinates (α i) (supAxisField e)
                (shiftedRealCoordinates (b i) (τ i) (y₀ i) z).2) atTop (K i)) ∧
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
  refine ⟨P,phi,hphi,Phi,R,bf,hsrc,htgt,co,mark,e,hmark,hmodel,C,hC,A,?_⟩
  intro V d
  dsimp only
  intro ι s hs τ hτ α y₀ hy₀ b K B hdata
  -- every chart has a uniform limit along a further subsequence of any sequence
  have hex : ∀ i ∈ s, ∀ μ : ℕ → ℕ, StrictMono μ → ∃ σ : ℕ → ℕ, StrictMono σ ∧
      ChartUniformLimit Phi R bf hsrc htgt co e (A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i))
        (fun k t => cghSupVector Phi k
      (steadyNativeVector (M := M) h ((metricScalarAt g (x (phi k)))⁻¹) (d k) (V k) t)) (steadyCGHAxis h p x Phi) C (K i) (μ ∘ σ) := by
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
    have Hc := steady_cgh_family_compactness_at h p x Phi R bf hsrc htgt co (α i) (y₀ i) (b i)
      (A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)) (truncatedField (co.φ ((A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)).start + m₀)) V) d
    dsimp only at Hc
    refine ChartUniformLimit.exists_subseq Phi R bf hsrc htgt co e
      (K₀ := co.φ ((A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)).start + m₀))
      (U' := fun k t => cghSupVector Phi k (steadyNativeVector (M := M) h
        ((metricScalarAt g (x (phi k)))⁻¹) (d k)
        (truncatedField (co.φ ((A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)).start + m₀)) V k) t))
      (fun k hk => by simp only [truncatedField_of_le V hk]) (fun σ₀ hσ₀ => ?_)
      (fun σ₀ => Hc (B i) 1 hB zero_le_one hb.1 hb.2 (K i) hK hKR σ₀)
      (fun σ₀ => steady_cgh_axis_compactness_at h p x Phi R bf hsrc htgt co (α i) (y₀ i) (b i)
        (A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)) (K i) hK hKR σ₀) hμ
    obtain ⟨σ, hσ, v, hvK, hvc, sg, hsg, hax, hinv⟩ :=
      Hk (B i) 1 hB zero_le_one hb.1 hb.2 (K i) hK hpre hKR σ₀ hσ₀
    exact ⟨σ, hσ, v, hvK, hvc, sg, hsg, hax, hinv⟩
  -- the diagonal sequence
  obtain ⟨μ, hμ, hPμ⟩ := exists_diagonal_subseq_countable hs
    (fun i μ => ChartUniformLimit Phi R bf hsrc htgt co e (A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i))
      (fun k t => cghSupVector Phi k
      (steadyNativeVector (M := M) h ((metricScalarAt g (x (phi k)))⁻¹) (d k) (V k) t)) (steadyCGHAxis h p x Phi) C (K i) μ)
    (fun i μ σ hσ hP => ChartUniformLimit.comp Phi R bf hsrc htgt co e hσ hP) hex
  have hfull : ∀ i ∈ s, ChartUniformLimit Phi R bf hsrc htgt co e (A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i))
      (fun k t => cghSupVector Phi k
      (steadyNativeVector (M := M) h ((metricScalarAt g (x (phi k)))⁻¹) (d k) (V k) t)) (steadyCGHAxis h p x Phi) C (K i) μ := fun i hi => by
    obtain ⟨m, hm⟩ := hPμ i hi
    exact ChartUniformLimit.of_tail Phi R bf hsrc htgt co e hm
  unfold ChartUniformLimit at hfull
  choose! v hv using hfull
  refine ⟨μ, hμ, v, fun i hi => hv i hi, ?_⟩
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
    (fun i hi z hz => (hv i hi).2.1.tendsto_at hz)
    (fun i hi => (hv i hi).2.2.1)
    (fun i hi φ hφ hφc hφK k => by
      obtain ⟨hB, hK, -, -, hU, src, hsrc0, hsource⟩ := hdata i hi
      exact steady_cgh_weak_heat_limit_diag h p x Phi R bf hsrc htgt co (α i) (y₀ i) (b i)
        (A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)) V d hB hU src hsrc0 hsource hK (hKr i hi) hμ (v i)
        (fun z hz => (hv i hi).2.1.tendsto_at hz) hφ hφc hφK k)
    (fun i hi => (hv i hi).1)
    hc ζ₀ hcover

end BryantVerification.VectorTransport
