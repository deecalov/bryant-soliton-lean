import BryantSymmetry.NormalizedCommonBounds

noncomputable section
set_option autoImplicit false
open Bundle Manifold Set
open scoped Manifold ContDiff
namespace BryantVerification.CGHCoordinates
open DifferentialGeometry BryantVerification.UpstreamAdapter BryantVerification.Symmetry
set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
/-- Supnorm charts on an native manifold: every R17 chart followed by `L`. -/
@[instance_reducible]
def cghSupCharted (M : Type*) [TopologicalSpace M] [ChartedSpace (EuclideanSpace ℝ (Fin 3)) M] :
    ChartedSpace (Model 3) M where
  atlas := (fun e => e.transHomeomorph r17EuclideanEquiv.symm.toHomeomorph) '' atlas (EuclideanSpace ℝ (Fin 3)) M
  chartAt p := (chartAt (EuclideanSpace ℝ (Fin 3)) p).transHomeomorph r17EuclideanEquiv.symm.toHomeomorph
  mem_chart_source p := by simp [mem_chart_source]
  chart_mem_atlas p := ⟨_, chart_mem_atlas _ p, rfl⟩

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (EuclideanSpace ℝ (Fin 3)) M]
  [IsManifold (𝓡 3) ∞ M]

theorem cghSup_transition_contDiffOn (τ : OpenPartialHomeomorph (EuclideanSpace ℝ (Fin 3)) (EuclideanSpace ℝ (Fin 3)))
    (hτ : ContDiffOn ℝ ∞ τ τ.source) :
    ContDiffOn ℝ ∞ (fun y => r17EuclideanEquiv.symm (τ (r17EuclideanEquiv.symm.symm y)))
      (r17EuclideanEquiv.symm.symm ⁻¹' τ.source) :=
  r17EuclideanEquiv.symm.contDiff.comp_contDiffOn
    (hτ.comp r17EuclideanEquiv.symm.symm.contDiff.contDiffOn (fun _ hy => hy))

omit [IsManifold (𝓡 3) ∞ M] in
theorem cgh_atlas_transition_contDiffOn [h : IsManifold (𝓡 3) ∞ M]
    {φ ψ : OpenPartialHomeomorph M (EuclideanSpace ℝ (Fin 3))} (hφ : φ ∈ atlas (EuclideanSpace ℝ (Fin 3)) M)
    (hψ : ψ ∈ atlas (EuclideanSpace ℝ (Fin 3)) M) :
    ContDiffOn ℝ ∞ (φ.symm ≫ₕ ψ) (φ.symm ≫ₕ ψ).source := by
  have hG := (mem_groupoid_of_pregroupoid.mp (HasGroupoid.compatible
    (G := contDiffGroupoid ∞ (𝓡 3)) hφ hψ)).1
  simpa [contDiffPregroupoid] using hG

attribute [local instance] cghSupCharted

/-- The Supnorm charts form a smooth atlas. -/
theorem cghSup_isManifold : IsManifold (model 3) ∞ M := by
  apply isManifold_of_contDiffOn
  rintro _ _ ⟨φ, hφ, rfl⟩ ⟨ψ, hψ, rfl⟩
  have hτ := cgh_atlas_transition_contDiffOn hφ hψ
  have h := cghSup_transition_contDiffOn _ hτ
  refine (h.congr_mono ?_ ?_)
  · intro y hy
    simp [mfld_simps] at hy ⊢
  · intro y hy
    simp [mfld_simps] at hy ⊢
    exact hy

attribute [local instance] cghSup_isManifold

omit [IsManifold (𝓡 3) ∞ M] in
theorem cghSup_extChartAt_symm (x : M) (z : Model 3) :
    (extChartAt (model 3) x).symm z = (chartAt (EuclideanSpace ℝ (Fin 3)) x).symm (r17EuclideanEquiv.symm.symm z) := rfl

omit [IsManifold (𝓡 3) ∞ M] in
theorem cghSup_extChartAt_apply (x y : M) :
    extChartAt (model 3) x y = r17EuclideanEquiv.symm (chartAt (EuclideanSpace ℝ (Fin 3)) x y) := rfl

omit [IsManifold (𝓡 3) ∞ M] in
theorem cghSup_extChartAt_target (x : M) :
    (extChartAt (model 3) x).target = r17EuclideanEquiv.symm.symm ⁻¹' (chartAt (EuclideanSpace ℝ (Fin 3)) x).target := by
  rw [extChartAt_target]
  ext z
  simp [mfld_simps]
  rfl

omit [IsManifold (𝓡 3) ∞ M] in
theorem cghSup_extChartAt_source (x : M) :
    (extChartAt (model 3) x).source = (chartAt (EuclideanSpace ℝ (Fin 3)) x).source := by
  rw [extChartAt_source]
  rfl

/-- The identity is smooth from the Supnorm charts to the native Euclidean charts. -/
theorem cghSup_contMDiff_toR17 : ContMDiff (model 3) (𝓡 3) ∞ (id : M → M) := by
  rw [contMDiff_iff]
  refine ⟨continuous_id, fun x y => ?_⟩
  have hc := contDiffOn_ext_coord_change (I := 𝓡 3) (n := ∞) y x
  refine (hc.comp r17EuclideanEquiv.symm.symm.contDiff.contDiffOn ?_).congr ?_
  · intro z hz
    rw [cghSup_extChartAt_target] at hz
    simp only [mfld_simps] at hz ⊢
    exact ⟨hz.1, hz.2⟩
  · intro z _
    simp only [Function.comp_apply, id_eq, cghSup_extChartAt_symm]
    rfl

/-- The identity is smooth from the native Euclidean charts to the Supnorm charts. -/
theorem cghSup_contMDiff_fromR17 : ContMDiff (𝓡 3) (model 3) ∞ (id : M → M) := by
  rw [contMDiff_iff]
  refine ⟨continuous_id, fun x y => ?_⟩
  have hc := contDiffOn_ext_coord_change (I := 𝓡 3) (n := ∞) y x
  refine (r17EuclideanEquiv.symm.contDiff.comp_contDiffOn hc).mono ?_ |>.congr ?_
  · intro z hz
    simp only [mfld_simps] at hz ⊢
    exact ⟨hz.1, hz.2⟩
  · intro z _
    simp only [Function.comp_apply, id_eq, cghSup_extChartAt_apply]
    rfl

/-- The identity of `M`, from the Supnorm charts to the native Euclidean charts. -/
def cghSupEquiv (M : Type*) [TopologicalSpace M] [ChartedSpace (EuclideanSpace ℝ (Fin 3)) M]
    [IsManifold (𝓡 3) ∞ M] : M ≃ₘ⟮model 3, 𝓡 3⟯ M where
  toEquiv := Equiv.refl M
  contMDiff_toFun := cghSup_contMDiff_toR17
  contMDiff_invFun := cghSup_contMDiff_fromR17

theorem cghSupEquiv_apply (x : M) : cghSupEquiv M x = x := rfl

omit [IsManifold (𝓡 3) ∞ M] in
private theorem cghSup_written_eqOn (x : M) :
    EqOn (writtenInExtChartAt (model 3) (𝓡 3) x (id : M → M))
      (fun z => r17EuclideanEquiv.symm.symm z) (extChartAt (model 3) x).target := by
  intro z hz
  rw [cghSup_extChartAt_target] at hz
  simp only [writtenInExtChartAt, Function.comp_apply, id_eq, cghSup_extChartAt_symm]
  exact (chartAt (EuclideanSpace ℝ (Fin 3)) x).right_inv hz

theorem cghSupEquiv_mfderiv (x : M) :
    mfderiv (model 3) (𝓡 3) (cghSupEquiv M : M → M) x =
      r17EuclideanEquiv.symm.symm.toContinuousLinearMap := by
  change mfderiv (model 3) (𝓡 3) (id : M → M) x = _
  have hbase : HasFDerivWithinAt (fun z => r17EuclideanEquiv.symm.symm z)
      r17EuclideanEquiv.symm.symm.toContinuousLinearMap (range (model 3)) (extChartAt (model 3) x x) :=
    r17EuclideanEquiv.symm.symm.hasFDerivWithinAt
  have hpoint : writtenInExtChartAt (model 3) (𝓡 3) x (id : M → M) (extChartAt (model 3) x x) =
      r17EuclideanEquiv.symm.symm (extChartAt (model 3) x x) :=
    cghSup_written_eqOn x (mem_extChartAt_target x)
  refine HasMFDerivAt.mfderiv ⟨continuousAt_id, hbase.congr_of_eventuallyEq ?_ hpoint⟩
  rw [Filter.EventuallyEq, ← nhdsWithin_extChartAt_target_eq (I := model 3) x]
  exact eventually_nhdsWithin_iff.mpr (Filter.Eventually.of_forall fun _ hy =>
    cghSup_written_eqOn x hy)


end BryantVerification.CGHCoordinates
