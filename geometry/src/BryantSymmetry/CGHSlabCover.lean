import BryantSymmetry.SteadyFieldEstimate

/-! From the common charts to a compact set of space-time, once and for all.

Every estimate of the actual CGH data is first obtained in a common chart, on a compact set of
its working cylinder and from some member on. To be used it has to be read at the points
`e (θ, ζ)` of the limit manifold and at given times. This passage is the same for every
property, so it is proved here for an arbitrary property `Q k t y` of an index, a time and a
point of the source domain of that index.

* `cgh_compact_of_charts`: a family of common charts with compact sets, a compact set of
  space-time covered by the interiors of the regions of the charts, a sequence `μ` of
  indices tending to infinity. If in every chart the property holds on the compact set for
  the members read by `μ` from some index on, then from some index on the property holds at
  every point of the compact set of space-time, at the point of the source domain lying over
  `e q.2`.
* `cgh_slab_of_charts`: the same for the charts centred at the points of a slab
  `[t₁, t₂] × S² × [-L, L]`, with the quarter cylinders as compact sets. -/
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

attribute [local instance] PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact
attribute [local instance] PointedFlowData.topology PointedFlowData.charted
  PointedFlowData.smooth PointedFlowData.t2 PointedFlowData.sigmaCompact
attribute [local instance] sourceDomTop sourceDomCharted sourceDomSmooth sourceDomT2
  targetDomTop targetDomCharted targetDomSmooth targetDomT2 cghSupCharted cghSup_isManifold

variable {X : PointedFlowSeq.{u,0,0} (I := I3)} {P : PointedRiemannianManifold.{u,0,0} I3}
  {phi : ℕ → ℕ} (Phi : PointedCGHMaps X P phi) (R : SmoothRiemannianMetric I3 P.M)
  (bf : BumpFamily Phi) (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
  (co : HalfLineMetricConvergenceData Phi R bf hsrc htgt)
  (e : SpatialNeckCylinder ≃ₘ⟮SpatialNeckCylinderModel, I3⟯ P.M)

/-- **From the common charts to a compact set of space-time.** -/
theorem cgh_compact_of_charts {ι : Type*}
    (τ : ι → ℝ) (α : ι → P.M) (y₀ : ι → Model 3) (b : ι → OrthonormalBasis (Fin 3) ℝ E3)
    (a : ∀ i, CGHCommonCoefficients Phi R bf hsrc htgt co (τ i) (α i) (y₀ i) (b i))
    (K : ι → Set ST) (hKo : ∀ i, K i ⊆ parabolicCylinder (a i).outer)
    (Q : ∀ k : ℕ, ℝ → SourceDomain Phi k → Prop)
    {μ : ℕ → ℕ} (hμ : Tendsto μ atTop atTop)
    {Ω : Set (ℝ × SpatialNeckCylinder)} (hΩ : IsCompact Ω)
    (hcov : ∀ q ∈ Ω, ∃ i, e q.2 ∈ (chartAt (Model 3) (α i)).source ∧
      (shiftedRealHomeomorph (b i) (τ i) (y₀ i)).symm
        (q.1, extChartAt (model 3) (α i) (e q.2)) ∈ interior (K i))
    (hQ : ∀ i, ∀ᶠ n in atTop, ∀ m : ℕ, μ n = (a i).start + m → ∀ z ∈ K i,
      Q (co.φ ((a i).start + m)) (shiftedRealCoordinates (b i) (τ i) (y₀ i) z).1
        ((extChartAt (model 3) ((a i).center m)).symm
          (shiftedRealCoordinates (b i) (τ i) (y₀ i) z).2)) :
    ∀ᶠ n in atTop, ∀ q ∈ Ω, ∃ y : SourceDomain Phi (co.φ (μ n)),
      (y : P.M) = e q.2 ∧ Q (co.φ (μ n)) q.1 y := by
  classical
  have hOpen : ∀ i, IsOpen {q : ℝ × SpatialNeckCylinder |
      e q.2 ∈ (chartAt (Model 3) (α i)).source ∧
      (shiftedRealHomeomorph (b i) (τ i) (y₀ i)).symm
        (q.1, extChartAt (model 3) (α i) (e q.2)) ∈ interior (K i)} := fun i =>
    chart_region_isOpen e (α i) (b i) (τ i) (y₀ i) (K i)
  obtain ⟨s', hs'⟩ := hΩ.elim_finite_subcover
    (fun i => {q : ℝ × SpatialNeckCylinder |
      e q.2 ∈ (chartAt (Model 3) (α i)).source ∧
      (shiftedRealHomeomorph (b i) (τ i) (y₀ i)).symm
        (q.1, extChartAt (model 3) (α i) (e q.2)) ∈ interior (K i)}) hOpen
    (fun q hq => by
      obtain ⟨i, hi⟩ := hcov q hq
      exact mem_iUnion.mpr ⟨i, hi⟩)
  have hev : ∀ i ∈ s', ∀ᶠ n in atTop, (∀ m : ℕ, μ n = (a i).start + m → ∀ z ∈ K i,
      Q (co.φ ((a i).start + m)) (shiftedRealCoordinates (b i) (τ i) (y₀ i) z).1
        ((extChartAt (model 3) ((a i).center m)).symm
          (shiftedRealCoordinates (b i) (τ i) (y₀ i) z).2)) ∧ (a i).start ≤ μ n := fun i _ =>
    (hQ i).and (hμ.eventually (eventually_ge_atTop (a i).start))
  filter_upwards [(Filter.eventually_all_finset s').mpr hev] with n hn
  intro q hq
  obtain ⟨i, hi', hqi⟩ := mem_iUnion₂.mp (hs' hq)
  obtain ⟨hE, hst⟩ := hn i hi'
  obtain ⟨m, hm⟩ : ∃ m, μ n = (a i).start + m := ⟨μ n - (a i).start, by omega⟩
  have hsrc_i : e q.2 ∈ (chartAt (Model 3) (α i)).source := hqi.1
  have hzK := interior_subset hqi.2
  have hsh : shiftedRealCoordinates (b i) (τ i) (y₀ i)
      ((shiftedRealHomeomorph (b i) (τ i) (y₀ i)).symm
        (q.1, extChartAt (model 3) (α i) (e q.2))) =
      (q.1, extChartAt (model 3) (α i) (e q.2)) :=
    (shiftedRealHomeomorph (b i) (τ i) (y₀ i)).apply_symm_apply _
  have hQz := hE m hm _ hzK
  have hpt := (cgh_common_chart_point Phi R bf hsrc htgt co (α i) (y₀ i) (b i) (a i) m _
    (hKo i hzK)).2
  rw [hsh] at hQz hpt
  have hptM : (((extChartAt (model 3) ((a i).center m)).symm
      (extChartAt (model 3) (α i) (e q.2)) : SourceDomain Phi (co.φ ((a i).start + m))) : P.M) =
      e q.2 :=
    hpt.trans ((extChartAt (model 3) (α i)).left_inv (by
      rw [extChartAt_source (I := model 3)]
      exact hsrc_i))
  have key : ∀ k', k' = (a i).start + m → ∃ y : SourceDomain Phi (co.φ k'),
      (y : P.M) = e q.2 ∧ Q (co.φ k') q.1 y := by
    rintro k' rfl
    exact ⟨_, hptM, hQz⟩
  exact key (μ n) hm

/-- **From the common charts to a slab.** The charts are those centred at the points
`e (θ₀, ζ₀)` of the slab and at the times of `[t₁, t₂]`; the compact sets are the closed
quarter cylinders. -/
theorem cgh_slab_of_charts
    (A : ∀ (τ₀ : ℝ), τ₀ < 0 → ∀ (α : P.M) (y₀ : Model 3),
      y₀ ∈ (extChartAt (model 3) α).target → ∀ b : OrthonormalBasis (Fin 3) ℝ E3,
      CGHCommonCoefficients Phi R bf hsrc htgt co τ₀ α y₀ b)
    (b₀ : OrthonormalBasis (Fin 3) ℝ E3)
    (Q : ∀ k : ℕ, ℝ → SourceDomain Phi k → Prop)
    {μ : ℕ → ℕ} (hμ : Tendsto μ atTop atTop)
    {t₁ t₂ L : ℝ} (ht₂ : t₂ < 0)
    (hQ : ∀ (τ₀ : ℝ) (hτ₀ : τ₀ ∈ Icc t₁ t₂) (θ₀ : SpatialNeckSphere) (ζ₀ : ℝ)
      (_ : ζ₀ ∈ Icc (-L) L),
      ∀ᶠ n in atTop, ∀ m : ℕ,
        μ n = (A τ₀ (lt_of_le_of_lt hτ₀.2 ht₂) (e (θ₀, ζ₀))
          (extChartAt (model 3) (e (θ₀, ζ₀)) (e (θ₀, ζ₀)))
          (mem_extChartAt_target (I := model 3) (e (θ₀, ζ₀))) b₀).start + m →
        ∀ z ∈ closedParabolicCylinder (V := E3)
          ((A τ₀ (lt_of_le_of_lt hτ₀.2 ht₂) (e (θ₀, ζ₀))
            (extChartAt (model 3) (e (θ₀, ζ₀)) (e (θ₀, ζ₀)))
            (mem_extChartAt_target (I := model 3) (e (θ₀, ζ₀))) b₀).radius/4),
          Q (co.φ ((A τ₀ (lt_of_le_of_lt hτ₀.2 ht₂) (e (θ₀, ζ₀))
              (extChartAt (model 3) (e (θ₀, ζ₀)) (e (θ₀, ζ₀)))
              (mem_extChartAt_target (I := model 3) (e (θ₀, ζ₀))) b₀).start + m))
            (shiftedRealCoordinates b₀ τ₀
              (extChartAt (model 3) (e (θ₀, ζ₀)) (e (θ₀, ζ₀))) z).1
            ((extChartAt (model 3) ((A τ₀ (lt_of_le_of_lt hτ₀.2 ht₂) (e (θ₀, ζ₀))
              (extChartAt (model 3) (e (θ₀, ζ₀)) (e (θ₀, ζ₀)))
              (mem_extChartAt_target (I := model 3) (e (θ₀, ζ₀))) b₀).center m)).symm
              (shiftedRealCoordinates b₀ τ₀
                (extChartAt (model 3) (e (θ₀, ζ₀)) (e (θ₀, ζ₀))) z).2)) :
    ∀ᶠ n in atTop, ∀ t ∈ Icc t₁ t₂, ∀ (θ : SpatialNeckSphere), ∀ ζ ∈ Icc (-L) L,
      ∃ y : SourceDomain Phi (co.φ (μ n)), (y : P.M) = e (θ, ζ) ∧ Q (co.φ (μ n)) t y := by
  have hτ : ∀ i : ↥(Icc t₁ t₂ ×ˢ ((univ : Set SpatialNeckSphere) ×ˢ Icc (-L) L)), i.1.1 < 0 :=
    fun i => lt_of_le_of_lt i.2.1.2 ht₂
  have hΩ : IsCompact (Icc t₁ t₂ ×ˢ ((univ : Set SpatialNeckSphere) ×ˢ Icc (-L) L)) :=
    isCompact_Icc.prod (isCompact_univ.prod isCompact_Icc)
  have hrad : ∀ i : ↥(Icc t₁ t₂ ×ˢ ((univ : Set SpatialNeckSphere) ×ˢ Icc (-L) L)),
      0 < (A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2))
        (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2)))
        (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).radius := fun i =>
    (A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2))
      (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2)))
      (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).radius_pos
  have key := cgh_compact_of_charts Phi R bf hsrc htgt co e
    (ι := ↥(Icc t₁ t₂ ×ˢ ((univ : Set SpatialNeckSphere) ×ˢ Icc (-L) L)))
    (fun i => i.1.1) (fun i => e (i.1.2.1, i.1.2.2))
    (fun i => extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2)))
    (fun _ => b₀)
    (fun i => A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2))
      (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2)))
      (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀)
    (fun i => closedParabolicCylinder (V := E3)
      ((A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2))
        (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2)))
        (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).radius/4))
    (fun i => (closedParabolicCylinder_subset (by linarith [hrad i])
      (by linarith [hrad i])).trans (parabolicCylinder_mono
        (A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2))
          (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2)))
          (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).radius_pos.le
        (A i.1.1 (hτ i) (e (i.1.2.1, i.1.2.2))
          (extChartAt (model 3) (e (i.1.2.1, i.1.2.2)) (e (i.1.2.1, i.1.2.2)))
          (mem_extChartAt_target (I := model 3) (e (i.1.2.1, i.1.2.2))) b₀).radius_lt_outer.le))
    Q hμ hΩ
    (fun q hq => by
      refine ⟨⟨q, hq⟩, mem_chart_source (Model 3) (e (q.2.1, q.2.2)), ?_⟩
      show (shiftedRealHomeomorph b₀ q.1
        (extChartAt (model 3) (e (q.2.1, q.2.2)) (e (q.2.1, q.2.2)))).symm
        (q.1, extChartAt (model 3) (e (q.2.1, q.2.2)) (e (q.2.1, q.2.2))) ∈ _
      rw [shiftedRealHomeomorph_symm_center]
      exact zero_mem_interior_closedParabolicCylinder
        (by linarith [hrad ⟨q, hq⟩]))
    (fun i => hQ i.1.1 i.2.1 i.1.2.1 i.1.2.2 i.2.2.2)
  filter_upwards [key] with n hn
  intro t ht θ ζ hζ
  exact hn (t, (θ, ζ)) ⟨ht, mem_univ θ, hζ⟩

end BryantVerification.VectorTransport
