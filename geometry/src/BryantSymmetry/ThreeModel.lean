import BryantSymmetry.CurvatureOperatorPositive

/-! The R17 manifold as a manifold modelled on Euclidean space itself.

Several upstream kappa-solution theorems (fixed-kappa compactness, the cylindrical
limit of normalized flows, strong necks) are stated only for the model
`𝓡 3 = 𝓘(ℝ, EuclideanSpace ℝ (Fin 3))`, whose charts take values in Euclidean space.
The R18 model `(model 3).transContinuousLinearEquiv L` has an inner product but its
charts still take values in `Fin 3 → ℝ`. Here the same manifold `M` receives the
charts `φ ≫ L`; the identity of `M` is a diffeomorphism between the two structures,
with derivative `L⁻¹`. No norm identification is made. -/
noncomputable section
open Bundle Manifold Set
open scoped Manifold ContDiff

namespace BryantVerification.Symmetry
open DifferentialGeometry DifferentialGeometry.Geometry
open BryantVerification.UpstreamAdapter

/-- Euclidean charts on an R17 manifold: every R17 chart followed by `L`. -/
@[instance_reducible]
def r17ThreeCharted (M : Type*) [TopologicalSpace M] [ChartedSpace (Model 3) M] :
    ChartedSpace (EuclideanSpace ℝ (Fin 3)) M where
  atlas := (fun e => e.transHomeomorph r17EuclideanEquiv.toHomeomorph) '' atlas (Model 3) M
  chartAt p := (chartAt (Model 3) p).transHomeomorph r17EuclideanEquiv.toHomeomorph
  mem_chart_source p := by simp [mem_chart_source]
  chart_mem_atlas p := ⟨_, chart_mem_atlas _ p, rfl⟩

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M]

theorem r17Three_transition_contDiffOn (τ : OpenPartialHomeomorph (Model 3) (Model 3))
    (hτ : ContDiffOn ℝ ∞ τ τ.source) :
    ContDiffOn ℝ ∞ (fun y => r17EuclideanEquiv (τ (r17EuclideanEquiv.symm y)))
      (r17EuclideanEquiv.symm ⁻¹' τ.source) :=
  r17EuclideanEquiv.contDiff.comp_contDiffOn
    (hτ.comp r17EuclideanEquiv.symm.contDiff.contDiffOn (fun _ hy => hy))

omit [IsManifold (model 3) ∞ M] in
theorem r17_atlas_transition_contDiffOn [h : IsManifold (model 3) ∞ M]
    {φ ψ : OpenPartialHomeomorph M (Model 3)} (hφ : φ ∈ atlas (Model 3) M)
    (hψ : ψ ∈ atlas (Model 3) M) :
    ContDiffOn ℝ ∞ (φ.symm ≫ₕ ψ) (φ.symm ≫ₕ ψ).source := by
  have hG := (mem_groupoid_of_pregroupoid.mp (HasGroupoid.compatible
    (G := contDiffGroupoid ∞ (model 3)) hφ hψ)).1
  simpa [contDiffPregroupoid] using hG

attribute [local instance] r17ThreeCharted

/-- The Euclidean charts form a smooth atlas. -/
theorem r17Three_isManifold : IsManifold (𝓡 3) ∞ M := by
  apply isManifold_of_contDiffOn
  rintro _ _ ⟨φ, hφ, rfl⟩ ⟨ψ, hψ, rfl⟩
  have hτ := r17_atlas_transition_contDiffOn hφ hψ
  have h := r17Three_transition_contDiffOn _ hτ
  refine (h.congr_mono ?_ ?_)
  · intro y hy
    simp [mfld_simps] at hy ⊢
  · intro y hy
    simp [mfld_simps] at hy ⊢
    exact hy

attribute [local instance] r17Three_isManifold

omit [IsManifold (model 3) ∞ M] in
theorem r17Three_extChartAt_symm (x : M) (z : EuclideanSpace ℝ (Fin 3)) :
    (extChartAt (𝓡 3) x).symm z = (chartAt (Model 3) x).symm (r17EuclideanEquiv.symm z) := rfl

omit [IsManifold (model 3) ∞ M] in
theorem r17Three_extChartAt_apply (x y : M) :
    extChartAt (𝓡 3) x y = r17EuclideanEquiv (chartAt (Model 3) x y) := rfl

omit [IsManifold (model 3) ∞ M] in
theorem r17Three_extChartAt_target (x : M) :
    (extChartAt (𝓡 3) x).target = r17EuclideanEquiv.symm ⁻¹' (chartAt (Model 3) x).target := by
  rw [extChartAt_target]
  ext z
  simp [mfld_simps]
  rfl

omit [IsManifold (model 3) ∞ M] in
theorem r17Three_extChartAt_source (x : M) :
    (extChartAt (𝓡 3) x).source = (chartAt (Model 3) x).source := by
  rw [extChartAt_source]
  rfl

/-- The identity is smooth from the Euclidean charts to the R17 charts. -/
theorem r17Three_contMDiff_toR17 : ContMDiff (𝓡 3) (model 3) ∞ (id : M → M) := by
  rw [contMDiff_iff]
  refine ⟨continuous_id, fun x y => ?_⟩
  have hc := contDiffOn_ext_coord_change (I := model 3) (n := ∞) y x
  refine (hc.comp r17EuclideanEquiv.symm.contDiff.contDiffOn ?_).congr ?_
  · intro z hz
    rw [r17Three_extChartAt_target] at hz
    simp only [mfld_simps] at hz ⊢
    exact ⟨hz.1, hz.2⟩
  · intro z _
    simp only [Function.comp_apply, id_eq, r17Three_extChartAt_symm]
    rfl

/-- The identity is smooth from the R17 charts to the Euclidean charts. -/
theorem r17Three_contMDiff_fromR17 : ContMDiff (model 3) (𝓡 3) ∞ (id : M → M) := by
  rw [contMDiff_iff]
  refine ⟨continuous_id, fun x y => ?_⟩
  have hc := contDiffOn_ext_coord_change (I := model 3) (n := ∞) y x
  refine (r17EuclideanEquiv.contDiff.comp_contDiffOn hc).mono ?_ |>.congr ?_
  · intro z hz
    simp only [mfld_simps] at hz ⊢
    exact ⟨hz.1, hz.2⟩
  · intro z _
    simp only [Function.comp_apply, id_eq, r17Three_extChartAt_apply]
    rfl

/-- The identity of `M`, from the Euclidean charts to the R17 charts. -/
def r17ThreeEquiv (M : Type*) [TopologicalSpace M] [ChartedSpace (Model 3) M]
    [IsManifold (model 3) ∞ M] : M ≃ₘ⟮𝓡 3, model 3⟯ M where
  toEquiv := Equiv.refl M
  contMDiff_toFun := r17Three_contMDiff_toR17
  contMDiff_invFun := r17Three_contMDiff_fromR17

theorem r17ThreeEquiv_apply (x : M) : r17ThreeEquiv M x = x := rfl

omit [IsManifold (model 3) ∞ M] in
private theorem r17Three_written_eqOn (x : M) :
    EqOn (writtenInExtChartAt (𝓡 3) (model 3) x (id : M → M))
      (fun z => r17EuclideanEquiv.symm z) (extChartAt (𝓡 3) x).target := by
  intro z hz
  rw [r17Three_extChartAt_target] at hz
  simp only [writtenInExtChartAt, Function.comp_apply, id_eq, r17Three_extChartAt_symm]
  exact (chartAt (Model 3) x).right_inv hz

theorem r17ThreeEquiv_mfderiv (x : M) :
    mfderiv (𝓡 3) (model 3) (r17ThreeEquiv M : M → M) x =
      r17EuclideanEquiv.symm.toContinuousLinearMap := by
  change mfderiv (𝓡 3) (model 3) (id : M → M) x = _
  have hbase : HasFDerivWithinAt (fun z => r17EuclideanEquiv.symm z)
      r17EuclideanEquiv.symm.toContinuousLinearMap (range (𝓡 3)) (extChartAt (𝓡 3) x x) :=
    r17EuclideanEquiv.symm.hasFDerivWithinAt
  have hpoint : writtenInExtChartAt (𝓡 3) (model 3) x (id : M → M) (extChartAt (𝓡 3) x x) =
      r17EuclideanEquiv.symm (extChartAt (𝓡 3) x x) :=
    r17Three_written_eqOn x (mem_extChartAt_target x)
  refine HasMFDerivAt.mfderiv ⟨continuousAt_id, hbase.congr_of_eventuallyEq ?_ hpoint⟩
  rw [Filter.EventuallyEq, ← nhdsWithin_extChartAt_target_eq (I := 𝓡 3) x]
  exact eventually_nhdsWithin_iff.mpr (Filter.Eventually.of_forall fun _ hy =>
    r17Three_written_eqOn x hy)

section Transfer

open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Tensor0SBundle
open DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.EternalFlow BryantVerification.Kappa

attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯}

private local instance : IsManifold (model 3) 1 M := IsManifold.of_le (n := ∞) (by decide)
private local instance : IsManifold (𝓡 3) 1 M := IsManifold.of_le (n := ∞) (by decide)
local instance r17ThreeTangentT2 : T2Space (TangentBundle (𝓡 3) M) :=
  tangentBundle_t2Space_of_model

/-- The R17 metric seen through the Euclidean charts. -/
abbrev r17ThreeMetric (g : SmoothRiemannianMetric (model 3) M) : SmoothRiemannianMetric (𝓡 3) M :=
  Diffeomorph.pullbackMetricCross g (r17ThreeEquiv M)

/-- The R17 potential seen through the Euclidean charts. -/
abbrev r17ThreePotential (f : C^∞⟮model 3, M; ℝ⟯) : C^∞⟮𝓡 3, M; ℝ⟯ :=
  f.comp (r17ThreeEquiv M).toContMDiffMap

omit [SigmaCompactSpace M] in
theorem r17ThreeMetric_inner (x : M) (a b : TangentSpace (𝓡 3) x) :
    (r17ThreeMetric g).inner x a b =
      g.inner x (r17EuclideanEquiv.symm a) (r17EuclideanEquiv.symm b) := by
  rw [Diffeomorph.pullbackMetricCross_inner, r17ThreeEquiv_mfderiv]
  rfl

omit [SigmaCompactSpace M] in
theorem r17ThreeMetric_scalar (x : M) :
    metricScalarAt (r17ThreeMetric g) x = metricScalarAt g x :=
  metricScalar_cross g (r17ThreeEquiv M) x

variable {kappa : ℝ}

theorem steady_three_complete (h : SteadyNoncollapsed3 g f kappa) :
    RiemannianMetricComplete (r17ThreeMetric g) :=
  RiemannianMetricComplete.pullbackCross g (r17ThreeEquiv M) h.complete

theorem steady_three_soliton (h : SteadyNoncollapsed3 g f kappa) :
    gradientRicciSoliton (r17ThreeMetric g) (r17ThreePotential f) 0 :=
  gradientRicciSoliton_pullbackCross h.steady (r17ThreeEquiv M)

theorem steady_three_noncollapsed (h : SteadyNoncollapsed3 g f kappa) :
    StaticNoncollapsed (r17ThreeMetric g) kappa :=
  (staticNoncollapsed_pullbackCross_iff g (r17ThreeEquiv M) (by simp [Model]) kappa).mpr
    h.noncollapsed

theorem steady_three_nonflat (h : SteadyNoncollapsed3 g f kappa) :
    ¬ ∀ y : M, metricRm04At (r17ThreeMetric g) y = 0 := by
  intro hz
  apply h.nonflat
  intro y
  apply (normSq0S_eq_zero_iff g y 4 _).mp
  have hy := (normSq0S_eq_zero_iff (r17ThreeMetric g) y 4 _).mpr (hz y)
  exact (metricRmNormSq_pullbackCross g (r17ThreeEquiv M) y).symm.trans hy

/-- The steady eternal flow of the R17 soliton, on the Euclidean charts. -/
abbrev r17ThreeFlow (h : SteadyNoncollapsed3 g f kappa) :
    EternalRicciFlow (r17ThreeMetric g) (r17ThreePotential f) :=
  letI : ConnectedSpace M := h.connected
  steadyEternalRicciFlow _ _ (steady_three_complete h) (steady_three_soliton h)

/-- Each pointing of the steady flow on the Euclidean charts is an ancient kappa solution
with the same kappa, for the model used by the upstream compactness theorems. -/
theorem steady_three_kappa (h : SteadyNoncollapsed3 g f kappa) (p : M) :
    IsAncientKappaSolution kappa (modelPointedFlow (r17ThreeFlow h) p) := by
  let : ConnectedSpace M := h.connected
  exact steady_pointed_model_of_model (by simp) h.connected (steady_three_soliton h) h.kappa_pos
    (steady_three_noncollapsed h) (steady_three_nonflat h) (r17ThreeFlow h) p

end Transfer

end BryantVerification.Symmetry
