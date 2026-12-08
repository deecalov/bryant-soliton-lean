import BryantSymmetry.CylinderStraightening

/-! One subsequence for finitely many charts.

Each common chart of the CGH data gives convergence of the normalized fields along a
further subsequence of any given increasing sequence of indices. A finite induction then gives
one increasing sequence of indices along which the fields converge in every chart of a finite
family, with the axial invariance of each limit in cylinder coordinates. All charts read the
same CGH indices `co.φ (μ n + N)`. -/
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

/-- **One subsequence for finitely many properties**, each stable under passing to a further
subsequence and attainable along a further subsequence of any increasing sequence. -/
theorem exists_common_subseq {ι : Type*} [DecidableEq ι] (s : Finset ι)
    (P : ι → (ℕ → ℕ) → Prop)
    (hsub : ∀ i μ σ, StrictMono σ → P i μ → P i (μ ∘ σ))
    (hex : ∀ i ∈ s, ∀ μ : ℕ → ℕ, StrictMono μ → ∃ σ : ℕ → ℕ, StrictMono σ ∧ P i (μ ∘ σ)) :
    ∃ μ : ℕ → ℕ, StrictMono μ ∧ ∀ i ∈ s, P i μ := by
  revert hex
  refine Finset.induction_on s ?_ ?_
  · intro _
    exact ⟨id, strictMono_id, fun i hi => by simp at hi⟩
  · intro j s _ ih hex
    obtain ⟨μ, hμ, hP⟩ := ih (fun i hi => hex i (Finset.mem_insert_of_mem hi))
    obtain ⟨σ, hσ, hPj⟩ := hex j (Finset.mem_insert_self j s) μ hμ
    refine ⟨μ ∘ σ, hμ.comp hσ, fun i hi => ?_⟩
    rcases Finset.mem_insert.mp hi with rfl | hi
    · exact hPj
    · exact hsub i μ σ hσ (hP i hi)

/-- Shifting an increasing sequence of indices to start after a given chart. -/
theorem strictMono_shift {μ : ℕ → ℕ} (hμ : StrictMono μ) {N s : ℕ} (hs : s ≤ N) :
    StrictMono (fun n => μ n + N - s) := by
  intro m n hmn
  have := hμ hmn
  show μ m + N - s < μ n + N - s
  omega

attribute [local instance] PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact
attribute [local instance] PointedFlowData.topology PointedFlowData.charted
  PointedFlowData.smooth PointedFlowData.t2 PointedFlowData.sigmaCompact
attribute [local instance] sourceDomTop sourceDomCharted sourceDomSmooth sourceDomT2
  targetDomTop targetDomCharted targetDomSmooth targetDomT2 cghSupCharted cghSup_isManifold

variable {M : Type u} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3,M;ℝ⟯} {κ : ℝ}

/-- **One subsequence for finitely many common charts (gluing, first step).** From the soliton
and an escaping sequence alone: on the CGH data carrying the classified R21 cylinder, with
one common-coefficient choice `A` for every chart, for every finite family of charts, connected
compact sets of their working cylinders and uniform component C⁰ bounds of field and source,
with arbitrary centre times `τ i < 0`, there is one increasing sequence of indices `μ` such
that in every chart of the family the
fields at the CGH indices `co.φ (μ n + N)` converge to a continuous limit, and in the cylinder
coordinates of any sphere chart each limit is constant along the axial segments of its
working domain. -/
theorem steady_normalized_CGH_common_subsequence (h : SteadyNoncollapsed3 g f κ) (p : M)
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
        ∃ μ : ℕ → ℕ, StrictMono μ ∧ ∀ i ∈ s, ∃ v : ST → Model 3, ContinuousOn v (K i) ∧
          (∀ z ∈ K i, Tendsto (fun n => localVectorCoordinates
            ((A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)).center (μ n + N - (A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)).start))
            (U (co.φ ((A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)).start +
              (μ n + N - (A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)).start)))
              (shiftedRealCoordinates (b i) (τ i) (y₀ i) z).1)
            (shiftedRealCoordinates (b i) (τ i) (y₀ i) z).2) atTop (𝓝 (v z))) ∧
          ∀ (θ : SpatialNeckSphere) (q : ℝ × Model 3) (r₁ : ℝ),
            (∀ r ∈ Icc (0:ℝ) 1, q + (r*r₁) • axialDir ∈ (cylStraightening e (α i) θ).domain
              (modelDomain (b i) (τ i) (y₀ i) (K i) (cylStraightening e (α i) θ).O)) →
            (cylStraightening e (α i) θ).field
              (fun x => v ((shiftedRealHomeomorph (b i) (τ i) (y₀ i)).symm x)) (q + r₁ • axialDir) =
            (cylStraightening e (α i) θ).field
              (fun x => v ((shiftedRealHomeomorph (b i) (τ i) (y₀ i)).symm x)) q := by
  obtain ⟨P,phi,hphi,Phi,R,bf,hsrc,htgt,co,mark,e,hmark,hmodel,C,hC,H⟩ :=
    steady_normalized_CGH_cylinder_invariance h p x hescape
  choose A hA using H
  refine ⟨P,phi,hphi,Phi,R,bf,hsrc,htgt,co,mark,e,hmark,hmodel,A,?_⟩
  intro V d
  dsimp only
  intro ι _ s τ hτ α y₀ hy₀ b K B S N hdata
  refine exists_common_subseq s _ ?_ ?_
  · -- stability under further subsequences
    intro i μ σ hσ hP
    obtain ⟨v, hvK, hvc, hinv⟩ := hP
    exact ⟨v, hvK, fun z hz => (hvc z hz).comp hσ.tendsto_atTop, hinv⟩
  · intro i hi μ hμ
    obtain ⟨hB, hS, hK, hpre, hKR, hN, hval, hsource⟩ := hdata i hi
    have Hk := hA (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i) V d
    dsimp only at Hk
    obtain ⟨σ, hσ, v, hvK, hvc, _τ, _hτ, _hax, hinv⟩ := Hk (B i) (S i) hB hS hval hsource (K i)
      hK hpre hKR (fun n => μ n + N - (A (τ i) (hτ i) (α i) (y₀ i) (hy₀ i) (b i)).start) (strictMono_shift hμ hN)
    exact ⟨σ, hσ, v, hvK, hvc, hinv⟩

section Consistency

variable {X : PointedFlowSeq.{u,0,0} (I := I3)} {P : PointedRiemannianManifold.{u,0,0} I3}
  {phi : ℕ → ℕ} (Phi : PointedCGHMaps X P phi) (R : SmoothRiemannianMetric I3 P.M)
  (bf : BumpFamily Phi) (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
  (co : HalfLineMetricConvergenceData Phi R bf hsrc htgt)

/-- On a source domain, the chart coordinates of a field read back through the trivialization
of the same chart of the limit manifold give the field itself. -/
theorem cgh_open_coordinates_trivFromE {k : ℕ} (center : SourceDomain Phi k)
    (σ : SmoothVectorField (SourceDomain Phi k)) {y : Model 3}
    (hy : y ∈ (extChartAt (model 3) center).target) {α' X' : P.M}
    (hα : (center : P.M) = α') (hX : ((extChartAt (model 3) center).symm y : P.M) = X') :
    (trivFromE (model 3) α' X' (localVectorCoordinates center σ y) : Model 3) =
      σ ((extChartAt (model 3) center).symm y) := by
  subst hα hX
  have hb := chartLeviCivitaGoodSet_mem_baseSet (chart_point_good center hy)
  have hh := (cghSup_open_target (sourceOpen Phi k) center y).mp hy
  have hv := cghSup_open_symm_val (sourceOpen Phi k) center hy
  have hx : (((extChartAt (model 3) center).symm y : SourceDomain Phi k) : P.M) ∈
      (extChartAt (model 3) (center : P.M)).source := by
    rw [hv]
    exact (extChartAt (model 3) (center : P.M)).map_target hh.1
  rw [← cghSup_open_trivFromE (sourceOpen Phi k) center _ hx]
  simp only [localVectorCoordinates, Function.comp_apply, chartE_section_repr_eq_trivToE]
  exact trivFromE_trivToE (model 3) center hb _

/-- Values of a family of fields on the source domains depend only on the index, the time
and the point of the limit manifold. -/
theorem sourceField_congr (U : ∀ k : ℕ, ℝ → SmoothVectorField (SourceDomain Phi k))
    {k₁ k₂ : ℕ} (hk : k₁ = k₂) {t₁ t₂ : ℝ} (ht : t₁ = t₂)
    (x₁ : SourceDomain Phi k₁) (x₂ : SourceDomain Phi k₂) (hx : (x₁ : P.M) = (x₂ : P.M)) :
    (U k₁ t₁ x₁ : Model 3) = (U k₂ t₂ x₂ : Model 3) := by
  subst hk ht
  have : x₁ = x₂ := Subtype.ext hx
  subst this
  rfl

/-- **The glued limit does not depend on the chart.** Two common charts read the same CGH
indices `co.φ (μ n + N)`. If their limits are taken at the same time and the same point of
the limit manifold, the limit vectors, read through the two chart trivializations, coincide. -/
theorem cgh_limit_vector_eq (U : ∀ k : ℕ, ℝ → SmoothVectorField (SourceDomain Phi k))
    {τ₁ τ₂ : ℝ} {α₁ α₂ : P.M} {y₁ y₂ : Model 3} {b₁ b₂ : OrthonormalBasis (Fin 3) ℝ E3}
    (a₁ : CGHCommonCoefficients Phi R bf hsrc htgt co τ₁ α₁ y₁ b₁)
    (a₂ : CGHCommonCoefficients Phi R bf hsrc htgt co τ₂ α₂ y₂ b₂)
    {μ : ℕ → ℕ} {N : ℕ} (hN₁ : a₁.start ≤ N) (hN₂ : a₂.start ≤ N)
    {z₁ z₂ : ST} (hz₁ : z₁ ∈ parabolicCylinder a₁.outer) (hz₂ : z₂ ∈ parabolicCylinder a₂.outer)
    {w₁ w₂ : Model 3}
    (h₁ : Tendsto (fun n => localVectorCoordinates (a₁.center (μ n + N - a₁.start))
      (U (co.φ (a₁.start + (μ n + N - a₁.start))) (shiftedRealCoordinates b₁ τ₁ y₁ z₁).1)
      (shiftedRealCoordinates b₁ τ₁ y₁ z₁).2) atTop (𝓝 w₁))
    (h₂ : Tendsto (fun n => localVectorCoordinates (a₂.center (μ n + N - a₂.start))
      (U (co.φ (a₂.start + (μ n + N - a₂.start))) (shiftedRealCoordinates b₂ τ₂ y₂ z₂).1)
      (shiftedRealCoordinates b₂ τ₂ y₂ z₂).2) atTop (𝓝 w₂))
    (ht : (shiftedRealCoordinates b₁ τ₁ y₁ z₁).1 = (shiftedRealCoordinates b₂ τ₂ y₂ z₂).1)
    (hpt : (extChartAt (model 3) α₁).symm (shiftedRealCoordinates b₁ τ₁ y₁ z₁).2 =
      (extChartAt (model 3) α₂).symm (shiftedRealCoordinates b₂ τ₂ y₂ z₂).2) :
    (trivFromE (model 3) α₁ ((extChartAt (model 3) α₁).symm
        (shiftedRealCoordinates b₁ τ₁ y₁ z₁).2) w₁ : Model 3) =
      trivFromE (model 3) α₂ ((extChartAt (model 3) α₂).symm
        (shiftedRealCoordinates b₂ τ₂ y₂ z₂).2) w₂ := by
  set X₁ := (extChartAt (model 3) α₁).symm (shiftedRealCoordinates b₁ τ₁ y₁ z₁).2 with hX₁
  set X₂ := (extChartAt (model 3) α₂).symm (shiftedRealCoordinates b₂ τ₂ y₂ z₂).2 with hX₂
  -- the two sequences of field values
  have hterm₁ : ∀ n, (trivFromE (model 3) α₁ X₁ (localVectorCoordinates
      (a₁.center (μ n + N - a₁.start))
      (U (co.φ (a₁.start + (μ n + N - a₁.start))) (shiftedRealCoordinates b₁ τ₁ y₁ z₁).1)
      (shiftedRealCoordinates b₁ τ₁ y₁ z₁).2) : Model 3) =
      U (co.φ (a₁.start + (μ n + N - a₁.start))) (shiftedRealCoordinates b₁ τ₁ y₁ z₁).1
        ((extChartAt (model 3) (a₁.center (μ n + N - a₁.start))).symm
          (shiftedRealCoordinates b₁ τ₁ y₁ z₁).2) := fun n =>
    cgh_open_coordinates_trivFromE Phi _ _ (a₁.chart _ z₁ hz₁) (a₁.center_val _)
      (cgh_common_chart_point Phi R bf hsrc htgt co α₁ y₁ b₁ a₁ _ z₁ hz₁).2
  have hterm₂ : ∀ n, (trivFromE (model 3) α₂ X₂ (localVectorCoordinates
      (a₂.center (μ n + N - a₂.start))
      (U (co.φ (a₂.start + (μ n + N - a₂.start))) (shiftedRealCoordinates b₂ τ₂ y₂ z₂).1)
      (shiftedRealCoordinates b₂ τ₂ y₂ z₂).2) : Model 3) =
      U (co.φ (a₂.start + (μ n + N - a₂.start))) (shiftedRealCoordinates b₂ τ₂ y₂ z₂).1
        ((extChartAt (model 3) (a₂.center (μ n + N - a₂.start))).symm
          (shiftedRealCoordinates b₂ τ₂ y₂ z₂).2) := fun n =>
    cgh_open_coordinates_trivFromE Phi _ _ (a₂.chart _ z₂ hz₂) (a₂.center_val _)
      (cgh_common_chart_point Phi R bf hsrc htgt co α₂ y₂ b₂ a₂ _ z₂ hz₂).2
  have hsame : ∀ n,
      (U (co.φ (a₁.start + (μ n + N - a₁.start))) (shiftedRealCoordinates b₁ τ₁ y₁ z₁).1
        ((extChartAt (model 3) (a₁.center (μ n + N - a₁.start))).symm
          (shiftedRealCoordinates b₁ τ₁ y₁ z₁).2) : Model 3) =
      U (co.φ (a₂.start + (μ n + N - a₂.start))) (shiftedRealCoordinates b₂ τ₂ y₂ z₂).1
        ((extChartAt (model 3) (a₂.center (μ n + N - a₂.start))).symm
          (shiftedRealCoordinates b₂ τ₂ y₂ z₂).2) := by
    intro n
    refine sourceField_congr Phi U (by congr 1; omega) ht _ _ ?_
    rw [(cgh_common_chart_point Phi R bf hsrc htgt co α₁ y₁ b₁ a₁ _ z₁ hz₁).2,
      (cgh_common_chart_point Phi R bf hsrc htgt co α₂ y₂ b₂ a₂ _ z₂ hz₂).2]
    exact hpt
  have hl₁ := ((trivFromE (model 3) α₁ X₁).continuous.tendsto w₁).comp h₁
  have hl₂ := ((trivFromE (model 3) α₂ X₂).continuous.tendsto w₂).comp h₂
  have hl₁' : Tendsto (fun n =>
      (U (co.φ (a₂.start + (μ n + N - a₂.start))) (shiftedRealCoordinates b₂ τ₂ y₂ z₂).1
        ((extChartAt (model 3) (a₂.center (μ n + N - a₂.start))).symm
          (shiftedRealCoordinates b₂ τ₂ y₂ z₂).2) : Model 3)) atTop
      (𝓝 (trivFromE (model 3) α₁ X₁ w₁ : Model 3)) :=
    hl₁.congr fun n => (hterm₁ n).trans (hsame n)
  have hl₂' : Tendsto (fun n =>
      (U (co.φ (a₂.start + (μ n + N - a₂.start))) (shiftedRealCoordinates b₂ τ₂ y₂ z₂).1
        ((extChartAt (model 3) (a₂.center (μ n + N - a₂.start))).symm
          (shiftedRealCoordinates b₂ τ₂ y₂ z₂).2) : Model 3)) atTop
      (𝓝 (trivFromE (model 3) α₂ X₂ w₂ : Model 3)) :=
    hl₂.congr fun n => hterm₂ n
  exact tendsto_nhds_unique hl₁' hl₂'

end Consistency

end BryantVerification.VectorTransport
